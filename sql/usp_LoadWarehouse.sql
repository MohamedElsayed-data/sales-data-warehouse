CREATE OR ALTER PROCEDURE dbo.usp_LoadWarehouse
AS
BEGIN
  SET NOCOUNT ON;
  SET XACT_ABORT ON;

  BEGIN TRY
    BEGIN TRANSACTION;

    -- Guard: refuse to wipe the warehouse if staging is empty
    IF NOT EXISTS (SELECT 1 FROM stg.Orders)
    BEGIN
      RAISERROR('stg.Orders is empty - load aborted, warehouse left untouched.', 16, 1);
    END;

    DELETE FROM fact.FactSales;
    DELETE FROM dim.DimDate;
    DELETE FROM dim.DimProduct;
    DELETE FROM dim.DimCustomer;
    DELETE FROM dim.DimLocation;
    DELETE FROM dim.DimShipMode;

    INSERT INTO dim.DimShipMode (ShipMode)
    SELECT DISTINCT ShipMode FROM stg.Orders;

    INSERT INTO dim.DimCustomer (CustomerID, CustomerName, Segment)
    SELECT CustomerID, MAX(CustomerName), MAX(Segment)
    FROM stg.Orders GROUP BY CustomerID;

    INSERT INTO dim.DimLocation (City, State, PostalCode, Region)
    SELECT DISTINCT SUBSTRING(Location, CHARINDEX(', ', Location) + 2, 100),
           State, PostalCode, Region
    FROM stg.Orders;

    INSERT INTO dim.DimProduct (ProductID, ProductName, Category, SubCategory)
    SELECT ProductID, MAX(ProductName), MAX(Category), MAX(SubCategory)
    FROM stg.Orders GROUP BY ProductID;

    WITH Dates AS (
      SELECT CAST(MIN(OrderDate) AS date) AS d, CAST(MAX(OrderDate) AS date) AS mx
      FROM stg.Orders
      UNION ALL
      SELECT DATEADD(DAY, 1, d), mx FROM Dates WHERE d < mx
    )
    INSERT INTO dim.DimDate (DateKey, FullDate, YearNo, QuarterNo, MonthNo, MonthName, DayOfMonth, DayName)
    SELECT YEAR(d) * 10000 + MONTH(d) * 100 + DAY(d), d, YEAR(d), DATEPART(QUARTER, d),
           MONTH(d), DATENAME(MONTH, d), DAY(d), DATENAME(WEEKDAY, d)
    FROM Dates
    OPTION (MAXRECURSION 0);

    INSERT INTO fact.FactSales
      (OrderID, CustomerKey, ProductKey, DateKey, ShipModeKey, LocationKey,
       Sales, Quantity, Discount, Profit)
    SELECT s.OrderID, c.CustomerKey, p.ProductKey,
           YEAR(s.OrderDate) * 10000 + MONTH(s.OrderDate) * 100 + DAY(s.OrderDate),
           sm.ShipModeKey, l.LocationKey,
           s.Sales, s.Quantity, s.Discount, s.Profit
    FROM stg.Orders s
    JOIN dim.DimCustomer c ON c.CustomerID = s.CustomerID
    JOIN dim.DimProduct p ON p.ProductID = s.ProductID
    JOIN dim.DimShipMode sm ON sm.ShipMode = s.ShipMode
    JOIN dim.DimLocation l
      ON l.City = SUBSTRING(s.Location, CHARINDEX(', ', s.Location) + 2, 100)
     AND l.State = s.State AND l.PostalCode = s.PostalCode AND l.Region = s.Region;

    -- Reconciliation: the INNER JOINs above drop rows silently, so compare counts
    DECLARE @stgRows  INT = (SELECT COUNT(*) FROM stg.Orders);
    DECLARE @factRows INT = (SELECT COUNT(*) FROM fact.FactSales);

    IF @stgRows <> @factRows
    BEGIN
      RAISERROR('Row count mismatch: stg.Orders has %d rows but fact.FactSales has %d. Load rolled back.', 16, 1, @stgRows, @factRows);
    END;

    COMMIT TRANSACTION;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
  END CATCH
END;
GO
