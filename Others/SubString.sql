USE DATABASE TasksDB

SUBSTRING(string, start_position, length)

CHARINDEX(substring, string, [start_location])

CREATE TABLE Strings(
	Val varchar(50)
)
INSERT INTO strings
VALUES
('Hamza|Faiz|abc@g.com|0333'),
('Usman|Ali|123@g.com|0332'),
('Ahmed|Zia|aqec@g.com|0313'),
('Ali|Arshad|abeef@g.com|0344'),
('Muhammad|Rizwan|12345@g.com|0312'),
('Babar|Azam|ar23c@g.com|0300')

DECLARE @st int = 1
--DECLARE @i int = 1
SELECT
	SUBSTRING(val, 1, 
					CHARINDEX('|', val, 1)-1) FirstName,

	SUBSTRING(val, CHARINDEX('|', val, 1)+1, 
					CHARINDEX('|', val, CHARINDEX('|', val, 1)+1)-CHARINDEX('|', val, 1)-1) LastName,
	SUBSTRING(val, CHARINDEX('|', val, CHARINDEX('|', val, 1)+1)+1,
					CHARINDEX('|', val ,CHARINDEX('|', val, CHARINDEX('|', val, 1)+1)+1) - CHARINDEX('|', val, CHARINDEX('|', val, 1)+1)-1) Email,
	SUBSTRING(val, CHARINDEX('|', val, CHARINDEX('|', val, CHARINDEX('|', val, 1)+1)+1)+1,
				CHARINDEX('|', val, CHARINDEX('|', val, 1)+1-CHARINDEX('|', val, 1)+1 - CHARINDEX('|', val, CHARINDEX('|', val, 1)+1)-CHARINDEX('|', val, 1)-1)) Code													
FROM
	Strings
	 
SELECT 
	@st =
SELECT 
	SUBSTRING(val, @st, CHARINDEX('|', val, @st)-1) LastName
FROM
	Strings