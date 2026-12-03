# PayTM – T-SQL Time Series Analysis (Transaction Trends & Billing Breakdown)

A T-SQL project that tracks how PayTM payment activity changes over time across 2019 and 2020. It measures monthly and weekly transaction volumes, finds the months with the most failures, estimates how often Telco customers pay, and breaks Billing payments down by type with pivots, shares and moving averages.

- **Script:** `window_functions_time_series_paytm.sql`
- **Engine:** Microsoft SQL Server (T-SQL)
- **Database:** PayTM (2019 and 2020 transactions)
- **Rule used throughout:** `status_id = 1` means a successful transaction

---

## Project overview

| Part | Business question | Output |
|---|---|---|
| A. Transaction analysis | How do successful and failed transactions trend by month, and how often do Telco customers pay? | Monthly counts, monthly share of each year, top 3 failure months per year, average days between payments |
| B. Billing time series | How do Billing transactions (internet, electricity, water) evolve, and what is the mix by bill type? | Monthly counts by sub-category, pivot table, share of each bill type, 4-week moving average |

---

## Data sources

| Table | Purpose |
|---|---|
| `fact_transaction_2019`, `fact_transaction_2020` | Transactions (`customer_id`, `transaction_id`, `scenario_id`, `status_id`, `transaction_time`) |
| `dim_scenario` | Transaction type, sub-category and category (e.g. Telco, Billing) |

---

## Analyses delivered

### Part A: Transaction analysis

| Analysis | Description | Key techniques |
|---|---|---|
| A1 Monthly volume 2019 | Number of successful transactions per month in 2019 | `GROUP BY MONTH()`, `COUNT` |
| A2 Monthly share of year | Successful transactions per month for 2019 and 2020, with each month's percentage of its year | `UNION` of fact tables, `SUM() OVER (PARTITION BY year)`, `FORMAT(..., 'p')` |
| A3 Top failure months | Top 3 months with the most failed transactions in each year | `RANK() OVER (PARTITION BY year ORDER BY ...)` |
| A4 Payment frequency | Average number of days between two successful Telco payments per customer in 2019, built in two ways | `LAG`, `DATEDIFF`, `AVG() OVER (PARTITION BY ...)` |

### Part B: Billing time series

| Analysis | Description | Key techniques |
|---|---|---|
| B1 Monthly Billing volume | Successful Billing transactions per month in 2019 to 2020, with a `yyyyMM` calendar key | `CONVERT(varchar(6), ..., 112)`, `LEFT JOIN` |
| B2 By sub-category | Monthly counts split into internet, electricity and water | `GROUP BY` on year, month, sub-category |
| B2 Pivot | One row per month with one column per sub-category | `SUM(CASE WHEN ...)` pivot |
| B3 Mix by bill type | Total transactions per month and the share of each bill type, using a local temp table to keep the query readable | `SELECT ... INTO #table`, `ISNULL`, percentage calculation, `DROP TABLE` |
| B4 Weekly trend | Weekly electricity transactions in 2019 with the average of the current week and the 3 previous weeks | `DATEPART(week, ...)`, `AVG() OVER (ORDER BY ... ROWS BETWEEN 3 PRECEDING AND CURRENT ROW)` |

An extra query at the end lists the transactions of one customer (ID 102) to inspect how `ROWS` and `RANGE` window frames behave on real data.

---

## Method

1. **Combine** the 2019 and 2020 fact tables when a query spans both years.
2. **Filter** by status (`status_id = 1` for success, `!= 1` for failure) and by category or sub-category through `dim_scenario`.
3. **Aggregate** by month or week.
4. **Add context with window functions**: yearly totals, ranks within a year, previous transaction dates and moving averages.
5. **Reshape** results with `CASE WHEN` pivots and temp tables for share calculations.

Note on frames: `ROWS BETWEEN` works on row positions, while `RANGE BETWEEN` with time-based offsets is not fully supported in SQL Server.

---

## How to run

1. Restore or attach the **PayTM** database in SQL Server.
2. Open `window_functions_time_series_paytm.sql` in VS Code.
3. Run each analysis separately by selecting it and pressing **F5** (or Ctrl+E).
4. For B3, run the steps in order within the same session, because the local table `#table_count_month` only exists for that session and is removed by the final `DROP TABLE`.

---

## Notes and known issues

- **`UNION` of fact tables:** `UNION` removes duplicates and adds a sort cost on the full dataset. The two tables cover different years, so `UNION ALL` returns the same result faster.
- **B3 NULL handling:** only `water_trans` is wrapped in `ISNULL`. If a month has no internet or electricity transactions, the total becomes NULL, so wrap all three columns. The column `pct_inwater` should be renamed `pct_water`.
- **Integer averages:** `AVG` on an integer column truncates the result (B4 `avg_last_4w`, A4 `avg_gap_day`). Use `AVG(1.0 * value)` for exact averages.
- **A3 ties:** `RANK()` can return more than 3 months in a year when counts tie. Use `ROW_NUMBER()` if exactly 3 rows per year are required.
- **A4 first payment:** each customer's first payment has no previous date, so its gap is NULL and is ignored by `AVG`.
- The final extra query still carries a `-- (question?)` comment that should be resolved or removed.
- Comments in the script are written in English.