/* Exercise 1:
Retrieve the customer information and their address ID (only for customers who have an address).*/

SELECT *
FROM SalesLT.Customer AS cus -- xuất phát 847 KH 
INNER JOIN SalesLT.CustomerAddress As cus_add -- 417 dòng 
ON cus.CustomerID = cus_add.CustomerID 


/* Exercise 2:
Retrieve the information of all customers and their address IDs (if available).*/
    
SELECT cus.CustomerID, cus_add.CustomerID, LastName, CompanyName, AddressID, AddressType
FROM SalesLT.Customer AS cus
LEFT JOIN SalesLT.CustomerAddress As cus_add
ON cus.CustomerID = cus_add.CustomerID 


/* Exercise 3:
Retrieve the information of all customers and their orders. Then, exclude customers who have not placed any orders and orders that do not have a corresponding buyer.*/
    
SELECT cus.CustomerID
    , head.CustomerID
    , head.SalesOrderID
    , cus.LastName
FROM SalesLT.Customer AS cus 
FULL JOIN SalesLT.SalesOrderHeader AS head 
ON cus.CustomerID = head.CustomerID
WHERE head.SalesOrderID IS NOT NULL


/* Exercise 4:
Retrieve all orders, and then add additional information about the customer (LastName, CompanyName) and product information (product name, price).*/

SELECT detail.SalesOrderID
    , pro.Name
    , pro.ListPrice
    , cus.LastName
    , cus.CompanyName
FROM SalesLT.SalesOrderDetail AS detail
JOIN SalesLT.Product AS pro
ON detail.ProductID = pro.ProductID
JOIN SalesLT.SalesOrderHeader AS head
ON detail.SalesOrderID = head.SalesOrderID
JOIN SalesLT.Customer AS cus 
ON head.CustomerID = cus.CustomerID 


/* Exercise 5:
Retrieve all transaction information that was successfully completed in May 2017 and paid for with a credit card.*/

SELECT * 
FROM payment_history_17 AS his_17 
LEFT JOIN table_message AS mess 
    ON his_17.message_id = mess.message_id
LEFT JOIN paying_method AS method 
    ON his_17.payment_id = method.method_id
WHERE description = 'success' AND method.name = 'credit card' AND MONTH(transaction_data) = 5


/* Exercise 6:
Retrieve all transactions from January 2017 and May 2018. Then, JOIN with the product table to find information about the product group for these transactions.*/

SELECT table_union.*
    , pro.product_group
FROM (
    SELECT customer_id, order_id, product_id, transaction_date 
    FROM payment_history_17
    WHERE MONTH (transaction_date) = 1
    UNION 
    SELECT customer_id, order_id, product_id, transaction_date 
    FROM payment_history_18
    WHERE MONTH (transaction_date) = 5 
) AS table_union
LEFT JOIN product AS pro


/* Exercise 7:
Create an invoice report
Adventure Works Cycles sells directly to retailers, and anyone who makes a purchase must receive an invoice for their order.
You are tasked with writing a query to create a list of invoices sent to customers.
Write a query that returns the company name from the SalesLT.Customer table, the sales order ID, and the total amount to be paid from the SalesLT.SalesOrderHeader table.*/

SELECT cus.CompanyName
    , head.SalesOrderID
    , head.TotalDue 
FROM SalesLT.SalesOrderHeader AS head 
    INNER JOIN SalesLT.Customer AS cus 
    ON head.CustomerID = cus.CustomerID

/* Exercise 8: 
Retrieve customer orders along with their address information:
Extend the query for customer orders. For customers with the address 'Main Office', retrieve the following information: full street address, city, state or province, postal code, and country or region.*/
    
SELECT head.CustomerID
    , City
    , StateProvince
    , CountryRegion
    , PostalCode
FROM SalesLT.SalesOrderHeader AS head 
    LEFT JOIN SalesLT.CustomerAddress AS cus_add 
    ON head.CustomerID = cus_add.CustomerID 
    LEFT JOIN SalesLT.Address AS ad 
    ON cus_add.AddressID = ad.AddressID
WHERE cus_add.AddressType = 'Main Office'


/* Exercise 9: 
Retrieve a List of Products
A sales manager needs a list of products that have been ordered with detailed information as follows:
- Product name (created from the string before the '-' character, e.g., "HL Road Frame". If there is no '-' character, use the default product name).
- These products must meet the following conditions:
    + Started selling from the year 2006
    + Product model name contains "Road", Category name contains "Bikes",
    + ListPrice has an integer part of 2443.*/
    
SELECT DISTINCT detail.ProductID  
    , pro.Name AS product_name
    , CASE WHEN CHARINDEX ('-', pro.Name) > 0 THEN LEFT (pro.Name, CHARINDEX ( '-', pro.Name) -1)
        ELSE pro.Name
        END AS new_company_name
    , pro.SellStartDate
    , model.Name AS model_name
    , cate.Name AS category_name
    , ListPrice
FROM SalesLT.SalesOrderDetail AS detail 
LEFT JOIN SalesLT.Product AS pro 
    ON detail.ProductID = pro.ProductID
LEFT JOIN SalesLT.ProductCategory AS cate 
    ON pro.ProductCategoryID = cate.ProductCategoryID
LEFT JOIN SalesLT.ProductModel AS model 
    ON pro.ProductModelID = model.ProductModelID
WHERE YEAR (SellStartDate) = 2006
AND model.Name LIKE '%Road%'
AND cate.Name LIKE '%Bike%'
AND CAST ( ListPrice AS INT) = 2443


/* Exercise 10:
Retrieve a report that includes the following information: customer_id, order_id, product_id, product_group, sub_category, category.
The orders must meet the following conditions:
- Generated in January 2017
- The product_group is not 'payment'.*/

SELECT customer_id, order_id, pay.product_id, product_group, sub_category, category  
    FROM payment_history_17 AS pay
LEFT JOIN product AS pro
    ON pay.product_id = pro.product_number
WHERE MONTH (transaction_date) = 1 AND product_group <> 'payment'


/* Exercise 11:  
Retrieve a report that includes the following information: customer_id, order_id, product_id, product_group, category, and payment name.
The orders must meet the following conditions:
- Generated from January to June 2017
- The item type is "shopping"
- Paid through a Bank Account.*/

SELECT customer_id
, order_id
, pay.product_id
, product_group
, sub_category
, category
, method.name AS payment_name
    FROM payment_history_17 AS pay
LEFT JOIN product AS pro
    ON pay.product_id = pro.product_number
LEFT JOIN paying_method AS method 
    ON pay.payment_id = method.method_id 
WHERE MONTH (transaction_date) < 7 AND category = 'shopping'
AND method.name = 'banking account'
    ON table_union.product_id = pro.product_number
WHERE product_group = 'payment'
