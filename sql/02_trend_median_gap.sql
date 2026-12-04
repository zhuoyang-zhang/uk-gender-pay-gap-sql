-- Q2. National trend: median of employers' median hourly pay gaps, by year
-- SQLite has no MEDIAN(), so the median is computed with window functions.
WITH ranked AS (
    SELECT
        reporting_year,
        diff_median_hourly AS gap,
        ROW_NUMBER() OVER (PARTITION BY reporting_year ORDER BY diff_median_hourly) AS rn,
        COUNT(*)     OVER (PARTITION BY reporting_year)                          AS n
    FROM reports_dedup
    WHERE diff_median_hourly IS NOT NULL
)
SELECT
    reporting_year,
    MAX(n)                 AS employers,
    ROUND(AVG(gap), 1)     AS median_gap_pct
FROM ranked
WHERE rn IN ((n + 1) / 2, (n + 2) / 2)
GROUP BY reporting_year
ORDER BY reporting_year;
