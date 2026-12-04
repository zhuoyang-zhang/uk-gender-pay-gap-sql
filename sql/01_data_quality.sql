-- Q1. Data quality: reports per year, duplicate filings, missing values, late filings
SELECT
    reporting_year,
    COUNT(*)                                             AS reports,
    COUNT(*) - COUNT(DISTINCT employer_id)               AS duplicate_filings,
    SUM(diff_median_hourly IS NULL)                      AS missing_median_gap,
    SUM(female_top_q IS NULL)                            AS missing_quartiles,
    ROUND(100.0 * AVG(submitted_late), 1)                AS pct_submitted_late
FROM reports
GROUP BY reporting_year
ORDER BY reporting_year;
