-- Q8. How many employers pay women less, equally, or more? Distribution by year
SELECT
    reporting_year,
    COUNT(*) AS employers,
    ROUND(100.0 * AVG(diff_median_hourly < 0), 1)                    AS pct_gap_favours_women,
    ROUND(100.0 * AVG(diff_median_hourly = 0), 1)                    AS pct_no_gap,
    ROUND(100.0 * AVG(diff_median_hourly > 0 AND diff_median_hourly < 10), 1) AS pct_0_to_10,
    ROUND(100.0 * AVG(diff_median_hourly >= 10 AND diff_median_hourly < 20), 1) AS pct_10_to_20,
    ROUND(100.0 * AVG(diff_median_hourly >= 20), 1)                  AS pct_20_plus
FROM reports_dedup
WHERE diff_median_hourly IS NOT NULL
GROUP BY reporting_year
ORDER BY reporting_year;
