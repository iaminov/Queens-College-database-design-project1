--SIMPLE QUERIES
--#1
---Returns all orders placed in 2015
USE AdventureWorks2017

SELECT SalesOrderID
	,OrderDate
	,CustomerID
FROM Sales.SalesOrderHeader
WHERE OrderDate >= ('20160101')
ORDER BY SalesOrderID
FOR JSON PATH, ROOT('Orders'), INCLUDE_NULL_VALUES
--#2
---returns all emplyees whose first name starts with the letter D
USE AdventureWorksDW2017

SELECT EmployeeKey
	,LastName
	,FirstName
FROM dbo.DimEmployee
WHERE FirstName LIKE N'D%'
FOR JSON PATH, ROOT('Employee'), INCLUDE_NULL_VALUES

--#3
--Returns all the customer Id and the Customer Names who placed orders
USE Northwinds2020TSQLV6

SELECT C1.CustomerId
	,C1.CustomerCompanyName
	,O.OrderId
FROM Sales.Customer AS C1
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C1.CustomerId
FOR JSON PATH, ROOT('Customer'), INCLUDE_NULL_VALUES
--#4
--Returns the details of all the orders places 
USE Northwinds2020TSQLV6

SELECT O.OrderId
	,O.OrderDate
	,OD.ProductId
FROM Sales.[Order] AS O
LEFT JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
FOR JSON PATH, ROOT('Order DEtails'), INCLUDE_NULL_VALUES


--#5
--returns all customer orders between Jan and Feb of 2015
 USE Northwinds2020TSQLV6

SELECT C.CustomerId
	,C.CustomerCompanyName
	,O.OrderId
	,O.OrderDate
FROM Sales.Customer AS C
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
WHERE O.OrderDate >= '20150101'
	AND O.OrderDate <= '20150301'
FOR JSON PATH, ROOT('JAN-FEB 2015 Orders'), INCLUDE_NULL_VALUES


--MIDDLE Queries 
--#1
--Returns the total number of orders placed by Customer in Brazil
USE Northwinds2020TSQLV6

SELECT C.CustomerId
	,COUNT(DISTINCT O.OrderId) AS NumOrders
FROM Sales.Customer AS C
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
WHERE C.CustomerCountry = N'Brazil'
GROUP BY C.CustomerId
FOR JSON PATH, ROOT('Orders from Brazil'), INCLUDE_NULL_VALUES

USE Northwinds2020TSQLV6
--#2
---returns all orders where the product Id is between 50 and 100
SELECT C.CustomerId
	,O.OrderId
	,OD.ProductID
FROM Sales.Customer AS C
LEFT JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
INNER JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
WHERE OD.ProductId BETWEEN 50
		AND 100
FOR JSON PATH, ROOT('Orders with ProductID (50-100'), INCLUDE_NULL_VALUES

USE Northwinds2020TSQLV6
--#3
--returns the latest order where the customer Id is between 70 and 80
SELECT C.CustomerId
	,O.OrderId
	,MAX(O.OrderDate) AS OrderDate
FROM Sales.Customer AS C
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
WHERE C.CustomerId BETWEEN 70
		AND 80
GROUP BY C.CustomerId
	,O.OrderId
FOR JSON PATH, ROOT('Latest Order Placed By Customers(70-80)'), INCLUDE_NULL_VALUES


USE Northwinds2020TSQLV6
--#4
---returns all the orders where the orderdste is in the year form
SELECT C.CustomerId
	,O.OrderId
	,YEAR(O.OrderDate) AS OrderDate
FROM Sales.Customer AS C
LEFT JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
ORDER BY C.CustomerId
	,O.OrderId
FOR JSON PATH, ROOT('Orders by Year'), INCLUDE_NULL_VALUES

--#5
--returns the total orders placed by a customer with NULL values
USE Northwinds2020TSQLV6

SELECT C.CustomerId
	,O.OrderId
	,SUM(OD.Quantity) AS totalorders
FROM Sales.Customer AS C
LEFT JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
LEFT JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
GROUP BY C.CustomerId
	,O.OrderId
ORDER BY C.CustomerId
FOR JSON PATH, ROOT('TotalOrders'), INCLUDE_NULL_VALUES

