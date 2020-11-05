-- Andrew Li - G10_2
-- 20 queries
/*
	Query 1 - Simple
	Find all orders that were worked on by employee id 2 in the year 2016
*/
USE Northwinds2020TSQLV6;

SELECT O.EmployeeId
	,O.OrderId
	,O.OrderDate
FROM Sales.[Order] AS O
INNER JOIN HumanResources.Employee AS E ON O.EmployeeId = E.EmployeeId
WHERE O.OrderDate >= '20160101'
	AND O.OrderDate < '20170101'
	AND O.EmployeeId = 2
ORDER BY O.OrderId
	,O.OrderDate
--FOR JSON PATH, ROOT ('Query1'), INCLUDE_NULL_VALUES;


/*
	Query 2 - Simple
	Find the total price of each order id in the UK
*/
USE Northwinds2020TSQLV6;

SELECT O.OrderId
	,O.ShipToCountry
	,OD.UnitPrice
	,OD.Quantity
	,OD.UnitPrice * OD.Quantity AS TotalPrice
FROM Sales.[Order] AS O
INNER JOIN Sales.OrderDetail AS OD ON O.OrderId = OD.OrderId
WHERE O.ShipToCountry LIKE N'UK'
ORDER BY O.OrderId
	,TotalPrice
--FOR JSON PATH, ROOT ('Query2'), INCLUDE_NULL_VALUES;


/*
	Query 3 - Simple
	Find the pay rate of each employee that doesn't have a title
*/
USE AdventureWorks2017;

SELECT EP.BusinessEntityID
	,P.Title
	,P.FirstName
	,P.LastName
	,EP.Rate
FROM Person.Person AS P
INNER JOIN HumanResources.EmployeePayHistory AS EP ON EP.BusinessEntityID = P.BusinessEntityID
WHERE P.Title IS NULL
ORDER BY EP.BusinessEntityID
--FOR JSON PATH, ROOT ('Query3'), INCLUDE_NULL_VALUES;


/*
	Query 4 - Simple
	Show all the people that uses a SuperiorCard where the expiration month is in March
*/
USE AdventureWorks2017;

SELECT P.BusinessEntityID
	,P.FirstName
	,P.LastName
	,C.CreditCardID
	,C.CardType
	,C.ExpMonth
	,C.ExpYear
FROM Person.Person AS P
INNER JOIN Sales.PersonCreditCard AS PC ON PC.BusinessEntityID = P.BusinessEntityID
INNER JOIN Sales.CreditCard AS C ON C.CreditCardID = PC.CreditCardID
WHERE C.CardType = 'SuperiorCard'
	AND C.ExpMonth = 3
ORDER BY P.BusinessEntityID
--FOR JSON PATH, ROOT ('Query4'), INCLUDE_NULL_VALUES;


/*
	Query 5 - Simple
	Return the total unit price for each customer
*/
USE AdventureWorksDW2017;

SELECT C.CustomerKey
	,C.GeographyKey
	,SUM(S.UnitPrice) AS TotalUnitPrice
FROM dbo.DimCustomer AS C
INNER JOIN dbo.FactInternetSales AS S ON S.CustomerKey = C.CustomerKey
GROUP BY C.CustomerKey
	,C.GeographyKey
--FOR JSON PATH, ROOT ('Query5'), INCLUDE_NULL_VALUES;


/*
	Query 6 - Medium
	Find the total and average freight of each customer
*/
USE Northwinds2020TSQLV6;

SELECT O.CustomerId
	,COUNT(O.OrderId) AS OrderCount
	,SUM(O.Freight) AS SumFreight
	,CAST(AVG(O.Freight) AS NUMERIC(10, 2)) AS AvgFreight
FROM Sales.Customer AS C
INNER JOIN Sales.[Order] AS O ON O.CustomerId = C.CustomerId
GROUP BY O.CustomerId
ORDER BY O.CustomerId
--FOR JSON PATH, ROOT ('Query6'), INCLUDE_NULL_VALUES;


/*
	Query 7 - Medium
	Find the max order id of each employee during 2015
*/
USE Northwinds2020TSQLV6;

WITH MaxOrder
AS (
	SELECT EmployeeId
		,MAX(OrderId) AS MaxOrderId
	FROM Sales.[Order]
	WHERE OrderDate >= '20150101'
		AND OrderDate < '20160101'
	GROUP BY EmployeeId
	)
