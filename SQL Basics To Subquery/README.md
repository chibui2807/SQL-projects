# SQL Basics to Subquery Project

A small T-SQL project built on the **AdventureWorksLT** sample database (`SalesLT` schema) for Microsoft SQL Server. It collects a set of queries for exploring customers, products, and sales orders, building up from basic filtering and sorting to multi-table joins, data transformations, and subqueries.

## Project Goals

- Explore and filter customer and product data.
- Transform raw values into report-ready fields (codes, groups, formatted dates, revenue).
- Combine data from several tables into reports such as invoices and product lists.
- Document the main subquery patterns used for more advanced analysis.

## Project Structure

```
SQL_Basics_to_Subquery_Project/
├── 01_Filtering_WHERE_IN.sql
├── 02_LIKE_Operator.sql
├── 03_Order_Data.sql
├── 04_Built-in_Functions.sql
├── 05_JOIN_and_UNION.sql
├── 06_Specific_Subquery_Types.pdf
└── README.md
```

## Modules

| # | File | Focus | Techniques |
|---|------|-------|------------|
| 01 | `01_Filtering_WHERE_IN.sql` | Product filtering | `WHERE`, `OR`, `IN`, `BETWEEN` |
| 02 | `02_LIKE_Operator.sql` | Name pattern search | `LIKE` with `%`, `_`, and `[^...]` |
| 03 | `03_Order_Data.sql` | Sorting results | `ORDER BY` (ASC/DESC, multi-column) |
| 04 | `04_Built-in_Functions.sql` | Data transformation | `CONCAT`, `CASE WHEN`, `FORMAT`, `DATEPART`, `ROUND`, `CHARINDEX`, `SUBSTRING`, `REPLACE`, `LEN`, `RIGHT` |
| 05 | `05_JOIN_and_UNION.sql` | Reporting across tables | `INNER JOIN`, `LEFT JOIN`, `FULL JOIN`, multi-table joins, `UNION`, derived tables |
| 06 | `06_Specific_Subquery_Types.pdf` | Subquery reference | Subqueries in `FROM`, `WHERE`, `SELECT`, `HAVING` |

## What Each Module Does

### 01 – Product Filtering
- Filter products by color using `OR` and the equivalent `IN` list.
- Combine conditions with `AND` and `BETWEEN` (e.g., black products priced between 100 and 1000).

### 02 – Name Pattern Search
- Find products whose names contain `'Road'`.
- Use `_` (single character) and `[^1]` / `[^0-9]` (negated character sets) to match specific name patterns.

### 03 – Sorting
- Sort customers by last name ascending, then by customer ID descending.
- Reuses the filtering logic from module 01.

### 04 – Data Transformation
- **Strings:** build a combined customer code; extract text starting from the second word of a company name.
- **Conditional logic:** segment products into weight groups (`None`, `Type 1`, `Type 2`, `Type 3`) with `CASE`.
- **Dates:** format dates as `yyyy.MM.dd`, get the week number, and get the day name.
- **Math:** calculate revenue per order line using `ROUND`.

### 05 – Joins and Reports
- Compare `INNER`, `LEFT`, and `FULL` joins on customers, addresses, and orders.
- Join up to four tables (order detail, product, order header, customer).
- Build an invoice report and a product list with model and category filters.
- Combine monthly transaction tables with `UNION` and enrich them with product information.

### 06 – Subquery Reference
Slides showing where a subquery can appear:
- **FROM** – subquery as a derived table
- **WHERE** – subquery with `IN`
- **SELECT** – scalar subquery (e.g., company-wide `MAX(salary)`)
- **HAVING** – subquery used to compare aggregated values


## Database Notes

- Most queries run against **AdventureWorksLT** tables: `SalesLT.Customer`, `SalesLT.CustomerAddress`, `SalesLT.Address`, `SalesLT.Product`, `SalesLT.ProductCategory`, `SalesLT.ProductModel`, `SalesLT.SalesOrderHeader`, and `SalesLT.SalesOrderDetail`.
- Some queries in `05_JOIN_and_UNION.sql` use **custom tables** that are not part of AdventureWorks: `payment_history_17`, `payment_history_18`, `table_message`, `paying_method`, and `product`. These queries will only run if you create those tables yourself.
- Some comments in the SQL files are written in Vietnamese.

## Skills Demonstrated

- Data filtering and sorting
- Pattern matching with `LIKE`
- String, date, and numeric transformations
- Conditional logic with `CASE`
- Joining and combining multiple tables
- Writing subqueries in different clauses