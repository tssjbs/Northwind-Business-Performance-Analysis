/*
Northwind Sales, Customer, and Product Performance Analysis
Team: Justin Blanco and Jean Saus
Database: Northwind
Platform: Azure SQL Database / VS Code
*/

-- QUERY 1: Which customers have placed the most orders?
SELECT
    c.CustomerID,
    c.CompanyName,
    COUNT(so.OrderID) AS TotalOrders
FROM dbo.Customer AS c
INNER JOIN dbo.SalesOrder AS so
    ON c.CustomerID = so.CustomerID
GROUP BY c.CustomerID, c.CompanyName
ORDER BY TotalOrders DESC;
GO

-- QUERY 2: Which customers generated the most total revenue?
SELECT
    c.CustomerID,
    c.CompanyName,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS TotalRevenue
FROM dbo.Customer AS c
INNER JOIN dbo.SalesOrder AS so
    ON c.CustomerID = so.CustomerID
INNER JOIN dbo.OrderDetails AS od
    ON so.OrderID = od.OrderID
GROUP BY c.CustomerID, c.CompanyName
ORDER BY TotalRevenue DESC;
GO

-- QUERY 3: Which products have sold the greatest total quantity?
SELECT
    p.ProductID,
    p.ProductName,
    SUM(od.Quantity) AS TotalQuantitySold
FROM dbo.Product AS p
INNER JOIN dbo.OrderDetails AS od
    ON p.ProductID = od.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalQuantitySold DESC;
GO

-- QUERY 4: Which products generated the most total revenue?
SELECT
    p.ProductID,
    p.ProductName,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS TotalRevenue
FROM dbo.Product AS p
INNER JOIN dbo.OrderDetails AS od
    ON p.ProductID = od.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalRevenue DESC;
GO

-- QUERY 5: Which product categories generate the most total revenue?
SELECT
    c.CategoryID,
    c.CategoryName,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS TotalRevenue
FROM dbo.Category AS c
INNER JOIN dbo.Product AS p
    ON c.CategoryID = p.CategoryID
INNER JOIN dbo.OrderDetails AS od
    ON p.ProductID = od.ProductID
GROUP BY c.CategoryID, c.CategoryName
ORDER BY TotalRevenue DESC;
GO

-- QUERY 6: Which suppliers provide the greatest number of products?
SELECT
    s.SupplierID,
    s.CompanyName,
    COUNT(p.ProductID) AS TotalProductsSupplied
FROM dbo.Supplier AS s
INNER JOIN dbo.Product AS p
    ON s.SupplierID = p.SupplierID
GROUP BY s.SupplierID, s.CompanyName
ORDER BY TotalProductsSupplied DESC;
GO

-- QUERY 7: Which suppliers are associated with the highest-selling products?
SELECT
    s.SupplierID,
    s.CompanyName,
    SUM(od.Quantity) AS TotalQuantitySold
FROM dbo.Supplier AS s
INNER JOIN dbo.Product AS p
    ON s.SupplierID = p.SupplierID
INNER JOIN dbo.OrderDetails AS od
    ON p.ProductID = od.ProductID
GROUP BY s.SupplierID, s.CompanyName
ORDER BY TotalQuantitySold DESC;
GO

-- QUERY 8: Which employees generated the most total sales revenue?
SELECT
    e.EmployeeID,
    e.FirstName,
    e.LastName,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS TotalRevenue
FROM dbo.Employee AS e
INNER JOIN dbo.SalesOrder AS so
    ON e.EmployeeID = so.EmployeeID
INNER JOIN dbo.OrderDetails AS od
    ON so.OrderID = od.OrderID
GROUP BY e.EmployeeID, e.FirstName, e.LastName
ORDER BY TotalRevenue DESC;
GO

-- QUERY 9: Which customers generated more than $20,000 in total revenue? (GROUP BY + HAVING)
SELECT
    c.CustomerID,
    c.CompanyName,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS TotalRevenue
FROM dbo.Customer AS c
INNER JOIN dbo.SalesOrder AS so
    ON c.CustomerID = so.CustomerID
INNER JOIN dbo.OrderDetails AS od
    ON so.OrderID = od.OrderID
GROUP BY c.CustomerID, c.CompanyName
HAVING SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) > 20000
ORDER BY TotalRevenue DESC;
GO

-- QUERY 10: Which customers generated more revenue than the average customer? (Subquery)
SELECT
    c.CustomerID,
    c.CompanyName,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS TotalRevenue
FROM dbo.Customer AS c
INNER JOIN dbo.SalesOrder AS so
    ON c.CustomerID = so.CustomerID
INNER JOIN dbo.OrderDetails AS od
    ON so.OrderID = od.OrderID
