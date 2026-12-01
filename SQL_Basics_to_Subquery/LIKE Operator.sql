/* Exercise 1:
Retrieve products whose names contain the word 'Road'.*/ 

SELECT Name
FROM SalesLT.Product 
WHERE [Name] LIKE '%Road%'

/* Exercise 2:
Retrieve products whose name starts with the word 'Road' and the 6th character in the product name is not the number 1.*/

SELECT Name
FROM SalesLT.Product 
WHERE [Name] LIKE 'Road_[^1]%'

/* 
Exercise 3:
Retrieve products whose names start with "Road" and the 6th character is not a number.*/

SELECT Name
FROM SalesLT.Product 
WHERE [Name] LIKE 'Road_[^0-9]%'
