# Sales Data Warehouse & Analysis


![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-blue) ![ETL](https://img.shields.io/badge/ETL-SSIS-green) ![Model](https://img.shields.io/badge/model-star%20schema-orange)

A sales data analysis project built on a small data warehouse in SQL Server. I imported a raw sales file into a source table, loaded it into a staging table with SSIS, and modelled it as a star schema so I could answer business questions with SQL instead of guessing.

![Star schema](star-schema.jpeg)

## What I built

- **7 warehouse tables** in `SalesDW`: a staging table (`stg.Orders`), five dimension tables and one fact table, plus the raw source table `Sales.dbo.Orders` that SSIS reads from.
- **An SSIS package** that reads the raw orders table (`Sales.dbo.Orders`), loads it into staging, then calls a stored procedure that rebuilds the star schema.
- **A stored procedure** (`usp_LoadWarehouse`) that rebuilds the whole warehouse inside a single transaction, so a failure halfway leaves the warehouse untouched. It also refuses to run on empty staging, checks that every staging row reached the fact table with matching Sales and Profit totals (within a cent, to allow for float-to-decimal rounding), and reseeds the identity columns so the surrogate keys come out identical on every reload.
- **Five analysis queries** that answer the questions below.

## Schema

One fact table and five dimensions:

```
stg.Orders        raw staging, 9,994 rows
      |
      v
fact.FactSales    9,994 rows
   OrderID
   DateKey, CustomerKey, ProductKey, LocationKey, ShipModeKey
   Sales, Quantity, Discount, Profit

dim.DimDate       1,458 rows
dim.DimCustomer   793
dim.DimProduct    1,862
dim.DimLocation   632
dim.DimShipMode   4
```

### How the pipeline runs

The SSIS package runs three steps in order. The Control Flow is deliberately thin: it orchestrates the load, while the transformation is done in T-SQL inside the stored procedure.

![Control Flow](control-flow.jpeg)

1. Truncate Staging - clears stg.Orders so every run is a full reload with no duplicates.
2. Load Orders into Staging - copies the raw source table as is.
3. Rebuild Warehouse - calls usp_LoadWarehouse, which rebuilds the dimensions and the fact table in a single transaction.

The Data Flow is a straight copy from the source table into staging, with no transformations:

![Data Flow](data-flow.jpeg)

This is an ELT design, not ETL. Transformation happens in T-SQL inside the stored procedure rather than in SSIS components. That keeps the package simple and puts the business logic in one place that is version-controlled with the rest of the SQL.

## Prerequisites

- SQL Server (local default instance) with SSMS, and Visual Studio with the SQL Server Integration Services Projects extension to open `SalesDWH/SalesDWH.slnx` and run `Package.dtsx`.
- The package connects with the `MSOLEDBSQL19.1` provider and Windows authentication (Integrated Security) through two connection managers, `LocalHost.Sales` and `LocalHost.SalesDW`, both pointing at `Data Source=.`. Update them if your instance is named differently.
- The Tableau Sample Superstore CSV (the Orders sheet), 9,994 rows, with these 20 columns, in order: Row ID, Order ID, Order Date, Ship Date, Ship Mode, Customer ID, Customer Name, Segment, Location, State, Postal Code, Region, Product ID, Category, Sub-Category, Product Name, Sales, Quantity, Discount, Profit. Note that `Location` combines country and city in one field, in the format `Country, City`.

The source table keeps the CSV's original column names (`[Row ID]`, `[Order ID]`, `[Sub-Category]`, ...). The package maps them to the clean names in `stg.Orders`, so leave them exactly as they are.

## How it runs

1. `create_source_table.sql` creates the `Sales` database and the raw `dbo.Orders` table. Import the Superstore CSV into it: SSMS > right-click the `Sales` database > Tasks > Import Flat File, target `dbo.Orders`, tick "Use existing table". It should land 9,994 rows.
2. `create_database.sql` creates the `SalesDW` database and the `stg`, `dim` and `fact` schemas.
3. `create_tables.sql` creates staging, the dimensions and the fact table.
4. `usp_LoadWarehouse.sql` creates the stored procedure that rebuilds the warehouse. Run it **before** the SSIS package, because the package calls it.
5. The SSIS package reads `Sales.dbo.Orders`, loads it into `stg.Orders`, then executes `dbo.usp_LoadWarehouse`.
6. `analysis_queries.sql` holds the analysis queries. Run them after a load.

The load is a *full reload*: staging is truncated, then the procedure deletes the fact and the dimensions and rebuilds them. It is not an incremental load, which keeps it simple and repeatable at this size.

Note: the `SalesDW` setup scripts assume a fresh instance and are not re-runnable as written; the load itself is repeatable. Ship Date, Row ID and the country part of `Location` are carried into staging but not modelled in the star schema, which is built around order date.

## Questions and findings

**1. Which category sells the most, and which earns the most?**
Technology leads on both: 836k in sales and 145k in profit.

**2. Is sales volume the same as profitability?**
No. Furniture sells almost as much as Technology (742k) but earns only 18k. Its margin is 2.49% against Technology's 17.40%.

**3. Why is Furniture so weak?**
It is not the whole category. Two sub-categories are losing money: Tables (-17,725) and Bookcases (-3,473). Without Tables, Furniture would have earned about 36k.

**4. Is discounting the cause?**
It tracks it closely. Sold at full price, Tables makes money: 72 order lines, +13,276 profit. Every discounted band loses money, and the 21-40% band is the worst at -19,589 over 129 order lines. That is a strong association, but it is a correlation in the data, not proof that the discount alone causes the loss.

**5. Does the monthly sales trend match the profit trend?**

No. Sales grow across the four years: 14.2k in January 2014, 44.3k in May 2017, 118.4k in November 2017 (+52% on October). Profit does not follow the same line. January 2014 sold 14.2k and lost 2,450. March 2014 sold 55.7k but earned only 499, a 0.9% margin. And in 2017, September sold 87.9k for 11.0k profit while November sold 118.4k for 9.7k.

Comparing January 2014 with November 2017 spans different years, so part of that gap is seasonal. The September against November 2017 comparison stays inside one year, and the pattern still holds there: the bigger month earned less.

**Takeaway:** sales volume hides the real story. The Furniture problem tracks discounting on Tables closely, and the monthly view shows the same pattern: the months that sell the most are not the months that earn the most.

## Tools

SQL Server, T-SQL, SSMS, SSIS.

## Data

Tableau Sample Superstore, a public dataset. No company or client data is used.
