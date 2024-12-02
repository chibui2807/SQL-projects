-- Ghi chú, take note
/* Ghi chú nhiều dòng
dòng 1 
dòng 2
*/

-- Simple Query: Những câu lệnh truy vấn cơ bản
-- 1. Hiển thị kết quả: SELECT 
SELECT 'Toi ten la Mazhocdata'
    , 'Toi ten la Hieu'

-- 2. Hiển thị dữ liệu từ 1 bảng: SELECT ... FROM ... 
SELECT * -- hiển thị tất cả các cột
FROM SalesLT.Customer -- lấy data từ bảng nào 

SELECT CustomerID
    , Title
    , MiddleName
    , LastName
FROM SalesLT.Customer -- lấy data từ bảng nào 

-- 3. Sắp xếp kết quả : ORDER BY 
SELECT CustomerID
    , Title
    , MiddleName
    , LastName
FROM SalesLT.Customer
ORDER BY LastName ASC , CustomerID DESC 

-- 4. Thay đổi tên gọi hiển thị của column 
-- naming convention: 
--- snake: ma_khach_hang
--- camel: maKhachHang
--- pascal: MaKhachHang

-- EX: 
SELECT CustomerID AS ma_khach_hang
    , Title
    , MiddleName
    , LastName
FROM SalesLT.Customer
ORDER BY LastName ASC , CustomerID DESC 

-- 4.1. SQL không phân biệt viết hoa viết thường 
-- 4.2. SQL không phân biệt xuống dòng hay cùng 1 dòng

-- EX1: 
SELECT CustomerID AS ma_khach_hang  
    , Title
    , MiddleName
    , LastName
FROM SalesLT.Customer
ORDER BY LastName ASC , CustomerID DESC 

-- có thể dùng AS trong phần ORDER BY
-- EX2: 
SELECT CustomerID AS ma_khach_hang  
    , Title
    , MiddleName
    , LastName
FROM SalesLT.Customer
ORDER BY LastName ASC , ma_khach_hang DESC

--> thứ tự thực hiện của các câu lệnh: FROM --> SELECT --> ORDER BY 

-- EX3:
--- Lấy ra những sản phẩm có màu đỏ hoặc đen 
SELECT ProductID
, ProductNumber
, Color
FROM SalesLT.Product 
WHERE Color = 'Black' OR COLOR = 'Red' 
 
-- Sử dụng IN 
SELECT ProductID
, ProductNumber
, Color
FROM SalesLT.Product 
WHERE Color IN ('Black', 'Red')

-- EX4: 
--- Lấy ra tất cả sản phẩm có màu đen và có giá trị niêm yết từ 100 đến 1000 đồng 
SELECT ProductID
, ProductNumber
, ListPrice
, Color
FROM SalesLT.Product 
WHERE Color = 'Black' AND ListPrice BETWEEN 100 AND 1000

-- 5. So sánh với LIKE: So sánh gần giống
-- Wildcard: %, _, [ ], ^
-- %: đại diện cho có hoặc không có kí tự nào cũng được 
-- _: thể hiện cho chính xác 1 kí tự bất kì
-- []: apply cho 1 kí tự cụ thể và ràng buộc điều kiện cho kí tự đó 
-- ^: loại trừ, khác, không phải kí tự nào đó

-- EX1: Lấy ra các sản phẩm tên có chứa chữ 'Road' 
SELECT Name
FROM SalesLT.Product 
WHERE [Name] LIKE '%Road%' --> dùng ngoặc vuông để không bị trùng cột Name với các chức năng khác 

-- EX2: Lấy các sản phẩm tên bắt đầu là chữ 'Road', kí tự thứ 6 khác số 1 
SELECT Name
FROM SalesLT.Product 
WHERE [Name] LIKE 'Road_[^1]%'

-- EX3: Lấy các sản phẩm tên bắt đầu là chữ 'Road', kí tự thứ 6 không phải số 
SELECT Name
FROM SalesLT.Product 
WHERE [Name] LIKE 'Road_[^0-9]%'

SELECT MiddleName
, LastName
, CONCAT (MiddleName,' ', LastName) AS new_name
, COALESCE (MiddleName,LastName) AS new_name_2
FROM SalesLT.Customer

-- Tách ra tên cuả người bán hàng trongg cột SalesPerson
SELECT CustomerID
    , SalesPerson
    , SUBSTRING (SalesPerson, 17, 100) AS new_sales_person
FROM SalesLT.Customer

SELECT SellStartDate 
    , SellEndDate 
    , CASE 
    WHEN SellEndDate IS NULL THEN DATEDIFF (year, SellStartDate, CURRENT_TIMESTAMP) 
    ELSE DATEDIFF (year, SellStartDate, SellEndDate)
    END AS year_diff
FROM SalesLT.Product


