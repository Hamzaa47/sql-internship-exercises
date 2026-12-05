SELECT *											-- database source
INTO StagingSource
FROM StSales
WHERE RowID BETWEEN 201 AND 300


SELECT *											-- Destination
INTO StagingDest
FROM StSales
WHERE 1=2


SELECT * 
FROM StagingDest


