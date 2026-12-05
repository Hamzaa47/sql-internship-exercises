/*
Ex 1
Your manager has requested you provide him with detailed extract of the Total Sales using 
FactInternetSales dataset which he need to present to the finance manager. The key 
attributes are like CustomerKey, ProductKey are irrelevant for Finance, and they would be 
looking into the names of relevant fields.  
*/
SELECT e.[EnglishProductName], cus.[FirstName], cus.[LastName], dO.FullDateAlternateKey OrderDate, dD.FullDateAlternateKey DueDate, dS.FullDateAlternateKey ShipDate, p.[EnglishPromotionName], c.CurrencyName, st.SalesTerritoryRegion, f.[SalesOrderNumber], f.[UnitPrice], f.[SalesAmount]
FROM 
	[dbo].[FactInternetSales] f 
	INNER JOIN [dbo].[DimCustomer] cus ON f.CustomerKey=cus.CustomerKey 
	INNER JOIN [dbo].[DimProduct] e ON f.ProductKey=e.ProductKey 
	INNER JOIN [dbo].[DimPromotion] p ON f.promotionkey=p.promotionkey 
	INNER JOIN [dbo].[DimCurrency] c ON f.currencykey=c.currencykey 
	INNER JOIN [dbo].[DimSalesTerritory] st ON f.salesterritorykey=st.salesterritorykey 
	INNER JOIN DimDate dO ON f.OrderDateKey = dO.DateKey 
	INNER JOIN DimDate dS ON f.ShipDateKey = dS.DateKey  
	INNER JOIN DimDate dD ON f.DueDateKey = dD.DateKey
ORDER BY c.CurrencyName DESC

SELECT * 
FROM DimDate

/* 
Ex 2
Your manager is interested in identifying the Products that a customer never ordered so 
that he can ask the production department to stop spending resources on those products. 
You need to provide information about those products to your manager which is available 
in DimProduct table, and their order information is available in FactInternetSales table. 
*/
SELECT p.[ProductKey], p.[ProductAlternateKey], p.[EnglishProductName],  p.[Color], p.[SafetyStockLevel], p.[DaysToManufacture]
FROM [dbo].[DimProduct] p LEFT JOIN [dbo].[FactInternetSales] s ON s.[ProductKey]=p.[ProductKey]
WHERE s.SalesOrde rNumber IS NULL
ORDER BY p.[ProductKey]

/*
Ex 3
Your manager has asked you to provide him with the extract of designation of each 
employee along with the designation of his parent and grand parent as well. Using 
DimEmployee table you need to produce following result.  
*/
SELECT e.FirstName + ' ' + e.LastName EmployeeName, e.Title EmployeeTitle, m.FirstName + ' ' + m.LastName ManagerName, m.Title ManagerTitle, g.FirstName + ' ' + g.LastName GrandManagerName, g.Title GrandManagerTitle
FROM [dbo].[DimEmployee] e LEFT JOIN [dbo].[DimEmployee] m ON m.EmployeeKey = e.ParentEmployeeKey LeFT JOIN [dbo].[DimEmployee] g ON g.EmployeeKey = m.ParentEmployeeKey 
WHERE e.Title='Chief Executive Officer'


/*
Ex 4
Your manager has provided you with two datasets having information about products 
purchased in 2011 and 2012 respectively in each dataset. He needs to figure out which 
products were purchased in 2011 but missed out in 2012 along with the products which 
were purchased in 2012 but missed out 2011. You need to ustilize tables named 
CustomerSales2011 for products purchased in 2011 and CustomerSales2012 for products 
purchased in 2012   
*/
SELECT ISNULL(c11.ProductId, c12.ProductId) ProductId, ISNULL(c11.ProductName, c12.ProductName) ProductName,
	CASE 
		WHEN c11.ProductId IS NULL THEN 'Not Purchased in 2011'
		WHEN c12.ProductId IS NULL THEN 'Not Purchased in 2012'
	END AS MissingYear
FROM CustomerSales2011 c11 FULL OUTER JOIN CustomerSales2012 c12 ON c11.Productid=c12.productid
WHERE c12.ProductId IS NOT NULL 