GROUP BY c.CustomerID, c.CompanyName
HAVING SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) >
(
    SELECT AVG(CustomerRevenue)
    FROM
    (
        SELECT
            SUM(od2.UnitPrice * od2.Quantity * (1 - od2.Discount)) AS CustomerRevenue
        FROM dbo.SalesOrder AS so2
        INNER JOIN dbo.OrderDetails AS od2
            ON so2.OrderID = od2.OrderID
        GROUP BY so2.CustomerID
    ) AS RevenueByCustomer
)
ORDER BY TotalRevenue DESC;
GO

-- QUERY 11: Which customers rank highest by total revenue using a CTE?
WITH CustomerRevenue AS
(
    SELECT
        c.CustomerID,
        c.CompanyName,
        SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) AS TotalRevenue
    FROM dbo.Customer AS c
    INNER JOIN dbo.SalesOrder AS so
        ON c.CustomerID = so.CustomerID
    INNER JOIN dbo.OrderDetails AS od
        ON so.OrderID = od.OrderID
    GROUP BY c.CustomerID, c.CompanyName
)
SELECT TOP 10
    CustomerID,
    CompanyName,
    ROUND(TotalRevenue, 2) AS TotalRevenue
FROM CustomerRevenue
ORDER BY TotalRevenue DESC;
GO

-- QUERY 12: How does each product rank by revenue within its category? (Window function)
SELECT
    c.CategoryName,
    p.ProductID,
    p.ProductName,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS ProductRevenue,
    RANK() OVER (
        PARTITION BY c.CategoryName
        ORDER BY SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) DESC
    ) AS RevenueRankInCategory
FROM dbo.Category AS c
INNER JOIN dbo.Product AS p
    ON c.CategoryID = p.CategoryID
INNER JOIN dbo.OrderDetails AS od
    ON p.ProductID = od.ProductID
GROUP BY c.CategoryName, p.ProductID, p.ProductName
ORDER BY c.CategoryName, RevenueRankInCategory;
GO

-- STORED PROCEDURE: Customers above a minimum revenue amount (IF/ELSE)
CREATE OR ALTER PROCEDURE dbo.GetCustomersByMinimumRevenue
    @MinimumRevenue DECIMAL(12,2)
AS
BEGIN
    IF @MinimumRevenue > 0
    BEGIN
        SELECT
            c.CustomerID,
            c.CompanyName,
            ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS TotalRevenue
        FROM dbo.Customer AS c
        INNER JOIN dbo.SalesOrder AS so
            ON c.CustomerID = so.CustomerID
        INNER JOIN dbo.OrderDetails AS od
            ON so.OrderID = od.OrderID
        GROUP BY c.CustomerID, c.CompanyName
        HAVING SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) >= @MinimumRevenue
        ORDER BY TotalRevenue DESC;
    END
    ELSE
    BEGIN
        SELECT
            c.CustomerID,
            c.CompanyName,
            ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS TotalRevenue
        FROM dbo.Customer AS c
        INNER JOIN dbo.SalesOrder AS so
            ON c.CustomerID = so.CustomerID
        INNER JOIN dbo.OrderDetails AS od
            ON so.OrderID = od.OrderID
        GROUP BY c.CustomerID, c.CompanyName
        ORDER BY TotalRevenue DESC;
    END
END;
GO

-- Test:
-- EXEC dbo.GetCustomersByMinimumRevenue @MinimumRevenue = 50000;
-- GO

-- VIEW: Customer sales summary
CREATE OR ALTER VIEW dbo.vw_CustomerSalesSummary
AS
SELECT
    c.CustomerID,
    c.CompanyName,
    COUNT(DISTINCT so.OrderID) AS TotalOrders,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS TotalRevenue,
    ROUND(
        SUM(od.UnitPrice * od.Quantity * (1 - od.Discount))
        / COUNT(DISTINCT so.OrderID),
        2
    ) AS AverageOrderValue
FROM dbo.Customer AS c
INNER JOIN dbo.SalesOrder AS so
    ON c.CustomerID = so.CustomerID
INNER JOIN dbo.OrderDetails AS od
    ON so.OrderID = od.OrderID
GROUP BY c.CustomerID, c.CompanyName;
GO

-- Test:
-- SELECT * FROM dbo.vw_CustomerSalesSummary ORDER BY TotalRevenue DESC;
-- GO

-- VISUALIZATION QUERY: Monthly sales revenue trend
SELECT
    YEAR(so.OrderDate) AS SalesYear,
    MONTH(so.OrderDate) AS SalesMonth,
    DATENAME(MONTH, so.OrderDate) AS MonthName,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS MonthlyRevenue
FROM dbo.SalesOrder AS so
INNER JOIN dbo.OrderDetails AS od
    ON so.OrderID = od.OrderID
GROUP BY
    YEAR(so.OrderDate),
    MONTH(so.OrderDate),
    DATENAME(MONTH, so.OrderDate)
ORDER BY SalesYear, SalesMonth;
GO
