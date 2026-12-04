# UK Gender Pay Gap Analysis in SQL (2017-18 to 2025-26)

SQL analysis of **94,209 employer reports** (15,728 employers, 9 reporting years) from the UK Government's Gender Pay Gap Service. Every employer with 250+ staff must publish its pay and bonus gaps each year.

This project complements my Tableau dashboard on the same data:
[Why the UK Gender Pay Gap Persists 2017-2026](https://public.tableau.com/app/profile/zhuoyang.zhang/viz/WhytheUKGenderPayGapPersists2017-2026/UKGenderPayGapDashboard).
The dashboard shows *what* changed. The SQL queries here test *why*, using same-employer comparisons and year-on-year changes that are hard to do in a dashboard.

**Tools:** SQLite, SQL (CTEs, window functions, self-joins, views), Python for loading the data.

## Key findings

1. **Slow progress.** The median employer gap fell only from **9.3% to 8.0%** in eight years (Q2). The share of employers with a gap of 20% or more fell from 27.1% to 23.5% (Q8).
2. **It is not just a change in who reports.** Among the **7,403 employers** that reported in both 2017-18 and 2025-26, 54.5% narrowed their own gap by more than 1 point, but **31.9% widened it** (Q6).
3. **The gap comes from who holds senior roles.** In Finance & Insurance, women are 56.1% of the lowest-paid quarter but only 32.6% of the highest-paid, a 23.5-point drop, the largest of any sector. In Health & Social Work the drop is only 2.4 points and the pay gap is 0% (Q4).
4. **Bonuses widen the gap.** Men and women in Finance are equally likely to receive a bonus (70.6% vs 70.1%), yet the median bonus gap is **33.1%**, so the difference is in bonus size, not access (Q5).
5. **Education is the outlier.** It is the only large sector where the gap rose sharply, from 10.2% to **23.0%** (Q3), and among sectors with 100+ employers it has the highest share whose gap widened three years running (7.5%, Q7). One possible cause is the changing mix of reporting schools and trusts; this needs further checking.
6. **Larger employers have smaller gaps and file on time more often.** The median gap is 8.9% for 250-499 staff vs 5.0% for 20,000+ (Q9).

## Queries

| # | File | Question | SQL techniques |
|---|---|---|---|
| Q1 | `01_data_quality.sql` | Reports, duplicates, missing values and late filings by year | aggregation, `COUNT(DISTINCT)` |
| Q2 | `02_trend_median_gap.sql` | National median gap by year | median with `ROW_NUMBER()` / `COUNT() OVER` |
| Q3 | `03_sector_ranking.sql` | Sector ranking in 2025-26 and change since 2017-18 | CTEs, self-join, `RANK()` |
| Q4 | `04_quartile_drop.sql` | Share of women in each pay quarter by sector | conditional aggregation |
| Q5 | `05_bonus_gap.sql` | Bonus gap vs who receives bonuses | two CTEs joined, `USING` |
| Q6 | `06_same_employer_change.sql` | Did the same employers narrow their gap? | self-join on employer and year |
| Q7 | `07_persistent_widening.sql` | Which sectors have gaps widening three years running? | `LAG()`, named `WINDOW`, gap checks |
| Q8 | `08_gap_bands.sql` | How employers are spread across gap bands | `CASE`-style boolean averages |
| Q9 | `09_employer_size.sql` | Gap and late filing by employer size | window median, custom sort |
| Q10 | `10_finance_top_employers.sql` | Largest finance employers ranked by gap | `JOIN`, `DENSE_RANK()` |

Results for every query are saved in [`results/`](results/).

## Database design

- `employers`: one row per employer (latest name, company number, sector, size)
- `reports`: one row per report, with pay gaps, bonus gaps and pay-quarter shares
- `reports_dedup` (view): keeps the latest submission where an employer filed twice for the same year (4 cases)

Sector = SIC 2007 section of the employer's first listed SIC code.

## Data notes and limitations

- 2019-20 has far fewer reports (7,055) because enforcement was suspended during COVID-19, so reporting was voluntary.
- 2020-21 and 2021-22 have about 200 reports each without pay-quarter data.
- Gaps are the median *across employers*, each employer weighted equally and not by headcount.
- Using the first SIC code can misclassify groups (for example, Veolia appears under Finance & Insurance in Q10). Some reports contain implausible values, such as bonus gaps below −800%; Q7 excludes gaps outside −100% to 100%.

## How to run

```bash
# 1. Download the yearly CSVs from https://gender-pay-gap.service.gov.uk/viewing/download
#    into data/, then combine them (produces data/gpg_2017_2026_clean.csv)
python3 scripts/clean_gpg.py

# 2. Build the SQLite database
python3 scripts/build_db.py

# 3. Run one query, or all of them
sqlite3 -header -column gpg.db < sql/02_trend_median_gap.sql
python3 scripts/run_queries.py      # saves every result to results/
```

Data: UK Government Gender Pay Gap Service, under the Open Government Licence v3.0.
