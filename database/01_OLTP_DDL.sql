-- RACEWISE | Task 2 | SQL Server / SSMS
-- Run first. Non-destructive: does not replace an existing database or tables.
USE master;
GO
IF DB_ID(N'OLTP_RACEWISE') IS NULL
    EXEC(N'CREATE DATABASE OLTP_RACEWISE;');
GO
USE OLTP_RACEWISE;
GO
IF OBJECT_ID(N'dbo.Drivers', N'U') IS NOT NULL OR OBJECT_ID(N'dbo.Constructors', N'U') IS NOT NULL
 OR OBJECT_ID(N'dbo.Circuits', N'U') IS NOT NULL OR OBJECT_ID(N'dbo.Races', N'U') IS NOT NULL
 OR OBJECT_ID(N'dbo.Results', N'U') IS NOT NULL OR OBJECT_ID(N'dbo.Status', N'U') IS NOT NULL
BEGIN
    THROW 50001, 'RACEWISE tables already exist. Inspect them before running DDL.', 1;
END;
SET XACT_ABORT ON;
BEGIN TRANSACTION;
CREATE TABLE dbo.Drivers (
 driverId INT NOT NULL PRIMARY KEY,
 forename NVARCHAR(100) NOT NULL,
 surname NVARCHAR(100) NOT NULL,
 dob DATE NOT NULL,
 nationality NVARCHAR(100) NOT NULL
);
CREATE TABLE dbo.Constructors (
 constructorId INT NOT NULL PRIMARY KEY,
 name NVARCHAR(100) NOT NULL,
 nationality NVARCHAR(100) NOT NULL
);
CREATE TABLE dbo.Circuits (
 circuitId INT NOT NULL PRIMARY KEY,
 name NVARCHAR(150) NOT NULL,
 location NVARCHAR(100) NOT NULL,
 country NVARCHAR(100) NOT NULL
);
CREATE TABLE dbo.Status (
 statusId INT NOT NULL PRIMARY KEY,
 status NVARCHAR(100) NOT NULL
);
CREATE TABLE dbo.Races (
 raceId INT NOT NULL PRIMARY KEY,
 [year] SMALLINT NOT NULL,
 [round] SMALLINT NOT NULL,
 circuitId INT NOT NULL REFERENCES dbo.Circuits(circuitId),
 name NVARCHAR(150) NOT NULL,
 [date] DATE NOT NULL,
 CONSTRAINT UQ_Races_Year_Round UNIQUE ([year],[round])
);
CREATE TABLE dbo.Results (
 resultId INT NOT NULL PRIMARY KEY,
 raceId INT NOT NULL REFERENCES dbo.Races(raceId),
 driverId INT NOT NULL REFERENCES dbo.Drivers(driverId),
 constructorId INT NOT NULL REFERENCES dbo.Constructors(constructorId),
 grid SMALLINT NOT NULL CHECK (grid >= 0),
 position SMALLINT NULL CHECK (position IS NULL OR position > 0),
 positionOrder SMALLINT NOT NULL CHECK (positionOrder > 0),
 points DECIMAL(6,2) NOT NULL CHECK (points >= 0),
 laps SMALLINT NOT NULL CHECK (laps >= 0),
 statusId INT NOT NULL REFERENCES dbo.Status(statusId),
 CONSTRAINT UQ_Results_Race_Driver UNIQUE (raceId,driverId)
);
COMMIT;
GO
