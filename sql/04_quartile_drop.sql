-- Q4. Where do women sit in the pay distribution? 2025-26, by sector
-- "drop" = share of women in the lowest-paid quarter minus share in the top quarter
SELECT
    sector,
    COUNT(*)                                        AS employers,
    ROUND(AVG(female_lower_q), 1)                   AS women_lowest_q_pct,
    ROUND(AVG(female_lower_mid_q), 1)               AS women_lower_mid_q_pct,
    ROUND(AVG(female_upper_mid_q), 1)               AS women_upper_mid_q_pct,
    ROUND(AVG(female_top_q), 1)                     AS women_top_q_pct,
    ROUND(AVG(female_lower_q) - AVG(female_top_q), 1) AS drop_pp
FROM reports_dedup
WHERE year_start = 2025
  AND female_top_q IS NOT NULL
  AND sector NOT IN ('Not provided', 'Not classified', 'Public Sector (unclassified)')
GROUP BY sector
ORDER BY drop_pp DESC;
