-- SIMPLE QUERIES
--1**
--A lot of repeats for no reason, add DISTINCT to at least browsing through it efficient
--Produces the result of all the Supplier options in the system
USE AdventureWorksDW2017;
SELECT DateKey
FROM dbo.FactFinance;

--2
--Good Because it neatly returns countries in order and shows their affiliated companies
--Produces both the result of all the Supplier options and the country they're from
USE Northwinds2020TSQLV6
SELECT SupplierCountry, SupplierCompanyName
FROM Production.Supplier

--3 
--Good, neatly returns all the available products and comes with their descriptions. 
--Straight to the point list with goods descriptions
-- Results of the products available with their descriptions
USE Northwinds2020TSQLV6
SELECT CategoryName, Description
FROM Production.Category

--4 **
--Unclear first impression of what this table is supposed to be about besides the details it carries
--Switch the position of the supplier name with the product name, this will immediately let someone know, oh it's a list of the products available
-- Returns results of Supplier Company's name with their product names and the country the products are from. 
-- Production supplier and and production product are connected by inner joining the supplierId between them
USE Northwinds2020TSQLV6;
SELECT s.SupplierCompanyName,
       p.ProductName,
       s.SupplierCountry
FROM Production.[Supplier] AS s
    INNER JOIN Production.Product AS p
        ON s.SupplierId = p.SupplierId;

--CORRECTED
--USE Northwinds2020TSQLV6;
--SELECT	p.ProductName,
--		s.SupplierCompanyName,
--		s.SupplierCountry
--FROM Production.[Supplier] AS s
--    INNER JOIN Production.Product AS p
--        ON s.SupplierId = p.SupplierId;

--5
-- Returns the phone number of each business entity id
USE AdventureWorks2017
SELECT o.Businessentityid, c.phonenumber
FROM Person.person AS o
INNER JOIN person.personphone AS c ON c.BusinessEntityID=o.BusinessEntityID;

-- MEDIUM QUERIES
--6 
--Good, very neat query that gives detailed information on suppliers production activity. 
-- It gives the table results of the supplierId, their contact names and the number of orders
-- each supplier has given out
USE Northwinds2020TSQLV6

SELECT s.supplierId
,s.SupplierContactName
,COUNT(*) Orders
FROM Production.supplier AS s
INNER JOIN production.product AS p ON p.supplierId = s.supplierId
WHERE s.supplierId >= 0 
GROUP BY s.SupplierContactName
,s.supplierId
--ORDER BY s.SupplierContactName DESC;
ORDER BY s.supplierid ASC;


--7**
--Here we are JOINGing the wrong tables together!
--Sales Notes does have ORDERID but as a foreign Key so you cannot the results you want by connecting it with the orders using ORDERID
--Use Sales.orderdetails instead!
-- Supposed to retain the freight value for each customer and the average freight overall
USE Northwinds2020TSQLV6
SELECT o.customerid, freight, (SELECT AVG(freight) FROM sales.[order]) AS Average_Freight
FROM sales.[order] AS o
INNER JOIN Sales.Note AS sn ON sn.OrderID = o.OrderID
--INNER JOIN Sales.orderdetail AS sn ON sn.OrderID = o.OrderID
GROUP BY o.CustomerId, o.Freight
ORDER BY o.CustomerId

----CORRECTED
--USE Northwinds2020TSQLV6
--SELECT o.customerid, freight, (SELECT AVG(freight) FROM sales.[order]) AS Average_Freight
--FROM sales.[order] AS o
----INNER JOIN Sales.Note AS sn ON sn.OrderID = o.OrderID
--INNER JOIN Sales.orderdetail AS sn ON sn.OrderID = o.OrderID
--GROUP BY o.CustomerId, o.Freight
--ORDER BY o.CustomerId




--8
--Returns products and the amount sold for each
USE Northwinds2020TSQLV6
SELECT P.productName AS Product
,COUNT(*) AS Sold
FROM Sales.OrderDetail AS d
INNER JOIN Production.Product AS P ON d.ProductID = P.ProductID
GROUP BY P.productName
ORDER BY Sold DESC;

--9
--Returns The employees shipping info on who they ship it with and the destination of the package
USE Northwinds2020TSQLV6
SELECT o.shipperID, o.ShipToCity, COUNT(*)employeeid
FROM sales.[order] AS o
INNER JOIN Sales.Customer AS c ON c.customerID = o.customerID
WHERE employeeid IN (SELECT employeeid FROM HumanResources.Employee WHERE employeefirstname LIKE LOWER('%A%')) 
GROUP BY o.employeeID, o.shipperID, o.Shiptocity

--10 
--Returns the Average number of calculation below
USE Northwinds2020TSQLV6
SELECT AVG(digit3.digit * 100 + digit2.digit * 10 + digit1.digit + 1) AS n
FROM   
			 dbo.Digits AS digit1
  CROSS JOIN dbo.Digits AS digit2
  CROSS JOIN dbo.Digits AS digit3
ORDER BY n;

