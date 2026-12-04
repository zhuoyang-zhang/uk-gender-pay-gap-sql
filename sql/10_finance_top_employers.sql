-- Q10. Finance & Insurance, 2025-26: largest employers (5,000+) ranked by median gap
SELECT
    DENSE_RANK() OVER (ORDER BY r.diff_median_hourly DESC) AS gap_rank,
    e.employer_name,
    r.employer_size,
    r.diff_median_hourly  AS median_gap_pct,
    r.diff_median_bonus   AS median_bonus_gap_pct,
    r.female_lower_q      AS women_lowest_q_pct,
    r.female_top_q        AS women_top_q_pct
FROM reports_dedup r
JOIN employers e USING (employer_id)
WHERE r.year_start = 2025
  AND r.sector = 'Finance & Insurance'
  AND r.employer_size IN ('5000 to 19,999', '20,000 or more')
  AND r.diff_median_hourly IS NOT NULL
ORDER BY gap_rank
LIMIT 15;