SELECT O.EmployeeId
	,O.OrderId
	,O.OrderDate
FROM Sales.[Order] AS O
INNER JOIN HumanResources.Employee AS E ON E.EmployeeId = O.EmployeeId
INNER JOIN MaxOrder AS M ON O.OrderId = M.MaxOrderId
ORDER BY O.EmployeeId
--FOR JSON PATH, ROOT ('Query7'), INCLUDE_NULL_VALUES;


/*
	Query 8 - Medium
	Find how much orders employees have worked on each year
*/
USE Northwinds2020TSQLV6;

WITH OrderCount
AS (
	SELECT EmployeeId
		,YEAR(OrderDate) AS OrderYear
		,COUNT(OrderId) AS NumOrders
	FROM Sales.[Order]
	GROUP BY EmployeeId
		,YEAR(OrderDate)
	)
SELECT C.EmployeeId
	,C.OrderYear
	,C.NumOrders
FROM OrderCount AS C
INNER JOIN HumanResources.Employee AS E ON E.EmployeeId = C.EmployeeId
ORDER BY C.EmployeeId
--FOR JSON PATH, ROOT ('Query8'), INCLUDE_NULL_VALUES;


/*
	Query 9 - Medium
	Find the total standard cost of products for sales order id
	40,000 to 50,000
*/
USE AdventureWorks2017;

SELECT OD.SalesOrderID
	,SUM(P.StandardCost) AS TotalStandardCost
FROM Sales.SalesOrderDetail AS OD
INNER JOIN Production.Product AS P ON P.ProductID = OD.ProductID
WHERE OD.SalesOrderID >= '40000'
	AND OD.SalesOrderID <= '50000'
GROUP BY OD.SalesOrderID
ORDER BY OD.SalesOrderID
--FOR JSON PATH, ROOT ('Query9'), INCLUDE_NULL_VALUES;


/*
	Query 10 - Medium
	Find the total freight for each customer in 2013
*/
USE AdventureWorks2017;

WITH OneYear
AS (
	SELECT OrderDate
		,YEAR(OrderDate) AS OrderYear
	FROM Sales.SalesOrderHeader
	GROUP BY OrderDate
	HAVING YEAR(OrderDate) = 2013
	)
SELECT OH.CustomerID
	,Y.OrderYear
	,SUM(OH.Freight) AS TotalFreight
FROM OneYear AS Y
INNER JOIN Sales.SalesOrderHeader AS OH ON OH.OrderDate = Y.OrderDate
GROUP BY OH.CustomerID
	,Y.OrderYear
ORDER BY OH.CustomerID
--FOR JSON PATH, ROOT ('Query10'), INCLUDE_NULL_VALUES;


/*
	Query 11 - Medium
	Show the employees that had more than one shift and how long they have worked during those former shifts
*/
USE AdventureWorks2017;

SELECT DH.BusinessEntityID
	,DH.StartDate
	,DH.EndDate
	,S.[Name]
	,S.StartTime
	,S.EndTime
	,DATEDIFF(MONTH, DH.StartDate, DH.EndDate) AS TimeWorkedInMonths
FROM HumanResources.EmployeeDepartmentHistory AS DH
INNER JOIN HumanResources.[Shift] AS S ON S.ShiftID = DH.ShiftID
WHERE DH.EndDate IS NOT NULL
ORDER BY TimeWorkedInMonths DESC
--FOR JSON PATH, ROOT ('Query11'), INCLUDE_NULL_VALUES;


/*
	Query 12 - Medium
	Find the average unit cost of each product key and then the difference
	between the unit price and average unit cost
*/
USE AdventureWorksDW2017;

WITH AvgUnit
AS (
	SELECT ProductKey
		,CAST(AVG(UnitCost) AS MONEY) AS AvgUnitCost
	FROM dbo.FactProductInventory
	GROUP BY ProductKey
	)
SELECT A.ProductKey
	,A.UnitPrice
	,B.AvgUnitCost
	,CAST(A.UnitPrice - B.AvgUnitCost AS MONEY) AS UnitDifference
FROM dbo.FactInternetSales AS A
INNER JOIN AvgUnit AS B ON B.ProductKey = A.ProductKey
GROUP BY A.ProductKey
	,A.UnitPrice
	,B.AvgUnitCost
ORDER BY A.ProductKey
--FOR JSON PATH, ROOT ('Query12'), INCLUDE_NULL_VALUES;


