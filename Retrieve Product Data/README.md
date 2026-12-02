# AdventureWorksLT – T-SQL Data Retrieval (Shipping & Product Catalog)

This project contains T-SQL queries on the **AdventureWorksLT** database, serving two needs: **shipping reports** and **product catalog management**. All queries are in the file `adventureworks_data_retrieval.sql`, with comments explaining the approach.

## Objectives

- Retrieve a list of customer locations for shipping reports.
- Identify the heaviest products to monitor transportation costs.
- Filter the product catalog by color, size, and product number rules.
- Find products that have never been ordered, to review the catalog.

## Data

- **Database:** AdventureWorksLT
- **Schema:** `SalesLT`

| Table | Description |
|-------|-------------|
| `SalesLT.Address` | Customer addresses (City, StateProvince, ...) |
| `SalesLT.Product` | Product catalog |
| `SalesLT.SalesOrderDetail` | Order details (products that have been ordered) |

## Queries

### Group 1: Shipping Reports

| ID | Purpose | Key Techniques | Result |
|----|---------|----------------|--------|
| 1.1 | List of customer cities/states, without duplicates, sorted by `StateProvince` ascending and `City` descending | `SELECT DISTINCT`, `ORDER BY ... ASC/DESC` | Two ways to write it (swapping column order) |
| 1.2 | Name and weight of the heaviest 10% of products | `TOP 10 PERCENT`, `ORDER BY Weight DESC` | 30 rows |

### Group 2: Product Catalog Management

| ID | Purpose | Key Techniques | Result |
|----|---------|----------------|--------|
| 2.1 | Products that are Black/Red/White and size S/M | `WHERE ... IN (...) AND ... IN (...)` | – |
| 2.2 | Products whose number starts with `BK-`, whose 4th character is not `T`, that end with `-` followed by 2 digits, and that are (Black/Red/White or size S/M) | `LIKE`, `NOT LIKE`, wildcards `_`, `[0-9]`, `[^T]` | 50 rows |
| 2.3 | Products whose name contains "HL " or "Mountain", whose number is at least 8 characters long, and that have never been ordered | `LIKE`, `NOT IN` + subquery | 39 rows |

## Approach

**1.1 – Location list:** `DISTINCT` removes rows with duplicate values across all columns in the `SELECT`, then the results are sorted as required.

**1.2 – Heaviest products:** sort `Weight` in descending order, then take `TOP 10 PERCENT`. With 295 products, the result is 30 rows.

**2.2 – Filtering by product number:** there are two ways to write it, with the same result.

- *Way 1:* split each condition into separate `LIKE` clauses
  - `LIKE 'BK-%'`: starts with `BK-`
  - `NOT LIKE '___T%'`: 4th character is not `T`
  - `LIKE '%-[0-9][0-9]'`: ends with `-` followed by 2 digits
- *Way 2:* combine them into a single pattern: `LIKE 'BK-[^T]%-[0-9][0-9]'`

The condition `( Color IN (...) OR Size IN (...) )` must be wrapped in parentheses so that `OR` does not break the logic of the preceding `AND` conditions.

**2.3 – Products that have never been ordered:**

1. `SalesLT.Product` has 295 products.
2. `SELECT DISTINCT ProductID FROM SalesLT.SalesOrderDetail` returns 142 products that have been ordered.
3. That leaves 153 products that have never been ordered, filtered using `ProductID NOT IN (subquery)`.
4. Combine this with the name condition (`LIKE '%HL %' OR LIKE '%Mountain%'`) and the number length condition (`LIKE '________%'`, i.e. at least 8 characters) to get 39 products.

## Syntax Reference

| Syntax | Meaning |
|--------|---------|
| `SELECT DISTINCT` | Remove duplicate rows |
| `TOP N` / `TOP N PERCENT` | Limit the number of rows returned |
| `ORDER BY ... ASC/DESC` | Sort in ascending/descending order |
| `IN (...)` | Match any value in a list |
| `LIKE`, `NOT LIKE` | Match strings against a pattern |
| `%` | Any sequence of characters |
| `_` | Exactly one character |
| `[0-9]` / `[^T]` | A character in a range / any character other than `T` |
| `NOT IN (subquery)` | Exclude values found in a subquery |


## Directory Structure

```
.
├──adventureworks_data_retrieval.sql   # All queries with comments
└── README.md
```
