--Isakhar "Alex" Aminov 20 queries

--SIMPLE QUERIES
--1. Returns all e-mail addresses in the system. 
USE AdventureWorks2017

SELECT EmailAddress
FROM Person.EmailAddress;

--2. Returns e-mail address of employees only. 
USE AdventureWorks2017

SELECT P.EmailAddress
FROM Person.EmailAddress AS P
INNER JOIN HumanResources.Employee AS H ON P.BusinessEntityID = H.BusinessEntityID;

--3. Returns all states/provinces in the system. 
USE AdventureWorks2017

SELECT Name
FROM Person.StateProvince;


--4. Returns states/provinces that start with the letter A. 
USE AdventureWorks2017

SELECT Name
FROM Person.StateProvince
WHERE NAME LIKE N'A%';

--5. Returns the account numbers of all customers that placed orders (uniquely). 
USE AdventureWorks2017

SELECT DISTINCT (C.AccountNumber)
FROM Sales.Customer AS C
INNER JOIN Sales.SalesOrderHeader AS O ON C.CustomerID = O.CustomerID;

--MEDIUM QUERIES

--6. Returns the customerIDs, salesorderIDs, and the number of orders for all 
--order IDs passed 50000. 
USE AdventureWorks2017
SELECT O.SalesOrderID
	,O.CustomerID
	,COUNT(*) AS numorders
FROM Sales.SalesOrderHeader AS O
INNER JOIN Sales.SalesOrderDetail AS S ON S.SalesOrderID = O.SalesOrderID
WHERE O.SalesOrderID >= 50000
GROUP BY O.CustomerID
	,O.SalesOrderID
ORDER BY O.CustomerID;


--7. Returns the LoginID and BusinessEntityID of the top 10 employees in terms of
--number of sales. 
USE AdventureWorks2017

SELECT TOP (10) H.LoginID
	,P.BusinessEntityID
	,COUNT(*) AS numorders
FROM Sales.SalesOrderHeader AS O
INNER JOIN Sales.SalesOrderDetail AS S ON S.SalesOrderID = O.SalesOrderID
INNER JOIN Sales.SalesPerson AS P ON O.SalesPersonID = P.BusinessEntityID
INNER JOIN HumanResources.Employee AS H ON h.BusinessEntityID = p.BusinessEntityID
GROUP BY H.LoginID
	,P.BusinessEntityID
ORDER BY numorders DESC;

--8. Returns the top 10 percent of products in terms of number of products sold, with the one that had the most sold first.
USE AdventureWorks2017

SELECT TOP (10) PERCENT P.Name AS ProductName
	,COUNT(*) AS numSold
FROM Sales.SalesOrderHeader AS SOH
INNER JOIN Sales.SalesOrderDetail AS SOD ON SOH.SalesOrderID = SOD.SalesOrderID
INNER JOIN Production.Product AS P ON SOD.ProductID = P.ProductID
GROUP BY P.Name
ORDER BY numSold DESC;


--9. Returns the total sum of all sales each salesperson made, as well as their salepersonID. 
USE AdventureWorks2017

SELECT S.SalesPersonID
	,SUM(S.TotalDue) AS totalSold
FROM Sales.SalesOrderHeader AS S
INNER JOIN HumanResources.Employee AS H ON S.SalesPersonID = H.BusinessEntityID
GROUP BY S.SalesPersonID
ORDER BY S.SalesPersonID;


--10. Returns the average of all sales each salesperson made, as well as their full name.

USE AdventureWorks2017

SELECT P.FirstName + ' ' + P.LastName AS fullName
	,FORMAT(AVG(S.TotalDue), 'C') AS avgSold
FROM Sales.SalesOrderHeader AS S
INNER JOIN HumanResources.Employee AS H ON S.SalesPersonID = H.BusinessEntityID
INNER JOIN Person.Person AS P ON H.BusinessEntityID = P.BusinessEntityID
GROUP BY P.FirstName + ' ' + P.LastName
ORDER BY avgSold;


