--Name: Richie Budijono
--20 Queries are ordered from 5 Simple, to 8 Medium, then 7 Complex

--SIMPLE CATEGORY
--Preposition 1: Shows all product and their supplier
USE Northwinds2020TSQLV6;
GO
SELECT P.ProductId, P.ProductName, S.SupplierContactName, S.SupplierCompanyName
FROM Production.Product AS P
	INNER JOIN Production.Supplier AS S
		ON S.SupplierId = P.SupplierId
for json path
GO

--Preposition 2 (WORST): Shows customers and orders made in 2015
USE Northwinds2020TSQLV6;
GO
SELECT C.CustomerId, O.OrderId, O.OrderDate
FROM Sales.Customer AS C
	LEFT OUTER JOIN Sales.[Order] AS O
		ON O.CustomerId = C.CustomerId
WHERE O.OrderDate BETWEEN '20150101' AND '20151231'
GO

--Preposition 2 IMPROVEMENT
USE Northwinds2020TSQLV6;
GO
SELECT C.CustomerId, O.OrderId, O.OrderDate, C.CustomerContactName, C.CustomerAddress
FROM Sales.Customer AS C
	LEFT OUTER JOIN Sales.[Order] AS O
		ON O.CustomerId = C.CustomerId
WHERE O.OrderDate BETWEEN '20150101' AND '20151231'
for json path
GO

--Preposition 3: Shows all order and the corresponding shipper
USE Northwinds2020TSQLV6;
GO
SELECT O.OrderId, O.OrderDate, O.RequiredDate, SHIP.ShipperId, SHIP.ShipperCompanyName
FROM Sales.[Order] AS O
	LEFT OUTER JOIN Sales.Shipper AS SHIP
		ON SHIP.ShipperId = O.ShipperId
--for json path
GO

--Preposition 4: (BEST) Shows all employee with more than 1 departments/occupations
USE AdventureWorks2017;
GO
WITH Employee AS (
	SELECT E.BusinessEntityID, COUNT(ED.DepartmentID) AS NumOfDepartment
	FROM HumanResources.Employee AS E
		LEFT OUTER JOIN HumanResources.EmployeeDepartmentHistory AS ED
			ON ED.BusinessEntityID = E.BusinessEntityID
	Group By E.BusinessEntityID
)
SELECT *
FROM Employee AS E
WHERE E.NumOfDepartment > 1
for json path
GO

--Preposition 5: Shows Employee, their department, and the department name
USE AdventureWorks2017;
GO
SELECT E.BusinessEntityID, ED.DepartmentID, D.[Name] AS DepartmentName
FROM HumanResources.Employee AS E
	LEFT OUTER JOIN HumanResources.EmployeeDepartmentHistory AS ED
		ON ED.BusinessEntityID = E.BusinessEntityID
	LEFT OUTER JOIN HumanResources.Department AS D
		ON D.DepartmentID = ED.DepartmentID
GO

--MEDIUM CATEGORY
--Preposition 6: Shows all customers who are in Brazil and their total orders
USE Northwinds2020TSQLV6;
GO
SELECT C.CustomerId, COUNT(DISTINCT O.OrderId) AS NumOrders
FROM Sales.Customer AS C
	INNER JOIN Sales.[Order] AS O
		ON O.CustomerId = C.CustomerId
	INNER JOIN Sales.OrderDetail AS OD
		ON OD.OrderId = O.OrderId
WHERE C.CustomerCountry = N'Brazil'
GROUP BY C.CustomerId
for json path
GO

--Preposition 7: Shows all employee, their first handled order, and their date.
USE Northwinds2020TSQLV6;
GO
SELECT E.EmployeeId, O1.OrderId, O1.OrderDate
FROM HumanResources.Employee AS E
	INNER JOIN Sales.[Order] AS O1
		ON O1.EmployeeId = E.EmployeeId
WHERE OrderDate = (SELECT MIN(OrderDate)
					FROM Sales.[Order] AS O2
					WHERE O2.EmployeeId = O1.EmployeeId)
ORDER BY EmployeeId
for json path
GO

