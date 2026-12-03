SELECT 'Category' AS TableName, COUNT_BIG(*) AS ActualRows, 8 AS ExpectedRows FROM dbo.[Category]
UNION ALL
SELECT 'Customer' AS TableName, COUNT_BIG(*) AS ActualRows, 91 AS ExpectedRows FROM dbo.[Customer]
UNION ALL
SELECT 'Employee' AS TableName, COUNT_BIG(*) AS ActualRows, 9 AS ExpectedRows FROM dbo.[Employee]
UNION ALL
SELECT 'Shipper' AS TableName, COUNT_BIG(*) AS ActualRows, 3 AS ExpectedRows FROM dbo.[Shipper]
UNION ALL
SELECT 'Supplier' AS TableName, COUNT_BIG(*) AS ActualRows, 29 AS ExpectedRows FROM dbo.[Supplier]
UNION ALL
SELECT 'Product' AS TableName, COUNT_BIG(*) AS ActualRows, 77 AS ExpectedRows FROM dbo.[Product]
UNION ALL
SELECT 'SalesOrder' AS TableName, COUNT_BIG(*) AS ActualRows, 830 AS ExpectedRows FROM dbo.[SalesOrder]
UNION ALL
SELECT 'OrderDetails' AS TableName, COUNT_BIG(*) AS ActualRows, 2155 AS ExpectedRows FROM dbo.[OrderDetails];

SELECT name, is_disabled, is_not_trusted FROM sys.foreign_keys WHERE parent_object_id IN (SELECT object_id FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo'));
