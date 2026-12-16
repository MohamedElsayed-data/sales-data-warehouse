USE SalesDW;
GO

-- Q1: Which product category sells the most, and which earns the most?
SELECT p.Category, SUM(f.Sales) AS TotalSales, SUM(f.Profit) AS TotalProfit
FROM fact.FactSales f
JOIN dim.DimProduct p ON p.ProductKey = f.ProductKey
GROUP BY p.Category
ORDER BY TotalSales DESC;
GO

-- Q2: Is sales volume the same as profitability? (compare margin, not just totals)
SELECT p.Category, SUM(f.Sales) AS TotalSales, SUM(f.Profit) AS TotalProfit,
       ROUND(SUM(f.Profit) * 100.0 / SUM(f.Sales), 2) AS MarginPct
FROM fact.FactSales f
JOIN dim.DimProduct p ON p.ProductKey = f.ProductKey
GROUP BY p.Category
ORDER BY MarginPct DESC;
GO

-- Q3: Which sub-categories actually lose money?
SELECT p.Category, p.SubCategory, SUM(f.Sales) AS TotalSales,
       SUM(f.Profit) AS TotalProfit,
       ROUND(SUM(f.Profit) * 100.0 / SUM(f.Sales), 2) AS MarginPct
FROM fact.FactSales f
JOIN dim.DimProduct p ON p.ProductKey = f.ProductKey
GROUP BY p.Category, p.SubCategory
ORDER BY TotalProfit ASC;
GO

-- Q4: For Tables, how does the discount band affect profit?
SELECT CASE WHEN f.Discount = 0 THEN '0%'
            WHEN f.Discount <= 0.20 THEN '1-20%'
            WHEN f.Discount <= 0.40 THEN '21-40%'
            ELSE '40%+' END AS DiscountBand,
       COUNT(*) AS [Order Lines], SUM(f.Sales) AS TotalSales, SUM(f.Profit) AS TotalProfit
FROM fact.FactSales f
JOIN dim.DimProduct p ON p.ProductKey = f.ProductKey
WHERE p.SubCategory = 'Tables'
GROUP BY CASE WHEN f.Discount = 0 THEN '0%'
              WHEN f.Discount <= 0.20 THEN '1-20%'
              WHEN f.Discount <= 0.40 THEN '21-40%'
              ELSE '40%+' END
ORDER BY DiscountBand;
GO

-- Q5: How do sales and profit move month over month, and is there a trend?
-- Uses dim.DimDate (the date dimension) plus LAG and a running total.
WITH MonthlySales AS (
    SELECT d.YearNo,
           d.MonthNo,
           d.MonthName,
           SUM(f.Sales)  AS TotalSales,
           SUM(f.Profit) AS TotalProfit
    FROM fact.FactSales f
    JOIN dim.DimDate d ON d.DateKey = f.DateKey
    GROUP BY d.YearNo, d.MonthNo, d.MonthName
),
WithPrevious AS (
    SELECT *,
           LAG(TotalSales) OVER (ORDER BY YearNo, MonthNo) AS PrevMonthSales
    FROM MonthlySales
)
SELECT YearNo,
       MonthNo,
       MonthName,
       TotalSales,
       TotalProfit,
       PrevMonthSales,
       ROUND((TotalSales - PrevMonthSales) * 100.0 / NULLIF(PrevMonthSales, 0), 2) AS MoMChangePct,
       SUM(TotalSales) OVER (ORDER BY YearNo, MonthNo
                             ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS RunningTotalSales
FROM WithPrevious
ORDER BY YearNo, MonthNo;
GO
