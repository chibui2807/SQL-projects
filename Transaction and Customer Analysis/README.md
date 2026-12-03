# PayTM – T-SQL Transaction Analysis (Scenario Reports & Customer Segmentation)

A T-SQL project that analyzes PayTM payment data in two steps: first it builds transaction reports by scenario and status (including a failed-transaction deep dive), then it profiles the highest-spending customers and segments all customers against the average spend.

- **Script:** `transaction_analysis_paytm.sql`
- **Engine:** Microsoft SQL Server (T-SQL)
- **Database:** PayTM (2019 and 2020 transactions)

---

## Project overview

| Part | Business question | Output |
|---|---|---|
| 1 | What do transactions look like by scenario, and which failed payments are the largest? | Transaction report for Feb 2019 and the top 10% of failed payments by value |
| 2 | Who are the top-spending customers, and how many customers spend above or below the average? | Top 10 customer profile for Q1 2020 and a two-group segmentation of all customers |

---

## Data sources

| Table | Purpose |
|---|---|
| `fact_transaction_2019`, `fact_transaction_2020` | Transactions (`customer_id`, `transaction_id`, `scenario_id`, `status_id`, `transaction_time`, `charged_amount`) |
| `dim_scenario` | Transaction type, sub-category and category |
| `dim_status` | Transaction result (`status_id`, `status_description`) |

---

## Analyses delivered

### Part 1: Transaction reports (2019)

| Analysis | Description | Key techniques |
|---|---|---|
| 1.1 Scenario report | Transactions created in Feb 2019 with a non-empty transaction type, showing customer, transaction, scenario, type, sub-category and category | `JOIN`, `IS NOT NULL`, `MONTH()` |
| 1.2 Largest failed payments | Top 10% of failed payment transactions in Feb 2019 by charged amount | `TOP 10 PERCENT`, multiple `LEFT JOIN`s, `ORDER BY ... DESC` |

### Part 2: Customer payment behavior (Q1 2020)

Scope: successful transactions of type `payment`, created from 01/01/2020 to 31/03/2020.

| Analysis | Description | Key techniques |
|---|---|---|
| 2.1 Top 10 customers | Per customer: number of transactions, distinct scenarios, distinct categories and total charged amount, limited to the top 10 by total amount | `COUNT(DISTINCT ...)`, `SUM(charged_amount * 1.0)`, `TOP 10` |
| 2.2 A Segmentation | Computes the average total amount across all customers and labels each customer `greater_than_average` or `lower_than_average` | Chained CTEs, scalar subquery for the average, `CASE WHEN` |
| 2.2 B Segment size | Number of customers in each segment and its share of all customers | CTEs, scalar subquery for the total, percentage calculation |

---

## Method

1. **Join** the fact table to `dim_scenario` (and `dim_status` where status matters).
2. **Filter** by period, transaction type and status.
3. **Aggregate** per customer with `GROUP BY customer_id`.
4. **Benchmark** each customer against the average total of all customers, computed once in a CTE.
5. **Summarize** the segments with counts and shares.

Multiplying amounts by `1.0` avoids integer-arithmetic issues in sums and averages.

---

## How to run

1. Restore or attach the **PayTM** database in SQL Server.
2. Open `transaction_analysis_paytm.sql` in VS Code.
3. Run each analysis separately by selecting it and pressing **F5** (or Ctrl+E). Blocks that start with `WITH` are self-contained.

