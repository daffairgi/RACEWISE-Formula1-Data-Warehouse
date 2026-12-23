-- Task 2 | Run after 02. Expected values are from the cleaned ZIP.
USE OLTP_RACEWISE;
GO
SELECT 'Drivers' TableName,COUNT(*) Actual,28 Expected FROM dbo.Drivers
UNION ALL SELECT 'Constructors',COUNT(*),12 FROM dbo.Constructors
UNION ALL SELECT 'Circuits',COUNT(*),25 FROM dbo.Circuits
UNION ALL SELECT 'Races',COUNT(*),68 FROM dbo.Races
UNION ALL SELECT 'Results',COUNT(*),1359 FROM dbo.Results
UNION ALL SELECT 'Status',COUNT(*),40 FROM dbo.Status;
SELECT [year],COUNT(*) RaceCount FROM dbo.Races GROUP BY [year] ORDER BY [year];
SELECT COUNT(*) TotalResults, SUM(CASE WHEN position IS NULL THEN 1 ELSE 0 END) MissingPositions,
 SUM(points) TotalPoints, SUM(CASE WHEN position=1 THEN 1 ELSE 0 END) Wins,
 SUM(CASE WHEN position BETWEEN 1 AND 3 THEN 1 ELSE 0 END) Podiums FROM dbo.Results;
-- Expected 1359 | 166 | 6927.00 | 68 | 204
SELECT raceId,driverId,COUNT(*) DuplicateCount FROM dbo.Results GROUP BY raceId,driverId HAVING COUNT(*)>1;
SELECT 'Results-Races' Relationship,COUNT(*) OrphanCount FROM dbo.Results x LEFT JOIN dbo.Races r ON x.raceId=r.raceId WHERE r.raceId IS NULL
UNION ALL SELECT 'Results-Drivers',COUNT(*) FROM dbo.Results x LEFT JOIN dbo.Drivers d ON x.driverId=d.driverId WHERE d.driverId IS NULL
UNION ALL SELECT 'Results-Constructors',COUNT(*) FROM dbo.Results x LEFT JOIN dbo.Constructors c ON x.constructorId=c.constructorId WHERE c.constructorId IS NULL
UNION ALL SELECT 'Results-Status',COUNT(*) FROM dbo.Results x LEFT JOIN dbo.Status s ON x.statusId=s.statusId WHERE s.statusId IS NULL
UNION ALL SELECT 'Races-Circuits',COUNT(*) FROM dbo.Races r LEFT JOIN dbo.Circuits c ON r.circuitId=c.circuitId WHERE c.circuitId IS NULL;
-- Expected no duplicate rows in previous result and zero for each orphan count.
SELECT TOP (10) r.[year], r.name RaceName,d.forename,d.surname,c.name ConstructorName,x.position,x.points,s.status
FROM dbo.Results x JOIN dbo.Races r ON x.raceId=r.raceId JOIN dbo.Drivers d ON x.driverId=d.driverId
JOIN dbo.Constructors c ON x.constructorId=c.constructorId JOIN dbo.Status s ON x.statusId=s.statusId
ORDER BY r.[date],x.positionOrder;
GO
