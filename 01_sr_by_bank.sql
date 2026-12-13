-- Q1: Success Rate (SR) by bank
-- SR = successful payments / all attempts * 100
-- Pending payments count as not successful
-- Result matches the Excel pivot (overall 92.20%, Bank H lowest at 84.20%)

SELECT
    bank,
    COUNT(*) AS attempts,
    SUM(CASE WHEN status = 'Success' THEN 1 ELSE 0 END) AS successful,
    ROUND(
        100.0 * SUM(CASE WHEN status = 'Success' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS success_rate_pct
FROM public.transactions
GROUP BY bank
ORDER BY success_rate_pct ASC;
