from pathlib import Path
import pandas as pd

from journal_lots import log_batch
from pseudonymisation import get_secret_key, pseudonymize_column

BASE_DIR = Path(__file__).resolve().parent.parent
IGNORED_EXTENSIONS = {".pdf"}


def should_skip_file(file_path: Path) -> bool:
    """Skip temporary Excel lock files (~$) and unsupported extensions like PDF."""
    return file_path.name.startswith("~$") or file_path.suffix.lower() in IGNORED_EXTENSIONS


def read_raw_file(cfg: dict) -> pd.DataFrame:
    """Read a CSV or XLSX file strictly as text to preserve raw values."""
    file_path = Path(cfg["path"])
    if not file_path.is_absolute():
        file_path = BASE_DIR / file_path

    file_type = cfg["type"].lower().strip()

    if file_type == "csv":
        return pd.read_csv(
            file_path,
            sep=cfg.get("sep", ";"),
            encoding=cfg.get("encoding", "cp1252"),
            dtype=str,
            keep_default_na=False,
        )

    if file_type == "xlsx":
        return pd.read_excel(
            file_path,
            sheet_name=cfg.get("sheet_name", 0),
            dtype=str,
            keep_default_na=False,
        )

    raise ValueError(f"Unsupported file type: '{file_type}'")


def process_file(cfg: dict, secret_key: bytes) -> None:
    """Ingest one raw file into Bronze Parquet and log the execution result."""
    file_path = Path(cfg["path"])
    if not file_path.is_absolute():
        file_path = BASE_DIR / file_path

    output_path = Path(cfg["output_parquet"])
    if not output_path.is_absolute():
        output_path = BASE_DIR / output_path

    source_name = cfg.get("name", file_path.stem)
    file_type = cfg["type"].lower().strip()

    if should_skip_file(file_path):
        log_batch(
            source_name=source_name,
            source_type=file_type,
            status="SKIPPED",
            output_file=output_path,
            message="Ignored temporary (~$) or non-tabular file",
        )
        print(f"[SKIPPED] {source_name}")
        return

    try:
        df = read_raw_file(cfg)
        rows_read = len(df)

        for col in cfg.get("columns_to_pseudonymize", []):
            df = pseudonymize_column(df, col, secret_key)

        output_path.parent.mkdir(parents=True, exist_ok=True)
        df.to_parquet(output_path, index=False)

        log_batch(
            source_name=source_name,
            source_type=file_type,
            status="SUCCESS",
            rows_read=rows_read,
            rows_written=len(df),
            output_file=output_path,
            message=f"Exported {len(df.columns)} columns to Bronze Parquet",
        )
        print(f"[SUCCESS] {source_name} -> {output_path} ({len(df)} rows)")

    except Exception as exc:
        log_batch(
            source_name=source_name,
            source_type=file_type,
            status="ERROR",
            output_file=output_path,
            message=str(exc),
        )
        print(f"[ERROR] {source_name}: {exc}")


FILE_SOURCES = [
{
        "name": "deces",
        "path": "data/sources/DECES EN FRANCE/deces.csv",
        "type": "csv",
        "sep": ",",
        "encoding": "utf-8",
        "columns_to_pseudonymize": [
            "nom",
            "prenom",
            "numero_acte_deces",
        ],
        "output_parquet": "data/bronze/files/deces.parquet",
    },
    {
        "name": "hospitalisations",
        "path": "data/sources/Hospitalisation/Hospitalisations.csv",
        "type": "csv",
        "sep": ";",
        "encoding": "cp1252",
        "columns_to_pseudonymize": [
            "Id_patient",
        ],
        "output_parquet": "data/bronze/files/hospitalisations.parquet",
    },
    {
        "name": "etablissement_sante",
        "path": "data/sources/Etablissement de SANTE/etablissement_sante.csv",
        "type": "csv",
        "sep": ";",
        "encoding": "utf-8",
        "columns_to_pseudonymize": [],
        "output_parquet": "data/bronze/files/etablissement_sante.parquet",
    },
]


def run_file_ingestion(sources: list[dict] = FILE_SOURCES) -> None:
    """Run Bronze Parquet ingestion for all configured file sources."""
    secret_key = get_secret_key()
    for cfg in sources:
        process_file(cfg, secret_key)


if __name__ == "__main__":
    run_file_ingestion()