--#6
---returns the total orders placed by a customer excluding the Null values
USE Northwinds2020TSQLV6
SELECT C.CustomerId
	,O.OrderId
	,SUM(OD.Quantity) AS totalorders
FROM Sales.Customer AS C
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
INNER JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
GROUP BY C.CustomerId
	,O.OrderId
FOR JSON PATH, ROOT('TotalOrders without NULLs')

--#7
---returns the customers with Ids between 10 and 20 
USE Northwinds2020TSQLV6

SELECT O.CustomerId
	,COUNT(H.EmployeeID) AS totalemployees
FROM Sales.[Order] AS O
LEFT OUTER JOIN HumanResources.Employee AS H ON H.EmployeeId = O.EmployeeId
WHERE O.CustomerId BETWEEN 10
		AND 20
GROUP BY O.CustomerId
FOR JSON PATH, ROOT('Orders (10-20)'), INCLUDE_NULL_VALUES

--#8
---returns the first 5 orders thats in the table
USE Northwinds2020TSQLV6
SELECT TOP (5) O.OrderID
	,C.CustomerID
	,YEAR(O.OrderDate) AS OrderDate
	,O.EmployeeID
FROM Sales.Customer AS C
LEFT JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
GROUP BY O.OrderId
	,C.CustomerId
	,YEAR(O.OrderDate)
	,O.EmployeeId
ORDER BY C.CustomerId
FOR JSON PATH, ROOT('Latest 5 orders'), INCLUDE_NULL_VALUES


--Complex Level 
USE Northwinds2020TSQLV6
--#1
---returns the maximum orderdate

CREATE FUNCTION max_Orderdate (@orderdate DATE)
RETURNS DATE
AS
BEGIN
	DECLARE @date DATE
	DECLARE @maxdate DATE

	SET @maxdate = MAX(@date)

	RETURN @maxdate
END

SELECT C.CustomerId
	,O.OrderId
	,dbo.max_Orderdate(O.OrderDate) AS OrderDate
FROM Sales.Customer AS C
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
GROUP BY O.OrderId
	,C.CustomerId
	,O.OrderDate
FOR JSON PATH, ROOT('Latest date the order was placed'), INCLUDE_NULL_VALUES


USE Northwinds2020TSQLV6
--#2
---returns the total cost of all orders placed by customers on March 12, 2016

CREATE FUNCTION total_cost (
	@price MONEY
	,@quantity INT
	)
RETURNS MONEY
AS
BEGIN
	DECLARE @totalcost MONEY = @price * @quantity

	RETURN @totalcost
END

SELECT C.CustomerID
	,O.OrderID
	,OD.UnitPrice
	,OD.Quantity
	,dbo.total_cost(OD.UnitPrice, OD.Quantity) AS totalcost
FROM Sales.Customer AS C
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
INNER JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
WHERE O.OrderDate = '20160312'
FOR JSON PATH, ROOT('Total cost '), INCLUDE_NULL_VALUES

USE Northwinds2020TSQLV6
--#3
---returns the total cost of all orders placed by a customer after the discount is applied
CREATE FUNCTION calculatediscount (
	@quantity INT
	,@unitprice MONEY
	,@percentdiscount DECIMAL(5, 2)
	)
RETURNS MONEY
AS
BEGIN
	DECLARE @costperquantity MONEY = (@quantity * @unitprice)
	DECLARE @totalcost MONEY = (@costperquantity - (@costperquantity * @percentdiscount))

	RETURN @totalcost
END

SELECT C.CustomerID
	,O.OrderID
	,OD.UnitPrice
	,OD.Quantity
	,dbo.calculatediscount(OD.Quantity, OD.UnitPrice, OD.DiscountPercentage) AS totalcostafterdiscount
FROM Sales.Customer AS C
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
INNER JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
WHERE O.OrderDate <= '20160301'
	AND O.OrderDate < '20160401'
FOR JSON PATH, ROOT('Total cost after discount '), INCLUDE_NULL_VALUES

