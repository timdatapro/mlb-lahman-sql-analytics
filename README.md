# mlb-lahman-sql-analytics

![MLB Advanced SQL Analytics](assets/mlb-lahman-sql-analytics.png)

Advanced SQL analysis of the Lahman Baseball Database (1871-2025) — school pipelines, team payroll, and player careers across 150+ years of MLB history, built with window functions, CTEs, and pivoting in PostgreSQL.

## Overview

This project analyzes the [Lahman Baseball Database](https://sabr.org/lahman-database/) — a comprehensive historical MLB dataset maintained by SABR — to answer 12 questions across four areas:

1. **School Analysis** — which colleges produce the most MLB players, and how that's changed by decade
2. **Salary Analysis** — team payroll trends, cumulative spending, and the top-spending franchises
3. **Player Career Analysis** — career length, age at debut/retirement, and team loyalty
4. **Player Comparison Analysis** — shared birthdays, batting-hand distribution by team, and how player height/weight have changed over time

Originally built in T-SQL against a 2014-cutoff dataset, then fully rebuilt on PostgreSQL using the refreshed 2025-season SABR release.

## Tech stack

- **Database**: PostgreSQL
- **Techniques**: Window functions (`RANK`, `NTILE`, `LAG`, running `SUM() OVER`), CTEs, `STRING_AGG`, `FILTER`-based conditional aggregation (pivoting)
- **Data source**: [SABR Lahman Database 2025](https://sabr.org/lahman-database/) (comma-delimited release)

## Repository structure

```
mlb-lahman-sql-analytics/
├── assets/
│   └── mlb-lahman-sql-analytics.png
├── data/                            # Raw CSV files from the SABR Lahman Database
│   ├── People.csv
│   ├── Salaries.csv
│   ├── Schools.csv
│   └── CollegePlaying.csv
├── sql/
│   ├── 01_create_tables.sql         # Table definitions
│   ├── 02_load_data.sql             # Data load (psql \copy)
│   ├── 03_part1_school_analysis.sql
│   ├── 04_part2_salary_analysis.sql
│   ├── 05_part3_player_career_analysis.sql
│   └── 06_part4_player_comparison_analysis.sql
└── README.md
```

## Data notes

- `People` is current through the 2025 season.
- `Salaries`, `Schools`, and `CollegePlaying` are capped at 2016, 2014, and 2014 respectively — a known limitation of the source data itself (SABR hasn't updated these three tables since those years), not a gap in this analysis.

## Key findings

- University of Texas at Austin, USC, and Arizona State are the all-time top MLB player producers among colleges.
- Only 28 of 35 teams have ever crossed $1B in cumulative payroll (within the available 1985–2016 salary data).
- 63 players started and ended their career on the same team while playing 10+ years.
- Average player height and weight have climbed steadily since the 1870s, with a sharp weight jump in the 1990s–2000s.

## How to reproduce

1. Create a PostgreSQL database.
2. Run `sql/01_create_tables.sql`.
3. Use the CSVs already included in `data/`, or download a fresh copy from the [SABR Lahman Database](https://sabr.org/lahman-database/).
4. Edit the file paths in `sql/02_load_data.sql` to point to your local `data/` folder, then run it.
5. Run any of the `03`–`06` analysis scripts.
