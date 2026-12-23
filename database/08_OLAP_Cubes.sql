USE OLAP_RACEWISE;
GO

CREATE OR ALTER VIEW dbo.vw_RacingPerformance
AS
SELECT
    f.ResultID,
    dt.FullDate AS RaceDate,
    dt.CalendarYear,
    dt.MonthName,
    dt.QuarterNumber,

    r.Season,
    r.RoundNumber,
    r.RaceName,

    d.DriverID,
    CONCAT(d.Forename, ' ', d.Surname) AS DriverName,
    d.Nationality AS DriverNationality,

    c.ConstructorID,
    c.ConstructorName,
    c.Nationality AS ConstructorNationality,

    ci.CircuitID,
    ci.CircuitName,
    ci.Location,
    ci.Country,

    f.Points,
    f.WinFlag AS Wins,
    f.PodiumFlag AS Podiums,
    f.EntryCount AS Entries

FROM dbo.FactRaceResult AS f

INNER JOIN dbo.DimDate AS dt
    ON f.DateKey = dt.DateKey

INNER JOIN dbo.DimRace AS r
    ON f.RaceKey = r.RaceKey

INNER JOIN dbo.DimDriver AS d
    ON f.DriverKey = d.DriverKey

INNER JOIN dbo.DimConstructor AS c
    ON f.ConstructorKey = c.ConstructorKey

INNER JOIN dbo.DimCircuit AS ci
    ON f.CircuitKey = ci.CircuitKey;
GO

USE OLAP_RACEWISE;
GO

CREATE OR ALTER VIEW dbo.vw_RaceReliability
AS
SELECT
    f.ResultID,
    dt.FullDate AS RaceDate,
    dt.CalendarYear,
    dt.MonthName,
    dt.QuarterNumber,

    r.Season,
    r.RoundNumber,
    r.RaceName,

    c.ConstructorID,
    c.ConstructorName,
    c.Nationality AS ConstructorNationality,

    ci.CircuitID,
    ci.CircuitName,
    ci.Location,
    ci.Country,

    s.StatusID,
    s.StatusDescription,
    s.CompletionGroup,

    f.EntryCount AS Entries,
    f.CompletionFlag AS CompletedEntries,
    f.OtherStatusFlag AS OtherStatusEntries,
    f.Laps

FROM dbo.FactRaceResult AS f

INNER JOIN dbo.DimDate AS dt
    ON f.DateKey = dt.DateKey

INNER JOIN dbo.DimRace AS r
    ON f.RaceKey = r.RaceKey

INNER JOIN dbo.DimConstructor AS c
    ON f.ConstructorKey = c.ConstructorKey

INNER JOIN dbo.DimCircuit AS ci
    ON f.CircuitKey = ci.CircuitKey

INNER JOIN dbo.DimStatus AS s
    ON f.StatusKey = s.StatusKey;
GO



SELECT
    'Racing Performance' AS CubeName,
    COUNT(*) AS TotalRecords
FROM dbo.vw_RacingPerformance

UNION ALL

SELECT
    'Race Reliability',
    COUNT(*)
FROM dbo.vw_RaceReliability;

-- Cube 1 Validation
SELECT
    SUM(Points) AS TotalPoints,
    SUM(CAST(Wins AS INT)) AS TotalWins,
    SUM(CAST(Podiums AS INT)) AS TotalPodiums,
    SUM(CAST(Entries AS INT)) AS TotalEntries
FROM dbo.vw_RacingPerformance;

-- Cube 2 Validation
SELECT
    SUM(CAST(Entries AS INT)) AS TotalEntries,
    SUM(CAST(CompletedEntries AS INT)) AS CompletedEntries,
    SUM(CAST(OtherStatusEntries AS INT)) AS OtherStatusEntries,
    SUM(CAST(Laps AS INT)) AS TotalLaps,
    CAST(
        100.0 * SUM(CAST(CompletedEntries AS INT)) /
        NULLIF(SUM(CAST(Entries AS INT)), 0)
        AS DECIMAL(6,2)
    ) AS CompletionRate
FROM dbo.vw_RaceReliability;

