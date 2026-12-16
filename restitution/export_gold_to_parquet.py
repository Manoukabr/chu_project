from pathlib import Path
import duckdb

DB_PATH = Path(__file__).resolve().parent.parent / "data" / "bronze" / "chu.duckdb"
EXPORT_DIR = Path(__file__).resolve().parent / "powerbi_data"
EXPORT_DIR.mkdir(parents=True, exist_ok=True)

if not DB_PATH.exists():
    raise FileNotFoundError(f"Base DuckDB introuvable : {DB_PATH}")

con = duckdb.connect(str(DB_PATH), read_only=True)

try:
    schemas = [
        row[0]
        for row in con.sql("""
            SELECT DISTINCT schema_name
            FROM information_schema.schemata
            ORDER BY schema_name
        """).fetchall()
    ]
    print("Schémas détectés :", schemas)

    objects = con.sql("""
        SELECT table_schema, table_name, table_type
        FROM information_schema.tables
        WHERE table_schema NOT IN ('information_schema', 'pg_catalog')
        ORDER BY table_schema, table_name
    """).fetchall()
    print("Objets disponibles :", objects)

    gold_schema = None
    for candidate in ("main_gold", "gold"):
        if candidate in schemas:
            gold_schema = candidate
            break

    if gold_schema is None:
        gold_candidates = [s for s in schemas if "gold" in s.lower()]
        if gold_candidates:
            gold_schema = gold_candidates[0]

    if gold_schema is None:
        raise RuntimeError(
            f"Aucun schéma Gold trouvé parmi {schemas}. Vérifie les schémas listés ci-dessus."
        )

    print(f"Export du schéma '{gold_schema}' vers '{EXPORT_DIR}'...")

    tables = con.sql(f"""
        SELECT table_name, table_type
        FROM information_schema.tables
        WHERE table_schema = '{gold_schema}'
        ORDER BY table_name
    """).fetchall()

    for table_name, table_type in tables:
        out_file = EXPORT_DIR / f"{table_name}.parquet"
        con.execute(
            f"COPY {gold_schema}.{table_name} "
            f"TO '{out_file.as_posix()}' "
            f"(FORMAT PARQUET, COMPRESSION SNAPPY)"
        )
        row_count = con.sql(f"SELECT COUNT(*) FROM {gold_schema}.{table_name}").fetchall()[0][0]
        print(f"OK ({table_type}, {row_count} lignes) -> {out_file.name}")

    print("Export terminé.")
finally:
    con.close()