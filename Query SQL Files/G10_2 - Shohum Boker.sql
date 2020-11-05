--Name: Shohum Boker
--Email: shohum.boker89@qmail.cuny.edu
--Query 1 -Simple 1- find all names and emails of those who did not receive an email promo
USE AdventureWorks2017

SELECT P.FirstName
	,P.LastName
	,E.EmailAddress
FROM Person.Person AS P
JOIN Person.EmailAddress AS E ON P.BusinessEntityID = E.BusinessEntityID
WHERE P.EmailPromotion = 0
--Query 2 -Medium 1- returns subcategories with the amount of distinct colors they have 
USE AdventureWorksDW2017

SELECT s.EnglishProductSubcategoryName
	,count(DISTINCT P.Color) AS ColorCount
FROM dbo.DimProduct AS P
JOIN dbo.DimProductSubcategory AS S ON S.ProductSubcategoryAlternateKey = P.ProductSubcategoryKey
GROUP BY s.EnglishProductSubcategoryName

--Query 3 -Simple 2 -Product 9 is defective  find all orders with product 9 and return their addresses for shipping of the fixed product 9
USE Northwinds2020TSQLV6

SELECT O.OrderId
	,O.ShipToAddress
FROM sales.[order] AS O
JOIN sales.OrderDetail AS D ON O.OrderId = D.OrderId
WHERE D.ProductId = 9

--Query 4 -Medium 2 -Count the amount of orders with each product
USE Northwinds2020TSQLV6

SELECT D.productId
	,count(O.OrderId) AS orderCountOfProduct
FROM sales.[order] AS O
JOIN sales.OrderDetail AS D ON O.OrderId = D.OrderId
GROUP BY D.productId
ORDER BY D.ProductId

--Query 5 -Simple 3 -Return the orders and the customers who bought more than five products
USE Northwinds2020TSQLV6

SELECT O.OrderId
	,O.CustomerId
	,D.Quantity
FROM sales.[order] AS O
JOIN sales.OrderDetail AS D ON O.OrderId = D.OrderId
WHERE D.Quantity >= 5

--Query 6 -Simple 4 - Returns all orders in 2016 with a Value of more than 1000
USE Northwinds2020TSQLV6

SELECT O.OrderId
	,D.ProductId
	,UnitPrice * Quantity AS ValueOfOrder
FROM sales.[Order] AS O
JOIN sales.OrderDetail AS D ON O.OrderId = D.OrderId
WHERE O.OrderDate >= '20160101'
	AND 1000 < UnitPrice * Quantity

--Query 7 -Simple 5 - Returns all orders in 2016 with a Value of less than 1000
USE Northwinds2020TSQLV6

SELECT O.OrderId
	,D.ProductId
	,UnitPrice * Quantity AS ValueOfOrder
FROM sales.[Order] AS O
JOIN sales.OrderDetail AS D ON O.OrderId = D.OrderId
WHERE O.OrderDate >= '20160101'
	AND 1000 > UnitPrice * Quantity

--Query 8 -Medium 3 - Returns the value of product 12 in sales per year 
USE Northwinds2020TSQLV6

SELECT year(O.OrderDate) AS OrderYear
	,(
		SELECT sum(D1.UnitPrice * D1.quantity)
		FROM Sales.OrderDetail AS D1
		JOIN sales.[Order] AS O1 ON O1.OrderId = D1.OrderId
		WHERE year(O1.OrderDate) = year(o.OrderDate)
			AND ProductId = 12
		) AS ValuebyYear
FROM sales.[Order] AS O
JOIN sales.OrderDetail AS D ON O.OrderId = D.OrderId
GROUP BY year(O.OrderDate)

--Query 9 -Medium 4 - Returns orders per monthof prduct 13
USE Northwinds2020TSQLV6

SELECT MONTH(o.OrderDate) AS MonthofOrder
	,count(O.OrderId) AS NumOrders
