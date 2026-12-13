-- Checks run after loading the CSV into Supabase
-- Expected: 60,000 rows; 55,320 Success, 4,310 Failed, 370 Pending;
-- dates from 2026-09-01 to 2026-11-30

-- 1. Total rows
SELECT COUNT(*) AS total_rows
FROM public.transactions;

-- 2. Rows by status
SELECT status, COUNT(*) AS row_count
FROM public.transactions
GROUP BY status
ORDER BY row_count DESC;

-- 3. Date range
SELECT MIN(txn_date) AS first_date,
       MAX(txn_date) AS last_date
FROM public.transactions;
