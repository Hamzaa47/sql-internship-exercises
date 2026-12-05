# sql-internship-exercises
SQL training exercises completed during my Data Engineering and Data Analysis internship at Brickclay. The work was split into four manuals, each with business-style questions solved in T-SQL on SQL Server, using sales data (FactInternetSales, DimProduct, DimCustomer, DimEmployee and others) and yearly customer sales tables.

## Sub-Modules
1. **Group By & Aggregation:** SUM, COUNT, AVG, HAVING, COUNT(DISTINCT), CASE pivots, duplicate detection
2. **Window Functions:** RANK, DENSE_RANK, ROW_NUMBER, LAG, PARTITION BY, sales contribution %
3. **Joins:** INNER, LEFT, SELF and FULL OUTER JOIN, NULL handling
4. **CTEs, Subqueries & Temp Tables:** each problem solved three ways and compared

## Others Folder
Supporting T-SQL scripts for the SSIS (SQL Server Integration Services) ETL and
ELT work done during the internship.

| File | Purpose |
|------|---------|
| `CDC_ColumnLevel.sql` | Change Data Capture at column level |
| `CompareCDC.sql` | Comparing CDC results |
| `CT.sql` | Change Tracking |
| `Trigger.sql` | Triggers |
| `MultipleSourcesToDestination.sql` | Loading data from multiple sources into one destination |
| `MultipleDestinationsToSource.sql` | Multi-destination data flow scenario |
| `SubString.sql` | String handling with SUBSTRING |


