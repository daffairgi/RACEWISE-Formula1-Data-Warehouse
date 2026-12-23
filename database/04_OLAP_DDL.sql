USE OLAP_RACEWISE;
GO

-- 1. DimDate
CREATE TABLE dbo.DimDate (
    DateKey INT IDENTITY(1,1) PRIMARY KEY,
    FullDate DATE NOT NULL UNIQUE,
    CalendarYear SMALLINT NOT NULL,
    MonthNumber TINYINT NOT NULL,
    MonthName NVARCHAR(15) NOT NULL,
    QuarterNumber TINYINT NOT NULL
);

-- 2. DimRace
CREATE TABLE dbo.DimRace (
    RaceKey INT IDENTITY(1,1) PRIMARY KEY,
    RaceID INT NOT NULL UNIQUE,
    Season SMALLINT NOT NULL,
    RoundNumber SMALLINT NOT NULL,
    RaceName NVARCHAR(150) NOT NULL
);

-- 3. DimCircuit
CREATE TABLE dbo.DimCircuit (
    CircuitKey INT IDENTITY(1,1) PRIMARY KEY,
    CircuitID INT NOT NULL UNIQUE,
    CircuitName NVARCHAR(150) NOT NULL,
    Location NVARCHAR(100) NOT NULL,
    Country NVARCHAR(100) NOT NULL
);

-- 4. DimDriver
CREATE TABLE dbo.DimDriver (
    DriverKey INT IDENTITY(1,1) PRIMARY KEY,
    DriverID INT NOT NULL UNIQUE,
    Forename NVARCHAR(100) NOT NULL,
    Surname NVARCHAR(100) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Nationality NVARCHAR(100) NOT NULL
);

-- 5. DimConstructor
CREATE TABLE dbo.DimConstructor (
    ConstructorKey INT IDENTITY(1,1) PRIMARY KEY,
    ConstructorID INT NOT NULL UNIQUE,
    ConstructorName NVARCHAR(100) NOT NULL,
    Nationality NVARCHAR(100) NOT NULL
);

-- 6. DimStatus
CREATE TABLE dbo.DimStatus (
    StatusKey INT IDENTITY(1,1) PRIMARY KEY,
    StatusID INT NOT NULL UNIQUE,
    StatusDescription NVARCHAR(100) NOT NULL,
    CompletionGroup NVARCHAR(30) NOT NULL
);
GO

USE OLAP_RACEWISE;
GO

CREATE TABLE dbo.FactRaceResult (
    RaceResultKey INT IDENTITY(1,1) PRIMARY KEY,
    ResultID INT NOT NULL UNIQUE,

    -- Foreign Keys
    DateKey INT NOT NULL,
    RaceKey INT NOT NULL,
    CircuitKey INT NOT NULL,
    DriverKey INT NOT NULL,
    ConstructorKey INT NOT NULL,
    StatusKey INT NOT NULL,

    -- Original Measures
    GridPosition SMALLINT NOT NULL,
    FinishingPosition SMALLINT NULL,
    PositionOrder SMALLINT NOT NULL,
    Points DECIMAL(6,2) NOT NULL,
    Laps SMALLINT NOT NULL,

    -- Derived Measures
    EntryCount TINYINT NOT NULL,
    WinFlag TINYINT NOT NULL,
    PodiumFlag TINYINT NOT NULL,
    CompletionFlag TINYINT NOT NULL,
    OtherStatusFlag TINYINT NOT NULL,

    -- Relationships
    CONSTRAINT FK_Fact_Date
        FOREIGN KEY (DateKey)
        REFERENCES dbo.DimDate(DateKey),

    CONSTRAINT FK_Fact_Race
        FOREIGN KEY (RaceKey)
        REFERENCES dbo.DimRace(RaceKey),

    CONSTRAINT FK_Fact_Circuit
        FOREIGN KEY (CircuitKey)
        REFERENCES dbo.DimCircuit(CircuitKey),

    CONSTRAINT FK_Fact_Driver
        FOREIGN KEY (DriverKey)
        REFERENCES dbo.DimDriver(DriverKey),

    CONSTRAINT FK_Fact_Constructor
        FOREIGN KEY (ConstructorKey)
        REFERENCES dbo.DimConstructor(ConstructorKey),

    CONSTRAINT FK_Fact_Status
        FOREIGN KEY (StatusKey)
        REFERENCES dbo.DimStatus(StatusKey),

    -- Grain Validation
    CONSTRAINT UQ_Fact_Race_Driver
        UNIQUE (RaceKey, DriverKey),

    -- Measure Validation
    CONSTRAINT CK_Fact_EntryCount
        CHECK (EntryCount = 1),

    CONSTRAINT CK_Fact_WinFlag
        CHECK (WinFlag IN (0,1)),

    CONSTRAINT CK_Fact_PodiumFlag
        CHECK (PodiumFlag IN (0,1)),

    CONSTRAINT CK_Fact_CompletionFlag
        CHECK (CompletionFlag IN (0,1)),

    CONSTRAINT CK_Fact_OtherStatusFlag
        CHECK (OtherStatusFlag IN (0,1)),

    CONSTRAINT CK_Fact_CompletionConsistency
        CHECK (CompletionFlag + OtherStatusFlag = EntryCount)
);
GO

USE OLAP_RACEWISE;
GO

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS FactTable,
    OBJECT_NAME(fk.referenced_object_id) AS DimensionTable
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id = OBJECT_ID('dbo.FactRaceResult')
ORDER BY fk.name;