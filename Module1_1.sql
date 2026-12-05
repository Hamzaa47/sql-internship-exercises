/*Exercise 1
Using FactInternetSales tables for each Sales Territory Key Find
1. Total Sales Amount
2. Total Transactions
3. Average Sales Amount
4. Maximum Sales Amount
5. Minimum Sales Amount */
SELECT *
FROM   FactInternetSales;

SELECT   SalesTerritoryKey,
         SUM(SalesAmount) AS Total_Sales_Amount,
         COUNT(*) AS Total_Transactions,
         AVG(SalesAmount) AS AvgSalesAmount,
         MAX(SalesAmount) AS MaxSalesAmount,
         MIN(SalesAmount) AS MinSalesAmount
FROM     FactInternetSales
GROUP BY SalesTerritoryKey
ORDER BY SalesTerritoryKey; 
/*
Exercises 2 
Modify the SQL code from Exercise 1 to find per each Customer Key and Product Key the 
same result. 
*/

SELECT   CustomerKey,
         ProductKey,
         SUM(SalesAmount) AS Total_Sales_Amount,
         COUNT(*) AS Total_Transactions,
         AVG(SalesAmount) AS AvgSalesAmount,
         MAX(SalesAmount) AS MaxSalesAmount,
         MIN(SalesAmount) AS MinSalesAmount
FROM     FactInternetSales
GROUP BY CustomerKey, ProductKey
ORDER BY CustomerKey, ProductKey; 
/*
Exercises 3
Your manager is complaining about duplicate Employee names present in the table names 
Employees. Identify the Employee IDs which have same attributes and how many times the 
duplicate value has been inserted.
*/

SELECT   FirstName,
         LastName,
         Email,
         Department,
         COUNT(*) AS DuplicateCount
FROM     Employees
GROUP BY FirstName, LastName, Email, Department
HAVING   COUNT(*) > 1; 
/*
Exercises 4
Using FactInternetSales your manager is interested in finding all the customers who 
ordered more than 5 Unique Products in 2014 to see which customers are interested in 
more than 5 products your company oAers.
*/

SELECT   CustomerKey,
         COUNT(DISTINCT ProductKey) AS TotalUniqueProducts
FROM     FactInternetSales
WHERE    OrderDateKey >= 20140101
         AND OrderDateKey < 20150000
GROUP BY CustomerKey
HAVING   COUNT(DISTINCT ProductKey) > 5
ORDER BY TotalUniqueProducts; 
/*
Exercise 5
Your manager is interested in comparing how each product has performed across United 
Kingdom, Germany & France in Europe. He needs to see each product sales spread across 
these countries, side by side. Use table named EuropeanSales to produce the following 
result.  
*/

SELECT   EnglishProductName,
         SalesTerritoryGroup,
         SUM(CASE WHEN SalesTerritoryCountry = 'Germany' THEN TotalSales END) AS GermanyTotalSales,
         SUM(CASE WHEN SalesTerritoryCountry = 'United Kingdom' THEN TotalSales END) AS UKTotalSales,
         SUM(CASE WHEN SalesTerritoryCountry = 'France' THEN TotalSales END) AS FranceTotalSales
FROM     EuropeanSales
GROUP BY EnglishProductName, SalesTerritoryGroup;