--Preposition 8 (BEST): Shows all Country, Total Orders, and money made in the country
USE Northwinds2020TSQLV6;
GO
SELECT O.ShipToCountry AS Country, Count(O.OrderId) AS TotalOrders, Sum(OD.UnitPrice) AS TotalPrice
FROM Sales.[Order] AS O
	LEFT OUTER JOIN Sales.OrderDetail AS OD
		ON OD.OrderId = O.OrderId
GROUP BY O.ShipToCountry
--for json path
GO

--Preposition 9: Shows all employee, their total handled orders, and money made
USE Northwinds2020TSQLV6;
GO
SELECT E.EmployeeId, COUNT(O.OrderId) AS HandledOrders, SUM(OD.UnitPrice) AS MoneyMade
FROM HumanResources.Employee AS E
	LEFT OUTER JOIN Sales.[Order] AS O
		ON O.EmployeeId = E.EmployeeId
	LEFT OUTER JOIN Sales.OrderDetail AS OD
		ON OD.OrderId = O.OrderId
GROUP BY E.EmployeeId
ORDER BY E.EmployeeId
--for json path
GO

--Preposition 10: Showing all customers who have made an order at least once.
USE AdventureWorks2017;
GO
WITH TotalOrder AS (
	SELECT CustomerID, COUNT(SalesOrderID) AS NumOfOrder
	FROM Sales.SalesOrderHeader
	GROUP BY CustomerID
)
SELECT C.CustomerID, O.NumOfOrder
FROM Sales.Customer AS C
	LEFT OUTER JOIN TotalOrder AS O
		ON O.CustomerID = C.CustomerID
WHERE O.NumOfOrder != 0
--for json path
GO

--Preposition 11 (WORST): Shows how many customer with no order
USE AdventureWorks2017;
GO
SELECT Count(C.CustomerID) AS TotalCustWithNoOrder
FROM Sales.Customer AS C
	LEFT OUTER JOIN Sales.SalesOrderHeader AS O
		ON O.CustomerID = C.CustomerID
WHERE O.SalesOrderID IS NULL
--for json path
GO

--Preposition 11 IMPROVEMENT
USE AdventureWorks2017;
GO
SELECT C.CustomerID, P.FirstName, P.MiddleName, P.LastName, E.EmailAddress
FROM Sales.Customer AS C
	LEFT OUTER JOIN Sales.SalesOrderHeader AS O
		ON O.CustomerID = C.CustomerID
	LEFT OUTER JOIN Person.Person AS P
		ON P.BusinessEntityID = C.CustomerID
	LEFT OUTER JOIN Person.EmailAddress AS E
		ON E.BusinessEntityID = C.CustomerID
WHERE O.SalesOrderID IS NULL
ORDER BY C.CustomerID
--for json path
GO

--Preposition 12: Shows all vendor, total purchase order, and the total Quantity of the products
USE AdventureWorks2017;
GO
SELECT V.BusinessEntityID, REPLACE(V.[Name], '&', 'and') AS [Name], COUNT(VO.PurchaseOrderID) AS TotalPurchase, COALESCE(SUM(VOD.OrderQty), 0) AS TotalQuantity
FROM Purchasing.Vendor AS V
	LEFT OUTER JOIN Purchasing.PurchaseOrderHeader AS VO
		ON VO.VendorID = V.BusinessEntityID
	LEFT OUTER JOIN Purchasing.PurchaseOrderDetail AS VOD
		ON VOD.PurchaseOrderID = VO.PurchaseOrderID
GROUP BY V.BusinessEntityID, V.[Name]
for json path, include_null_values
GO

--Preposition 13: Shows inventory location and their total product
USE AdventureWorks2017;
GO
SELECT L.LocationID, L.[Name], COUNT(I.ProductID) AS TotalProduct
FROM Production.[Location] AS L
	LEFT OUTER JOIN Production.ProductInventory AS I
		ON I.LocationID = L.LocationID
GROUP BY L.LocationID, L.[Name]
for json path
GO

