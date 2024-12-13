/* Exercise 1:
Retrieve the customer information and their address ID (only for customers who have an address).*/

SELECT *
FROM SalesLT.Customer AS cus -- xuất phát 847 KH 
INNER JOIN SalesLT.CustomerAddress As cus_add -- 417 dòng 
ON cus.CustomerID = cus_add.CustomerID 


/* Exercise 2:
Retrieve the information of all customers and their address IDs (if available).*/
    
SELECT cus.CustomerID, cus_add.CustomerID, LastName, CompanyName, AddressID, AddressType
FROM SalesLT.Customer AS cus -- xuất phát 847 KH 
LEFT JOIN SalesLT.CustomerAddress As cus_add -- 417 dòng 
ON cus.CustomerID = cus_add.CustomerID 
-- 857 dòng vì có những KH có nhiều hơn 1 địa chỉ 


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

    
The translation of your request into English is:

/* Exercise 6:
Retrieve all transactions from January 2017 and May 2018. Then, JOIN with the product table to find information about the product group for these transactions.*/

SELECT table_union.* -- lấy ra tất cả cột của bảng table_union
    , pro.product_group
FROM (
    SELECT customer_id, order_id, product_id, transaction_date 
    FROM payment_history_17
    WHERE MONTH (transaction_date) = 1 -- 6,628 dòng 
    UNION 
    SELECT customer_id, order_id, product_id, transaction_date 
    FROM payment_history_18
    WHERE MONTH (transaction_date) = 5 -- 12,846 dòng 
) AS table_union -- truy vấn lồng 
LEFT JOIN product AS pro
    ON table_union.product_id = pro.product_number
WHERE product_group = 'payment'
