USE OLAP_RACEWISE;
GO

SET LANGUAGE us_english;
SET XACT_ABORT ON;

-- Prevent duplicate loading
IF EXISTS (SELECT 1 FROM dbo.DimDate)
OR EXISTS (SELECT 1 FROM dbo.DimRace)
OR EXISTS (SELECT 1 FROM dbo.DimCircuit)
OR EXISTS (SELECT 1 FROM dbo.DimDriver)
OR EXISTS (SELECT 1 FROM dbo.DimConstructor)
OR EXISTS (SELECT 1 FROM dbo.DimStatus)
BEGIN
    THROW 50001, 'Dimension tables already contain data.', 1;
END;

BEGIN TRANSACTION;

-- 1. Load DimDate
INSERT INTO dbo.DimDate (
    FullDate,
    CalendarYear,
    MonthNumber,
    MonthName,
    QuarterNumber
)
SELECT DISTINCT
    [date],
    YEAR([date]),
    MONTH([date]),
    DATENAME(MONTH, [date]),
    DATEPART(QUARTER, [date])
FROM OLTP_RACEWISE.dbo.Races;


-- 2. Load DimRace
INSERT INTO dbo.DimRace (
    RaceID,
    Season,
    RoundNumber,
    RaceName
)
SELECT
    raceId,
    [year],
    [round],
    name
FROM OLTP_RACEWISE.dbo.Races;


-- 3. Load DimCircuit
INSERT INTO dbo.DimCircuit (
    CircuitID,
    CircuitName,
    Location,
    Country
)
SELECT
    circuitId,
    name,
    location,
    country
FROM OLTP_RACEWISE.dbo.Circuits;


-- 4. Load DimDriver
INSERT INTO dbo.DimDriver (
    DriverID,
    Forename,
    Surname,
    DateOfBirth,
    Nationality
)
SELECT
    driverId,
    forename,
    surname,
    dob,
    nationality
FROM OLTP_RACEWISE.dbo.Drivers;


-- 5. Load DimConstructor
INSERT INTO dbo.DimConstructor (
    ConstructorID,
    ConstructorName,
    Nationality
)
SELECT
    constructorId,
    name,
    nationality
FROM OLTP_RACEWISE.dbo.Constructors;


-- 6. Load DimStatus
INSERT INTO dbo.DimStatus (
    StatusID,
    StatusDescription,
    CompletionGroup
)
SELECT
    statusId,
    status,
    CASE
        WHEN status = 'Finished'
          OR status LIKE '+% Lap'
          OR status LIKE '+% Laps'
        THEN 'Completed'
        ELSE 'Other Status'
    END
FROM OLTP_RACEWISE.dbo.Status;

COMMIT TRANSACTION;
GO