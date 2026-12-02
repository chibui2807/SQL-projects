-- Part 1: Use database Adventurework
-- Task 1: Generate invoice reports
-- 1.1 Retrieve customer orders 
-- As an initial step towards generating the invoice report, write a query that returns the company name from the SalesLT.Customer table, 
-- and the sales order ID and total due from the SalesLT.SalesOrderHeader table.
 
SELECT cus.CustomerID
    , cus.CompanyName
    , header.SalesOrderID
    , header.TotalDue 
FROM SalesLT.Customer AS cus 
INNER JOIN SalesLT.SalesOrderHeader AS header 
ON cus.CustomerID = header.CustomerID


-- 1.2 Retrieve customer orders with addresses
-- Extend customer orders query to include the Main Office address for each customer, including the full street address, city, state or province, postal code, and country or region

SELECT
   cus.CustomerID
   , AddressLine1
   , City
   , StateProvince
   , CountryRegion
   , PostalCode
FROM SalesLT.Customer  AS cus -- xuất phát từ 847 KH
LEFT JOIN SalesLT.CustomerAddress AS cus_address -- tìm cái ID address
   ON cus.CustomerID = cus_address.CustomerID
LEFT JOIN SalesLT.Address AS adress -- tìm full địa chỉ
   ON cus_address.AddressID = adress.AddressID
INNER JOIN SalesLT.SalesOrderHeader AS header -- Lưu ý chỗ này : chỉ giữ lại các customer có đặt hàng (lọc lại xem KH nào đặt hàng)
   ON cus.CustomerID = header.CustomerID
WHERE AddressType = 'Main Office'


-- Task 2: Retrieve customer data

SELECT DISTINCT detail.ProductID
   , pro.Name
   , cat.name AS cat_name
   , model.name AS model_name
   , ListPrice
   , CHARINDEX ('-', pro.Name)
   , IIF ( CHARINDEX ('-', pro.Name) = 0, pro.Name,
           LEFT (pro.Name , CHARINDEX ('-', pro.Name) - 1 ) ) AS product_name
FROM SalesLT.SalesOrderDetail AS detail -- xuất phát detail --> lấy danh sách các products dc ordered (FACT)
LEFT JOIN SalesLT.Product AS pro -- lấy info sản phẩm
   ON detail.ProductID = pro.ProductID
LEFT JOIN SalesLT.ProductModel AS model -- lấy info model
   ON pro.ProductModelID = model.ProductModelID
LEFT JOIN SalesLT.ProductCategory AS cat -- lấy info category
   ON pro.ProductCategoryID = cat.ProductCategoryID
WHERE YEAR (SellStartDate) = 2006
   AND model.Name LIKE '%Road%'
   AND  , category
FROM dbo.cat.Name LIKE '%Bikes%'
   AND CAST (ListPrice AS INT) = 2443 -- CAST ListPrice về INT vì ban đầu là số thập phân

-- Part 2:Use database PayTM 
-- PayTM is an Indian multinational financial technology company specializing in digital payment system, e-commerce and financial services. 
-- Paytm wallet is a secure and RBI-approved digital/mobile wallet that you can use for multiple purposes. It is like digital cash that you can utilize for any kind of consumer payment. 
-- We can add money to the Paytm wallet through UPI, internet banking, or credit/debit cards. Also, we can send money from a Paytm wallet to a bank account or another person’s Paytm wallet. 
-- This is a small database of payment transactions from 2019 to 2020 of PayTM. The database includes 6 tables: 
--	•	fact_transaction: Store information of all types of transactions: Payments, Top-up, Transfers, Withdrawals
--	•	dim_scenario: Detailed description of transaction types
-- •	dim_payment_channel: Detailed description of payment methods
--	•	dim_platform: Detailed description of payment devices
--	•	dim_status: Detailed description of the results of the transaction

-- Task 1: Retrieve reports on transaction scenarios
-- Task 1.1: Retrieve a report that includes the following information: customer_id, transaction_id, scenario_id, transaction_type, sub_category, category. These transactions must meet the following conditions: 
--	•	Were created in Jan 2019 
--	•	Transaction type is not payment

-- Way 1
SELECT customer_id
        , transaction_id
        , fact_19.scenario_id
        , transaction_type
        , sub_category
        , category
FROM fact_transaction_2019 AS fact_19 
JOIN dbo.dim_scenario AS scenario
ON fact_19.scenario_id = scenario.scenario_id
WHERE MONTH (transaction_time) = 1 
AND transaction_type != 'Payment'

-- Way 2
SELECT
   customer_id
   , transaction_id
   , fact.scenario_id
   , transaction_type
   , sub_category
   , category
   , transaction_time
FROM fact_transaction_2019 AS fact -- 396K transaction_id --> (300K trans_id có scenario_id thuộc các scenario_id trong DIM_scenario)
JOIN dim_scenario AS scena --> dùng LEFT vì muốn giữ hết data trong bảng FACT (không bỏ sót giao dịch nào cả)
   ON fact.scenario_id = scena.scenario_id
WHERE transaction_time BETWEEN '2019-01-01' AND '2019-02-01' -- Between lấy hết các giá trị từ đầu mốc đến cuối mốc
   --  MONTH(transaction_time) = 1 -- transaction_time < '2019-02-01' , hạn chế viết MONTH (transaction_time) LIKE '1' So sánh String
   AND transaction_type != 'Payment'
ORDER BY transaction_time DESC

-- Task 1.2: Retrieve a report that includes the following information: customer_id, transaction_id, scenario_id, transaction_type, category, payment_method. These transactions must meet the following conditions: 
--	•	Were created from Jan to June 2019
-- •	Had category type is shopping
--	•	Were paid by Bank account

SELECT customer_id
        , transaction_id
        , fact_19.scenario_id
        , transaction_type
        , category
        , payment_method
FROM dbo.fact_transaction_2019 AS fact_19 
LEFT JOIN dbo.dim_scenario AS scenario
ON fact_19.scenario_id = scenario.scenario_id
LEFT JOIN dbo.dim_payment_channel AS channel 
ON fact_19.payment_channel_id = channel.payment_channel_id
WHERE transaction_time BETWEEN '2019-01-01' AND '2019-06-30' 
AND category = 'Shopping' 
AND channel.payment_method = 'Bank Account'

-- Task 1.3: Retrieve a report that includes the following information: customer_id, transaction_id, scenario_id, payment_method and payment_platform. These transactions must meet the following conditions: 
-- •	Were created in Jan 2019 and Jan 2020 -- data đang nằm ở 2 bảng fact (2019 và 2020) 
--	•	Had payment platform is android

SELECT fact_table.customer_id
    , fact_table.transaction_id
    , fact_table.scenario_id
    , channel.payment_method
    , platform.payment_platform 
FROM (
   SELECT *
   FROM fact_transaction_2019
   WHERE MONTH (transaction_time) = 1
   UNION  
   SELECT *
   FROM fact_transaction_2020
   WHERE MONTH (transaction_time) = 1
) AS fact_table
LEFT JOIN dbo.dim_platform AS platform
ON fact_table.platform_id = platform.platform_id
LEFT JOIN dbo.dim_payment_channel AS channel 
ON fact_table.payment_channel_id = channel.payment_channel_id 
WHERE platform.payment_platform = 'android'




