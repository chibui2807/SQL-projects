/* Exercise 1: From the information in the table SalesLT.Customer, create a new customer code that contains CustomerID and CompanyName. */

SELECT CustomerID
    , CompanyName
    , CONCAT (CustomerID, ' ' , CompanyName) AS new_customerid
FROM SalesLT.Customer

/* Exercise 2: With the data in the SalesLT.Product table, based on the product's weight column, divide it into 4 segments and name it "weight_segment":
- If there is no value, classify it into the "None" group
- If the weight is less than 100, classify it into the "Type 1" group
- If the weight is greater than or equal to 100 but less than 500, classify it into the "Type 2" group
- If the weight is greater than or equal to 500, classify it into the "Type 3" group */

SELECT ProductID
    , Weight 
    , CASE 
    WHEN Weight IS NULL THEN 'None'
    WHEN Weight < 100 THEN 'Type 1'
    WHEN Weight >= 100 AND Weight < 500 THEN 'Type 2'
    WHEN Weight >= 500 THEN 'Type 3'
    END AS weight_segment
FROM SalesLT.Product


/* Exercise 3: With the data in the SalesLT.SalesOrderHeader table, retrieve the following information:
- Order ID
- Order date in the format: yyyy.MM.dd
- Which week of the year was the order placed? */

SELECT SalesOrderID
    , OrderDate
    , FORMAT(OrderDate, 'yyyy.MM.dd') AS formatted_order_date
    , DATEPART (WEEK, OrderDate) AS week_number
FROM SalesLT.SalesOrderHeader


/* Exercise 4:
From the result of Exercise 3, process further to obtain the order date presented as the day of the week. For example: Monday, Tuesday, Wednesday, ... */

SELECT SalesOrderID
    , OrderDate
    , FORMAT(OrderDate, 'yyyy.MM.dd') AS formatted_order_date
    , DATEPART (WEEK, OrderDate) AS week_number
    , FORMAT (OrderDate, 'dddd') AS day_name
FROM SalesLT.SalesOrderHeader


/* Exercise 5: With the data in the SalesLT.SalesOrderDetails table, calculate the revenue for each product using the formula: Revenue = volume x (unit price - unit price discount) Round to 2 decimal places. */

SELECT ProductID , OrderQty, UnitPrice, UnitPriceDiscount, 
ROUND ((OrderQty * (UnitPrice - UnitPriceDiscount)), 2) AS revenue
FROM SalesLT.SalesOrderDetail


/* Exercise 6: From the CompanyName information in the SalesLT.Customer table, perform a string operation to extract everything starting from the second word in the CompanyName.
(Assume that each word is separated by a single space.) */

SELECT CustomerID
    , CompanyName
/*, CHARINDEX (' ', CompanyName) AS first_space
, CHARINDEX (' ', CompanyName, CHARINDEX (' ', CompanyName) +1) AS second_space*/
, CASE 
WHEN LEN (CompanyName) - LEN ( REPLACE (CompanyName, ' ','')) = 0 THEN NULL 
WHEN LEN (CompanyName) - LEN ( REPLACE (CompanyName, ' ','')) = 1 THEN RIGHT (CompanyName, LEN (CompanyName) - CHARINDEX (' ', CompanyName))
ELSE SUBSTRING (CompanyName, CHARINDEX (' ', CompanyName) + 1, CHARINDEX (' ', CompanyName, CHARINDEX (' ', CompanyName) +1) - CHARINDEX (' ', CompanyName))
END AS new_company_name
FROM SalesLT.Customer