FROM sales.[Order] AS O
JOIN sales.OrderDetail AS D ON O.OrderId = D.OrderId
where ProductId = 13
GROUP BY month(O.OrderDate)
ORDER BY MonthofOrder

--Query 10 -Medium 5 - Get high performing employees who dealt with high volume of orders and a high number of distinct customers in 2015
USE Northwinds2020TSQLV6

SELECT E.EmployeeId
	,count(O.OrderId) AS NumOrders
	,Count(DISTINCT C.CustomerId) AS NumofOrginalCustomers
FROM HumanResources.Employee AS E
JOIN Sales.[Order] AS O ON E.EmployeeId = O.EmployeeId
JOIN sales.Customer AS C ON O.CustomerId = C.CustomerId
WHERE O.OrderDate >= '20150101'
	AND O.OrderDate < '20160101'
GROUP BY E.EmployeeId
HAVING count(O.OrderId) >= 40
	AND Count(DISTINCT C.CustomerId) >= 40

--Query 11 -Medium 6 - Returns the running value of product 14 in sales per year 
USE Northwinds2020TSQLV6

SELECT year(O.OrderDate) AS OrderYear
	,(
		SELECT sum(D1.UnitPrice * D1.quantity)
		FROM Sales.OrderDetail AS D1
		JOIN sales.[Order] AS O1 ON O1.OrderId = D1.OrderId
		WHERE year(O1.OrderDate) <= year(o.OrderDate)
			AND productID = 14
		) AS RunningValuebyYear
FROM sales.[Order] AS O
JOIN sales.OrderDetail AS D ON O.OrderId = D.OrderId
GROUP BY year(O.OrderDate)

--Query 12 -Medium 7 - Finds the amount of orders carried out by each shipper 
USE Northwinds2020TSQLV6

SELECT S.ShipperId
	,COUNT(O.orderId) AS NumOfOrder
FROM sales.[order] AS O
JOIN sales.Shipper AS S ON S.ShipperId = O.ShipperId
GROUP BY S.ShipperId

--Query 13 -Medium 8 - Returns all Customers who had an orders handled by every employee at least one once
USE Northwinds2020TSQLV6

SELECT O.CustomerId
FROM HumanResources.Employee AS E
JOIN Sales.[Order] AS O ON E.EmployeeId = O.EmployeeId
JOIN sales.Customer AS C ON O.CustomerId = C.CustomerId
GROUP BY O.CustomerId
HAVING count(DISTINCT O.EmployeeId) = (
		SELECT count(EmployeeId)
		FROM HumanResources.Employee
		)

--Query 14 -Complex 1 - Uses a function that takes each shipper by year to see if that met quota that year without the best-selling product 
--by using a function that takes the amount of orders and a quota  then outputs if the quota was met
USE Northwinds2020TSQLV6

DROP FUNCTION

IF EXISTS sales.QutoaMet;
GO
	CREATE FUNCTION sales.QutoaMet (
		@W INT
		,@Q INT
		)
	RETURNS VARCHAR(3)
	AS
	BEGIN
		DECLARE @R VARCHAR(3)

		SELECT @R = CASE 
				WHEN @W >= @Q
					THEN 'YES'
				ELSE 'NO'
				END

		RETURN @R
	END;
GO

SELECT S.ShipperId
	,Year(o.OrderDate) AS OrderYear
	,sales.QutoaMet(COUNT(O.orderId), 200) AS QutoaMet
FROM Sales.OrderDetail AS D
JOIN Sales.[Order] AS O ON D.OrderId = O.OrderId
JOIN sales.Shipper AS S ON O.ShipperId = S.ShipperId
WHERE ProductId <> (
		SELECT max(ProductId)
		FROM sales.OrderDetail
		)
GROUP BY S.ShipperId
	,Year(o.OrderDate)

DROP FUNCTION

IF EXISTS sales.QutoaMet;
GO
--Query 15 -Complex 2 - Uses a function that takes a date and returns the quarter
--Gets the counts all sales from the best-selling product, but discuss the second quarter
USE Northwinds2020TSQLV6

DROP FUNCTION

