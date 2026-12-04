"""Load the cleaned UK Gender Pay Gap file into a SQLite database (gpg.db).

Schema
  employers : one row per employer (latest name, company number, sector, size)
  reports   : one row per employer report per reporting year
  reports_dedup (view) : latest submission per employer and year
"""
import csv, os, sqlite3

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SRC = os.path.join(ROOT, "data", "gpg_2017_2026_clean.csv")
if not os.path.exists(SRC):  # fallback: my local folder layout
    SRC = os.path.join(ROOT, "..", "clean", "gpg_2017_2026_clean.csv")
DB = os.environ.get("GPG_DB", os.path.join(ROOT, "gpg.db"))

def num(x):
    x = (x or "").strip()
    return float(x) if x not in ("", "NA") else None

if os.path.exists(DB):
    os.remove(DB)
con = sqlite3.connect(DB)
con.executescript(open(os.path.join(ROOT, "sql", "00_schema.sql"), encoding="utf-8").read())

rows = list(csv.DictReader(open(SRC, encoding="utf-8")))
reports = []
latest = {}  # employer_id -> (year_start, row)
for r in rows:
    eid = int(r["EmployerId"]); y = int(r["YearStart"])
    if eid not in latest or y >= latest[eid][0]:
        latest[eid] = (y, r)
    reports.append((
        eid, r["ReportingYear"], y, r["Sector"], r["SicFirst"] or None, r["EmployerSize"],
        num(r["DiffMeanHourlyPercent"]), num(r["DiffMedianHourlyPercent"]),
        num(r["DiffMeanBonusPercent"]), num(r["DiffMedianBonusPercent"]),
        num(r["MaleBonusPercent"]), num(r["FemaleBonusPercent"]),
        num(r["FemaleLowerQuartile"]), num(r["FemaleLowerMiddleQuartile"]),
        num(r["FemaleUpperMiddleQuartile"]), num(r["FemaleTopQuartile"]),
        1 if r["SubmittedAfterTheDeadline"].strip().lower() == "true" else 0,
        r["DueDate"][:10].replace("/", "-"), r["DateSubmitted"][:19].replace("/", "-"),
    ))

con.executemany("INSERT INTO employers VALUES (?,?,?,?,?)", [
    (eid, (r["CurrentName"] or r["EmployerName"]).strip(), r["CompanyNumber"] or None,
     r["Sector"], r["EmployerSize"]) for eid, (_, r) in latest.items()])
con.executemany("""INSERT INTO reports (employer_id, reporting_year, year_start, sector, sic_first,
    employer_size, diff_mean_hourly, diff_median_hourly, diff_mean_bonus, diff_median_bonus,
    male_bonus_pct, female_bonus_pct, female_lower_q, female_lower_mid_q, female_upper_mid_q,
    female_top_q, submitted_late, due_date, date_submitted)
    VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)""", reports)
con.commit()
print("employers:", con.execute("SELECT COUNT(*) FROM employers").fetchone()[0])
print("reports:  ", con.execute("SELECT COUNT(*) FROM reports").fetchone()[0])
print("dedup:    ", con.execute("SELECT COUNT(*) FROM reports_dedup").fetchone()[0])
