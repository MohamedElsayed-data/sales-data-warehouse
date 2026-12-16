USE SalesDW;
GO

CREATE TABLE dim.DimCustomer (
    CustomerKey   INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID    NVARCHAR(20)  NOT NULL,
    CustomerName  NVARCHAR(100) NULL,
    Segment       NVARCHAR(50)  NULL,
    CONSTRAINT UQ_DimCustomer_CustomerID UNIQUE (CustomerID)
);

CREATE TABLE dim.DimProduct (
    ProductKey    INT IDENTITY(1,1) PRIMARY KEY,
    ProductID     NVARCHAR(30)  NOT NULL,
    ProductName   NVARCHAR(255) NULL,
    Category      NVARCHAR(50)  NULL,
    SubCategory   NVARCHAR(50)  NULL,
    CONSTRAINT UQ_DimProduct_ProductID UNIQUE (ProductID)
);

CREATE TABLE dim.DimShipMode (
    ShipModeKey   INT IDENTITY(1,1) PRIMARY KEY,
    ShipMode      NVARCHAR(50) NOT NULL,
    CONSTRAINT UQ_DimShipMode_ShipMode UNIQUE (ShipMode)
);

CREATE TABLE dim.DimLocation (
    LocationKey   INT IDENTITY(1,1) PRIMARY KEY,
    City          NVARCHAR(50) NULL,
    State         NVARCHAR(50) NULL,
    Region        NVARCHAR(50) NULL,
    PostalCode    NVARCHAR(20) NULL,
    CONSTRAINT UQ_DimLocation_Natural UNIQUE (City, State, PostalCode, Region)
);

CREATE TABLE dim.DimDate (
    DateKey       INT PRIMARY KEY,
    FullDate      DATE NOT NULL,
    YearNo        INT  NOT NULL,
    QuarterNo     INT  NOT NULL,
    MonthNo       INT  NOT NULL,
    MonthName     NVARCHAR(20) NOT NULL,
    DayOfMonth    INT  NOT NULL,
    DayName       NVARCHAR(20) NOT NULL,
    CONSTRAINT UQ_DimDate_FullDate UNIQUE (FullDate)
);

CREATE TABLE fact.FactSales (
    SalesKey      BIGINT IDENTITY(1,1) PRIMARY KEY,
    OrderID       NVARCHAR(30) NOT NULL,
    CustomerKey   INT NOT NULL,
    ProductKey    INT NOT NULL,
    DateKey       INT NOT NULL,
    ShipModeKey   INT NOT NULL,
    LocationKey   INT NOT NULL,
    Sales         DECIMAL(18,4) NOT NULL,
    Quantity      INT NOT NULL,
    Discount      DECIMAL(9,4)  NOT NULL,
    Profit        DECIMAL(18,4) NOT NULL,
    CONSTRAINT FK_FactSales_DimCustomer FOREIGN KEY (CustomerKey) REFERENCES dim.DimCustomer(CustomerKey),
    CONSTRAINT FK_FactSales_DimProduct  FOREIGN KEY (ProductKey)  REFERENCES dim.DimProduct(ProductKey),
    CONSTRAINT FK_FactSales_DimDate     FOREIGN KEY (DateKey)     REFERENCES dim.DimDate(DateKey),
    CONSTRAINT FK_FactSales_DimShipMode FOREIGN KEY (ShipModeKey) REFERENCES dim.DimShipMode(ShipModeKey),
    CONSTRAINT FK_FactSales_DimLocation FOREIGN KEY (LocationKey) REFERENCES dim.DimLocation(LocationKey)
);
GO

CREATE TABLE stg.Orders (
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
GO
