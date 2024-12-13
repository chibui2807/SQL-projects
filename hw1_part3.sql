/* Bài tập 1: Từ thông tin trong bảng SalesLT.Customer, tạo ra một mã khách hàng mới
có chứa CustomerID và CompanyName. */

SELECT CustomerID
    , CompanyName
    , CONCAT (CustomerID, ' ' , CompanyName) AS new_customerid
FROM SalesLT.Customer

/* Bài tập 2:
Với dữ liệu trong bảng SalesLT.Product, hãy dựa vào cột khối lượng của sản phẩm để chia
thành 4 phân khúc, đặt tên là “weight_segment”.
 - Nếu không có giá trị thì xếp vào nhóm "None"
 - Nếu khối lượng < 100 thì xếp vào nhóm "Type 1"
 - Nếu khối lượng >= 100 và < 500 thì xếp vào nhóm "Type 2"
 - Nếu khối lượng >= 500 thì xếp vào nhóm "Type 3" */

SELECT ProductID
    , Weight 
    , CASE 
    WHEN Weight IS NULL THEN 'None'
    WHEN Weight < 100 THEN 'Type 1'
    WHEN Weight >= 100 AND Weight < 500 THEN 'Type 2'
    WHEN Weight >= 500 THEN 'Type 3'
    END AS weight_segment
FROM SalesLT.Product


/* Bài tập 3:
Với dữ liệu trong bảng SalesLT.SalesOrderHeader, hãy lấy ra các thông tin:
 - Mã đơn hàng
 - Thời gian đặt hàng biểu diễn theo định dạng: yyyy.MM.dd
 - Tuần đặt hàng là tuần mấy trong năm ? */

SELECT SalesOrderID
    , OrderDate
    , FORMAT(OrderDate, 'yyyy.MM.dd') AS formatted_order_date
    , DATEPART (WEEK, OrderDate) AS week_number
FROM SalesLT.SalesOrderHeader


/* 4. Từ kết quả của bài 3, hãy xử lý thêm để có được thông tin ngày đặt hàng nhưng
trình bày dưới dạng các thứ trong tuần. Ví dụ là Monday, Tuesday, Wednesday, ... */

SELECT SalesOrderID
    , OrderDate
    , FORMAT(OrderDate, 'yyyy.MM.dd') AS formatted_order_date
    , DATEPART (WEEK, OrderDate) AS week_number
    , FORMAT (OrderDate, 'dddd') AS day_name
FROM SalesLT.SalesOrderHeader


/* 5. Với dữ liệu trong bảng SalesLT.SalesOrderDetails, hãy tính ra doanh thu của từng
sản phẩm bằng công thức:
doanh thu = volume x ( unit price - unit price discount )
Làm tròn đến 2 chữ số thập phân. */


SELECT ProductID , OrderQty, UnitPrice, UnitPriceDiscount, 
ROUND ((OrderQty * (UnitPrice - UnitPriceDiscount)), 2) AS revenue
FROM SalesLT.SalesOrderDetail


/* 6. Từ thông tin CompanyName ở bảng SalesLT.Customer, hãy thực hiện thao tác cắt
chuỗi để lấy ra từ thứ hai trong CompanyName.
(giả định mỗi từ được ngăn cách bởi 1 khoảng trắng) */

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