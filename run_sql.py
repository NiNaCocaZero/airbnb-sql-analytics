from pathlib import Path
import sqlite3
import sys

BASE_DIR = Path(__file__).resolve().parent
DB_PATH = BASE_DIR / "airbnb.db"


def main() -> None:
  if len(sys.argv) < 2:
    print("Uso: python run_sql.py sql/02_cleaning_and_modeling.sql")
    return

  sql_path = BASE_DIR / sys.argv[1]
  sql_text = sql_path.read_text(encoding="utf-8")

  conn = sqlite3.connect(DB_PATH)
  try:
    conn.executescript(sql_text)
    conn.commit()
    tables = conn.execute(
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
    ).fetchall()
    print(f"Ejecutado correctamente: {sql_path.name}")
    print("Tablas en airbnb.db:", [t[0] for t in tables])
  finally:
    conn.close()


if __name__ == "__main__":
  main()