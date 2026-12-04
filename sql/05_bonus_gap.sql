-- Q5. Bonus gap by sector, 2025-26 (only employers that pay bonuses)
WITH bonus AS (
    SELECT
        sector, diff_median_bonus AS gap,
        ROW_NUMBER() OVER (PARTITION BY sector ORDER BY diff_median_bonus) AS rn,
        COUNT(*)     OVER (PARTITION BY sector)                          AS n
    FROM reports_dedup
    WHERE year_start = 2025
      AND (male_bonus_pct > 0 OR female_bonus_pct > 0)
      AND diff_median_bonus IS NOT NULL
      AND sector NOT IN ('Not provided', 'Not classified', 'Public Sector (unclassified)')
),
coverage AS (
    SELECT sector,
           COUNT(*) AS employers,
           SUM(male_bonus_pct > 0 OR female_bonus_pct > 0) AS pay_bonus,
           ROUND(AVG(male_bonus_pct), 1)   AS men_receiving_bonus_pct,
           ROUND(AVG(female_bonus_pct), 1) AS women_receiving_bonus_pct
    FROM reports_dedup
    WHERE year_start = 2025
    GROUP BY sector
)
SELECT
    b.sector,
    c.employers,
    c.pay_bonus,
    ROUND(100.0 * c.pay_bonus / c.employers, 1) AS pct_paying_bonus,
    ROUND(AVG(b.gap), 1)                        AS median_bonus_gap_pct,
    c.men_receiving_bonus_pct,
    c.women_receiving_bonus_pct
FROM bonus b
JOIN coverage c USING (sector)
WHERE b.rn IN ((b.n + 1) / 2, (b.n + 2) / 2)
GROUP BY b.sector
ORDER BY median_bonus_gap_pct DESC;