--COMPLEX CATEGORY
--Preposition 14: Return most sold product in given country
USE Northwinds2020TSQLV6;
GO
DROP FUNCTION IF EXISTS dbo.udfnMostSoldProduct
GO
CREATE FUNCTION dbo.udfnMostSoldProduct(@Country VARCHAR(20))
RETURNS INT
AS
BEGIN
	DECLARE @ProdId INT
	SELECT TOP 1 @ProdId = COUNT(OD.ProductId)
	FROM Sales.[Order] AS O
		LEFT OUTER JOIN Sales.OrderDetail AS OD
			ON OD.OrderId = O.OrderId
		LEFT OUTER JOIN Production.Product AS P
			ON P.ProductId = OD.ProductId
	GROUP BY O.ShipToCountry, P.ProductId
	ORDER BY COUNT(OD.ProductId) DESC
	RETURN @ProdId
END
GO
SELECT dbo.udfnMostSoldProduct(N'USA') AS ProductID
GO

--Preposition 15: Return the most expensive product by given supplier
USE Northwinds2020TSQLV6;
GO
DROP FUNCTION IF EXISTS dbo.udfnMostExpensiveProduct
GO
CREATE FUNCTION dbo.udfnMostExpensiveProduct(@SupId int)
RETURNS INT
AS
BEGIN
	DECLARE @HighestPrice int
	SELECT TOP 1 @HighestPrice = P.UnitPrice
	FROM Production.Supplier AS S
		LEFT OUTER JOIN Production.Product AS P
			ON P.SupplierId = S.SupplierId
	WHERE S.SupplierId = @SupId
	ORDER BY UnitPrice DESC;
RETURN @HighestPrice
END
GO
SELECT S.SupplierId, dbo.udfnMostExpensiveProduct(S.SupplierId) AS MostExpensiveProdID
FROM Production.Supplier AS S
for json path
go

--Preposition 16: Return highest purchase price made by customers
USE AdventureWorks2017;
GO
DROP FUNCTION IF EXISTS dbo.udfnGetHighestPurchase;
GO
CREATE FUNCTION dbo.udfnGetHighestPurchase(@CustID INT)
	 RETURNS INT
AS
BEGIN
	DECLARE @HighestPrice INT;
	SELECT TOP 1 @HighestPrice = OD.UnitPrice
	FROM Sales.Customer AS C
		INNER JOIN Sales.SalesOrderHeader AS O
			ON O.CustomerID = C.CustomerID
		INNER JOIN Sales.SalesOrderDetail AS OD
			ON OD.SalesOrderID = O.SalesOrderID
	WHERE C.CustomerID = @CustID
	ORDER BY OD.UnitPrice DESC;
	RETURN @HighestPrice
END
GO
SELECT C.CustomerID, dbo.udfnGetHighestPurchase(C.CustomerID) AS HighestPurchase
FROM Sales.Customer AS C
ORDER BY C.CustomerID DESC
for json path
GO

--Preposition 17: Returns Customer's Address based on the shipping address
USE AdventureWorks2017;
GO
DROP FUNCTION IF EXISTS dbo.udfnGetAddress 
GO
CREATE FUNCTION dbo.udfnGetAddress (@CustID INT)
	 RETURNS VARCHAR(50)
AS
BEGIN
	DECLARE @Address VARCHAR(50);
	SELECT @Address = A.AddressLine1
	FROM Sales.Customer AS C
		INNER JOIN Sales.SalesOrderHeader AS O
			ON O.CustomerID = C.CustomerID
		INNER JOIN Person.[Address] AS A
			ON A.AddressID = O.ShipToAddressID
	WHERE C.CustomerID = @CustID
	RETURN @Address
END
GO
SELECT C.CustomerID, dbo.udfnGetAddress(C.CustomerID) AS [Address]
FROM Sales.Customer AS C
ORDER BY C.CustomerID DESC
--for json path
GO