--11. Returns the last date a given customer placed an order.
USE AdventureWorks2017

SELECT SO.CustomerID
	,P.FirstName + ' ' + P.LastName AS FullName
	,CAST(MAX(SO.OrderDate) AS DATE) AS LastOrderDate
FROM Sales.SalesOrderHeader AS SO
INNER JOIN Person.Person AS P ON SO.CustomerID = P.BusinessEntityID
GROUP BY SO.CustomerID
	,P.FirstName + ' ' + P.LastName
ORDER BY LastOrderDate;


--12. Returns the customers that placed the most orders in the year 2014. 
USE AdventureWorks2017

SELECT SO.CustomerID
	,P.FirstName + ' ' + P.LastName AS FullName
	,COUNT(*) AS NumOrders
FROM Sales.SalesOrderHeader AS SO
INNER JOIN Person.Person AS P ON SO.CustomerID = P.BusinessEntityID
WHERE YEAR(So.OrderDate) = N'2014'
GROUP BY SO.CustomerID
	,P.FirstName + ' ' + P.LastName
ORDER BY NumOrders DESC;


--13. Returns the last order date, number of orders, and total quantity for each product for all employees with a D in their last name.
USE Northwinds2020TSQLV6

SELECT H.EmployeeLastName + ', ' + H.EmployeeFirstName AS FullName
	,COUNT(O.orderid) AS NumOrders
	,MAX(O.OrderDate) AS LastOrderDate
	,SUM(D.Quantity) AS TotalQuantity
	,P.ProductName
FROM HumanResources.Employee AS H
INNER JOIN Sales.[Order] AS O ON H.EmployeeId = O.EmployeeId
INNER JOIN Sales.OrderDetail AS D ON O.OrderId = D.OrderId
INNER JOIN Production.Product AS P ON D.ProductId = P.ProductId
WHERE H.EmployeeLastName LIKE N'%D%'
GROUP BY H.EmployeeLastName + ', ' + H.EmployeeFirstName
	,P.ProductName
ORDER BY FullName;

--COMPLEX QUERIES
--14. Returns various pieces of information including the last day a customer placed an order, the number of products they ordered in that order and 
--the last product name they ordered alphabetically. Uses a custom scalar function to calculate the last day an order was placed by a customer. 
USE AdventureWorks2017;
GO

DROP FUNCTION IF EXISTS [dbo].lastDayPlacedOrder;
GO
CREATE FUNCTION [dbo].lastDayPlacedOrder (@cust INT)
RETURNS DATE
AS
BEGIN
	DECLARE @result DATE

	SELECT @result = MAX(orderdate)
	FROM Sales.SalesOrderHeader
	WHERE CustomerID = @cust;

	RETURN @result
END;
GO


SELECT Soh.CustomerId
	,[dbo].lastDayPlacedOrder(soh.CustomerId) AS LastDayOrdered
	,COUNT(SOD.ProductID) AS numProducts
	,MAX(P.Name) AS LastProductNameAlphabetically
	,c.PersonID
FROM Sales.SalesOrderHeader AS SOH
INNER JOIN Sales.SalesOrderDetail AS SOD ON SOD.SalesOrderID = SOH.SalesOrderID
INNER JOIN Production.Product AS P ON P.ProductID = sod.ProductID
INNER JOIN sales.Customer AS C ON C.CustomerID = soh.CustomerID
WHERE SOH.OrderDate = [dbo].lastDayPlacedOrder(soh.CustomerId)
GROUP BY Soh.CustomerId
	,C.PersonID;


--15. Uses a scalar function to return the full name of the employee that had the most amount of orders in the year 2015.  
USE AdventureWorks2017;
GO

DROP FUNCTION IF EXISTS [dbo].numOrdersForEmployee;
GO