IF EXISTS sales.getQuarter;
GO
	CREATE FUNCTION sales.getQuarter (@Y DATE)
	RETURNS INT
	AS
	BEGIN
		DECLARE @R INT

		SELECT @R = CASE 
				WHEN month(@Y) BETWEEN 1
						AND 3
					THEN 1
				WHEN month(@Y) BETWEEN 4
						AND 6
					THEN 2
				WHEN month(@Y) BETWEEN 7
						AND 9
					THEN 3
				WHEN month(@Y) BETWEEN 10
						AND 12
					THEN 4
				ELSE NULL
				END

		RETURN @R
	END;
GO

SELECT S.ShipperId
	,Year(o.OrderDate) AS OrderYear
	,count(D.orderID) AS orderCount
FROM Sales.OrderDetail AS D
JOIN Sales.[Order] AS O ON D.OrderId = O.OrderId
JOIN sales.Shipper AS S ON O.ShipperId = S.ShipperId
WHERE sales.getQuarter(o.OrderDate) <> 2
	AND ProductId = (
		SELECT max(ProductId)
		FROM sales.OrderDetail
		)
GROUP BY S.ShipperId
	,YEAR(o.orderdate)

DROP FUNCTION

IF EXISTS sales.getQuarter;
GO
--Query 16 -Complex 3 - Takes a productId and returns a brand, the qury is finding out how many sales the shippers sent out for CJ Nickle
USE Northwinds2020TSQLV6

DROP FUNCTION

IF EXISTS sales.brand;
GO
	CREATE FUNCTION sales.brand (@Y INT)
	RETURNS VARCHAR(50)
	AS
	BEGIN
		DECLARE @R VARCHAR(50)

		SELECT @R = CASE 
				WHEN @Y BETWEEN 1
						AND 25
					THEN 'Tay Queens'
				WHEN @Y BETWEEN 26
						AND 34
					THEN 'CS R US'
				WHEN @Y BETWEEN 35
						AND 54
					THEN 'Killer Bugs'
				WHEN @Y BETWEEN 55
						AND 66
					THEN 'CJ Nickle'
				WHEN @Y BETWEEN 66
						AND 77
					THEN 'New Maroon'
				ELSE 'Unknown'
				END

		RETURN @R
	END;
GO

SELECT S.ShipperId
	,count(O.orderID) AS orderCount
FROM Sales.OrderDetail AS D
JOIN Sales.[Order] AS O ON D.OrderId = O.OrderId
JOIN sales.Shipper AS S ON O.ShipperId = S.ShipperId
WHERE sales.brand(d.productid) = 'CJ Nickle'
GROUP BY S.ShipperId

DROP FUNCTION

IF EXISTS sales.brand;
GO
--Query 17 -Complex 4- gets customerType by the id and gets the number of orders each employee handled orders that belonged to the VIPS
USE Northwinds2020TSQLV6

DROP FUNCTION

IF EXISTS sales.customerType;
GO
	CREATE FUNCTION sales.customerType (@Y INT)
	RETURNS VARCHAR(50)
	AS
	BEGIN
		DECLARE @R VARCHAR(50)

		SELECT @R = CASE 
				WHEN @Y BETWEEN 1
						AND 21
					THEN 'Regular'
				WHEN @Y BETWEEN 22
						AND 34
					THEN 'Not so activte'
				WHEN @Y BETWEEN 35
						AND 54
					THEN 'Holiday Spenders'
				WHEN @Y BETWEEN 55
						AND 66
					THEN 'VIPS'
				WHEN @Y BETWEEN 66
						AND 77
					THEN 'Bluck Buyer'
				WHEN @Y BETWEEN 78
						AND 91
					THEN 'New Customers'
				ELSE 'Unknown'
				END

		RETURN @R
	END;
GO

SELECT E.EmployeeId
	,Count(orderID) AS NumbofOrders
