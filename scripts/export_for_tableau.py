"""Export the three dashboard tables (the dbt marts) to CSV files for Tableau Public.

Tableau Public can't connect to a database, so it reads these files instead.
The script writes to data/exports/:
  mart_institution_value.csv   one row per school
  mart_program_growth.csv      one row per field of study
  mart_program_trend.csv       one row per field of study per year
  README.md                    what each file holds: row count and columns

Run it from the project folder, with the college environment active, after `dbt build`:
    python scripts/export_for_tableau.py
"""
from pathlib import Path

import duckdb

PROJECT = Path(__file__).resolve().parents[1]           # the project folder
DATABASE = PROJECT / "data" / "college.duckdb"          # built by dbt
EXPORTS = PROJECT / "data" / "exports"                  # the folder Tableau reads

# Each table and the order its rows are written in. A fixed order means that when
# the data hasn't changed, the files don't change either, so GitHub Desktop only
# lists an export when its contents really changed.
TABLES = {
    "mart_institution_value": "unitid",
    "mart_program_growth": "cip4",
    "mart_program_trend": "cip4, year",
}


def main():
    if not DATABASE.exists():
        raise SystemExit(f"{DATABASE} not found. Run `dbt build` in the college_dbt folder first.")

    EXPORTS.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(str(DATABASE), read_only=True)

    readme = [
        "# Tableau exports",
        "",
        "CSV copies of the three dbt marts, written by `scripts/export_for_tableau.py` "
        "from `data/college.duckdb`. Tableau Public reads these files. Re-run the script "
        "after every `dbt build`. Empty cells are missing values (NULL).",
    ]

    for table, order in TABLES.items():
        path = EXPORTS / f"{table}.csv"
        sql_path = path.as_posix().replace("'", "''")   # safe inside a SQL string
        con.execute(f"copy (select * from {table} order by {order}) to '{sql_path}' (header, delimiter ',')")

        rows = con.execute(f"select count(*) from {table}").fetchone()[0]
        columns = con.execute(f"describe {table}").fetchall()   # (name, type, ...)
        size_kb = path.stat().st_size / 1024
        print(f"Wrote {path.name}: {rows:,} rows, {len(columns)} columns, {size_kb:,.0f} KB")

        readme += ["", f"## {path.name}", "", f"{rows:,} rows, {len(columns)} columns.", "",
                   "| Column | Type |", "|---|---|"]
        readme += [f"| `{name}` | {column_type} |" for name, column_type, *_ in columns]

    (EXPORTS / "README.md").write_text("\n".join(readme) + "\n")
    print("Wrote README.md")


if __name__ == "__main__":
    main()