/*
	Query 13 - Medium
	Rank the sales amount of each even customer with highest amount as first
*/
USE AdventureWorksDW2017;

SELECT A.CustomerKey
	,B.CustomerAlternateKey
	,A.SalesOrderNumber
	,A.SalesAmount
	,ROW_NUMBER() OVER (
		PARTITION BY A.CustomerKey ORDER BY A.SalesAmount DESC
		) AS Ranking
FROM dbo.FactInternetSales AS A
INNER JOIN dbo.DimCustomer AS B ON B.CustomerKey = A.CustomerKey
WHERE A.CustomerKey % 2 = 0
--FOR JSON PATH, ROOT ('Query13'), INCLUDE_NULL_VALUES;


/*
	Query 14 - Complex
	Find the total unit price of each order id by mutliplying unit price
	with quantity, and whether the supplier country is in Europe or not
*/
USE Northwinds2020TSQLV6;

DROP FUNCTION

IF EXISTS dbo.Country;
	GO
	CREATE FUNCTION dbo.Country (@Country VARCHAR(18))
	RETURNS VARCHAR(18)
	AS
	BEGIN
		DECLARE @Europe VARCHAR(12);

		SELECT @Europe = CASE 
				WHEN @Country LIKE N'UK'
					THEN 'In Europe'
				WHEN @Country LIKE N'Denmark'
					THEN 'In Europe'
				WHEN @Country LIKE N'Finland'
					THEN 'In Europe'
				WHEN @Country LIKE N'France'
					THEN 'In Europe'
				WHEN @Country LIKE N'Germany'
					THEN 'In Europe'
				WHEN @Country LIKE N'Norway'
					THEN 'In Europe'
				WHEN @Country LIKE N'Spain'
					THEN 'In Europe'
				WHEN @Country LIKE N'Sweden'
					THEN 'In Europe'
				WHEN @Country LIKE N'Italy'
					THEN 'In Europe'
				WHEN @Country LIKE N'Netherlands'
					THEN 'In Europe'
				ELSE 'Not in Europe'
				END;

		RETURN @Europe;
	END;
GO

SELECT OD.OrderId
	,OD.UnitPrice
	,OD.Quantity
	,OD.UnitPrice * OD.Quantity AS TotalPrice
	,S.SupplierCountry
	,dbo.Country(S.SupplierCountry) AS Europe
FROM Sales.OrderDetail AS OD
INNER JOIN Production.Product AS P ON P.ProductId = OD.ProductId
INNER JOIN Production.Supplier AS S ON S.SupplierId = P.SupplierId
ORDER BY TotalPrice DESC;
--FOR JSON PATH, ROOT ('Query14'), INCLUDE_NULL_VALUES;

DROP FUNCTION

IF EXISTS dbo.Country;


/*
	Query 15 - Complex
	Return only even numbered order ids, their discounted
	price, and where their supplier is from
*/
USE Northwinds2020TSQLV6;

DROP FUNCTION

IF EXISTS dbo.DiscountPrice;
	GO
	CREATE FUNCTION dbo.DiscountPrice (
		@Price MONEY
		,@Discount DECIMAL(4, 3)
		)
	RETURNS MONEY
	AS
	BEGIN
		RETURN (@Price - (@Price * @Discount));
	END;
GO

SELECT OD.OrderId
	,S.SupplierCountry
	,S.SupplierCity
	,OD.UnitPrice
	,OD.DiscountPercentage
	,dbo.DiscountPrice(OD.UnitPrice, OD.DiscountPercentage) AS DiscountPrice
FROM Sales.OrderDetail AS OD
INNER JOIN Production.Product AS P ON P.ProductId = OD.ProductId
INNER JOIN Production.Supplier AS S ON S.SupplierId = P.SupplierId
WHERE OD.OrderId % 2 = 0
ORDER BY DiscountPrice DESC

--FOR JSON PATH, ROOT ('Query14'), INCLUDE_NULL_VALUES;
DROP FUNCTION

IF EXISTS dbo.DiscountPrice;


/*
	Query 16 - Complex
	Find difference between the order date and ship date, the method of
	transportation, and the quantity that have been stocked
*/
USE AdventureWorks2017;

DROP FUNCTION

