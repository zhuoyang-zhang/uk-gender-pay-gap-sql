-- Q7. Persistent widening: employers whose median gap rose in each of their last three
-- consecutive annual reports, counted by sector (LAG compares each report with the previous year).
-- Extreme values outside -100%..100% are excluded as likely reporting errors.
WITH series AS (
    SELECT
        employer_id, sector, year_start,
        diff_median_hourly - LAG(diff_median_hourly) OVER w AS change_pp,
        year_start         - LAG(year_start)         OVER w AS years_since_prev
    FROM reports_dedup
    WHERE diff_median_hourly BETWEEN -100 AND 100
    WINDOW w AS (PARTITION BY employer_id ORDER BY year_start)
),
recent AS (                      -- the three year-on-year changes ending in 2025-26
    SELECT employer_id,
           MAX(CASE WHEN year_start = 2025 THEN sector END) AS sector,
           COUNT(*)                                         AS changes,
           SUM(change_pp > 0)                               AS rises
    FROM series
    WHERE year_start BETWEEN 2023 AND 2025 AND years_since_prev = 1
    GROUP BY employer_id
)
SELECT
    sector,
    COUNT(*)                                   AS employers_with_3_changes,
    SUM(rises = 3)                             AS widened_3_years_running,
    ROUND(100.0 * AVG(rises = 3), 1)           AS pct_widened_3_years,
    SUM(rises = 0)                             AS narrowed_or_flat_3_years,
    ROUND(100.0 * AVG(rises = 0), 1)           AS pct_narrowed_or_flat_3_years
FROM recent
WHERE changes = 3
  AND sector NOT IN ('Not provided', 'Not classified', 'Public Sector (unclassified)')
GROUP BY sector
HAVING COUNT(*) >= 50
ORDER BY pct_widened_3_years DESC;
