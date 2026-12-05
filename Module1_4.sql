/*
Ex 1
Your manager is Interested in looking what was the first Product each Customer Purchased 
based on Order Date.
*/

-- SubQuery
SELECT EnglishProductName, CustomerName, OrderDate, SalesAmount TotalSales
FROM (
	SELECT
		p.EnglishProductName, 
		c.firstName+' '+c.lastName CustomerName, 
		d.FullDateAlternateKey OrderDate, 
		fis.SalesAmount, 
		ROW_NUMBER() OVER(PARTITION BY c.firstName+' '+c.lastName ORDER BY OrderDate) rnk
	FROM 
		FactInternetSales fis 
		INNER JOIN DimProduct p ON p.ProductKey=fis.ProductKey 
		INNER JOIN DimCustomer c ON c.customerKey=fis.customerkey 
		INNER JOIN DimDate d ON d.datekey=fis.orderdatekey
) t
WHERE rnk=1
ORDER BY CustomerName

-- CTE
WITH FirstSale AS(
	SELECT
		p.EnglishProductName, 
		c.firstName+' '+c.lastName CustomerName, 
		d.FullDateAlternateKey OrderDate, 
		fis.SalesAmount, 
		ROW_NUMBER() OVER(PARTITION BY c.firstName+' '+c.lastName ORDER BY OrderDate) rnk
	FROM 
		FactInternetSales fis 
		INNER JOIN DimProduct p ON p.ProductKey=fis.ProductKey 
		INNER JOIN DimCustomer c ON c.customerKey=fis.customerkey 
		INNER JOIN DimDate d ON d.datekey=fis.orderdatekey
)
SELECT EnglishProductName, CustomerName, OrderDate, SalesAmount TotalSales
FROM 
	   FirstSale
WHERE rnk=1
ORDER BY CustomerName

-- TempTable
SELECT
	p.EnglishProductName, 
	c.firstName+' '+c.lastName CustomerName, 
	d.FullDateAlternateKey OrderDate, 
	fis.SalesAmount, 
	ROW_NUMBER() OVER(PARTITION BY c.firstName+' '+c.lastName ORDER BY OrderDate) rnk
INTO 
	#Temp1
FROM 
	FactInternetSales fis 
	INNER JOIN DimProduct p ON p.ProductKey=fis.ProductKey 
	INNER JOIN DimCustomer c ON c.customerKey=fis.customerkey 
	INNER JOIN DimDate d ON d.datekey=fis.orderdatekey

SELECT EnglishProductName, CustomerName, OrderDate, SalesAmount TotalSales
FROM 
	   #Temp1
WHERE rnk=1
ORDER BY CustomerName

/*
Ex 2
Your manager is looking to find the high value customers which have made more sales than 
the average sales with respect to customers so that they can be given discounts. 
*/

-- SubQuery
SELECT 
	   c.firstName+' '+c.lastName CustomerName, 
	   c.BirthDate, 
	   c.MaritalStatus, 
	   c.Gender, 
	   c.EmailAddress, 
	   c.TotalChildren, 
	   c.EnglishEducation, 
	   c.EnglishOccupation, 
	   c.AddressLine1, 
	   c.Phone,
	   a.TotalSales,
	   a.OverallAverageSales
FROM(
	    
	   SELECT *, 
	   	    AVG(TotalSales) OVER() OverallAverageSales
	   FROM(
	   	    SELECT CustomerKey, 
	   	    	   SUM(SalesAmount) TotalSales  
	   	    FROM 
	   	    	   FactInternetSales
	   	    GROUP BY 
	   	    	   CustomerKey
	   ) t
	) a 
	   INNER JOIN DimCustomer c ON c.CustomerKey = a.CustomerKey
WHERE
	   a.TotalSales>a.OverallAverageSales

-- CTE
WITH SumSales AS(
	   SELECT CustomerKey, 
	   	   SUM(SalesAmount) TotalSales  
	   FROM 
	   	   FactInternetSales
	   GROUP BY 
	   	   CustomerKey
),
AvgSales AS(
	   SELECT *, 
	   	    AVG(TotalSales) OVER() OverallAverageSales
	   FROM SumSales
)
SELECT 
	   c.firstName+' '+c.lastName CustomerName, 
	   c.BirthDate, 
	   c.MaritalStatus, 
	   c.Gender, 
	   c.EmailAddress, 
	   c.TotalChildren, 
	   c.EnglishEducation, 
	   c.EnglishOccupation, 
	   c.AddressLine1, 
	   c.Phone,
	   a.TotalSales,
	   a.OverallAverageSales
FROM
	   AvgSales a
	   INNER JOIN DimCustomer c ON c.CustomerKey = a.CustomerKey
WHERE
	   a.TotalSales>a.OverallAverageSales;

-- TempTable
SELECT CustomerKey, 
	   SUM(SalesAmount) TotalSales  
INTO 
	   #Temp2_1
FROM 
	   FactInternetSales
GROUP BY 
	   CustomerKey

