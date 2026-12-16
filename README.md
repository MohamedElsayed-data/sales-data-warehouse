# Sales Data Warehouse & Analysis


![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-blue) ![ETL](https://img.shields.io/badge/ETL-SSIS-green) ![Model](https://img.shields.io/badge/model-star%20schema-orange)

A sales data analysis project built on a small data warehouse in SQL Server. I took a raw sales file, loaded it into a staging table with SSIS, and modelled it into a star schema so I could answer business questions with SQL instead of guessing.

![Star schema](star-schema.jpeg)

## What I built

- **7 tables**: a staging table (`stg.Orders`), five dimension tables and one fact table.
- **An SSIS package** that reads the raw orders table (`Sales.dbo.Orders`), loads it into staging, then calls a stored procedure that rebuilds the star schema.
- **A stored procedure** (`usp_LoadWarehouse`) that rebuilds the whole warehouse inside a single transaction, so a failure halfway leaves the warehouse untouched. It also refuses to run on empty staging, checks that every staging row reached the fact table with the same Sales and Profit totals, and reseeds the identity columns so the surrogate keys come out identical on every reload.
- **Five analysis queries** that answer the questions below.

## Schema

One fact table and five dimensions:

```
stg.Orders        raw staging, 9,994 rows
      |
      v
fact.FactSales    9,994 rows
   DateKey, CustomerKey, ProductKey, LocationKey, ShipModeKey
   Sales, Quantity, Discount, Profit

dim.DimDate       1,458 rows
dim.DimCustomer   793
dim.DimProduct    1,862
dim.DimLocation   632
dim.DimShipMode   4
```

## Before you run it

- SQL Server with a local default instance: the package connects to `Data Source=.`.
- Visual Studio with the SQL Server Integration Services extension, to open the package.
- The Tableau Sample Superstore CSV (the Orders sheet), 9,994 rows.

The source table keeps the CSV's original column names (`[Row ID]`, `[Order ID]`, `[Sub-Category]`, ...). The package maps them to the clean names in `stg.Orders`, so leave them exactly as they are.

## How it runs

1. `create_source_table.sql` creates the `Sales` database and the raw `dbo.Orders` table. Import the Superstore CSV into it: SSMS > right-click the `Sales` database > Tasks > Import Flat File, target `dbo.Orders`, tick "Use existing table". It should land 9,994 rows.
2. `create_database.sql` creates the `SalesDW` database and the `stg`, `dim` and `fact` schemas.
3. `create_tables.sql` creates staging, the dimensions and the fact table.
4. `usp_LoadWarehouse.sql` creates the stored procedure that rebuilds the warehouse. Run it **before** the SSIS package, because the package calls it.
5. The SSIS package reads `Sales.dbo.Orders`, loads it into `stg.Orders`, then executes `dbo.usp_LoadWarehouse`. Both connections point at the local default instance (`Data Source=.`); change them if your instance is named.
6. `analysis_queries.sql` holds the analysis queries. Run them after a load.

The load is a *full reload*: staging is truncated, then the procedure deletes the fact and the dimensions and rebuilds them. It is not an incremental load, which keeps it simple and repeatable at this size.

## Questions and findings

**1. Which category sells the most, and which earns the most?**
Technology leads on both: 836k in sales and 145k in profit.

**2. Is sales volume the same as profitability?**
No. Furniture sells almost as much as Technology (742k) but earns only 18k. Its margin is 2.49% against Technology's 17.40%.

**3. Why is Furniture so weak?**
It is not the whole category. Two sub-categories are losing money: Tables (-17,725) and Bookcases (-3,473). Without Tables, Furniture would have earned about 36k.

**4. Is discounting the cause?**
It tracks it closely. Sold at full price, Tables makes money: 72 order lines, +13,276 profit. Every discount band loses money, and the 21-40% band is the worst at -19,589 over 129 order lines. That is a strong association, but it is a correlation in the data, not proof that the discount alone causes the loss.

**5. Does the monthly sales trend match the profit trend?**

No. Sales grow across the four years: 14.2k in January 2014, 44.3k in May 2017, 118.4k in November 2017 (+52% on October). Profit does not follow the same line. January 2014 sold 14.2k and lost 2,450. March 2014 sold 55.7k but earned only 499, a 0.9% margin. And in 2017, September sold 87.9k for 11.0k profit while November sold 118.4k for 9.7k.

Comparing January 2014 with November 2017 spans different years, so part of that gap is seasonal. The September against November 2017 comparison stays inside one year, and the pattern still holds there: the bigger month earned less.

**Takeaway:** sales volume hides the real story. The Furniture problem is the discount policy on Tables, and the monthly view shows the same pattern: the months that sell the most are not the months that earn the most.

## Tools

SQL Server, T-SQL, SSMS, SSIS.

## Data

Tableau Sample Superstore, a public dataset. No company or client data is used.
