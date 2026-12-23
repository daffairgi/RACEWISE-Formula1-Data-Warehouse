USE OLAP_RACEWISE;
GO

SET XACT_ABORT ON;

-- Dimension validation before loading
IF (SELECT COUNT(*) FROM dbo.DimDate) <> 68
OR (SELECT COUNT(*) FROM dbo.DimRace) <> 68
OR (SELECT COUNT(*) FROM dbo.DimCircuit) <> 25
OR (SELECT COUNT(*) FROM dbo.DimDriver) <> 28
OR (SELECT COUNT(*) FROM dbo.DimConstructor) <> 12
OR (SELECT COUNT(*) FROM dbo.DimStatus) <> 40
BEGIN
    THROW 50001, 'Dimension record counts are incorrect.', 1;
END;

-- Prevent duplicate loading
IF EXISTS (SELECT 1 FROM dbo.FactRaceResult)
BEGIN
    THROW 50002, 'FactRaceResult already contains data.', 1;
END;

BEGIN TRANSACTION;

INSERT INTO dbo.FactRaceResult (
    ResultID,
    DateKey,
    RaceKey,
    CircuitKey,
    DriverKey,
    ConstructorKey,
    StatusKey,
    GridPosition,
    FinishingPosition,
    PositionOrder,
    Points,
    Laps,
    EntryCount,
    WinFlag,
    PodiumFlag,
    CompletionFlag,
    OtherStatusFlag
)
SELECT
    res.resultId,
    dd.DateKey,
    dr.RaceKey,
    dc.CircuitKey,
    ddv.DriverKey,
    dcon.ConstructorKey,
    ds.StatusKey,

    res.grid,
    res.position,
    res.positionOrder,
    res.points,
    res.laps,

    -- Derived Measures
    1 AS EntryCount,

    CASE 
        WHEN res.position = 1 THEN 1
        ELSE 0
    END AS WinFlag,

    CASE
        WHEN res.position BETWEEN 1 AND 3 THEN 1
        ELSE 0
    END AS PodiumFlag,

    CASE
        WHEN ds.CompletionGroup = 'Completed' THEN 1
        ELSE 0
    END AS CompletionFlag,

    CASE
        WHEN ds.CompletionGroup = 'Completed' THEN 0
        ELSE 1
    END AS OtherStatusFlag

FROM OLTP_RACEWISE.dbo.Results AS res

INNER JOIN OLTP_RACEWISE.dbo.Races AS r
    ON res.raceId = r.raceId

INNER JOIN dbo.DimDate AS dd
    ON r.[date] = dd.FullDate

INNER JOIN dbo.DimRace AS dr
    ON res.raceId = dr.RaceID

INNER JOIN dbo.DimCircuit AS dc
    ON r.circuitId = dc.CircuitID

INNER JOIN dbo.DimDriver AS ddv
    ON res.driverId = ddv.DriverID

INNER JOIN dbo.DimConstructor AS dcon
    ON res.constructorId = dcon.ConstructorID

INNER JOIN dbo.DimStatus AS ds
    ON res.statusId = ds.StatusID;

-- Prevent incomplete loading
IF @@ROWCOUNT <> 1359
BEGIN
    ROLLBACK TRANSACTION;
    THROW 50003, 'Fact record count does not match source.', 1;
END;

COMMIT TRANSACTION;
GO