SELECT *, 
	   AVG(TotalSales) OVER() OverallAverageSales
INTO 
	   #Temp2
FROM
	   #Temp2_1


SELECT 
	   c.firstName+' '+c.lastName CustomerName, 
	   c.BirthDate, 
	   c.MaritalStatus, 
	   c.Gender, 
	   c.EmailAddress, 
	   c.TotalChildren, 
	   c.EnglishEducation, 
	   c.EnglishOccupation, 
	   c.AddressLine1, 
	   c.Phone,
	   a.TotalSales,
	   a.OverallAverageSales
FROM
	   #Temp2 a
	   INNER JOIN DimCustomer c ON c.CustomerKey = a.CustomerKey
WHERE
	   a.TotalSales>a.OverallAverageSales;
/*
Ex 3
Based on each day of 2014, your manager is interested to see how much sales have grown 
or dropped with respect to previous and next day sales based on order date to figure out 
the best-selling days.
*/

-- SubQuery
SELECT 
		*,
		ISNULL(CASE 
			WHEN TotalSales > PreviousSales THEN 'Sales Increased'
			WHEN TotalSales < PreviousSales THEN 'Sales Decreased'
		END, 'Sales Increased') AS StatusPerPreviousSales,
		ISNULL(CASE 
			WHEN TotalSales > NextSales THEN 'Sales Increased'
			WHEN TotalSales < NextSales THEN 'Sales Decreased'
		END, 'Sales Increased') AS StatusPerNextSales
FROM(
		SELECT 
				*,
				LAG(TotalSales) OVER (ORDER BY OrderDate) PreviousSales,
				LEAD(TotalSales) OVER (ORDER BY OrderDate) NextSales
		FROM(
				SELECT 
						d.FullDateAlternateKey OrderDate,
						SUM(FIS.SalesAmount) TotalSales
				FROM 
						DimDate d
						INNER JOIN FactInternetSales FIS ON FIS.OrderDateKey=d.DateKey
				WHERE
						FIS.OrderDate BETWEEN '2014-01-01' AND '2014-12-31'
				GROUP BY
						d.FullDateAlternateKey

		) t
) a

-- CTE
WITH Total AS(
		SELECT 
				d.FullDateAlternateKey OrderDate,
				SUM(FIS.SalesAmount) TotalSales
		FROM 
				DimDate d
				INNER JOIN FactInternetSales FIS ON FIS.OrderDateKey=d.DateKey
		WHERE
				FIS.OrderDate BETWEEN '2014-01-01' AND '2014-12-31'
		GROUP BY
				d.FullDateAlternateKey
),
sales AS (
	    SELECT 
				*,
				LAG(TotalSales) OVER (ORDER BY OrderDate) PreviousSales,
				LEAD(TotalSales) OVER (ORDER BY OrderDate) NextSales
		FROM
				Total
) 
SELECT 
		*,
		ISNULL(CASE 
			WHEN TotalSales > PreviousSales THEN 'Sales Increased'
			WHEN TotalSales < PreviousSales THEN 'Sales Decreased'
		END, 'Sales Increased') AS StatusPerPreviousSales,
		ISNULL(CASE 
			WHEN TotalSales > NextSales THEN 'Sales Increased'
			WHEN TotalSales < NextSales THEN 'Sales Decreased'
		END, 'Sales Increased') AS StatusPerNextSales
FROM
		sales


-- TempTable
SELECT 
		d.FullDateAlternateKey OrderDate,
		SUM(FIS.SalesAmount) TotalSales
INTO 
		#Temp3_1
FROM 
		DimDate d
		INNER JOIN FactInternetSales FIS ON FIS.OrderDateKey=d.DateKey
WHERE
		FIS.OrderDate BETWEEN '2014-01-01' AND '2014-12-31'
GROUP BY
		d.FullDateAlternateKey


SELECT 
		*,
		LAG(TotalSales) OVER (ORDER BY OrderDate) PreviousSales,
		LEAD(TotalSales) OVER (ORDER BY OrderDate) NextSales
INTO 
		#Temp3
FROM 
		#Temp3_1


SELECT 
		*,
		ISNULL(CASE 
			WHEN TotalSales > PreviousSales THEN 'Sales Increased'
			WHEN TotalSales < PreviousSales THEN 'Sales Decreased'
		END, 'Sales Increased') AS StatusPerPreviousSales,
		ISNULL(CASE 
			WHEN TotalSales > NextSales THEN 'Sales Increased'
			WHEN TotalSales < NextSales THEN 'Sales Decreased'
		END, 'Sales Increased') AS StatusPerNextSales
FROM
		#Temp3

SELECT * FROM FactInternetSales
WHERE CustomerKey = 24953
SELECT * FROM DimCustomer
WHERE FIRSTNAME='aaron'
SELECT * FROM DimProduct

SELECT *, AVG(SalesAmount) OVER()
FROM FactInternetSales
WHERE SalesAmount > AVG(SalesAmount) OVER()