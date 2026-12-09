"""Run every query in queries/ against DuckDB and write the results to results/.

Usage (from the repo root): python scripts/run_all.py
Fails with a non-zero exit code if any query errors, so CI catches broken SQL.
"""
import os
import sys
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
QUERIES = sorted((ROOT / "queries").glob("*.sql"))
RESULTS = ROOT / "results"
RESULTS.mkdir(exist_ok=True)

os.chdir(ROOT)  # setup query reads data/ with relative paths
con = duckdb.connect()
failed = []
for path in QUERIES:
    sql = path.read_text()
    try:
        if path.name.startswith("00_"):
            con.execute(sql)
            continue
        df = con.sql(sql).df()
        md = df.head(15).to_markdown(index=False)
        more = f"\n\n_{len(df)} rows total, first 15 shown._" if len(df) > 15 else ""
        (RESULTS / f"{path.stem}.md").write_text(f"# {path.stem}\n\n{md}{more}\n")
        print(f"OK   {path.name} ({len(df)} rows)")
    except Exception as exc:  # noqa: BLE001
        failed.append(path.name)
        print(f"FAIL {path.name}: {exc}")

sys.exit(1 if failed else 0)
