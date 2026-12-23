# RACEWISE | Formula 1 Data Warehouse & Analytics

An end-to-end Enterprise Data Warehouse project that integrates Formula 1 race results from the 2022–2024 seasons into a dimensional model for competitive performance and race reliability analysis.

**Tools:** Python · Pandas · Google Colab · Microsoft SQL Server · T-SQL · SSMS · Microsoft Excel · Draw.io

## Project Overview

Formula 1 race data is distributed across multiple operational tables. RACEWISE integrates these datasets into a centralized data warehouse, enabling consistent historical analysis and helping stakeholders compare driver and constructor performance, monitor race completion, and identify recurring non-completion statuses.

| Metric | Value |
|---|---:|
| Seasons analyzed | 2022–2024 |
| Grand Prix events | 68 |
| Original source records (across six tables) | 30,214 |
| Preprocessed operational records (across six tables) | 1,532 |
| Race result records in the fact table | 1,359 |
| Fact tables / dimension tables | 1 / 6 |
| Analytical datasets / PivotTables | 2 / 4 |

**Data source:** [TracingInsights – RaceData](https://github.com/TracingInsights/RaceData). The source data is used for educational analysis; consult the original repository for applicable data usage terms.

## Business Questions

| Stakeholder | Business question |
|---|---|
| Sporting Department | How did the top constructors perform across the 2022–2024 seasons? |
| Sporting Department | Which drivers achieved the highest cumulative points? |
| Technical Department | Which constructors recorded the highest and lowest race completion rates? |
| Technical Department | Which non-completion race statuses occurred most frequently? |

## Data Warehouse Architecture

```mermaid
flowchart TD
    A[Formula 1 source CSV files] --> B[Python preprocessing and validation]
    B --> C[OLTP database - 3NF]
    C --> D[SQL-based ETL]
    D --> E[OLAP data warehouse - Star Schema]
    E --> F[Racing Performance Analytics]
    E --> G[Race Reliability Analytics]
    F --> H[Excel PivotTables and charts]
    G --> H
```

### OLTP Entity Relationship Diagram

The relational source database contains six tables: Drivers, Constructors, Circuits, Races, Results, and Status. The model uses primary keys, foreign keys, and third normal form (3NF).

![OLTP Entity Relationship Diagram](diagrams/RACEWISE_OLTP_ERD.png)

### Dimensional Model (Star Schema)

The warehouse contains one central fact table, **FactRaceResult**, and six dimensions: DimDate, DimRace, DimCircuit, DimDriver, DimConstructor, and DimStatus.

**Fact grain:** One driver's result in one Grand Prix.

![Data Warehouse Star Schema](diagrams/RACEWISE_Star_Schema.png)

### ETL and Analytical Datasets

Python preprocessing standardizes data types, selects relevant attributes and seasons, and checks key integrity. T-SQL loads dimension tables first, maps surrogate keys, then loads and validates the race result fact table.

Two SQL views support distinct analytical needs; they are analytical datasets rather than deployed SSAS cubes.

| Dataset | Measures |
|---|---|
| Racing Performance Analytics | Points, wins, podiums, entries |
| Race Reliability Analytics | Entries, completed entries, other status entries, laps, completion rate (derived) |

## Key Findings

### 1. Constructor Performance Trend

![Top 5 Constructor Performance Trend](visuals/01_Constructor_Performance_Trend.png)

Red Bull recorded the highest cumulative points (2,051) over the period. McLaren increased from 150 points in 2022 to 609 in 2024, overtaking the other teams in this comparison in 2024.

### 2. Driver Performance Ranking

![Top 10 Drivers by Total Points](visuals/02_Top_10_Drivers.png)

Max Verstappen led the three-season points ranking with 1,362 points, 43 wins, and 52 podiums, followed by Charles Leclerc with 803 points.

### 3. Constructor Race Completion Rate

![Constructor Race Completion Rate](visuals/03_Constructor_Completion_Rate.png)

Overall, 1,165 of 1,359 race entries were classified as completed (85.72%). McLaren recorded the highest completion rate (93.38%), while Williams recorded the lowest (75.56%).

Completion rate is calculated as completed entries divided by total entries. The completion category follows the project's race-status classification rather than a direct measurement of mechanical reliability.

### 4. Non-Completion Race Status

![Top 10 Non-Completion Race Statuses](visuals/04_Non_Completion_Race_Status.png)

Collision (31 entries), collision damage (27), accident (26), and engine (22) were the most frequent recorded non-completion statuses. These categories provide starting points for further investigation, not evidence of underlying causes.

## Business Recommendations

- Benchmark competitive performance across constructors and drivers, taking season length into account.
- Review teams with lower completion rates and compare incident patterns across seasons and circuits.
- Investigate engine-related and other technical statuses alongside telemetry and maintenance records before making engineering decisions.

## Repository Contents

| Path | Description |
|---|---|
| [data/](data/) | Original and prepared Formula 1 data |
| [Preprocessing notebook](UAS_EDW%20.ipynb) | Python data preparation and validation |
| [database/](database/) | Eight ordered SQL scripts and database backups |
| [diagrams/](diagrams/) | OLTP ERD and data warehouse Star Schema |
| [analytics/](analytics/) | Analytical CSV files and Excel PivotTables |
| [visuals/](visuals/) | Four final analytical charts |
| [Technical report](Final%20Report%20EDW.pdf) | Project requirements, design, implementation, validation, and findings |

## How to Reproduce

1. Review the preprocessing notebook and source CSV files in Google Colab.
2. Open Microsoft SQL Server Management Studio (SSMS) and execute scripts `01_OLTP_DDL.sql`, `02_OLTP_Data_Insert.sql`, and `03_OLTP_Validation.sql` in order.
3. Create the database `OLAP_RACEWISE` if it does not already exist, then run `04_OLAP_DDL.sql`.
4. Run `05_ETL_Dimensions.sql`, `06_ETL_Fact.sql`, and `07_OLAP_Validation.sql` in order.
5. Run `08_OLAP_Cubes.sql` to create the two analytical views and obtain the analysis datasets.
6. Open [RACEWISE_Analytics.xlsx](analytics/RACEWISE_Analytics.xlsx) in Microsoft Excel to explore the PivotTables and charts.

Use a fresh SQL Server environment for a clean rebuild. The database backups are included as an alternative to rebuilding the databases from scripts.

## Limitations and Future Development

- The analysis covers Grand Prix results from 2022–2024 and excludes sprint races, pit stops, qualifying, and telemetry.
- Season lengths and constructor name changes can affect comparisons across years.
- Non-completion statuses do not independently establish the root cause of a failure.
- Future enhancements could include automated incremental ETL, expanded historical coverage, and interactive BI dashboards.

## Author

**Daffa Irgi Ramadhan**  
BINUS University  
Enterprise Data Warehouse Final Project
