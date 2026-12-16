-- Creates the raw source database that the SSIS package reads from.
-- The package connects to the local default instance and expects a database
-- called Sales, so this script builds it and the dbo.Orders table it reads.
--
-- The column names below are the ORIGINAL Superstore CSV headers, spaces and
-- all. They have to stay that way: the SSIS package maps [Row ID] -> RowID,
-- [Order ID] -> OrderID, [Sub-Category] -> SubCategory and so on into stg.Orders.
-- Renaming them here breaks the package at validation.
--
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
    -- Column names and types match the source CSV exactly as imported,
    -- including Ship Date arriving as text; cleaning happens in the load.
    CREATE TABLE dbo.Orders (
        [Row ID]        FLOAT          NULL,
        [Order ID]      NVARCHAR(255)  NULL,
        [Order Date]    DATETIME       NULL,
        [Ship Date]     NVARCHAR(255)  NULL,
        [Ship Mode]     NVARCHAR(255)  NULL,
        [Customer ID]   NVARCHAR(255)  NULL,
        [Customer Name] NVARCHAR(255)  NULL,
        [Segment]       NVARCHAR(255)  NULL,
        [Location]      NVARCHAR(255)  NULL,
        [State]         NVARCHAR(255)  NULL,
        [Postal Code]   FLOAT          NULL,
        [Region]        NVARCHAR(255)  NULL,
        [Product ID]    NVARCHAR(255)  NULL,
        [Category]      NVARCHAR(255)  NULL,
        [Sub-Category]  NVARCHAR(255)  NULL,
        [Product Name]  NVARCHAR(255)  NULL,
        [Sales]         FLOAT          NULL,
        [Quantity]      FLOAT          NULL,
        [Discount]      FLOAT          NULL,
        [Profit]        FLOAT          NULL
    );
END;
GO

-- After running this, load the Superstore CSV into Sales.dbo.Orders:
--   SSMS > right-click the Sales database > Tasks > Import Flat File...
--   File: the Superstore CSV. Table: dbo.Orders. Tick "Use existing table".
-- Then check the row count:
--   SELECT COUNT(*) FROM Sales.dbo.Orders;   -- expect 9,994
