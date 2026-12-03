# SQL Projects

A collection of T-SQL projects for **Microsoft SQL Server**, built while learning SQL for data analysis. The projects move from basic filtering and sorting to joins, subqueries, CTEs and window functions, using two private datasets: **AdventureWorksLT** (sales and products) and **PayTM** (digital payment transactions).

## Databases

| Database | Domain | Used in |
|---|---|---|
| **AdventureWorksLT** (`SalesLT` schema) | Customers, products, sales orders | Projects 1 to 4 |
| **PayTM** (2019 and 2020 transactions) | Payments, top-ups, transfers, withdrawals | Projects 4 to 8 |

> Project 1 also contains a few tasks on custom tables (`payment_history_17`, `payment_history_18`, `table_message`, `paying_method`, `product`) that are not part of AdventureWorks. These only run if you create the tables yourself.

## Projects

| # | Project | Database | Focus | Key techniques |
|---|---|---|---|---|
| 1 | [SQL Basics To Subquery](./SQL%20Basics%20To%20Subquery) | AdventureWorksLT | Fundamentals: filtering, pattern search, sorting, built-in functions, joins, subquery reference | `WHERE`, `IN`, `BETWEEN`, `LIKE`, `ORDER BY`, `CASE`, `FORMAT`, `DATEPART`, `JOIN`, `UNION` |
| 2 | [Retrieve Product Data](./Retrieve%20Product%20Data) | AdventureWorksLT | Shipping reports and product catalog filtering | `DISTINCT`, `TOP N PERCENT`, `LIKE` patterns, `NOT IN` subquery |
| 3 | [Sales Report](./Sales%20Report) | AdventureWorksLT | Report-ready customer and order data | `CONCAT`, `CONCAT_WS`, `COALESCE`, `ISNULL`, `CAST`, `CONVERT`, `NOT IN` |
| 4 | [Invoice and Transaction Reports](./Invoice%20and%20Transaction%20Reports) | AdventureWorksLT + PayTM | Invoice reports and payment transaction reports | `INNER` / `LEFT JOIN`, `UNION` as subquery, `CHARINDEX`, date filters |
| 5 | [Transaction and Customer Analysis](./Transaction%20and%20Customer%20Analysis) | PayTM | Scenario reports, failed payments, top customers, average-based segmentation | `TOP N PERCENT`, `COUNT(DISTINCT)`, chained CTEs, scalar subquery |
| 6 | [Payment Behavior Analysis](./Payment%20Behavior%20Analysis) | PayTM | Transaction mix and customer payment behavior | Subqueries, `GROUP BY`, CTEs, `CASE WHEN` binning |
| 7 | [Customer Spending Analysis](./Customer%20Spending%20Analysis) | PayTM | Frequency distributions and spending segments | CTEs, `SUM`, `HAVING`, `CASE WHEN` |
| 8 | [Time Series Analysis](./Time%20Series%20Analysis) | PayTM | Monthly and weekly trends, billing breakdown | `LAG`, `RANK`, `SUM() OVER`, moving average, `CASE WHEN` pivot, temp tables |

Each project folder has its own `README.md` with the business questions, tables used and known issues.

## Suggested Learning Path

1. **Fundamentals:** Project 1 (SQL Basics To Subquery), then Project 2 (Retrieve Product Data)
2. **Reporting and joins:** Project 3 (Sales Report), then Project 4 (Invoice and Transaction Reports)
3. **Subqueries, GROUP BY and CTEs:** Projects 5, 6 and 7
4. **Window functions and time series:** Project 8

## Skills Demonstrated

- Filtering, sorting and pattern matching (`WHERE`, `IN`, `BETWEEN`, `LIKE`, `ORDER BY`)
- String, date and numeric transformations
- Conditional logic with `CASE`, `IIF`, `COALESCE`
- Joining and combining tables (`INNER`, `LEFT`, `FULL JOIN`, `UNION`)
- Subqueries in `FROM`, `WHERE`, `SELECT` and `HAVING`
- Aggregation with `GROUP BY` and `HAVING`
- Common table expressions (CTEs) and temp tables
- Window functions: `LAG`, `RANK`, running and moving aggregates
- Customer segmentation, distributions and share-of-total analysis

## Getting Started

1. Install **SQL Server** and a client such as SQL Server Management Studio, Azure Data Studio or VS Code with the SQL Server extension.
2. Restore or attach the databases:
   - **AdventureWorksLT** for projects 1 to 4
   - **PayTM** for projects 4 to 8
3. Open a `.sql` file, select the database (`USE <database>;`), then run each query separately by selecting it and pressing **F5** (or **Ctrl+E**).
4. Queries starting with `WITH` are self-contained and can be run on their own.

## Repository Structure

```
.
├── SQL Basics To Subquery/
├── Retrieve Product Data/
├── Sales Report/
├── Invoice and Transaction Reports/
├── Transaction and Customer Analysis/
├── Payment Behavior Analysis/
├── Customer Spending Analysis/
├── Time Series Analysis/
└── README.md
```

## Notes

- Some comments in the SQL files are written in Vietnamese.
- A few scripts have small known issues (for example a syntax error in one query, integer-division averages, `UNION` vs `UNION ALL`). They are listed in the **Notes and known issues** section of each project's README.