--Preposition 18 (WORST): RETURN UNIT PRICE BASED ON ORDER ID
USE AdventureWorks2017
GO
DROP FUNCTION IF EXISTS dbo.udfnGetPrice
GO
CREATE FUNCTION dbo.udfnGetPrice(@id int)
RETURNS INT
AS
BEGIN
	DECLARE @Price INT;
	SELECT @Price = OD.UnitPrice
	FROM Sales.SalesOrderHeader AS O
		INNER JOIN Sales.SalesOrderDetail AS OD
			ON OD.SalesOrderID = O.SalesOrderID
	WHERE O.SalesOrderID = @id
	RETURN @Price ;
END
GO
SELECT O.SalesOrderID, dbo.udfnGetPrice(O.SalesOrderID) AS UnitPrice
FROM Sales.SalesOrderHeader AS O
ORDER BY O.SalesOrderID ASC
--for json path
GO

--Preposition 18 IMPROVEMENT
USE AdventureWorks2017
GO
DROP FUNCTION IF EXISTS dbo.udfnGetPriceImprov
GO
CREATE FUNCTION dbo.udfnGetPriceImprov(@id int)
RETURNS INT
AS
BEGIN
	DECLARE @Price INT;
	SELECT @Price = SUM(OD.UnitPrice * OrderQty)
	FROM Sales.SalesOrderHeader AS O
		INNER JOIN Sales.SalesOrderDetail AS OD
			ON OD.SalesOrderID = O.SalesOrderID
	WHERE O.SalesOrderID = @id
	GROUP BY O.SalesOrderID
	RETURN @Price ;
END
GO
SELECT C.CustomerID, O.SalesOrderID, dbo.udfnGetPriceImprov(O.SalesOrderID) AS UnitPrice, A.AddressLine1, O.DueDate
FROM Sales.Customer AS C
	INNER JOIN Sales.SalesOrderHeader AS O
		ON O.CustomerID = C.CustomerID
	INNER JOIN Person.[Address] AS A
		ON A.AddressID = O.BillToAddressID
ORDER BY O.SalesOrderID ASC
for json path
GO

--Preposition 19: Return average spending for each customer
USE AdventureWorks2017;
GO
DROP FUNCTION IF EXISTS dbo.udfnAverageSpending
GO
CREATE FUNCTION dbo.udfnAverageSpending(@CustID int)
RETURNS INT
AS
BEGIN
	DECLARE @Avg INT;
	SELECT @Avg = SUM(OD.UnitPrice) / COUNT(O.SalesOrderID)
	FROM Sales.SalesOrderHeader AS O
		INNER JOIN Sales.SalesOrderDetail AS OD
			ON OD.SalesOrderID = O.SalesOrderID
	WHERE O.CustomerID = @CustID
	GROUP BY O.CustomerID
	RETURN @Avg
END
GO
SELECT C.CustomerID, dbo.udfnAverageSpending(C.CustomerID) AS Average
FROM Sales.Customer AS C
WHERE dbo.udfnAverageSpending(C.CustomerID) IS NOT NULL
for json path
GO

--Preposition 20 (BEST): Return work shift time for given employee
USE AdventureWorks2017;
GO
DROP FUNCTION IF EXISTS dbo.udfnGetWorkShiftTime
GO
CREATE FUNCTION dbo.udfnGetWorkShiftTime(@id int)
RETURNS VARCHAR(50)
AS
BEGIN
	DECLARE @Shift VARCHAR(50)
	SELECT @Shift = 'From ' + CONVERT(VARCHAR(50),DATEPART(HOUR, S.StartTime)) + ' to ' + CONVERT(VARCHAR(50),DATEPART(HOUR, S.EndTime))
	FROM HumanResources.Employee AS E
		LEFT OUTER JOIN HumanResources.EmployeeDepartmentHistory AS DH
			ON DH.BusinessEntityID = E.BusinessEntityID
		LEFT OUTER JOIN HumanResources.[Shift] AS S
			ON S.ShiftID = DH.ShiftID
	WHERE E.BusinessEntityID = @id
RETURN @Shift
END
GO

SELECT E.BusinessEntityID, E.JobTitle, dbo.udfnGetWorkShiftTime(E.BusinessEntityID) AS WorkTime
FROM HumanResources.Employee AS E
for json path
GO