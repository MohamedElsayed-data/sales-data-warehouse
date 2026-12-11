# Sales Data Warehouse & Analysis


![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-blue) ![ETL](https://img.shields.io/badge/ETL-SSIS-green) ![Model](https://img.shields.io/badge/model-star%20schema-orange)

A sales data analysis project built on a small data warehouse in SQL Server. I took a raw sales file, loaded it into a staging table with SSIS, and modelled it into a star schema so I could answer business questions with SQL instead of guessing.

![Star schema](star-schema.jpeg)

## What I built

- **7 tables**: a staging table (`stg.Orders`), five dimension tables and one fact table.
- **An SSIS package** that loads the source file into staging, then calls a stored procedure that rebuilds the star schema.
- **A stored procedure** (`usp_LoadWarehouse`) that rebuilds the whole warehouse inside a single transaction, so a failure halfway leaves the warehouse untouched.
- **Four analysis queries** that answer the questions below.
  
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

## How it runs

1. `create_database.sql` creates the databases.
2. `create_tables.sql` creates staging, the dimensions and the fact table.
3. The SSIS package loads the source file into `stg.Orders`, then executes `dbo.usp_LoadWarehouse`.
4. analysis_queries.sql holds the analysis queries.

The load is a *full reload*: staging is truncated, then the procedure deletes the fact and the dimensions and rebuilds them. It is not an incremental load, which keeps it simple and repeatable at this size.

## Questions and findings

**1. Which category sells the most, and which earns the most?**
Technology leads on both: 836k in sales and 145k in profit.

**2. Is sales volume the same as profitability?**
No. Furniture sells almost as much as Technology (742k) but earns only 18k. Its margin is 2.49% against Technology's 17.40%.

**3. Why is Furniture so weak?**
It is not the whole category. Two sub-categories are losing money: Tables (-17,725) and Bookcases (-3,473). Without Tables, Furniture would have earned about 36k.

**4. Is discounting the cause?**
For Tables, yes. Sold at full price it makes money: 72 orders, +13,276 profit. Every discount band loses money, and the 21-40% band is the worst at -19,589 over 129 orders.

**Takeaway:** the problem is not the Furniture category as a whole, it is the discount policy on Tables.

## Tools

SQL Server, T-SQL, SSMS, SSIS.

## Data

Tableau Sample Superstore, a public dataset. No company or client data is used.
5. `analysis_queries.sql` holds the analysis queries.

The load is a **full reload**: staging is truncated, then the procedure deletes the fact and the dimensions and rebuilds them. It is not an incremental load, which keeps it simple and repeatable at this size.
