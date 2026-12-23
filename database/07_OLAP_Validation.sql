USE OLAP_RACEWISE;
GO

SELECT 'DimDate' AS TableName, COUNT(*) AS TotalRecords
FROM dbo.DimDate
UNION ALL
SELECT 'DimRace', COUNT(*) FROM dbo.DimRace
UNION ALL
SELECT 'DimCircuit', COUNT(*) FROM dbo.DimCircuit
UNION ALL
SELECT 'DimDriver', COUNT(*) FROM dbo.DimDriver
UNION ALL
SELECT 'DimConstructor', COUNT(*) FROM dbo.DimConstructor
UNION ALL
SELECT 'DimStatus', COUNT(*) FROM dbo.DimStatus
UNION ALL
SELECT 'FactRaceResult', COUNT(*) FROM dbo.FactRaceResult;

-- Duplicate Grain Validation
SELECT
    RaceKey,
    DriverKey,
    COUNT(*) AS DuplicateCount
FROM dbo.FactRaceResult
GROUP BY RaceKey, DriverKey
HAVING COUNT(*) > 1;

-- Missing Positions Validation
SELECT COUNT(*) AS MissingPositions
FROM dbo.FactRaceResult
WHERE FinishingPosition IS NULL;

-- Completion Consistency Validation
SELECT COUNT(*) AS InvalidCompletion
FROM dbo.FactRaceResult
WHERE CompletionFlag + OtherStatusFlag <> EntryCount;

SELECT COUNT(*) AS InvalidKeyMapping
FROM dbo.FactRaceResult AS f
LEFT JOIN OLTP_RACEWISE.dbo.Results AS res
    ON f.ResultID = res.resultId
LEFT JOIN OLTP_RACEWISE.dbo.Races AS r
    ON res.raceId = r.raceId
INNER JOIN dbo.DimDate AS dt
    ON f.DateKey = dt.DateKey
INNER JOIN dbo.DimRace AS dr
    ON f.RaceKey = dr.RaceKey
INNER JOIN dbo.DimCircuit AS dc
    ON f.CircuitKey = dc.CircuitKey
INNER JOIN dbo.DimDriver AS dd
    ON f.DriverKey = dd.DriverKey
INNER JOIN dbo.DimConstructor AS dcon
    ON f.ConstructorKey = dcon.ConstructorKey
INNER JOIN dbo.DimStatus AS ds
    ON f.StatusKey = ds.StatusKey
WHERE res.resultId IS NULL
   OR r.raceId IS NULL
   OR dt.FullDate <> r.[date]
   OR dr.RaceID <> res.raceId
   OR dc.CircuitID <> r.circuitId
   OR dd.DriverID <> res.driverId
   OR dcon.ConstructorID <> res.constructorId
   OR ds.StatusID <> res.statusId;

   SELECT
    SUM(CAST(EntryCount AS INT)) AS TotalEntries,
    SUM(CAST(CompletionFlag AS INT)) AS CompletedEntries,
    SUM(CAST(OtherStatusFlag AS INT)) AS OtherStatusEntries,
    CAST(
        100.0 * SUM(CAST(CompletionFlag AS INT)) /
        NULLIF(SUM(CAST(EntryCount AS INT)), 0)
        AS DECIMAL(6,2)
    ) AS CompletionRate
FROM dbo.FactRaceResult;