USE Northwinds2020TSQLV6
--#4
---using the scalar function the query returns the address of the customer
 CREATE FUNCTION customeraddress (
	@CustCity VARCHAR(15)
	,@CustPostalCode VARCHAR(15)
	,@CustCountry VARCHAR(15)
	)
RETURNS VARCHAR(30)
AS
BEGIN
	DECLARE @customeraddress VARCHAR(30) = CONCAT (
			@CustCity
			,' '
			,@CustPostalCode
			,' '
			,@CustCountry
			)

	RETURN @customeraddress
END
SELECT C.CustomerId
	,O.OrderId
	,OD.ProductId
	,dbo.customeraddress(C.CustomerCity, C.CustomerPostalCode, C.CustomerCountry) AS CustomerAddress
FROM Sales.Customer AS C
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
INNER JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
 FOR JSON PATH, ROOT('Customer Address '), INCLUDE_NULL_VALUES


 USE Northwinds2020TSQLV6
 --#5
 ---returns the row number assigned to the orders placed 
CREATE FUNCTION calculaterownum (
	@orderID INT
	,@orderDate DATE
	)
RETURNS INT
AS
BEGIN
	DECLARE @rowNum INT = ROW_NUMBER() OVER (
			ORDER BY @orderID
				,@orderDate
			)

	RETURN @rowNum
END

SELECT OD.ProductId
	,P.ProductName
	,COUNT(dbo.calculaterownum(O.OrderId, O.OrderDate)) AS rownum
FROM Sales.[Order] AS O
INNER JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
INNER JOIN Production.Product AS P ON P.ProductId = OD.ProductId
GROUP BY OD.ProductId
	,P.ProductName
FOR JSON PATH, ROOT('Row Numers'), INCLUDE_NULL_VALUES

--#6
---returns the current age of the employees using the scalar fucntion
USE Northwinds2020TSQLV6

CREATE FUNCTION AgeHired (
	@hiredate DATE
	,@birthdate DATE
	)
RETURNS INT
AS
BEGIN
	DECLARE @currentage INT

	SET @currentage = DATEDIFF(YEAR, @birthdate, @hiredate)

	RETURN @currentage
END

SELECT H.EmployeeId
	,dbo.AgeHired(H.HireDate, H.BirthDate) AS CurrentAge
	,O.OrderId
	,C.CustomerId
FROM HumanResources.Employee AS H
INNER JOIN Sales.[Order] AS O ON O.EmployeeId = H.EmployeeId
INNER JOIN Sales.Customer AS C ON C.CustomerId = O.CustomerId
FOR JSON PATH, ROOT('EMployee Current Age'), INCLUDE_NULL_VALUES

--Imporived (Simple)
USE Northwinds2020TSQLV6

SELECT O.OrderId
	,O.OrderDate
	,OD.ProductId
FROM Sales.[Order] AS O
LEFT JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
WHERE O.OrderDate >= '20160101'
	AND OD.ProductId BETWEEN 20
		AND 40

--Improved(Middle)
USE Northwinds2020TSQLV6
SELECT C.CustomerId
	,O.OrderId
	,YEAR(O.OrderDate) AS OrderDate
FROM Sales.Customer AS C
LEFT JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
WHERE C.CustomerId > 50 AND C.CustomerId <= 60
ORDER BY C.CustomerId
	,O.OrderId


--Improved(Complex)
USE Northwinds2020TSQLV6
--#4
---using the scalar function the query returns the address of the customer
 CREATE FUNCTION customeraddress (
	@CustCity VARCHAR(15)
	,@CustRegion VARCHAR(15)
	,@CustCountry VARCHAR(15)
	)
RETURNS VARCHAR(30)
AS
BEGIN
	DECLARE @customeraddress VARCHAR(30) = CONCAT (
			@CustCity
			,' '
			,@CustRegion
			,' '
			,@CustCountry
			)

	RETURN @customeraddress
END
SELECT C.CustomerId
	,O.OrderId
	,OD.ProductId
	,dbo.customeraddress(C.CustomerCity, C.CustomerRegion, C.CustomerCountry) AS CustomerAddress
FROM Sales.Customer AS C
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
INNER JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
 FOR JSON PATH, ROOT('Customer Address '), INCLUDE_NULL_VALUES