CREATE FUNCTION [dbo].numOrdersForEmployee (@TheYear INT)
RETURNS INT
AS
BEGIN
	DECLARE @result INT;
	DECLARE @highestNumber INT;

	SELECT TOP (1) @highestNumber = COUNT(*)
	FROM Sales.SalesOrderHeader AS O
	WHERE YEAR(OrderDate) = @TheYear
		AND O.SalesPersonID IS NOT NULL
	GROUP BY O.SalesPersonID
	ORDER BY COUNT(*) DESC;

	SELECT TOP (1) @result = SalesPersonID
	FROM Sales.SalesOrderHeader
	WHERE SalesPersonID IS NOT NULL
	GROUP BY SalesPersonID
	HAVING COUNT(*) = @highestNumber
	ORDER BY COUNT(*) DESC;

	RETURN @result;
END;
GO

SELECT P.FirstName + ' ' + P.LastName AS FullName
FROM Sales.SalesOrderDetail AS SOD
INNER JOIN Sales.SalesOrderHeader AS SOH ON SOD.SalesOrderID = SOH.SalesOrderID
INNER JOIN HumanResources.Employee AS H ON SOH.SalesPersonID = H.BusinessEntityID
INNER JOIN Person.Person AS P ON P.BusinessEntityID = H.BusinessEntityID
WHERE SOH.SalesPersonID = [dbo].employeeHighestNumSales(2015);




--16. Uses a scalar function that returns the number of orders an employee sold. Then a query returns the employee ID number, the number of orders they sold,
--and each product name they sold.
USE Northwinds2020TSQLV6;
GO

DROP FUNCTION IF EXISTS [dbo].numOrdersForEmployee;
GO

CREATE FUNCTION [dbo].numOrdersForEmployee (@employeeId INT)
RETURNS INT
AS
BEGIN
	DECLARE @result INT;

	SELECT @result = COUNT(OrderId)
	FROM Sales.[Order]
	WHERE EmployeeId = @employeeId

	RETURN @result;
END;
GO

SELECT O.EmployeeId
	,[dbo].numOrdersForEmployee(O.EmployeeId) AS numSold
	,P.ProductName
FROM HumanResources.Employee AS E
INNER JOIN Sales.[Order] AS O ON O.EmployeeId = E.EmployeeId
INNER JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
INNER JOIN Production.Product AS P ON P.ProductId = OD.ProductId
GROUP BY o.EmployeeId
	,P.ProductName;



--17. Uses a scalar function that returns the name of an employee based on their EmployeeId. Then a query returns the employee ID number, the name
--and the number of products they sold. 
USE Northwinds2020TSQLV6;
GO

DROP FUNCTION IF EXISTS [dbo].getEmployeeName;

GO

CREATE FUNCTION [dbo].getEmployeeName (@employeeId INT)
RETURNS NVARCHAR(50)
AS
BEGIN
	DECLARE @result NVARCHAR(50);

	SELECT @result = CONCAT (
			EmployeeFirstName
			,EmployeeLastName
			)
	FROM HumanResources.Employee
	WHERE EmployeeId = @employeeId

	RETURN @result;
END;
GO

SELECT O.EmployeeId
	,[dbo].getEmployeeName(O.EmployeeId) AS FullName
	,COUNT(P.ProductName) AS numProducts
FROM HumanResources.Employee AS E
INNER JOIN Sales.[Order] AS O ON O.EmployeeId = E.EmployeeId
INNER JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
INNER JOIN Production.Product AS P ON P.ProductId = OD.ProductId
GROUP BY o.EmployeeId




--18. Use a scalar function that returns a string with the month and year portion of a date. Then uses the function to
--return any date where a FactFinance, FactCurrencyRate, FactCallCenter, and a FactSurveyResponse all occur on the same day. At the current time
--there is no date that matches this. 


USE AdventureWorksDW2017;
GO

DROP FUNCTION IF EXISTS [dbo].monthAndYear;
GO

