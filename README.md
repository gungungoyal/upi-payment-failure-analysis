# UPI Payment Failure & Refund Analysis (Synthetic Data)

**Status: In Progress** (Excel and SQL stages done; Python, Power BI and recommendations not started yet)

## About the project

This project studies a merchant's UPI payment data to find:

1. Where payments fail
2. Why they fail
3. Why refunds are slow

The final goal is to recommend process fixes based on the findings.

> **Note on the data:** The dataset is synthetic (generated with a Python script). The findings show that the analysis method works. They are not facts about any real bank, merchant or customer.

## Key definitions

| Term | Rule used in this project |
|---|---|
| Success Rate (SR) | Successful payments ÷ all attempts × 100. Pending payments count as not successful. |
| Platform | Where the customer completed the payment. **Web** = on the merchant's website without a separate UPI app. **Mobile app** = inside the merchant's own app. **Third-party** = in a separate UPI app, for example after scanning a QR code. This is a simplified project rule, not an industry standard, so each payment falls in exactly one group. |
| Refund delay | Refund completed date minus refund request date. Refunds still pending on 30 Nov 2026 are left out of delay averages. |
| Out of scope | Reversals of failed debits, fraud, real customer data and live monitoring. Only successful payments can be refunded. |

## Dataset

| Item | Detail |
|---|---|
| Rows | 60,000 payment attempts |
| Period | 1 Sep 2026 to 30 Nov 2026 |
| Dimensions | 8 banks, 15 merchants, 5 merchant categories, 3 platforms |
| Status split | 55,320 Success, 4,310 Failed, 370 Pending |
| Amount range | ₹12 to ₹28,110 |

**Columns:** transaction_id, txn_datetime, txn_date, hour, bank, merchant, merchant_category, platform, amount, status, failure_reason, refund_requested, refund_request_date, refund_completed_date, refund_status, refund_delay_days

## Repository structure

```
upi-payment-failure-analysis/
├── README.md
├── data/
│   └── upi_transactions_supabase.csv   # clean file used for the database load
├── scripts/
│   └── generate_upi_data.py            # synthetic data generator (seed 42)
├── excel/
│   └── (workbook with data checks and SR pivots)
└── sql/
    ├── 00_load_checks.sql              # row count, status and date range checks after loading
    └── 01_sr_by_bank.sql               # Success Rate by bank
```

## Work completed

### 1. Data quality checks (Excel)
- 60,000 rows, 0 duplicate transaction IDs
- 0 failed payments without a failure reason
- Helper column `is_success` totals 55,320, matching the Success count

### 2. Success Rate pivots (Excel)

| View | Result |
|---|---|
| Overall | 92.20% |
| By bank | Bank A highest at 94.46%; Bank H lowest at 84.20%, then Bank G 89.13% and Bank C 90.76% |
| By platform | Mobile app 93.84%, Web 92.21%, Third-party 89.74% (Third-party is 30% of volume) |
| By category | Travel lowest at 88.12%; the other four categories are between 92.50% and 93.79% |
| By merchant | All three Travel merchants are at the bottom: FlyFast 87.09%, TripEasy 88.53%, RailBook 88.75% |

### 3. Database load and SQL (PostgreSQL on Supabase)
- Loaded all 60,000 rows into `public.transactions` with Row Level Security enabled
- Reconciled after loading: 60,000 rows, 55,320 / 4,310 / 370 by status, dates 2026-09-01 to 2026-11-30
- SQL query for SR by bank matches the Excel pivot exactly

## Data loading issues and fixes

| Problem | Cause | Fix |
|---|---|---|
| Dates showed as 01-09-2026 in the import preview | Excel re-saved the CSV with day-first dates, which PostgreSQL could misread or reject | Used a fresh copy with year-first dates that was never opened in Excel |
| `refund_delay_days` written as 5.0 | Blank cells made Python write whole numbers as decimals, which an integer column rejects | Created a clean CSV with whole numbers |
| Excel formulas showed errors | Table was still named Table1 | Renamed the table to Transactions |
| Supabase Row Level Security warning | New tables are open to the public API by default | Created the table with RLS enabled |

**Lesson:** always check the import preview, then reconcile row counts and the date range after loading.

## Roadmap

- [x] Generate synthetic dataset
- [x] Data quality checks in Excel
- [x] SR pivots by bank, platform, category and merchant
- [x] Load data into PostgreSQL (Supabase) and verify
- [x] SQL: SR by bank
- [ ] SQL: failure reasons and SR by hour
- [ ] SQL: SR by platform, category and merchant
- [ ] SQL drill-downs by bank, merchant, day and hour; refund delay comparison
- [ ] Python (Google Colab): root cause analysis, refund delay analysis, anomaly flags
- [ ] Power BI: two-page dashboard
- [ ] Recommendations with stated assumptions

## Tools

Excel (formulas, pivot tables), SQL (PostgreSQL on Supabase)

## Author

Gungun Goel, Meerut, India
