SELECT name, is_disabled
FROM sys.triggers
WHERE name = 'TriggerDimCustomer';

CREATE TABLE CustomerLog(
	LogId int identity PRIMARY KEY,
	CustomerID varchar(50) ,
	ColumnName varchar(50),
	OldVal varchar(50),
	NewVal varchar(50),
	Action varchar(50),
	ActionTime DATETIME
)

CREATE OR ALTER TRIGGER TriggerDimCustomer
ON DimCustomer
AFTER INSERT, UPDATE
AS
BEGIN
	SET NOCOUNT ON;
--INSERT
 	INSERT INTO CustomerLog
	SELECT 
		i.CustomerID,
		'N/A',
        'N/A',
		'N/A',
		'INSERT',
		GETDATE()
	FROM 
		inserted i
		LEFT JOIN deleted d ON d.CustomerId = i.CustomerId
	WHERE 
		d.CustomerId IS NULL

	SELECT * FROM 
		inserted i
		LEFT JOIN deleted d ON d.CustomerId = i.CustomerId
--CustomerName Update
 	INSERT INTO CustomerLog
	SELECT 
		i.CustomerID,
		'CustomerName',
        d.CustomerName,
        i.CustomerName,
		'UPDATE',
		GETDATE()
	FROM 
		inserted i
		INNER JOIN deleted d ON d.CustomerId = i.CustomerId
	WHERE 
		ISNULL(i.CustomerName, '') <> ISNULL(d.CustomerName, '')

--Segment Update
	INSERT INTO CustomerLog
	SELECT 
		d.CustomerID,
		'Segment',
        d.Segment,
        i.Segment,
		'UPDATE',
		GETDATE()
	FROM 
		inserted i
		INNER JOIN deleted d ON d.CustomerId = i.CustomerId
	WHERE 
		ISNULL(i.Segment, '') <> ISNULL(d.Segment, '')
		
END

UPDATE DimCustomer
SET Segment = 'Corporate'
WHERE CustomerId = 'AA-10315'


UPDATE DimCustomer
SET Segment = 'Corporate'
WHERE CustomerId = 'AA-10480'

INSERT INTO DimCustomer
VALUES(
'AA-10113', 'Ahmed Amjad', 'Consumer', GETDATE()
)

UPDATE DimCustomer
SET Segment = 'Corporate'
WHERE CustomerId = 'AA-10111'


TRUNCATE TABLE CustomerLog
SELECT * FROM DimCustomer
SELECT * FROM CustomerLog


