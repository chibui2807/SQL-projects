-- JOIN: Ghép bảng 
-- 1. Có 4 phép JOIN chính là: INNER JOIN - LEFT JOIN - RIGHT JOIN - FULL JOIN 

-- Bài tập 1: Hãy lấy ra thông tin của Khách hàng và mã địa chỉ của họ (chỉ lấy những KH có địa chỉ)

-- B1: xác định những bảng dữ liệu cần 
SELECT *
FROM SalesLT.Customer -- 847 khách hàng 

SELECT * 
FROM SalesLT.CustomerAddress -- 417 dòng 

-- B2: xác định related column: Customer ID

-- B3: Xác định phép JOIN: INNER JOIN 
SELECT *
FROM SalesLT.Customer AS cus -- xuất phát 847 KH 
INNER JOIN SalesLT.CustomerAddress As cus_add -- 417 dòng 
ON cus.CustomerID = cus_add.CustomerID 

-- 417 dòng vì tất cả  CustomerID trong bảng customer_address đều thuộc bảng Customer, ở customer mỗi KH chỉ có 1 dòng

-- Bài tập 2: Hãy lấy ra thông tin của tất cả KH và mã địa chỉ của họ (nếu có)
SELECT cus.CustomerID, cus_add.CustomerID, LastName, CompanyName, AddressID, AddressType
FROM SalesLT.Customer AS cus -- xuất phát 847 KH 
LEFT JOIN SalesLT.CustomerAddress As cus_add -- 417 dòng 
ON cus.CustomerID = cus_add.CustomerID 
-- 857 dòng vì có những KH có nhiều hơn 1 địa chỉ 


-- Bài tập 3: Hãy lấy ra thông tin của tất cả KH và đơn hàng. Sau đó loại đi những KH không có đặt hàng và đơn hàng không tìm được người mua
-- B1: xác định tables: SalesLT.Customer, SalesLT.SalesOrderHeader (có mã đơn hàng và mã KH)
SELECT *
FROM SalesLT.Customer -- 847 khách hàng 

SELECT * 
FROM SalesLT.SalesOrderHeader -- 32 dòng = 32 đơn hàng 

-- B2: CustomerID
-- B3: FULL JOIN 
SELECT cus.CustomerID
    , head.CustomerID
    , head.SalesOrderID
    , cus.LastName
FROM SalesLT.Customer AS cus 
FULL JOIN SalesLT.SalesOrderHeader AS head 
ON cus.CustomerID = head.CustomerID
WHERE head.SalesOrderID IS NOT NULL

-- FROM - JOIN - WHERE - SELECT - ORDER BY -- 


-- 2. JOIN nhiều bảng bảng :
-- Cú pháp :

SELECT 
FROM table_a
JOIN table_b
ON ...
JOIN table_c
ON ...
JOIN table_d
ON ...

-- Bài tập số 4: Hãy lấy ra tất cả đơn hàng, sau đó bổ sung thêm thông tin về khách hàng (LastName, CompanyName)
-- và thông tin về sản phẩm (tên sản phẩm, giá tiền)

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


-- Bài tập 5: Hãy lấy ra tất cả thông tin giao dịch được thực hiện thành công vào tháng 5/2017 và được thanh toán bằng thẻ tín dụng 

SELECT TOP 2 * FROM payment_history_17
SELECT TOP 2 * FROM table_message 
SELECT TOP 2 * FROM paying_method

SELECT * 
FROM payment_history_17 AS his_17 
LEFT JOIN table_message AS mess 
    ON his_17.message_id = mess.message_id
LEFT JOIN paying_method AS method 
    ON his_17.payment_id = method.method_id
WHERE description = 'success' AND method.name = 'credit card' AND MONTH(transaction_data) = 5

-- PRACTICE COMBINING JOIN AND UNION 
-- Bài tập 1: Hãy lấy ra tất cả các giao dịch của tháng 1.2017 và tháng 5.2018. Sau đó join với hàng product để tìm thông tin về product_group của những giao dịch này 
-- B1: UNION 2 data theo yêu cầu 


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