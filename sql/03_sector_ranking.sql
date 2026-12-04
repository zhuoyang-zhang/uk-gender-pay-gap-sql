-- Q3. Sector ranking 2025-26: median hourly gap, with change since 2017-18
WITH ranked AS (
    SELECT
        sector, year_start, diff_median_hourly AS gap,
        ROW_NUMBER() OVER (PARTITION BY sector, year_start ORDER BY diff_median_hourly) AS rn,
        COUNT(*)     OVER (PARTITION BY sector, year_start)                          AS n
    FROM reports_dedup
    WHERE diff_median_hourly IS NOT NULL
      AND year_start IN (2017, 2025)
      AND sector NOT IN ('Not provided', 'Not classified', 'Public Sector (unclassified)')
),
medians AS (
    SELECT sector, year_start, MAX(n) AS employers, AVG(gap) AS median_gap
    FROM ranked
    WHERE rn IN ((n + 1) / 2, (n + 2) / 2)
    GROUP BY sector, year_start
)
SELECT
    RANK() OVER (ORDER BY cur.median_gap DESC)     AS rank_2025_26,
    cur.sector,
    cur.employers                                  AS employers_2025_26,
    ROUND(cur.median_gap, 1)                       AS median_gap_2025_26,
    ROUND(old.median_gap, 1)                       AS median_gap_2017_18,
    ROUND(cur.median_gap - old.median_gap, 1)      AS change_pp
FROM medians cur
LEFT JOIN medians old
       ON old.sector = cur.sector AND old.year_start = 2017
WHERE cur.year_start = 2025
ORDER BY rank_2025_26;
