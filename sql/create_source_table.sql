-- Creates the raw source database that the SSIS package reads from.
-- The package connects to the local default instance and expects a database
-- called Sales, so this script builds it and the dbo.Orders table it reads.
-- Safe to re-run: it only creates what is missing.
USE master;
GO

IF DB_ID('Sales') IS NULL
    CREATE DATABASE Sales;
GO

USE Sales;
GO

IF OBJECT_ID('dbo.Orders', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Orders (
        RowID         FLOAT          NULL,
        OrderID       NVARCHAR(255)  NULL,
        OrderDate     DATETIME       NULL,
        ShipDate      NVARCHAR(255)  NULL,
        ShipMode      NVARCHAR(255)  NULL,
        CustomerID    NVARCHAR(255)  NULL,
        CustomerName  NVARCHAR(255)  NULL,
        Segment       NVARCHAR(255)  NULL,
        Location      NVARCHAR(255)  NULL,
        State         NVARCHAR(255)  NULL,
        PostalCode    FLOAT          NULL,
        Region        NVARCHAR(255)  NULL,
        ProductID     NVARCHAR(255)  NULL,
        Category      NVARCHAR(255)  NULL,
        SubCategory   NVARCHAR(255)  NULL,
        ProductName   NVARCHAR(255)  NULL,
        Sales         FLOAT          NULL,
        Quantity      FLOAT          NULL,
        Discount      FLOAT          NULL,
        Profit        FLOAT          NULL
    );
END;
GO

-- After running this, load the Superstore CSV into Sales.dbo.Orders:
--   SSMS > right-click the Sales database > Tasks > Import Flat File...
--   File: the Superstore CSV. Table: dbo.Orders. Tick "Use existing table".
-- Then check the row count:
--   SELECT COUNT(*) FROM Sales.dbo.Orders;   -- expect 9,994
