from pathlib import Path
import sqlite3
import pandas as pd

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"
DB_PATH = BASE_DIR / "airbnb.db"


def load_csv_or_gz(base_name: str) -> pd.DataFrame:
  csv_path = DATA_DIR / f"{base_name}.csv"
  gz_path = DATA_DIR / f"{base_name}.csv.gz"

  if csv_path.exists():
    return pd.read_csv(csv_path, low_memory=False)
  if gz_path.exists():
    return pd.read_csv(gz_path, compression="gzip", low_memory=False)

  raise FileNotFoundError(
      f"No se encontró {csv_path.name} ni {gz_path.name} en {DATA_DIR}"
  )


def main() -> None:
  conn = sqlite3.connect(DB_PATH)
  try:
    for table_name in ("listings", "reviews"):
      df = load_csv_or_gz(table_name)
      df.to_sql(f"raw_{table_name}", conn, if_exists="replace", index=False)
      print(
          f"Cargada raw_{table_name}: {len(df):,} filas x {len(df.columns)}"
          " columnas"
      )
  finally:
    conn.close()
  print(f"Base SQLite actualizada en: {DB_PATH}")


if __name__ == "__main__":
  main()