--11 - Good
--Returns Customer id and the company name they are affiliated with 
--plus the number of customers with similar ids, which is supposed to be 1
USE Northwinds2020TSQLV6
SELECT C.customerid, C.customercompanyname, COUNT(*)CustomerID
FROM Sales.Customer AS C
  LEFT JOIN Sales.[ORDER] AS O
    ON C.customerid = O.customerid
WHERE O.orderid IS NULL
GROUP BY C.customerid, C.customercompanyname

--12 Good
--Returns the orderdetails of a customer's order 
USE Northwinds2020TSQLV6
SELECT C.customerid, O.orderid, OD.productid,AVG(quantity) AS Quantity
FROM Sales.Customer AS C
  LEFT OUTER JOIN Sales.[ORDER] AS O
    ON C.customerid = O.customerid
  INNER JOIN Sales.OrderDetail AS OD
    ON O.orderid = OD.orderid
GROUP BY C.customerid, o.orderid, od.productid

----13
----Shows the employees from 1-9 befor it repeats the list in E1
----Shows all of the 1, then 2 and continues like that for each ID # in E2
--SELECT
--  E1.employeeid, E1.employeefirstname, E1.employeelastname,
--  E2.employeeid, E2.employeefirstname, E2.employeelastname,
--  COUNT(*)EmployeeId
--FROM HumanResources.Employee AS E1
--  INNER JOIN HumanResources.Employee AS E2
--    ON E1.employeeid < E2.employeeid
--GROUP BY  E1.employeeid, E1.employeefirStname, E1.employeelastname, E2.employeeid, E2.employeefirStname, E2.employeelastname

--13**
--Returns the orderdetails of a customer's order 
USE Northwinds2020TSQLV6
SELECT C.employeeid, O.orderid
FROM HumanResources.employee AS C
  LEFT OUTER JOIN Sales.[ORDER] AS O
    ON C.employeeid = O.employeeid
  INNER JOIN Sales.OrderDetail AS OD
    ON O.orderid = OD.orderid
GROUP BY C.employeeid, o.orderid
--ORDER BY c.employeeid ASC

--COMPLEX QUERIES

--14 **
-- With all these texts that don't return any erros, the result is blank. 
--No matter how fancy a query is written, if it produces nothing, it's useless
--*Make sure you're JOINing the corret queries or else you mess up your result
--Returns the price of the product after it has been discounted for each product.
USE Northwinds2020TSQLV6
drop function if exists sales.[udfn_DetermineNetSales] 
go

create FUNCTION sales.[udfn_DetermineNetSales] 
(
	-- Add the parameter for the function here
	@qty INT,
	@price DEC(10,2),
	@discountPrice DEC(4,2)
)
RETURNS DEC(10,2) -- return Data type 
AS
BEGIN

	RETURN @qty * @price * (1-@discountPrice);

END;
GO

SELECT 
    o.orderid,od.productid,
    sales.[udfn_DetermineNetSales](od.quantity, od.unitprice, od.discountPercentage) AS amount
FROM 
    sales.[ORDER] AS O
	INNER JOIN sales.orderdetail AS od ON od.orderid = o.OrderId
	INNER JOIN sales.OrderDetailsAudit AS pp ON pp.productid = od.productid
	--INNER JOIN production.product AS pp ON pp.productid = od.productid


--15
--Returns the quantity of orders bought by the customer whose ID is 1
USE Northwinds2020TSQLV6;
DROP FUNCTION IF EXISTS dbo.CustomerOrders;
GO
CREATE FUNCTION dbo.CustomerOrders
  (@customerid AS INT) 
  RETURNS TABLE
AS
RETURN
  SELECT orderid, customerid, employeeid
  FROM Sales.[ORDER]
  WHERE customerid = @customerid;
GO

SELECT O.orderid, COUNT(od.quantity) AS quantity
FROM dbo.CustomerOrders(1) AS O
	INNER JOIN Sales.OrderDetail AS OD
		ON O.orderid = OD.orderid
	INNER JOIN production.product AS pp 
		ON pp.productid = od.productid
GROUP BY O.orderid


--16
-- Shows the amount of orders a customer has placed overall
--** Could be fixed to include more details like countryside or town, or timeline
USE Northwinds2020TSQLV6;
GO
DROP FUNCTION IF EXISTS [dbo].customerOrders;
GO
CREATE FUNCTION [dbo].customerOrders (@customerid INT)
RETURNS INT
AS
BEGIN
DECLARE @total INT;
SELECT @total = COUNT(OrderId)
FROM Sales.[Order]
WHERE customerid = @customerid
RETURN @total;
END;
GO
SELECT O.CustomerId
,[dbo].customerOrders(O.customerid) AS OrderCount

FROM sales.customer AS c
INNER JOIN Sales.[Order] AS O ON O.CustomerId = c.CustomerId
INNER JOIN Sales.OrderDetail AS OD ON OD.OrderId = O.OrderId
GROUP BY o.CustomerId

--17
--Returns the discount percentage of each order, and which customer it belonged to
--** Add the DISTINCT keyword to remove duplicates to make it better
USE Northwinds2020TSQLV6
drop function if exists sales.[udfn_ShowDiscountPercentage] 
go

