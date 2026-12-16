import csv
import json
from datetime import datetime, timezone
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
DEFAULT_LOG_PATH = BASE_DIR / "logs" / "batch_journal.jsonl"


def log_batch(
    source_name: str,
    source_type: str,
    status: str,
    rows_read: int = 0,
    rows_written: int = 0,
    output_file: str | Path | None = None,
    message: str | None = None,
    log_path: Path = DEFAULT_LOG_PATH,
) -> dict:
    """Append a batch execution record to a JSONL log file."""
    log_path.parent.mkdir(parents=True, exist_ok=True)

    entry = {
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "source_name": source_name,
        "source_type": source_type,
        "status": status,
        "rows_read": rows_read,
        "rows_written": rows_written,
        "output_file": str(output_file) if output_file else None,
        "message": message,
    }

    with log_path.open("a", encoding="utf-8") as f:
        f.write(json.dumps(entry, ensure_ascii=False) + "\n")

    return entry


def export_journal_csv(
    log_path: Path = DEFAULT_LOG_PATH,
    csv_path: Path | None = None,
) -> Path | None:
    """Export the JSONL log file to CSV for quick inspection."""
    if not log_path.exists():
        return None

    target = csv_path or log_path.with_suffix(".csv")
    rows = []

    with log_path.open("r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line:
                rows.append(json.loads(line))

    if not rows:
        return None

    with target.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)

    return target


if __name__ == "__main__":
    log_batch(
        source_name="init_test",
        source_type="system",
        status="SUCCESS",
        rows_read=0,
        rows_written=0,
        message="Batch journal initialized",
    )
    print("Journal ready:", DEFAULT_LOG_PATH)