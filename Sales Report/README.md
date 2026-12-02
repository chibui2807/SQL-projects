# AdventureWorksLT – T-SQL Sales Reporting (Customers & Orders)

A small collection of T-SQL reporting queries for the **AdventureWorks (SalesLT)** database. The queries answer everyday requests from a sales team: building a call sheet, finding the heaviest products, formatting customer and order data for reports, choosing a primary contact method, and finding customers with missing address data.

## Overview

Adventure Works' sales and logistics teams need clean, report-ready data from the `SalesLT` schema. This project provides one query (or a few equivalent variants) for each request, using standard T-SQL so the results can be pasted into reports or reused in views and stored procedures.

## Project Structure

```
.
├── adventureworks_sales_reports.sql   # All report queries, grouped by report
└── README.md
```

## Getting Started

### Prerequisites

- Microsoft SQL Server or Azure SQL Database
- The **AdventureWorksLT** sample database
- A T-SQL client such as SQL Server Management Studio, Azure Data Studio, or VS Code with the SQL Server extension

### Run the queries

1. Restore or attach the AdventureWorksLT database.
2. Open `adventureworks_sales_reports.sql` and connect to that database.
3. Run each report separately by highlighting its block and executing it. Some reports include alternative versions of the same query, so running the whole file at once will produce many result sets.

## Data Model

| Table | Used for |
|---|---|
| `SalesLT.Customer` | Names, company, phone, email, assigned salesperson |
| `SalesLT.CustomerAddress` | Links customers to their addresses |
| `SalesLT.Product` | Product name, weight, sell start and end dates |
| `SalesLT.SalesOrderHeader` | Order number, revision number, order date |

## Reports

| # | Report | Output | Main techniques |
|---|---|---|---|
| 1 | **Sales call sheet** | Salesperson, greeting name (e.g. `Mr Smith`), phone number | `CONCAT`, `CONCAT_WS` |
| 2 | **Heaviest products** | Top 10% of products by weight, with number of days on sale (today's date is used when no end date exists) | `TOP ... PERCENT`, `DATEDIFF`, `CASE`, `IIF` |
| 3 | **Customer company list** | `ID: Company Name`, e.g. `78: Preferred Bikes` | `CAST`, `CONCAT` |
| 4 | **Sales order revisions** | Order number with revision, e.g. `SO71774 (2)`, and order date as `yyyy.mm.dd` | `CAST`, `CONVERT` (style 102) |
| 5 | **Customer full names** | `first last`, or `first middle last` when a middle name exists | `CONCAT_WS` |
| 6 | **Primary contact** | Email if available, otherwise phone | `COALESCE`, `ISNULL`, `CASE`, `IIF` |
| 7 | **Customers with no address** | Customer ID, company, contact name, phone | `NOT IN` subquery |

## Technical Notes

- **String building:** `+` returns `NULL` if any part is `NULL` and needs matching data types. `CONCAT` treats `NULL` as empty text, and `CONCAT_WS` also skips `NULL` values and inserts a separator, so it is the safest choice for names.
- **NULL handling:** `COALESCE` is preferred over `ISNULL` for portability and because it accepts more than two arguments.
- **Equivalent variants:** Reports 2 and 6 include several equivalent implementations (`CASE`, `IIF`, `ISNULL`, `COALESCE`) so they can be compared. Keep the one that fits your team's style.
- **Query order:** SQL logically runs `FROM` → `WHERE` → `SELECT` → `ORDER BY` → `TOP`, which matters when combining `TOP` with `ORDER BY`.

## Data Quality Findings

- `SalesLT.Customer` contains **847** customers, but only **407** distinct customers appear in `SalesLT.CustomerAddress`. Report 7 therefore returns about **440** customers without an address.
- Many customers have no title or middle name, which is why the name reports use `CONCAT_WS` instead of `+`.
- `TOP 10 PERCENT` of the 295 products in `SalesLT.Product` returns roughly 30 rows.

## Possible Next Steps

- Wrap each report in a view or stored procedure
- Replace `NOT IN` with `NOT EXISTS` for better NULL safety and performance on larger data
- Add parameters (for example, a salesperson filter on the call sheet)
- Export results to CSV or connect them to a BI tool

## Contributing

Suggestions and fixes are welcome. Open an issue or pull request describing the report affected and the proposed change.