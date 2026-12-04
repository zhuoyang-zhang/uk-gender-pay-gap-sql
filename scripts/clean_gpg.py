"""Combine UK Gender Pay Gap CSVs (2017-18 to 2025-26) into one clean file.
Adds: ReportingYear, YearStart, SicFirst, SicDivision, Sector (SIC 2007 section)."""
import csv, glob, os, re

SECTIONS = [  # (first division, last division, sector name)
    (1, 3, "Agriculture, Forestry & Fishing"), (5, 9, "Mining & Quarrying"),
    (10, 33, "Manufacturing"), (35, 35, "Energy Supply"), (36, 39, "Water & Waste"),
    (41, 43, "Construction"), (45, 47, "Wholesale & Retail"), (49, 53, "Transport & Storage"),
    (55, 56, "Hospitality & Food"), (58, 63, "Information & Communication"),
    (64, 66, "Finance & Insurance"), (68, 68, "Real Estate"),
    (69, 75, "Professional, Scientific & Technical"), (77, 82, "Administrative & Support"),
    (84, 84, "Public Administration & Defence"), (85, 85, "Education"),
    (86, 88, "Health & Social Work"), (90, 93, "Arts & Recreation"), (94, 96, "Other Services"),
]

def sector(code):
    if code == "":
        return None, "Not provided"
    if code == "1":
        return None, "Public Sector (unclassified)"
    div = int(code.zfill(5)[:2])
    for lo, hi, name in SECTIONS:
        if lo <= div <= hi:
            return div, name
    return div, "Not classified"

here = os.path.dirname(os.path.abspath(__file__))
data = os.path.join(here, "..", "data")
src = sorted(glob.glob(os.path.join(data, "UK Gender Pay Gap Data - *.csv")))
out = os.path.join(data, "gpg_2017_2026_clean.csv")
n = 0
with open(out, "w", newline="", encoding="utf-8") as fo:
    w = None
    for f in src:
        y = int(re.search(r"(\d{4}) to (\d{4})", f).group(1))
        for row in csv.DictReader(open(f, encoding="utf-8-sig")):
            codes = [c.strip() for c in row["SicCodes"].replace("\n", ",").split(",") if c.strip()]
            first = codes[0] if codes else ""
            div, sec = sector(first)
            row["SicCodes"] = ", ".join(codes)
            row.update(ReportingYear=f"{y}-{str(y+1)[2:]}", YearStart=y,
                       SicFirst=first, SicDivision=div if div is not None else "", Sector=sec)
            if w is None:
                w = csv.DictWriter(fo, fieldnames=list(row.keys()))
                w.writeheader()
            w.writerow(row); n += 1
print("rows written:", n, "->", out)
