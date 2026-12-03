SET NOCOUNT ON; SET QUOTED_IDENTIFIER ON; SET DATEFORMAT mdy; SET XACT_ABORT ON;
IF DB_NAME() <> N'Northwind' THROW 50001, 'Connect to Northwind first.', 1;
IF EXISTS (SELECT 1 FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo') AND name IN (N'Category',N'Customer',N'Employee',N'Shipper',N'Supplier',N'Product',N'SalesOrder',N'OrderDetails')) THROW 50002, 'Existing Northwind tables detected; no changes made.', 1;

BEGIN TRY
BEGIN TRANSACTION;
CREATE TABLE dbo."Employee" (
	"EmployeeID" "int" IDENTITY (1, 1) NOT NULL ,
	"LastName" nvarchar (20) NOT NULL ,
	"FirstName" nvarchar (10) NOT NULL ,
	"Title" nvarchar (30) NULL ,
	"TitleOfCourtesy" nvarchar (25) NULL ,
	"BirthDate" "datetime" NULL ,
	"HireDate" "datetime" NULL ,
	"Address" nvarchar (60) NULL ,
	"City" nvarchar (15) NULL ,
	"Region" nvarchar (15) NULL ,
	"PostalCode" nvarchar (10) NULL ,
	"Country" nvarchar (15) NULL ,
	"HomePhone" nvarchar (24) NULL ,
	"Extension" nvarchar (4) NULL ,
	"Photo" varbinary(max) NULL ,
	"Notes" nvarchar(max) NULL ,
	"ReportsTo" "int" NULL ,
	"PhotoPath" nvarchar (255) NULL ,
	CONSTRAINT "PK_Employees" PRIMARY KEY  CLUSTERED 
	(
		"EmployeeID"
	),
	CONSTRAINT "FK_Employees_Employees" FOREIGN KEY 
	(
		"ReportsTo"
	) REFERENCES "dbo"."Employee" (
		"EmployeeID"
	),
	CONSTRAINT "CK_Birthdate" CHECK (BirthDate < getdate())
)
;

 CREATE  INDEX "LastName" ON "dbo"."Employee"("LastName")
;

 CREATE  INDEX "PostalCode" ON "dbo"."Employee"("PostalCode")
;

CREATE TABLE dbo."Category" (
	"CategoryID" "int" IDENTITY (1, 1) NOT NULL ,
	"CategoryName" nvarchar (15) NOT NULL ,
	"Description" nvarchar(max) NULL ,
	"Picture" varbinary(max) NULL ,
	CONSTRAINT "PK_Categories" PRIMARY KEY  CLUSTERED 
	(
		"CategoryID"
	)
)
;

 CREATE  INDEX "CategoryName" ON "dbo"."Category"("CategoryName")
;

CREATE TABLE dbo."Customer" (
	"CustomerID" nchar (5) NOT NULL ,
	"CompanyName" nvarchar (40) NOT NULL ,
	"ContactName" nvarchar (30) NULL ,
	"ContactTitle" nvarchar (30) NULL ,
	"Address" nvarchar (60) NULL ,
	"City" nvarchar (15) NULL ,
	"Region" nvarchar (15) NULL ,
	"PostalCode" nvarchar (10) NULL ,
	"Country" nvarchar (15) NULL ,
	"Phone" nvarchar (24) NULL ,
	"Fax" nvarchar (24) NULL ,
	CONSTRAINT "PK_Customers" PRIMARY KEY  CLUSTERED 
	(
		"CustomerID"
	)
)
;

 CREATE  INDEX "City" ON "dbo"."Customer"("City")
;

 CREATE  INDEX "CompanyName" ON "dbo"."Customer"("CompanyName")
;

 CREATE  INDEX "PostalCode" ON "dbo"."Customer"("PostalCode")
;

 CREATE  INDEX "Region" ON "dbo"."Customer"("Region")
;

CREATE TABLE dbo."Shipper" (
	"ShipperID" "int" IDENTITY (1, 1) NOT NULL ,
	"CompanyName" nvarchar (40) NOT NULL ,
	"Phone" nvarchar (24) NULL ,
	CONSTRAINT "PK_Shippers" PRIMARY KEY  CLUSTERED 
	(
		"ShipperID"
	)
)
;

CREATE TABLE dbo."Supplier" (
	"SupplierID" "int" IDENTITY (1, 1) NOT NULL ,
	"CompanyName" nvarchar (40) NOT NULL ,
	"ContactName" nvarchar (30) NULL ,
	"ContactTitle" nvarchar (30) NULL ,
	"Address" nvarchar (60) NULL ,
	"City" nvarchar (15) NULL ,
	"Region" nvarchar (15) NULL ,
	"PostalCode" nvarchar (10) NULL ,
	"Country" nvarchar (15) NULL ,
	"Phone" nvarchar (24) NULL ,
	"Fax" nvarchar (24) NULL ,
	"HomePage" nvarchar(max) NULL ,
	CONSTRAINT "PK_Suppliers" PRIMARY KEY  CLUSTERED 
	(
		"SupplierID"
	)
)
;

 CREATE  INDEX "CompanyName" ON "dbo"."Supplier"("CompanyName")
;

 CREATE  INDEX "PostalCode" ON "dbo"."Supplier"("PostalCode")
;

CREATE TABLE dbo."SalesOrder" (
	"OrderID" "int" IDENTITY (1, 1) NOT NULL ,
	"CustomerID" nchar (5) NULL ,
	"EmployeeID" "int" NULL ,
	"OrderDate" "datetime" NULL ,
	"RequiredDate" "datetime" NULL ,
	"ShippedDate" "datetime" NULL ,
	"ShipVia" "int" NULL ,
	"Freight" "money" NULL CONSTRAINT "DF_Orders_Freight" DEFAULT (0),
	"ShipName" nvarchar (40) NULL ,
	"ShipAddress" nvarchar (60) NULL ,
	"ShipCity" nvarchar (15) NULL ,
	"ShipRegion" nvarchar (15) NULL ,
	"ShipPostalCode" nvarchar (10) NULL ,
	"ShipCountry" nvarchar (15) NULL ,
	CONSTRAINT "PK_Orders" PRIMARY KEY  CLUSTERED 
	(
		"OrderID"
	),
	CONSTRAINT "FK_Orders_Customers" FOREIGN KEY 
	(
		"CustomerID"
	) REFERENCES "dbo"."Customer" (
		"CustomerID"
	),
	CONSTRAINT "FK_Orders_Employees" FOREIGN KEY 
	(
		"EmployeeID"
	) REFERENCES "dbo"."Employee" (
		"EmployeeID"
	),
	CONSTRAINT "FK_Orders_Shippers" FOREIGN KEY 
	(
		"ShipVia"
	) REFERENCES "dbo"."Shipper" (
		"ShipperID"
	)
)
;

 CREATE  INDEX "CustomerID" ON "dbo"."SalesOrder"("CustomerID")
;

 CREATE  INDEX "CustomersOrders" ON "dbo"."SalesOrder"("CustomerID")
;

 CREATE  INDEX "EmployeeID" ON "dbo"."SalesOrder"("EmployeeID")
;

 CREATE  INDEX "EmployeesOrders" ON "dbo"."SalesOrder"("EmployeeID")
;

 CREATE  INDEX "OrderDate" ON "dbo"."SalesOrder"("OrderDate")
;

 CREATE  INDEX "ShippedDate" ON "dbo"."SalesOrder"("ShippedDate")
;

 CREATE  INDEX "ShippersOrders" ON "dbo"."SalesOrder"("ShipVia")
;

 CREATE  INDEX "ShipPostalCode" ON "dbo"."SalesOrder"("ShipPostalCode")
;

CREATE TABLE dbo."Product" (
	"ProductID" "int" IDENTITY (1, 1) NOT NULL ,
	"ProductName" nvarchar (40) NOT NULL ,
	"SupplierID" "int" NULL ,
	"CategoryID" "int" NULL ,
	"QuantityPerUnit" nvarchar (20) NULL ,
	"UnitPrice" "money" NULL CONSTRAINT "DF_Products_UnitPrice" DEFAULT (0),
	"UnitsInStock" "smallint" NULL CONSTRAINT "DF_Products_UnitsInStock" DEFAULT (0),
	"UnitsOnOrder" "smallint" NULL CONSTRAINT "DF_Products_UnitsOnOrder" DEFAULT (0),
	"ReorderLevel" "smallint" NULL CONSTRAINT "DF_Products_ReorderLevel" DEFAULT (0),
	"Discontinued" "bit" NOT NULL CONSTRAINT "DF_Products_Discontinued" DEFAULT (0),
	CONSTRAINT "PK_Products" PRIMARY KEY  CLUSTERED 
	(
		"ProductID"
	),
	CONSTRAINT "FK_Products_Categories" FOREIGN KEY 
	(
		"CategoryID"
	) REFERENCES "dbo"."Category" (
		"CategoryID"
	),
	CONSTRAINT "FK_Products_Suppliers" FOREIGN KEY 
	(
		"SupplierID"
	) REFERENCES "dbo"."Supplier" (
		"SupplierID"
	),
	CONSTRAINT "CK_Products_UnitPrice" CHECK (UnitPrice >= 0),
	CONSTRAINT "CK_ReorderLevel" CHECK (ReorderLevel >= 0),
	CONSTRAINT "CK_UnitsInStock" CHECK (UnitsInStock >= 0),
	CONSTRAINT "CK_UnitsOnOrder" CHECK (UnitsOnOrder >= 0)
)
;

 CREATE  INDEX "CategoriesProducts" ON "dbo"."Product"("CategoryID")
;

 CREATE  INDEX "CategoryID" ON "dbo"."Product"("CategoryID")
;

 CREATE  INDEX "ProductName" ON "dbo"."Product"("ProductName")
;

 CREATE  INDEX "SupplierID" ON "dbo"."Product"("SupplierID")
;

 CREATE  INDEX "SuppliersProducts" ON "dbo"."Product"("SupplierID")
;

CREATE TABLE dbo."OrderDetails" (
	"OrderID" "int" NOT NULL ,
	"ProductID" "int" NOT NULL ,
	"UnitPrice" "money" NOT NULL CONSTRAINT "DF_Order_Details_UnitPrice" DEFAULT (0),
	"Quantity" "smallint" NOT NULL CONSTRAINT "DF_Order_Details_Quantity" DEFAULT (1),
	"Discount" "real" NOT NULL CONSTRAINT "DF_Order_Details_Discount" DEFAULT (0),
	CONSTRAINT "PK_Order_Details" PRIMARY KEY  CLUSTERED 
	(
		"OrderID",
		"ProductID"
	),
	CONSTRAINT "FK_Order_Details_Orders" FOREIGN KEY 
	(
		"OrderID"
	) REFERENCES "dbo"."SalesOrder" (
		"OrderID"
	),
	CONSTRAINT "FK_Order_Details_Products" FOREIGN KEY 
	(
		"ProductID"
	) REFERENCES "dbo"."Product" (
		"ProductID"
	),
	CONSTRAINT "CK_Discount" CHECK (Discount >= 0 and (Discount <= 1)),
	CONSTRAINT "CK_Quantity" CHECK (Quantity > 0),
	CONSTRAINT "CK_UnitPrice" CHECK (UnitPrice >= 0)
)
;

 CREATE  INDEX "OrderID" ON "dbo"."OrderDetails"("OrderID")
;

 CREATE  INDEX "OrdersOrder_Details" ON "dbo"."OrderDetails"("OrderID")
;

 CREATE  INDEX "ProductID" ON "dbo"."OrderDetails"("ProductID")
;


COMMIT TRANSACTION;
END TRY
BEGIN CATCH
IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
THROW;
END CATCH;
