-- Q6. Same-employer comparison: employers that reported in both 2017-18 and 2025-26
-- Did their own gap narrow? (removes the effect of employers entering/leaving the data)
WITH first_last AS (
    SELECT
        a.employer_id,
        a.diff_median_hourly AS gap_2017,
        b.diff_median_hourly AS gap_2025,
        b.diff_median_hourly - a.diff_median_hourly AS change_pp
    FROM reports_dedup a
    JOIN reports_dedup b
      ON b.employer_id = a.employer_id AND b.year_start = 2025
    WHERE a.year_start = 2017
      AND a.diff_median_hourly IS NOT NULL
      AND b.diff_median_hourly IS NOT NULL
)
SELECT
    COUNT(*)                                          AS employers_in_both_years,
    ROUND(AVG(gap_2017), 1)                           AS avg_gap_2017_18,
    ROUND(AVG(gap_2025), 1)                           AS avg_gap_2025_26,
    ROUND(100.0 * AVG(change_pp < -1), 1)             AS pct_narrowed_over_1pp,
    ROUND(100.0 * AVG(change_pp BETWEEN -1 AND 1), 1) AS pct_roughly_unchanged,
    ROUND(100.0 * AVG(change_pp > 1), 1)              AS pct_widened_over_1pp
FROM first_last;
