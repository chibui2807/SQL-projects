/* Exercise 1:
Retrieve product information from the SalesLT.Product table. The query should:
- Select the columns ProductID, ProductNumber, and Color.
- Filter the results to include only products where the Color is either 'Black' or 'Red'.*/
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


/* Exercise 2:
Retrieve product information from the SalesLT.Product table. The query should:
- Select the columns ProductID, ProductNumber, ListPrice, and Color.
- Filter the results to include only products where the Color is 'Black' and the ListPrice is between 100 and 1000 (inclusive).*/

SELECT ProductID
, ProductNumber
, ListPrice
, Color
FROM SalesLT.Product 
WHERE Color = 'Black' AND ListPrice BETWEEN 100 AND 1000