IF EXISTS dbo.OrderNShip;
	GO
	CREATE FUNCTION dbo.OrderNShip (
		@Ship DATETIME
		,@Order DATETIME
		)
	RETURNS VARCHAR(15)
	AS
	BEGIN
		DECLARE @Result VARCHAR(15);

		SELECT @Result = CONCAT (
				DATEDIFF(DAY, @Order, @Ship)
				,' Days'
				);

		RETURN @Result;
	END;
GO

SELECT A.ShipMethodID
	,A.Name
	,B.OrderDate
	,B.ShipDate
	,B.TotalDue
	,C.ReceivedQty
	,C.RejectedQty
	,C.StockedQty
	,dbo.OrderNShip(B.ShipDate, B.OrderDate) AS DaysInBetween
FROM Purchasing.ShipMethod AS A
INNER JOIN Purchasing.PurchaseOrderHeader AS B ON B.ShipMethodID = A.ShipMethodID
INNER JOIN Purchasing.PurchaseOrderDetail AS C ON C.PurchaseOrderID = B.PurchaseOrderID
ORDER BY A.ShipMethodID
--FOR JSON PATH, ROOT ('Query16'), INCLUDE_NULL_VALUES;

DROP FUNCTION

IF EXISTS dbo.OrderNShip;


/*
	Query 17 - Complex
	Find the heaviest product in each subcategory and state their category
*/
USE AdventureWorksDW2017;

DROP FUNCTION

IF EXISTS dbo.ChangeNullNum;
	GO
	CREATE FUNCTION dbo.ChangeNullNum (@Weight FLOAT)
	RETURNS FLOAT
	AS
	BEGIN
		DECLARE @Result FLOAT;

		SELECT @Result = COALESCE(@Weight, 0);

		RETURN @Result;
	END;
GO

DROP FUNCTION

IF EXISTS dbo.ChangeNullChar;
	GO
	CREATE FUNCTION dbo.ChangeNullChar (@Unit NCHAR(3))
	RETURNS CHAR(12)
	AS
	BEGIN
		DECLARE @Result CHAR(12);

		SELECT @Result = COALESCE(@Unit, 'NotAvailable');

		RETURN @Result;
	END;
GO

WITH HeavyWeight
AS (
	SELECT ProductSubcategoryKey
		,MAX(Weight) AS Heaviest
		,WeightUnitMeasureCode
	FROM dbo.DimProduct
	WHERE ProductSubcategoryKey IS NOT NULL
	GROUP BY ProductSubcategoryKey
		,WeightUnitMeasureCode
	)
SELECT A.ProductSubcategoryKey
	,dbo.ChangeNullNum(A.Heaviest) AS Heaviest
	,dbo.ChangeNullChar(A.WeightUnitMeasureCode) AS WeightUnitMeasureCode
	,B.EnglishProductSubcategoryName
	,C.EnglishProductCategoryName
FROM HeavyWeight AS A
INNER JOIN dbo.DimProductSubcategory AS B ON B.ProductSubcategoryKey = A.ProductSubcategoryKey
INNER JOIN dbo.DimProductCategory AS C ON C.ProductCategoryKey = B.ProductCategoryKey
ORDER BY A.Heaviest DESC
--FOR JSON PATH, ROOT ('Query17'), INCLUDE_NULL_VALUES;

DROP FUNCTION

IF EXISTS dbo.ChangeNullNum;
DROP FUNCTION

IF EXISTS dbo.ChangeNullChar;


/*
	Query 18 - Complex
	Rank the pay rate of every male and female employee plus their past rates
	in the company and show which department they were in
*/
USE AdventureWorks2017;

DROP FUNCTION

IF EXISTS dbo.MaxRate;
	GO
	CREATE FUNCTION dbo.MaxRate (@Rate MONEY)
	RETURNS MONEY
	AS
	BEGIN
		DECLARE @MaxRate MONEY;

		SELECT @MaxRate = MAX(@Rate)
		FROM HumanResources.EmployeePayHistory
		GROUP BY BusinessEntityID

		RETURN @MaxRate;
	END;
GO

SELECT A.BusinessEntityID
	,A.JobTitle
	,C.DepartmentID
	,D.[Name]
	,D.GroupName
	,A.Gender
	,dbo.MaxRate(B.Rate) AS MaxRate
	,ROW_NUMBER() OVER (
		PARTITION BY A.Gender ORDER BY dbo.MaxRate(B.Rate) DESC
		) AS Ranking
