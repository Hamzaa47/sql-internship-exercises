CREATE DATABASE CT

ALTER DATABASE CT 
SET CHANGE_TRACKING = ON
(
    CHANGE_RETENTION = 2 DAYS,
    AUTO_CLEANUP = ON
);

SELECT * FROM sys.change_tracking_databases
SELECT * FROM sys.change_tracking_tables


CREATE TABLE CT_Test
(
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(50),
    City VARCHAR(50),
    Age INT
);

INSERT INTO CT_Test (CustomerID, CustomerName, City, Age)
VALUES
(7, 'Aliyan', 'Lahore', 24),
(1, 'Ali', 'Lahore', 22),
(2, 'Ahmed', 'Karachi', 25),
(3, 'Hamza', 'Faisalabad', 21),
(4, 'Bilal', 'Islamabad', 24),
(5, 'Usman', 'Multan', 27);


ALTER TABLE CT_Test
ENABLE CHANGE_TRACKING
WITH
(
    TRACK_COLUMNS_UPDATED = ON
);


UPDATE CT_Test
SET CustomerName = 'A777'
WHERE CustomerID = 7

 
SELECT TOP 20 *                         -- Making staging table with CT
INTO SourceCT
FROM SuperStoreDW_ELT.dbo.StSales


ALTER TABLE SourceCT                       -- CT requires primary key which should be 'not null'
ALTER COLUMN RowID INT NOT NULL

ALTER TABLE SourceCT
ADD CONSTRAINT SourceCT_PK
PRIMARY KEY (RowID);

ALTER TABLE SourceCT
ENABLE CHANGE_TRACKING
WITH
(
        TRACK_COLUMNS_UPDATED = ON
)

SELECT * FROM SourceCT

SELECT * FROM CHANGETABLE(CHANGES SourceCT,0) as ct


SELECT *                                                -- Making Staging Table for CT and inserting values
INTO StSales_CT
FROM SourceCT


SELECT *                                                -- Creating Staging Table without CT to compare and inserting values
INTO StSales
FROM SourceCT



SELECT * FROM StSales 
SELECT * FROM StSales_CT


CREATE TABLE LastVersion(                               -- Table to store last version
    version int DEFAULT 0
)
INSERT INTO LastVersion
VALUES(0)
UPDATE LastVersion
SET version = 0
SELECT * FROM LastVersion



UPDATE SourceCT                                         -- Updating (version 1)
SET CustomerName = 'Dork Vin'
WHERE RowID = 3


-- ======================================================================== --
-- ========================= STAGING with CT ============================== --
-- ======================================================================== --
CREATE OR ALTER PROCEDURE AddToStSales_CT
AS
BEGIN    
    TRUNCATE TABLE StSales_CT
    DECLARE @lastversion int;
    SELECT @lastversion = version FROM LastVersion
    
    INSERT INTO StSales_CT                              -- Inserting the updated adn newly inserted values in source from previous period
    SELECT S.*
    FROM 
        CHANGETABLE(CHANGES SourceCT, @lastversion) as ct 
        INNER JOIN SourceCT S ON S.RowID = ct.RowID
    WHERE 
        ct.SYS_CHANGE_OPERATION IN ('I','U')

    UPDATE LastVersion                                  -- Updating Value of lastversion to track previously handled change version
    SET version = CHANGE_TRACKING_CURRENT_VERSION();

END


-- ======================================================================== --
-- ======================= STAGING without CT ============================= --
-- ======================================================================== --
CREATE OR ALTER PROCEDURE AddToStSales
AS
BEGIN    
    TRUNCATE TABLE StSales
    INSERT INTO StSales                                 -- Inserting ALL values from source
    SELECT *
    FROM 
        SourceCT
END


-- ======================================================================== --
EXEC AddToStSales
EXEC AddToStSales_CT
-- ======================================================================== --
SELECT * FROM SourceCT
SELECT * FROM StSales 
SELECT * FROM StSales_CT
-- ======================================================================== --
INSERT INTO SourceCT                                    -- Inserting Values to check it inserts only new values in St_CT
SELECT * 
FROM SuperStoreDW_ELT.dbo.StSales
WHERE RowId BETWEEN 36 AND 40

UPDATE SourceCT                                         -- Updating values to check it inserts only these updated rows
SET Segment = 'Consumer'
WHERE RowID = 24

SELECT CHANGE_TRACKING_CURRENT_VERSION()