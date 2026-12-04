-- Q9. Does employer size matter? 2025-26 median gap and late filing by size band
WITH ranked AS (
    SELECT
        employer_size, diff_median_hourly AS gap, submitted_late,
        ROW_NUMBER() OVER (PARTITION BY employer_size ORDER BY diff_median_hourly) AS rn,
        COUNT(*)     OVER (PARTITION BY employer_size)                          AS n
    FROM reports_dedup
    WHERE year_start = 2025 AND diff_median_hourly IS NOT NULL
      AND employer_size NOT IN ('Not Provided', 'Less than 250')
)
SELECT
    employer_size,
    MAX(n) AS employers,
    ROUND(AVG(CASE WHEN rn IN ((n + 1) / 2, (n + 2) / 2) THEN gap END), 1) AS median_gap_pct,
    ROUND(100.0 * AVG(submitted_late), 1)                                 AS pct_submitted_late
FROM ranked
GROUP BY employer_size
ORDER BY CASE employer_size
    WHEN '250 to 499' THEN 1 WHEN '500 to 999' THEN 2 WHEN '1000 to 4999' THEN 3
    WHEN '5000 to 19,999' THEN 4 WHEN '20,000 or more' THEN 5 END;
