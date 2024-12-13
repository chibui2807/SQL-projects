-- Homework Part 4: Extending data queries with JOIN and UNION 
-- Bài 1: 

SELECT TOP 2 * FROM SalesLT.Customer -- danh sách KH -- 847 khách hàng hàng
SELECT TOP 2 * FROM SalesLT.SalesOrderHeader -- danh sáchh đơn hàng, 32 đơn hàng hàng

SELECT cus.CompanyName
    , head.SalesOrderID
    , head.TotalDue 
FROM SalesLT.SalesOrderHeader AS head 
    INNER JOIN SalesLT.Customer AS cus -- chỉ giữ lại những KH có đặt hàng và những đơn hàng tìm được KH 
    ON head.CustomerID = cus.CustomerID

-- Bài 2: 
SELECT head.CustomerID
    , City
    , StateProvince
    , CountryRegion
    , PostalCode
FROM SalesLT.SalesOrderHeader AS head -- truy xuất đơn hàng = xuất phát từ danh sách đơn hàng -- 32 đơn hàng 
    LEFT JOIN SalesLT.CustomerAddress AS cus_add -- mã KH đó liên quan đến địa chỉ nào?
    ON head.CustomerID = cus_add.CustomerID 
    LEFT JOIN SalesLT.Address AS ad -- tìm full địa chỉ
    ON cus_add.AddressID = ad.AddressID
WHERE cus_add.AddressType = 'Main Office'


-- Bài 3:
SELECT * FROM SalesLT.Product -- 295 sản phẩm 
SELECT * FROM SalesLT.SalesOrderDetail -- 542 dòng, sản phẩm nào xuất hiện trong bảng Detail là sp đã bán


SELECT DISTINCT detail.ProductID -- loại đi sản phẩm bị trùng 
    , pro.Name AS product_name
    , CASE WHEN CHARINDEX ('-', pro.Name) > 0 THEN LEFT (pro.Name, CHARINDEX ( '-', pro.Name) -1)
        ELSE pro.Name
        END AS new_company_name
    , pro.SellStartDate
    , model.Name AS model_name
    , cate.Name AS category_name
    , ListPrice
FROM SalesLT.SalesOrderDetail AS detail -- xuất phát từ danh sách sản phẩm đã bán 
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


-- Bài 4: 

SELECT customer_id, order_id, pay.product_id, product_group, sub_category, category  
    FROM payment_history_17 AS pay
LEFT JOIN product AS pro
    ON pay.product_id = pro.product_number
WHERE MONTH (transaction_date) = 1 AND product_group <> 'payment'


-- Bài 5: 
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