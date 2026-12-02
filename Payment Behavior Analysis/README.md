# PayTM – T-SQL Payment Behavior Analysis (Transaction Mix & Customer Segmentation)

A T-SQL project that analyzes 2019 PayTM payment data to answer two business questions: **which transaction types drive the business**, and **how customers behave when they pay**. It combines subqueries, `GROUP BY` aggregation and CTEs to produce share-of-total reports, customer-level metrics and binned distributions ready for charting.

- **Script:** `subquery_group_by_cte_paytm.sql`
- **Engine:** Microsoft SQL Server (T-SQL)
- **Database:** PayTM (2019 transactions)

---

## Project overview

| Part | Business question | Output |
|---|---|---|
| 1 | What share of successful transactions does each transaction type and category contribute? | Top 5 transaction types by share, then a category breakdown within each type |
| 2 | How do customers differ in their payment behavior? | Per-customer metrics, summary statistics, and binned distributions |

---

## Data sources

| Table | Purpose |
|---|---|
| `fact_transaction_2019` | All 2019 transactions (`customer_id`, `transaction_id`, `scenario_id`, `status_id`, `charged_amount`) |
| `dim_scenario` | Transaction type and category for each scenario |
| `dim_status` | Transaction result (`status_description`) |

**Scope applied throughout:** transactions created in 2019 with a successful status. Part 2 further restricts to the `payment` transaction type.

---

## Analyses delivered

### Part 1: Transaction type overview

| Analysis | Description | Key techniques |
|---|---|---|
| 1.1 Transaction type mix | Number of successful transactions per type and its percentage of the 2019 total, showing the top 5 types | CTEs, scalar subquery for the total, `GROUP BY`, `COUNT`, `FORMAT(..., 'p')`, `TOP 5` |
| 1.2 Category breakdown | For each transaction type, the number of transactions per category and each category's share within that type | Two aggregating CTEs joined on `transaction_type`, percentage calculation |

### Part 2: Customer payment behavior

| Analysis | Description | Key techniques |
|---|---|---|
| 2.1 Customer profile | Per customer: number of transactions, distinct payment scenarios, distinct categories and total charged amount, ranked by transaction count | `COUNT(DISTINCT ...)`, `SUM`, `GROUP BY customer_id` |
| 2.2.1 Metric summary | Minimum, maximum and average of the four customer metrics, used to decide how many bins each distribution needs | CTE reused across four `SELECT`s combined with `UNION` |
| 2.2.2 Distributions | Number of customers per bin for total charged amount (1M-wide bins up to "more than 10M"), number of categories and number of scenarios | `CASE WHEN` binning, grouping on a CTE result |

---

## Method

1. **Join** the fact table to `dim_scenario` and `dim_status` with `LEFT JOIN`s so no transaction is lost before filtering.
2. **Filter** to successful transactions (and `payment` type in Part 2).
3. **Aggregate** with `GROUP BY` and `COUNT` / `SUM`.
4. **Compute shares** by dividing a group count by a total obtained from a subquery or a second CTE (multiplying by `1.0` to avoid integer division).
5. **Bin** continuous metrics with `CASE WHEN` and count customers per bin to prepare data for histograms.

---

## How to run

1. Restore or attach the **PayTM** database in SQL Server.
2. Open `subquery_group_by_cte_paytm.sql` in VS Code Studio.
3. Run each analysis separately by selecting it and pressing **F5** (or Ctrl+E). Each block with a `WITH` clause is self-contained.

---

## Notes and known issues

- **Analysis 2.1:** `TOP 10` is commented out, so the query currently returns all customers. Uncomment it to show only the top 10 customers by number of transactions.
- **Analysis 2.2.1:** `AVG` on an integer column truncates the result. Only `total_amount` is multiplied by `1.0`; use `AVG(1.0 * number_trans)` and the same pattern for the other metrics to get exact averages.
- **Analysis 2.2.1:** `UNION` removes duplicates and adds a sort cost. The four rows are distinct by metric name, so `UNION ALL` returns the same result.
- **Analysis 2.2.2:** distributions are built for total charged amount, number of categories and number of scenarios. A distribution for the number of transactions is not included yet.
- **Analysis 1.2:** the `FULL JOIN` between the two CTEs followed by `IS NOT NULL` filters behaves like an `INNER JOIN`, which would be simpler.
- Comments in the script are written in both English and Vietnamese.