CREATE FUNCTION [dbo].monthAndYear (@date DATE)
RETURNS NVARCHAR(6)
AS
BEGIN
	DECLARE @result NVARCHAR(50);

	SELECT @result = CONCAT (
			MONTH(@date)
			,YEAR(@date)
			)

	RETURN @result;
END;
GO

SELECT [dbo].monthAndYear(FF.DATE) AS MonthYear
FROM dbo.FactFinance AS FF
INNER JOIN DBO.FactCurrencyRate AS FCR ON FCR.DATE = FF.DATE
INNER JOIN DBO.FactCallCenter AS FCC ON FCC.DATE = FCR.DATE
INNER JOIN DBO.FactSurveyResponse AS FSR ON FSR.DATE = FCC.DATE
GROUP BY ([dbo].monthAndYear(FF.DATE));


--19. Uses a custom scalar function that takes the first and last name and returns the full name. Then a query uses
--this function to return various pieces of information regarding the sales of employees with an F in their last name. 
USE Northwinds2020TSQLV6;
GO

DROP FUNCTION IF EXISTS [dbo].getFullName;

GO

CREATE FUNCTION [dbo].getFullName (
	@firstName VARCHAR(50)
	,@lastName VARCHAR(50)
	)
RETURNS VARCHAR(101)
AS
BEGIN
	DECLARE @result VARCHAR(101);

	SELECT @result = CONCAT (
			@firstName
			,' '
			,@lastName
			)

	RETURN @result;
END;
GO

SELECT [dbo].getFullName(H.EmployeeFirstName, H.EmployeeLastName) AS FullName
	,COUNT(O.orderid) AS NumOrders
	,MAX(O.OrderDate) AS LastOrderDate
	,SUM(D.Quantity) AS TotalQuantity
	,P.SupplierId
FROM HumanResources.Employee AS H
INNER JOIN Sales.[Order] AS O ON H.EmployeeId = O.EmployeeId
INNER JOIN Sales.OrderDetail AS D ON O.OrderId = D.OrderId
INNER JOIN Production.Product AS P ON D.ProductId = P.ProductId
WHERE H.EmployeeLastName LIKE N'%F%'
GROUP BY [dbo].getFullName(H.EmployeeFirstName, H.EmployeeLastName)
	,P.SupplierId
ORDER BY FullName;



--20. Uses a scalar function to calculate the highest dollar amount of sales (rounded to a whole number) in a year provided as input.
--Query uses this scalar function to return the ID and name of the employee that sold the most in terms of dollar amount in the year 2011. 
USE AdventureWorks2017;
GO

DROP FUNCTION IF EXISTS [dbo].HighestTotalDollarAmountSales;
GO

CREATE FUNCTION [dbo].HighestTotalDollarAmountSales (@TheYear INT)
RETURNS INT
AS
BEGIN
	DECLARE @result INT;

	SELECT TOP (1) @result = SUM(TotalDue)
	FROM Sales.SalesOrderHeader
	WHERE YEAR(OrderDate) = @TheYear
		AND SalesPersonID IS NOT NULL
	GROUP BY SalesPersonID
	ORDER BY SUM(TotalDue) DESC;

	RETURN @result;
END;
GO

SELECT SOH.SalesPersonID
	,P.FirstName + ' ' + P.LastName AS EmployeeName
	,CAST([dbo].HighestTotalDollarAmountSales(2011) AS INT) AS TotalHighestSales
FROM Sales.SalesOrderHeader AS SOH
INNER JOIN Sales.SalesPerson AS SP ON SP.BusinessEntityID = SOH.SalesPersonID
INNER JOIN HumanResources.Employee AS H ON SP.BusinessEntityID = H.BusinessEntityID
INNER JOIN Person.Person AS P ON P.BusinessEntityID = H.BusinessEntityID
WHERE YEAR(SOH.OrderDate) = 2011
GROUP BY SOH.SalesPersonID
	,P.FirstName + ' ' + P.LastName
HAVING CAST(SUM(SOH.TotalDue) AS INT) = [dbo].HighestTotalDollarAmountSales(2011);

