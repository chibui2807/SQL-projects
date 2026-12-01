--CORRECT HOMEWORK LESSON 1


-- Buổi 1: 
--- Phần 1: kiến thức nền tảng SQL 
--- SQL Server: nơi chứa tất cả các cấu phần để dữ liệu: database, views, store procedure, 
--- Database: Relational database , chứa rất nhiều tables
--- Table: khóa chính, khóa ngoại
--- Star schema: Fact (bảng ghi data về các sự kiện), Dimension (chiều dữ, chiều thông)

--- các nhóm lệnh SQL: 4 nhóm chính 
--- nhóm lệnh: Query : lệnh truy vấn 
--- nhóm modify database : tại bảng, tạo table, xóa, thêm ... 

-- Thực hành viết truy vấn cơ bản: 

--- FROM --> WHERE --> SELECT --> ORDER BY --> LIMIT (TOP N [Percent])

/* Task 1: Retrieve data for transportation reports 
1.1 Retrieve a list of cities: Initially, you need to produce a list of all of you customers' locations. 
Write a Transact-SQL query that queries the SalesLT.Address table and retrieves the values for City and StateProvince
, removing duplicates , then sorts in ascending order of StateProvince and descending order of City. */

-- Thứ tự execution của SQL: 
-- FROM -> WHERE -> SELECT (DISTINCT)-> ORDER BY -> LIMIT(TOP N [PERCENT])

SELECT TOP 5 * FROM SalesLT.Address --> nếu mn gắp table mới thì SELECT TOP 5/10 xem format của data 

SELECT DISTINCT -- loại bỏ các dòng dữ liệu bị trùng giá trị ở các columns trong lệnh SELECT 
    City
    , StateProvince
FROM SalesLT.Address
ORDER BY StateProvince ASC , city DESC

SELECT DISTINCT -- remove duplicates 
     StateProvince
    , City
FROM SalesLT.Address
ORDER BY StateProvince ASC , City DESC

/* 1.2 Retrieve the heaviest products information 
Transportation costs are increasing and you need to identify the heaviest products. 
Retrieve the names, weight of the top ten percent of products by weight. */


SELECT  * FROM SalesLT.Product -- 295 rows --> sản phẩm

SELECT TOP 10 PERCENT
     Name 
    , Weight 
FROM SalesLT.Product 
ORDER BY Weight DESC
-- 30 rows 



/* Task 2: Retrieve product data 
2.1 Filter products by color and size  
Retrieve the product number and name of the products 
that have a color of black, red, or white and a size of S or M */

SELECT TOP 5 * FROM SalesLT.Product


SELECT 
    Name
    , ProductNumber
    , Color
    , Size
FROM 
    SalesLT.Product
WHERE 
    Color IN ('Black', 'Red', 'White')
    AND Size IN ('S','M')

/*2.2 Filter products by color, size and product number 
Retrieve the ProductID, ProductNumber and Name of the products, 
- that must have Product number begins with 'BK-' 
- followed by any character other than 'T' : kí tự thứ 4 khác T
- and ends with a '-' followed by any two numerals. - và 2 chữ số 
- And satisfy one of the following conditions: color of black, red, or white, size is S or M and */

-- way 1: 


SELECT ProductID
    , ProductNumber
    , Name 
FROM SalesLT.product
WHERE ProductNumber LIKE 'BK-%'
    AND ProductNumber NOT LIKE '___T%' -- kí tự thứ 4 khác chữ T
    AND ProductNumber LIKE '%-[0-9][0-9]' -- Kết thúc bởi dấu '-' và 2 chữ số
    AND ( Color IN ('Black', 'Red', 'White') OR Size IN ('S','M') )

-- 50 rows 
    
-- way 2
SELECT    
    ProductID
    , ProductNumber
    , Color
    , Size
    , Name 
FROM SalesLT.Product
WHERE
    ProductNumber  LIKE 'BK-[^T]%-[0-9][0-9]'
    AND ( Color IN ('Black', 'Red', 'White')
        OR Size IN ('S','M'))

/*2.3 Retrieve specific products by product ID  
Retrieve the product ID, product number, name, and list price of products whose 
- product name contains "HL " or "Mountain", --> WHERE Name LIKE 
- product number is at least 8 characters --> WHERE ProductNumber 
- and never have been ordered. */ --> ??? phân tích thêm 

SELECT  * FROM SalesLT.Product --> 295 dòng --> 295 sản phẩm 

SELECT DISTINCT ProductID  
FROM SalesLT.SalesOrderDetail -- 142 dòng --> 142 sản phẩm đã được ordered 
--> chúng ta cần tìm 153 chưa dc ordered 

SELECT ProductID
    , ProductNumber 
    , Name 
    , ListPrice
FROM SalesLT.Product -- xuất phát từ bảng Product 
WHERE (Name LIKE '%HL %' OR Name LIKE '%Mountain%')
AND ProductNumber LIKE '________%' -- có ít 8 kí tự 
AND ProductID NOT IN ( SELECT DISTINCT ProductID  
                        FROM SalesLT.SalesOrderDetail ) -- tìm ra các sản phẩm chưa được ordered 

-- 39 dòng --> 39 sản phẩm thỏa yêu cầu 






