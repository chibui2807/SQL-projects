/* Exercise 1:
Retrieve customer information from the SalesLT.Customer table.  The query should:
- Display the CustomerID, Title, MiddleName, and LastName columns.
- Sort the results by LastName in ascending order.
- For customers with the same LastName, sort them further by CustomerID in descending order.*/ 

SELECT CustomerID 
    , Title
    , MiddleName
    , LastName
FROM SalesLT.Customer
ORDER BY LastName ASC , CustomerID DESC 


/* Exercise 2: 
Retrieve products from the SalesLT.Product table where the Color is Black or Red.*/
/* Solution 1*/

SELECT ProductID
, ProductNumber
, Color
FROM SalesLT.Product 
WHERE Color = 'Black' OR COLOR = 'Red' 

/* Solution 2*/

SELECT ProductID
, ProductNumber
, Color
FROM SalesLT.Product 
WHERE Color IN ('Black', 'Red')


/* Exercise 3: 
Retrieve all products that have a color of Black and a list price between 100 and 1000.*/

SELECT ProductID
, ProductNumber
, ListPrice
, Color
FROM SalesLT.Product 
WHERE Color = 'Black' AND ListPrice BETWEEN 100 AND 1000
