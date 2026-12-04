"""Run every query in sql/ (except the schema) and save each result to results/<name>.csv"""
import csv, glob, os, sqlite3
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
con = sqlite3.connect(os.environ.get("GPG_DB", os.path.join(ROOT, "gpg.db")))
os.makedirs(os.path.join(ROOT, "results"), exist_ok=True)
for path in sorted(glob.glob(os.path.join(ROOT, "sql", "*.sql"))):
    name = os.path.splitext(os.path.basename(path))[0]
    if name.startswith("00_"):
        continue
    cur = con.execute(open(path, encoding="utf-8").read())
    cols = [c[0] for c in cur.description]; rows = cur.fetchall()
    with open(os.path.join(ROOT, "results", name + ".csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(cols); w.writerows(rows)
    print(f"\n== {name} ({len(rows)} rows)")
    print(" | ".join(cols))
    for r in rows:
        print(" | ".join("" if v is None else str(v) for v in r))
