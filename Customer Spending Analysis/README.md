# PayTM – T-SQL Customer Spending Analysis (Distribution & Segmentation)

A T-SQL project that profiles how PayTM customers transact and spend in 2019. It builds per-customer summaries with CTEs, turns them into frequency distributions, and segments customers into low, medium and high spending groups.

- **Script:** `customer_distribution_segmentation_paytm.sql`
- **Engine:** Microsoft SQL Server (T-SQL)
- **Database:** PayTM (2019 transactions)
- **Sample:** 1,000 customers

---

## Project overview

| Analysis | Business question | Output |
|---|---|---|
| 1. Transaction frequency | What is the most common number of successful transactions per customer? | Number of customers for each transaction count |
| 2. Spending distribution | How is total spending distributed, and how many customers share each total? | Number of customers for each total charged amount (outliers excluded) |
| 3. Spending segmentation | How many customers fall into the low, medium and high spending groups? | Customer count per segment |

---

## Data sources

| Table | Purpose |
|---|---|
| `fact_transaction_2019` | 2019 transactions (`customer_id`, `transaction_id`, `scenario_id`, `status_id`, `charged_amount`) |
| `dim_scenario` | Transaction scenario details |
| `dim_status` | Transaction result (`status_description`) |

**Scope applied throughout:** successful transactions only (`status_description = 'success'`), based on a sample of 1,000 customers.

---

## Analyses delivered

| Analysis | Description | Key techniques |
|---|---|---|
| 1. Transaction frequency | Counts successful transactions per customer, then groups customers by that count (`number_trans`, `number_customers`) | CTE, `COUNT`, `GROUP BY`, two-level aggregation |
| 2. Spending distribution | Sums charged amount per customer (cast to decimal), groups customers by total amount and removes totals of 175,000,000 and above | `SUM(charged_amount * 1.0)`, `HAVING`, outlier filtering |
| 3. Spending segmentation | Assigns each customer to a segment based on total amount: **thap** (below 1,000,000), **trung binh** (1,000,000 to below 10,000,000), **cao** (10,000,000 and above) | Chained CTEs, `CASE WHEN`, `GROUP BY` |

---

## Method

1. **Join** the 2019 fact table to the scenario and status dimensions with `LEFT JOIN`s.
2. **Filter** to successful transactions.
3. **Summarize** each customer in a CTE (`COUNT` of transactions or `SUM` of charged amount).
4. **Aggregate again** on the CTE to build a distribution (customers per value) or a segment count.

Casting the amount with `* 1.0` avoids integer-arithmetic issues in the sum. The logical execution order the queries rely on is `FROM` > `JOIN` > `WHERE` > `GROUP BY` > `HAVING` > `SELECT` > `ORDER BY` > `TOP`.

---

## How to run

1. Restore or attach the **PayTM** database in SQL Server.
2. Open `customer_distribution_segmentation_paytm.sql` in VS Code Studio.
3. Run each analysis separately by selecting it and pressing **F5** (or Ctrl+E). Each block starts with its own `WITH` clause and is self-contained.

---

## Notes and known issues

- **Sampling:** `SELECT TOP 1000 ... GROUP BY customer_id` has no `ORDER BY`, so the 1,000 customers are not guaranteed to be the same on every run. Add `ORDER BY customer_id` for reproducible results.
- **Column naming:** `number_cutsomers` in analyses 1 and 2 is a typo for `number_customers`, and the CTE `segement_table` in analysis 3 should be `segment_table`.
- **Analysis 2:** grouping by the exact total amount makes most groups contain a single customer. For a readable histogram, bin the totals into ranges first (for example 1M-wide bins).
- **Analysis 2:** the outlier threshold is applied with `HAVING` on a column already computed in the CTE. `WHERE` expresses the same condition more directly.
- **Joins:** `dim_scenario` is joined in every analysis but none of its columns are used, so the join could be removed without changing the results (beyond dropping unmatched rows if it were an inner join).
- Comments in the script are written in both English and Vietnamese.