USE SalesDW;
GO

SELECT p.Category, SUM(f.Sales) AS TotalSales, SUM(f.Profit) AS TotalProfit
FROM fact.FactSales f
JOIN dim.DimProduct p ON p.ProductKey = f.ProductKey
GROUP BY p.Category
ORDER BY TotalSales DESC;

SELECT p.Category, SUM(f.Sales) AS TotalSales, SUM(f.Profit) AS TotalProfit,
       ROUND(SUM(f.Profit) * 100.0 / SUM(f.Sales), 2) AS MarginPct
FROM fact.FactSales f
JOIN dim.DimProduct p ON p.ProductKey = f.ProductKey
GROUP BY p.Category
ORDER BY MarginPct DESC;

SELECT p.Category, p.SubCategory, SUM(f.Sales) AS TotalSales,
       SUM(f.Profit) AS TotalProfit,
       ROUND(SUM(f.Profit) * 100.0 / SUM(f.Sales), 2) AS MarginPct
FROM fact.FactSales f
JOIN dim.DimProduct p ON p.ProductKey = f.ProductKey
GROUP BY p.Category, p.SubCategory
ORDER BY TotalProfit ASC;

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