FROM HumanResources.Employee AS E
JOIN Sales.[Order] AS O ON E.EmployeeId = O.EmployeeId
JOIN sales.Customer AS C ON O.CustomerId = C.CustomerId
WHERE sales.customerType(C.CustomerId) = 'VIPS'
GROUP BY E.EmployeeId

DROP FUNCTION

IF EXISTS sales.customerType;
GO
--Query 18 -Complex 5 - function gets last date for a shipper which is used to then find if the shipper handled an order on the most recent date 
--then we count the orders that have a value of 100 and get the total value of those shippers 
USE Northwinds2020TSQLV6

DROP FUNCTION

IF EXISTS sales.getShippersLastDate;
GO
	CREATE FUNCTION sales.getShippersLastDate (@w INT)
	RETURNS DATE

BEGIN
	DECLARE @R DATE

	SELECT @R = max(OrderDate)
	FROM sales.[Order]
	WHERE ShipperId = @w

	RETURN @R
END;
GO

SELECT S.ShipperId
	,count(o.orderID) AS orderCount
	,sum(d.UnitPrice * d.Quantity) AS TotalVal
FROM Sales.OrderDetail AS D
JOIN Sales.[Order] AS O ON D.OrderId = O.OrderId
JOIN sales.Shipper AS S ON O.ShipperId = S.ShipperId
WHERE d.UnitPrice * d.Quantity >= 100
GROUP BY S.ShipperId
HAVING max(o.OrderDate) = sales.getShippersLastDate(s.ShipperId)

DROP FUNCTION

IF EXISTS sales.getShippersLastDate;
GO
--Query 19 -Complex 6- function determines if customer matches with an employee by taking the first digit of the customer, 
-- matching with the empolyeeID and all customer with 0 as the last digit matches with any employee 
--and we count the amount of orders that handled by employees that where for the customers they matched with
USE Northwinds2020TSQLV6

DROP FUNCTION

IF EXISTS sales.MatchMaker;
GO
	CREATE FUNCTION sales.MatchMaker (@C INT)
	RETURNS VARCHAR(15)

BEGIN
	DECLARE @R VARCHAR(15)

	SELECT @R = CASE 
			WHEN EmployeeId = @C % 10
				OR @C % 10 = 0
				THEN 'Match'
			ELSE 'Not a Match'
			END
	FROM HumanResources.Employee

	RETURN @R
END;
GO

SELECT E.EmployeeId
	,Count(orderID) AS NumbofOrders
FROM HumanResources.Employee AS E
JOIN Sales.[Order] AS O ON E.EmployeeId = O.EmployeeId
JOIN sales.Customer AS C ON O.CustomerId = C.CustomerId
WHERE sales.MatchMaker(C.CustomerId) = 'Match'
GROUP BY E.EmployeeId

DROP FUNCTION

IF EXISTS sales.MatchMaker;
GO
--Query 20 -Complex 7- function determines if Shipper matches with an employee, by seeing if the employee's ID when divided by 3
--has a reminder that matches the shipper id minus 1 
--then we count we count the amount of orders that handled by Shippers that where also handled by the employee they matched with
USE Northwinds2020TSQLV6

DROP FUNCTION

IF EXISTS sales.ShipperMatch;
GO
	CREATE FUNCTION sales.ShipperMatch (@E INT)
	RETURNS VARCHAR(15)

BEGIN
	DECLARE @R VARCHAR(15)

	SELECT @R = CASE 
			WHEN @E % 3 = ShipperId - 1
				THEN 'Match'
			ELSE 'Not a Match'
			END
	FROM Sales.Shipper

	RETURN @R
END;
GO

SELECT S.ShipperId
	,Count(orderID) AS NumbofOrders
FROM HumanResources.Employee AS E
JOIN Sales.[Order] AS O ON E.EmployeeId = O.EmployeeId
JOIN sales.Shipper AS S ON S.ShipperId = o.ShipperId
WHERE sales.ShipperMatch(E.EmployeeId) = 'Match'
GROUP BY S.ShipperId

DROP FUNCTION

IF EXISTS sales.ShipperMatch;
GO