FROM HumanResources.Employee AS A
INNER JOIN HumanResources.EmployeePayHistory AS B ON B.BusinessEntityID = A.BusinessEntityID
INNER JOIN HumanResources.EmployeeDepartmentHistory AS C ON C.BusinessEntityID = B.BusinessEntityID
INNER JOIN HumanResources.Department AS D ON D.DepartmentID = C.DepartmentID
ORDER BY A.Gender DESC
	,MaxRate DESC
--FOR JSON PATH, ROOT ('Query18'), INCLUDE_NULL_VALUES;

DROP FUNCTION

IF EXISTS dbo.MaxRate;


/*
	Query 19 - Complex
	Find the sum of the total product cost of each sales reason
*/
USE AdventureWorksDW2017;

DROP FUNCTION

IF EXISTS dbo.NoReason;
	GO
	CREATE FUNCTION dbo.NoReason (@Reason FLOAT)
	RETURNS FLOAT
	AS
	BEGIN
		DECLARE @Result FLOAT;

		SELECT @Result = COALESCE(@Reason, 0);

		RETURN @Result;
	END;
GO

WITH SalesReason
AS (
	SELECT A.SalesOrderNumber
		,A.SalesOrderLineNumber
		,A.TotalProductCost
		,B.SalesReasonKey
	FROM dbo.FactInternetSales AS A
	INNER JOIN dbo.FactInternetSalesReason AS B ON B.SalesOrderNumber = A.SalesOrderNumber
		AND B.SalesOrderLineNumber = A.SalesOrderLineNumber
	)
SELECT A.SalesReasonKey
	,B.SalesReasonName
	,B.SalesReasonReasonType
	,COUNT(A.SalesOrderNumber) AS NumOfOrders
	,dbo.NoReason(SUM(A.TotalProductCost)) AS TotalProductCost
FROM SalesReason AS A
FULL OUTER JOIN dbo.DimSalesReason AS B ON B.SalesReasonKey = A.SalesReasonKey
GROUP BY A.SalesReasonKey
	,B.SalesReasonName
	,B.SalesReasonReasonType
ORDER BY NumOfOrders DESC
--FOR JSON PATH, ROOT ('Query19'), INCLUDE_NULL_VALUES;

DROP FUNCTION

IF EXISTS dbo.NoReason;


/*
	Query 20 - Complex
	Find the lightest product in each subcategory and state their category
*/
USE AdventureWorksDW2017;

DROP FUNCTION

IF EXISTS dbo.ChangeNullNum;
	GO
	CREATE FUNCTION dbo.ChangeNullNum (@Weight FLOAT)
	RETURNS FLOAT
	AS
	BEGIN
		DECLARE @Result FLOAT;

		SELECT @Result = COALESCE(@Weight, 0);

		RETURN @Result;
	END;
GO

DROP FUNCTION

IF EXISTS dbo.ChangeNullChar;
	GO
	CREATE FUNCTION dbo.ChangeNullChar (@Unit NCHAR(3))
	RETURNS CHAR(12)
	AS
	BEGIN
		DECLARE @Result CHAR(12);

		SELECT @Result = COALESCE(@Unit, 'NotAvailable');

		RETURN @Result;
	END;
GO

WITH HeavyWeight
AS (
	SELECT ProductSubcategoryKey
		,MIN(Weight) AS Lightest
		,WeightUnitMeasureCode
	FROM dbo.DimProduct
	WHERE ProductSubcategoryKey IS NOT NULL
	GROUP BY ProductSubcategoryKey
		,WeightUnitMeasureCode
	)
SELECT A.ProductSubcategoryKey
	,dbo.ChangeNullNum(A.Lightest) AS Lightest
	,dbo.ChangeNullChar(A.WeightUnitMeasureCode) AS WeightUnitMeasureCode
	,B.EnglishProductSubcategoryName
	,C.EnglishProductCategoryName
FROM HeavyWeight AS A
INNER JOIN dbo.DimProductSubcategory AS B ON B.ProductSubcategoryKey = A.ProductSubcategoryKey
INNER JOIN dbo.DimProductCategory AS C ON C.ProductCategoryKey = B.ProductCategoryKey
ORDER BY A.Lightest
--FOR JSON PATH, ROOT ('Query20'), INCLUDE_NULL_VALUES;


DROP FUNCTION

IF EXISTS dbo.ChangeNullNum;
DROP FUNCTION

IF EXISTS dbo.ChangeNullChar;