create FUNCTION sales.[udfn_ShowDiscountPercentage] 
(
	-- Add the parameter for the function here
	@qty INT,
	@price DEC(10,2),
	@discountPrice DEC(4,2)
)
RETURNS DEC(4,2) -- return Data type 
AS
BEGIN

	RETURN @discountPrice;

END;
GO

SELECT 
    o.orderid,pp.customerid,
    sales.[udfn_ShowDiscountPercentage](od.quantity, od.unitprice, od.discountPercentage) AS Discount_Percentage
FROM 
    sales.[ORDER] AS O
	INNER JOIN sales.orderdetail AS od ON od.orderid = o.OrderId
	INNER JOIN sales.customer AS pp ON pp.customerid = o.customerid

	--INNER JOIN sales.OrderDetailsAudit AS pp ON pp.productid = od.productid
	--INNER JOIN production.product AS pp ON pp.productid = od.productid

--17
--CORRECTED
--USE Northwinds2020TSQLV6
--drop function if exists sales.[udfn_ShowDiscountPercentage] 
--go

--create FUNCTION sales.[udfn_ShowDiscountPercentage] 
--(
--	-- Add the parameter for the function here
--	@qty INT,
--	@price DEC(10,2),
--	@discountPrice DEC(4,2)
--)
--RETURNS DEC(4,2) -- return Data type 
--AS
--BEGIN

--	RETURN @discountPrice;

--END;
--GO

--SELECT DISTINCT
--    o.orderid,pp.customerid,
--    sales.[udfn_ShowDiscountPercentage](od.quantity, od.unitprice, od.discountPercentage) AS Discount_Percentage
--FROM 
--    sales.[ORDER] AS O
--	INNER JOIN sales.orderdetail AS od ON od.orderid = o.OrderId
--	INNER JOIN sales.customer AS pp ON pp.customerid = o.customerid

	--INNER JOIN sales.OrderDetailsAudit AS pp ON pp.productid = od.productid
	--INNER JOIN production.product AS pp ON pp.productid = od.productid


--18
--Good Query, neatly arranged and organized and easy to browse through, details of each employee is shown at once without repeats as well
--Returns the quantity of orders SOLD by the Employee whose ID is #1
USE Northwinds2020TSQLV6;
DROP FUNCTION IF EXISTS dbo.OrdersSold;
GO
CREATE FUNCTION dbo.OrdersSold
  (@empid AS INT) 
  RETURNS TABLE
AS
RETURN
  SELECT orderid, customerid, employeeid
  FROM Sales.[ORDER]
  WHERE employeeid = @empid;
GO

SELECT o.Employeeid AS employee#, O.orderid, COUNT(od.quantity) AS quantity
FROM dbo.OrdersSold(1) AS O
	INNER JOIN Sales.OrderDetail AS OD
		ON O.orderid = OD.orderid
	INNER JOIN production.product AS pp 
		ON pp.productid = od.productid
GROUP BY o.Employeeid, O.orderid


--19
--Returns the Amount of each order a customer ordered
--** Add the DISTINCT keyword to remove duplicates to make it better
USE Northwinds2020TSQLV6
drop function if exists sales.[udfn_ShowOrderQuantity] 
go

create FUNCTION sales.[udfn_ShowOrderQuantity] 
(
	-- Add the parameter for the function here
	@qty INT,
	@price DEC(10,2),
	@discountPrice DEC(4,2)
)
RETURNS INT -- return Data type 
AS
BEGIN

	RETURN @qty;

END;
GO

SELECT 
    o.orderid,pp.customerid,
    sales.[udfn_ShowOrderQuantity](od.quantity, od.unitprice, od.discountPercentage) AS Quantity
FROM 
    sales.[ORDER] AS O
	INNER JOIN sales.orderdetail AS od ON od.orderid = o.OrderId
	INNER JOIN sales.customer AS pp ON pp.customerid = o.customerid




--20
--Good, very efficient in collecting specific details about 
--Returns the total number of orders SOLD by the Employee whose ID you specify, in this case #1
USE Northwinds2020TSQLV6;
DROP FUNCTION IF EXISTS dbo.OrdersSold;
GO
CREATE FUNCTION dbo.OrdersSold
  (@empid AS INT) 
  RETURNS TABLE
AS
RETURN
  SELECT orderid, customerid, employeeid
  FROM Sales.[ORDER]
  WHERE employeeid = @empid;
GO

SELECT o.Employeeid AS employee#, SUM(od.quantity) AS quantity
FROM dbo.OrdersSold(1) AS O 
	INNER JOIN Sales.OrderDetail AS OD
		ON O.orderid = OD.orderid
	INNER JOIN production.product AS pp 
		ON pp.productid = od.productid
GROUP BY o.Employeeid




--USE Northwinds2020TSQLV6
--GO
--ALTER AUTHORIZATION ON DATABASE::[Northwinds2020TSQLV6] TO [sa]
--GO

--USE AdventureWorksDW2017
--GO
--ALTER AUTHORIZATION ON DATABASE::[AdventureWorksDW2017] TO [sa]
--GO