SET NOCOUNT ON; SET QUOTED_IDENTIFIER ON; SET DATEFORMAT mdy; SET XACT_ABORT ON;
IF DB_NAME() <> N'Northwind' THROW 50001, 'Connect to Northwind first.', 1;
IF (SELECT COUNT_BIG(*) FROM dbo.[Shipper]) <> 0 THROW 50002, 'Unexpected starting row count; stop and check previous steps.', 1;
BEGIN TRY
BEGIN TRANSACTION;
SET IDENTITY_INSERT dbo.[Shipper] ON;
INSERT INTO dbo.[Shipper]("ShipperID","CompanyName","Phone") VALUES(1,'Speedy Express','(503) 555-9831');
INSERT INTO dbo.[Shipper]("ShipperID","CompanyName","Phone") VALUES(2,'United Package','(503) 555-3199');
INSERT INTO dbo.[Shipper]("ShipperID","CompanyName","Phone") VALUES(3,'Federal Shipping','(503) 555-9931');
SET IDENTITY_INSERT dbo.[Shipper] OFF;
IF (SELECT COUNT_BIG(*) FROM dbo.[Shipper]) <> 3 THROW 50003, 'Unexpected ending row count.', 1;

COMMIT TRANSACTION;
END TRY
BEGIN CATCH
IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
THROW;
END CATCH;
