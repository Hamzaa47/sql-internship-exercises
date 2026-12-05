CREATE TABLE LastLSN (
    lsn binary(10)
)

INSERT INTO LastLSN
VALUES
(
    sys.fn_cdc_get_min_lsn('dbo_Sample')
);

GO
CREATE OR ALTER PROCEDURE Define_LSN_range AS
BEGIN
    DECLARE @from_lsn binary(10); 
    DECLARE @to_lsn binary(10) = sys.fn_cdc_get_max_lsn();
    SELECT @from_lsn = lsn
    FROM LastLSN
    UPDATE LastLSN 
    SET lsn = @to_lsn
END


SELECT *
FROM cdc.fn_cdc_get_all_changes_dbo_Sample(
    @from_lsn,
    @to_lsn,
    'all'
);


---   MAKING STAGING TABLE THAT TAKES INPUT FROM CDC_CT =====================
SELECT TOP 1 *
INTO StSales_CDC
FROM Sample

TRUNCATE TABLE StSales_CDC

SELECT * FROM StSales_CDC


---   MAKING STAGING TABLE THAT TAKES INPUT FROM SOURCE TABLE WITHOUT CDC ====================
SELECT TOP 1 *
INTO StSales_withoutCDC
FROM Sample

TRUNCATE TABLE StSales_withoutCDC
SELECT * FROM StSales_withoutCDC

-- ==================================================================================== -- 
UPDATE Sample
SET CustomerName = 'Customer q'
WHERE CustomerId = 'AA-10480';

UPDATE Sample
SET CustomerName = 'Customer i'
WHERE CustomerId = 'AG-10270';

UPDATE Sample
SET CustomerName = 'Customer h'
WHERE CustomerId = 'BH-11710';

UPDATE Sample
SET CustomerName = 'Customer g'
WHERE CustomerId = 'BS-11590'

UPDATE Sample
SET CustomerName = 'Customer k'
WHERE CustomerId = 'CG-12520';

UPDATE Sample
SET CustomerName = 'Customer l'
WHERE CustomerId = 'CS-12400';

UPDATE Sample
SET CustomerName = 'Customer d'
WHERE CustomerId = 'DN-13690';

UPDATE Sample
SET CustomerName = 'Customer c'
WHERE CustomerId = 'DP-13000';

UPDATE Sample
SET CustomerName = 'Customer b'
WHERE CustomerId = 'DV-13045';

UPDATE Sample
SET CustomerName = 'Customer a'
WHERE CustomerId = 'EB-13870';

--------

INSERT INTO Sample
SELECT *
FROM StSales
WHERE RowID BETWEEN 103 AND 122;

--------

EXEC sys.sp_cdc_scan;
SELECT *
FROM cdc.dbo_Sample_CT;

-- ==================================================================================== -- 


-- ================================================================================== --
-- -------------------------COMPARING BOTH (WITH & WITHOUT CDC)---------------------- --
-- ================================================================================== --

TRUNCATE TABLE StSales_withoutCDC 
INSERT INTO StSales_withoutCDC
SELECT * FROM Sample

------

TRUNCATE TABLE StSales_CDC 
EXEC sys.sp_cdc_scan


    DECLARE @from_lsn binary(10); 
    DECLARE @to_lsn binary(10) = sys.fn_cdc_get_max_lsn();
    SELECT @from_lsn = lsn
    FROM LastLSN
    SET @from_lsn = sys.fn_cdc_increment_lsn(@from_lsn);  --INCREMENT

TRUNCATE TABLE StSales_CDC 

if @from_lsn <= @to_lsn
BEGIN
    INSERT INTO StSales_CDC
    (
        RowID,
        OrderID,
        OrderDate,
        ShipDate,
        ShipMode,
        CustomerID,
        CustomerName,
        Segment,
        Country,
        City,
        State,
        PostalCode,
        Region,
        ProductID,
        Category,
        SubCategory,
        ProductName,
        Sales
    )
    SELECT
        RowID,
        OrderID,
        OrderDate,
        ShipDate,
        ShipMode,
        CustomerID,
        CustomerName,
        Segment,
        Country,
        City,
        State,
        PostalCode,
        Region,
        ProductID,
        Category,
        SubCategory,
        ProductName,
        Sales
    FROM cdc.fn_cdc_get_all_changes_dbo_Sample(
        @from_lsn,
        @to_lsn,
        'all'
    )
    WHERE __$operation IN (2, 4);

    UPDATE LastLSN 
    SET lsn = @to_lsn
END-- only add updated or newly inserted vals

-- ========================================================================= --
-- ============================ COMPARISON ================================= --

SELECT * FROM StSales_withoutCDC    -- 120 row (all previous 100, 20 newly inserted)
SELECT * FROM StSales_CDC           -- 42 rows only (22 updated, 20 newly inserted)
