import hashlib
import hmac
import os
from pathlib import Path
from dotenv import load_dotenv
import pandas as pd

BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(dotenv_path=BASE_DIR / ".env")

EMPTY_VALUES = {"", "nan", "none", "null", "nat"}


def get_secret_key() -> bytes:
    """Load the HMAC secret key from the .env file."""
    secret = os.getenv("HMAC_SECRET_KEY", "").strip()
    if not secret:
        raise ValueError("HMAC_SECRET_KEY is missing or empty in the .env file")
    return secret.encode("utf-8")


def pseudonymize_value(value: object, secret_key: bytes) -> str | None:
    """
    Convert a value into a hexadecimal HMAC-SHA256 digest.
    Return None if the value is empty or null.
    """
    if value is None or pd.isna(value):
        return None

    text = str(value).strip()
    if text.lower() in EMPTY_VALUES:
        return None

    return hmac.new(secret_key, text.encode("utf-8"), hashlib.sha256).hexdigest()


def pseudonymize_column(df: pd.DataFrame, column: str, secret_key: bytes) -> pd.DataFrame:
    """Replace a DataFrame column with its pseudonymized version."""
    if column not in df.columns:
        raise KeyError(f"Sensitive column not found: '{column}'")

    df = df.copy()
    df[column] = df[column].apply(lambda v: pseudonymize_value(v, secret_key))
    return df


if __name__ == "__main__":
    key = get_secret_key()
    test_val = "PAT_0001"
    hash_1 = pseudonymize_value(test_val, key)
    hash_2 = pseudonymize_value(test_val, key)

    print("Original value :", test_val)
    print("Hash 1         :", hash_1)
    print("Hash 2         :", hash_2)
    print("Deterministic  :", hash_1 == hash_2)
    print("Empty value    :", pseudonymize_value("", key))