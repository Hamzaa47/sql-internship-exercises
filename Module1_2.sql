/*
Ex 1
You are given a table named CustomerSales to rank customers based on their sales with 3 
approaches. Your result should look like this 
*/
SELECT *,
       RANK() OVER (ORDER BY TotalSales) AS Rank,
       DENSE_RANK() OVER (ORDER BY TotalSales) AS Rank_V1,
       ROW_NUMBER() OVER (ORDER BY TotalSales) AS Num
FROM   CustomerSales; 

/*
Ex 2
You are provided with a dataset of table named CustomerProductSales and your manager 
has asked you to see  
1. What is the overall Rank of each Product and Customer based on Total Sales 
2. How much each Sale is rank within same customer 
*/

SELECT *,
       DENSE_RANK() OVER (ORDER BY Totalsales DESC) AS OverallSalesRank,
       RANK() OVER (PARTITION BY Customername ORDER BY Totalsales DESC) AS SalesWithinCustomerRank
FROM   CustomerProductSales; 

/*
Ex 3
Using the same dataset from exercise 2 your manager wants to see 
1. Percentage each sale has contributed to the overall Total Sales 
2. Percentage each sale has contributed within Total Sales of a Customer 
*/

SELECT *,
       ROUND(TotalSales * 100 / SUM(TotalSales) OVER (), 0) AS OverallTotalSalesContribution,
       ROUND(TotalSales * 100 / SUM(TotalSales) OVER (PARTITION BY Customername), 0) AS TotalSalesContributionWithinCustomer
FROM   CustomerProductSales; 

/*
Ex 4
Your manager has given you a dataset of yearly sales of some customers and he is 
interested in finding out how much growth a customer has had compared to his previous 
sales. 
*/

SELECT *,
       TotalSales - LAG(TotalSales) OVER (PARTITION BY CustomerName ORDER BY OrderYear) AS GrowthFromPreviousYear
FROM   CustomerYearlySales;