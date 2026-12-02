# AdventureWorksLT & PayTM – T-SQL JOINs (Invoice Reports & Transaction Analysis)

A T-SQL project that builds business reports by combining data across multiple tables in two databases: **AdventureWorksLT** (invoicing, customer addresses, product catalog) and **PayTM** (digital payment transaction analysis).

- **Script:** `joins_adventureworks_paytm.sql`
- **Engine:** Microsoft SQL Server (T-SQL)

---

## Project overview

| Part | Database | Goal |
|---|---|---|
| 1 | AdventureWorksLT | Generate invoice reports, link customers to their Main Office address, and build a filtered list of ordered products |
| 2 | PayTM | Analyze 2019 to 2020 payment transactions by scenario, payment method and platform |

---

## Data sources

### Part 1: AdventureWorksLT (schema `SalesLT`)

| Table | Purpose |
|---|---|
| `Customer` | Customer and company information |
| `CustomerAddress` | Link between customers and addresses (with `AddressType`) |
| `Address` | Street address, city, state/province, country, postal code |
| `SalesOrderHeader` | Order-level data (`SalesOrderID`, `TotalDue`) |
| `SalesOrderDetail` | Order line items (products that were ordered) |
| `Product`, `ProductModel`, `ProductCategory` | Product catalog information |

### Part 2: PayTM

| Table | Purpose |
|---|---|
| `fact_transaction_2019`, `fact_transaction_2020` | Transactions (payments, top-ups, transfers, withdrawals) |
| `dim_scenario` | Transaction type, sub-category, category |
| `dim_payment_channel` | Payment method (e.g. Bank Account) |
| `dim_platform` | Payment device/platform (e.g. android) |
| `dim_status` | Transaction result |

---

## Reports delivered

### Part 1: AdventureWorksLT

| Report | Description | Key techniques |
|---|---|---|
| 1.1 Customer orders | Company name, sales order ID and total due for each order | `INNER JOIN` |
| 1.2 Orders with addresses | Customer orders with their **Main Office** address (street, city, state/province, postal code, country/region) | Chained `LEFT JOIN` / `INNER JOIN`, filter on `AddressType` |
| 2. Product catalog extract | Ordered products that started selling in 2006, with model name containing "Road", category containing "Bikes", and list price with integer part 2443. Product name is cleaned to the text before `-` | `DISTINCT`, `CHARINDEX`, `LEFT`, `IIF`, `CAST`, `LIKE` |

### Part 2: PayTM

| Report | Description | Key techniques |
|---|---|---|
| 1.1 Non-payment transactions | Transactions created in Jan 2019 that are not payments (two implementations) | `JOIN`, `MONTH()`, date range filter |
| 1.2 Shopping by bank account | Shopping transactions paid by Bank Account, Jan to Jun 2019 | Multiple `LEFT JOIN`s on dimension tables |
| 1.3 Android transactions | Android transactions in Jan 2019 and Jan 2020 | `UNION` of two fact tables as a subquery, then `JOIN` |

---

## How to run

1. Restore or attach the **AdventureWorksLT** and **PayTM** databases in SQL Server.
2. Open `joins_adventureworks_paytm.sql` in VS Code Studio.
3. Run **Part 1** against AdventureWorksLT and **Part 2** against PayTM (switch the database with `USE <database>;`).
4. Run each query separately by selecting it and pressing **F5** (or Ctrl+E).

---

## Notes and known issues

- **Part 1, Report 2 has a syntax error** in the `WHERE` clause. These lines:
  ```sql
  AND  , category
  FROM dbo.cat.Name LIKE '%Bikes%'
  ```
  should be replaced with:
  ```sql
  AND cat.Name LIKE '%Bikes%'
  ```
- **Date ranges:** `BETWEEN '2019-01-01' AND '2019-02-01'` (Report 1.1, second implementation) also includes transactions at exactly `2019-02-01 00:00`, and `BETWEEN ... AND '2019-06-30'` (Report 1.2) excludes transactions on 30 June after midnight. A half-open range is safer:
  ```sql
  WHERE transaction_time >= '2019-01-01' AND transaction_time < '2019-07-01'
  ```
- **Report 1.1, second implementation:** the inline comment mentions `LEFT JOIN`, but the query uses an inner `JOIN`, so fact rows without a matching scenario are dropped.
- **Report 1.3:** `UNION` removes duplicates and adds a sort cost. Since the two tables cover different years, `UNION ALL` gives the same result faster.
- Comments in the script are written in both English and Vietnamese.
