import os
from pathlib import Path
import pandas as pd
import psycopg
from dotenv import load_dotenv

from journal_lots import log_batch
from pseudonymisation import get_secret_key, pseudonymize_column

BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(dotenv_path=BASE_DIR / ".env")


def get_pg_connection():
    """Open a PostgreSQL connection using environment variables from .env."""
    host = os.getenv("PG_HOST", "localhost").strip()
    port = int(os.getenv("PG_PORT", "5432").strip())
    dbname = os.getenv("PG_DB", "").strip()
    user = os.getenv("PG_USER", "").strip()
    password = os.getenv("PG_PASSWORD", "")

    if not all([host, dbname, user]):
        raise ValueError("Missing PG_HOST, PG_DB, or PG_USER in .env")

    return psycopg.connect(
        host=host,
        port=port,
        dbname=dbname,
        user=user,
        password=password or None,
    )


def read_postgres_table(conn, schema: str, table: str) -> pd.DataFrame:
    """Read an entire PostgreSQL table and preserve non-null values as strings."""
    query = f'SELECT * FROM "{schema}"."{table}"'
    with conn.cursor() as cur:
        cur.execute(query)
        rows = cur.fetchall()
        columns = [desc[0] for desc in cur.description]

    df = pd.DataFrame(rows, columns=columns)
    for col in df.columns:
        df[col] = df[col].where(df[col].isna(), df[col].astype(str))
    return df


def export_table(conn, cfg: dict, secret_key: bytes) -> None:
    """Export one PostgreSQL table to Bronze Parquet and log the batch."""
    schema = cfg["schema"]
    table = cfg["table"]
    name = cfg.get("name", f"{schema}_{table}")

    output_path = Path(cfg["output_parquet"])
    if not output_path.is_absolute():
        output_path = BASE_DIR / output_path

    try:
        df = read_postgres_table(conn, schema=schema, table=table)
        rows_read = len(df)

        for col in cfg.get("columns_to_pseudonymize", []):
            df = pseudonymize_column(df, col, secret_key)

        output_path.parent.mkdir(parents=True, exist_ok=True)
        df.to_parquet(output_path, index=False)

        log_batch(
            source_name=name,
            source_type="postgres",
            status="SUCCESS",
            rows_read=rows_read,
            rows_written=len(df),
            output_file=output_path,
            message=f"Exported {len(df.columns)} columns to Bronze Parquet",
        )
        print(f"[SUCCESS] {name} -> {output_path} ({len(df)} rows)")

    except Exception as exc:
        log_batch(
            source_name=name,
            source_type="postgres",
            status="ERROR",
            output_file=output_path,
            message=str(exc),
        )
        print(f"[ERROR] {name}: {exc}")

POSTGRES_TABLES = [
    {
        "name": "patient",
        "schema": "public",
        "table": "Patient",
        "columns_to_pseudonymize": [
            "Id_patient",
            "Num_Secu",
            "Nom",
            "Prenom",
            "EMail",
            "Tel",
            "Adresse",
        ],
        "output_parquet": "data/bronze/postgres/patient.parquet",
    },
    {
        "name": "professionnel_de_sante",
        "schema": "public",
        "table": "Professionnel_de_sante",
        "columns_to_pseudonymize": [
            "Identifiant",
            "Nom",
            "Prenom",
        ],
        "output_parquet": "data/bronze/postgres/professionnel_de_sante.parquet",
    },
    {
        "name": "consultation",
        "schema": "public",
        "table": "Consultation",
        "columns_to_pseudonymize": [
            "Id_patient",
            "Id_prof_sante",
        ],
        "output_parquet": "data/bronze/postgres/consultation.parquet",
    },
    {
        "name": "adher",
        "schema": "public",
        "table": "Adher",
        "columns_to_pseudonymize": [
            "Id_patient",
        ],
        "output_parquet": "data/bronze/postgres/adher.parquet",
    },
    {
        "name": "mutuelle",
        "schema": "public",
        "table": "Mutuelle",
        "columns_to_pseudonymize": [
            "Nom",
            "Adresse",
        ],
        "output_parquet": "data/bronze/postgres/mutuelle.parquet",
    },
    {
        "name": "specialites",
        "schema": "public",
        "table": "Specialites",
        "columns_to_pseudonymize": [],
        "output_parquet": "data/bronze/postgres/specialites.parquet",
    },
    {
        "name": "diagnostic",
        "schema": "public",
        "table": "Diagnostic",
        "columns_to_pseudonymize": [],
        "output_parquet": "data/bronze/postgres/diagnostic.parquet",
    },
    {
        "name": "prescription",
        "schema": "public",
        "table": "Prescription",
        "columns_to_pseudonymize": [],
        "output_parquet": "data/bronze/postgres/prescription.parquet",
    },
    {
        "name": "medicaments",
        "schema": "public",
        "table": "Medicaments",
        "columns_to_pseudonymize": [],
        "output_parquet": "data/bronze/postgres/medicaments.parquet",
    },
    {
        "name": "laboratoire",
        "schema": "public",
        "table": "Laboratoire",
        "columns_to_pseudonymize": [],
        "output_parquet": "data/bronze/postgres/laboratoire.parquet",
    },
    {
        "name": "salle",
        "schema": "public",
        "table": "Salle",
        "columns_to_pseudonymize": [],
        "output_parquet": "data/bronze/postgres/salle.parquet",
    },
]

def run_postgres_export(tables: list[dict] = POSTGRES_TABLES) -> None:
    """Run Bronze Parquet export for all configured PostgreSQL tables."""
    secret_key = get_secret_key()
    with get_pg_connection() as conn:
        for cfg in tables:
            export_table(conn, cfg, secret_key)


if __name__ == "__main__":
    run_postgres_export()