-- CORRECT HOMEWORK LESSON 2
-- Task 1:

/* 1.1 Retrieve customer names and phone numbers 
Each customer has an assigned salesperson. You must write a query to create a call sheet that lists: 
    - The salesperson 
    - A column named CustomerName that displays how the customer contact should be greeted 
    (for example, Mr Smith) 
    - The customer’s phone number. */
-- + 
-- CONCAT(col1, col2, col3) ghep cac String va khong bi NULL
SELECT TOP 5 * FROM SalesLT.Customer -- FROM -> WHERE --> SELECT --> ORDER BY --> LIMIT (TOP)

SELECT 
    CustomerID
    , SalesPerson
    , Title
    , Phone
    , ISNULL(Title, ' ') + LastName AS CustomerName
    , CONCAT(Title,' ', LastName) CustomerName_1 -- ignore NULL
    , CONCAT_WS(' ', Title, LastName) AS CustomerName_2 -- ignore NULL 
FROM SalesLT.Customer

-- CONCAT: Lệnh dùng để ghép các columns --> 
-- CONCAT_WS(special_letters, column1, column2, column3, ..)
--- Syntax: CONCAT(column1, column2, ...)

/* 1.2 Retrieve the heaviest products information 
Transportation costs are increasing and you need to identify the heaviest products. 
Retrieve the names, weight of the top ten percent of products by weight.  
Then, add new column named Number of sell days (caculated from SellStartDate and SellEndDate)
 of these products (if sell end date isn't defined then get Today date)  */
SELECT * FROM SalesLT.Product

-- CASE WHEN 
-- IIF 

SELECT TOP 10 PERCENT
    ProductID
    , Name 
    , Weight 
    , SellStartDate
    , SellEndDate
    , CASE 
        WHEN SellEndDate IS NULL THEN DATEDIFF(day, SellStartDate, CURRENT_TIMESTAMP)
        ELSE DATEDIFF(day, SellStartDate, SellEndDate)
        END AS number_of_sell_days
    , DATEDIFF(day, SellStartDate, ISNULL(SellEndDate, CURRENT_TIMESTAMP)) AS number_of_sell_days_1
    , IIF(SellEndDate IS NULL, DATEDIFF(day, SellStartDate, CURRENT_TIMESTAMP), 
            DATEDIFF(day, SellStartDate, SellEndDate) ) AS number_of_sell_days_2
FROM SalesLT.Product
ORDER BY Weight DESC

-- total rows: 295 rows --> 10% là ~ 30 rows 

-- Task 2:
/* Retrieve a list of customer companies 
You have been asked to provide a list of all customer companies in the format 
Customer ID : Company Name - for example, 78: Preferred Bikes. */

SELECT * FROM SalesLT.Customer
-- way1: ghép bằng phép +  --> Phải chuyển đổi cho đồng data types (CustomerID --> nvarchar)
-- way2: Ghép bằng CONCAT --> Khong can quan bi conflict datatype


SELECT
    CustomerID
    , Companyname
    , CAST(CustomerID AS nvarchar) + ': ' + CompanyName AS FormatedName
    , CONCAT(CustomerID, ': ', CompanyName) AS FormatedName_1
FROM SalesLT.Customer


-- 2.2 
/* Retrieve a list of sales order revisions 
The SalesLT.SalesOrderHeader table contains records of sales orders. 
You have been asked to retrieve data for a report that shows: 
    - The sales order number and revision number in the format () – for example SO71774 (2). 
    - The order date converted to ANSI standard 102 format (yyyy.mm.dd – for example 2015.01.31). */

SELECT top 10 * FROM SalesLT.SalesOrderHeader


SELECT 
    SalesOrderNumber +' (' + CAST(revisionNumber AS nvarchar) + ')' AS SalesOrder 
   , CONVERT(nvarchar,OrderDate, 102) AS OrderDate_ANSI
FROM SalesLT.SalesOrderHeader

--Task 3: 
-- 3.1 
/* Retrieve customer contact names with middle names if known 
You have been asked to write a query that returns a list of customer names. 
The list must consist of a single column in the format first last (for example Keith Harris) 
if the middle name is unknown, 
or first middle last (for example Jane M. Gates) if a middle name is known.  */

SELECT * FROM SalesLT.Customer

SELECT 
    FirstName
    , MiddleName
    , LastName
    , CONCAT(FirstName,' ', MiddleName, ' ', LastName) AS full_name
    , CONCAT_WS(' ', FirstName, MiddleName, LastName) AS full_name_2
FROM SalesLT.Customer 

-- 3.2 
/* Retrieve primary contact details 
Customers may provide Adventure Works with an email address, a phone number, or both. 
If an email address is available, then it should be used as the primary contact method; 
if not, then the phone number should be used. You must write a query that returns a 
list of customer IDs in one column, 
and a second column named PrimaryContact that contains the email address if known, 
and otherwise the phone number. */


SELECT 
    CASE WHEN EmailAddress IS NULL THEN Phone 
    ELSE EmailAddress 
    END pri_contact 
    , COALESCE(EmailAddress, Phone) AS pri_contact_1
    , IIF(EmailAddress IS NULL, Phone, EmailAddress) AS pri_contact_2
FROM SalesLT.Customer

-- other ways
SELECT TOP 10 
    CustomerID 
    , EmailAddress
    , Phone            
    , ISNULL(EmailAddress, Phone) AS PrimaryContact_1
    ,(CASE  
        WHEN EmailAddress IS NOT NULL THEN EmailAddress  
        ELSE Phone 
    END) AS PrimaryContact_2
    , COALESCE(EmailAddress, Phone) AS PrimaryContact_3
FROM SalesLT.Customer 

-- TOP: Limit result

SELECT TOP 10 * FROM SalesLT.Customer  

--3.3 
/* As you continue to work with the Adventure Works customer, product and sales data, 
you must create queries for reports that have been requested by the sales team.
Retrieve a list of customers with no address
o	A sales employee has noticed that Adventure Works does not have address information for all customers. 
You must write a query that returns a list of customer IDs, company names, 
contact names (first name and last name), and phone numbers for customers with no address stored 
in the database. */

SELECT * FROM SalesLT.Customer --> 847 rows --> Cty có tổng 847 khách hàng 
SELECT * FROM SalesLT.CustomerAddress --> 417 rows --> 407 customer có address --> (may be) 430 customer không có address 

Select DISTINCT CustomerID 
from SalesLT.CustomerAddress --> 407 khach hang co Address

--- Your code here
select CustomerID
    , CompanyName
    , FirstName + LastName as Contact_Name
    , Phone
from SalesLT.Customer
where CustomerID NOT IN (Select DISTINCT CustomerID 
                        from SalesLT.CustomerAddress) -- 407 rows -- 407 khách hàng có địa chỉ 
-- 440 rows --> 440 khách hàng không có Address

Select DISTINCT CustomerID 
from SalesLT.CustomerAddress