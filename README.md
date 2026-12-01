# SQL AdventureWorks Exercises

A collection of SQL practice exercises written in **T-SQL (Microsoft SQL Server)**, mostly using the **AdventureWorksLT** sample database (`SalesLT` schema). The exercises progress from basic filtering and sorting to joins, built-in functions, and subqueries.

## Repository Structure

```
SQL_AdventureWorks_Exercises/
├── 01_Filtering_WHERE_IN.sql
├── 02_LIKE_Operator.sql
├── 03_Order_Data.sql
├── 04_Built-in_Functions.sql
├── 05_JOIN_and_UNION.sql
├── 06_Specific_Subquery_Types.pdf
└── README.md
```

## Contents

| # | File | Topics Covered | Exercises |
|---|------|----------------|-----------|
| 01 | `Filtering_WHERE_IN.sql` | `WHERE`, `OR`, `IN`, `BETWEEN` | 2 |
| 02 | `LIKE_Operator.sql` | `LIKE` with wildcards `%`, `_`, and character sets `[^...]` | 3 |
| 03 | `Order_Data.sql` | `ORDER BY` (ASC/DESC, multi-column sorting) | 3 |
| 04 | `Built-in_Functions.sql` | `CONCAT`, `CASE WHEN`, `FORMAT`, `DATEPART`, `ROUND`, `CHARINDEX`, `SUBSTRING`, `REPLACE`, `LEN`, `RIGHT` | 6 |
| 05 | `JOIN_and_UNION.sql` | `INNER JOIN`, `LEFT JOIN`, `FULL JOIN`, multi-table joins, `UNION`, derived tables | 11 |
| 06 | `Specific_Subquery_Types.pdf` | Subqueries in `FROM`, `WHERE`, `SELECT`, and `HAVING` clauses (reference slides) | 4 examples |

## Highlights by File

### 01 – Filtering with WHERE ... IN
- Filter products by color using `OR` and the equivalent `IN` list.
- Combine conditions with `AND` and `BETWEEN` (e.g., black products priced between 100 and 1000).

### 02 – LIKE Operator
- Find products whose names contain `'Road'`.
- Use `_` (single character) and `[^1]` / `[^0-9]` (negated character sets) to match specific name patterns.

### 03 – ORDER BY
- Sort customers by last name ascending, then by customer ID descending.
- Re-uses the filtering logic from file 01.

### 04 – Built-in Functions
- **String functions:** build a combined customer code; extract text starting from the second word of a company name.
- **Conditional logic:** segment products into weight groups (`None`, `Type 1`, `Type 2`, `Type 3`) with `CASE`.
- **Date functions:** format dates as `yyyy.MM.dd`, get the week number, and get the day name.
- **Math functions:** calculate revenue per order line using `ROUND`.

### 05 – JOIN and UNION
- Compare `INNER`, `LEFT`, and `FULL` joins on customers, addresses, and orders.
- Join up to four tables (order detail, product, order header, customer).
- Build an invoice report and a product list with model and category filters.
- Combine monthly transaction tables with `UNION` and enrich them with product information.

### 06 – Specific Subquery Types
Slides show where a subquery can appear:
- **FROM** – subquery as a derived table
- **WHERE** – subquery with `IN`
- **SELECT** – scalar subquery (e.g., company-wide `MAX(salary)`)
- **HAVING** – subquery used to compare aggregated values

## Database Notes

- Most queries run against **AdventureWorksLT** tables: `SalesLT.Customer`, `SalesLT.CustomerAddress`, `SalesLT.Address`, `SalesLT.Product`, `SalesLT.ProductCategory`, `SalesLT.ProductModel`, `SalesLT.SalesOrderHeader`, and `SalesLT.SalesOrderDetail`.
- Some exercises in `05_JOIN_and_UNION.sql` (Exercises 5, 6, 10, 11) use **custom practice tables** that are not part of AdventureWorks: `payment_history_17`, `payment_history_18`, `table_message`, `paying_method`, and `product`. These queries will only run if you create those tables yourself.
- Some comments in the SQL files are written in Vietnamese.

## Skills Demonstrated

- Data filtering and sorting
- Pattern matching with `LIKE`
- String, date, and numeric transformations
- Conditional logic with `CASE`
- Joining and combining multiple tables
- Writing subqueries in different clauses
