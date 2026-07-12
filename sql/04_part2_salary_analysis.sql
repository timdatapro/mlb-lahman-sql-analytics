-- =====================================================================
-- MLB Final Project — Part II: Salary Analysis
-- PostgreSQL (database: maven_advanced_sql, schema: public)
--
-- Source: SABR Lahman Database 2025
-- Table used: salaries
-- Data note: salaries data is last updated 2016 in the source data
-- (SABR limitation, not a load issue) — covers 1985-2016, 35 teams.
-- =====================================================================

-- ---------------------------------------------------------------------
-- a) Return the top 20% of teams in terms of average annual spending
--
-- 35 teams total; NTILE(5) splits into 5 equal buckets of 7 teams each,
-- so tile 1 = top 20% exactly (no remainder to worry about).
-- ---------------------------------------------------------------------
WITH team_annual_spending AS (
    SELECT
        team_id,
        year_id,
        SUM(salary) AS annual_spending
    FROM public.salaries
    GROUP BY team_id, year_id
),
team_avg_spending AS (
    SELECT
        team_id,
        AVG(annual_spending) AS avg_annual_spending
    FROM team_annual_spending
    GROUP BY team_id
),
ranked_teams AS (
    SELECT
        team_id,
        avg_annual_spending,
        NTILE(5) OVER (ORDER BY avg_annual_spending DESC) AS spending_tile
    FROM team_avg_spending
)
SELECT
    team_id,
    ROUND(avg_annual_spending, 2) AS avg_annual_spending
FROM ranked_teams
WHERE spending_tile = 1
ORDER BY avg_annual_spending DESC;


-- ---------------------------------------------------------------------
-- b) For each team, show the cumulative sum of spending over the years
-- ---------------------------------------------------------------------
WITH team_annual_spending AS (
    SELECT
        team_id,
        year_id,
        SUM(salary) AS annual_spending
    FROM public.salaries
    GROUP BY team_id, year_id
)
SELECT
    team_id,
    year_id,
    annual_spending,
    SUM(annual_spending) OVER (
        PARTITION BY team_id
        ORDER BY year_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_spending
FROM team_annual_spending
ORDER BY team_id, year_id;


-- ---------------------------------------------------------------------
-- c) Return the first year that each team's cumulative spending
--    surpassed 1 billion
--
-- Note: only 28 of 35 teams ever cross $1B within the 1985-2016 window
-- covered by this data — the remaining 7 simply never reach the
-- threshold in the available years, which is expected, not an error.
-- ---------------------------------------------------------------------
WITH team_annual_spending AS (
    SELECT
        team_id,
        year_id,
        SUM(salary) AS annual_spending
    FROM public.salaries
    GROUP BY team_id, year_id
),
team_cumulative AS (
    SELECT
        team_id,
        year_id,
        SUM(annual_spending) OVER (
            PARTITION BY team_id
            ORDER BY year_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_spending
    FROM team_annual_spending
)
SELECT
    team_id,
    MIN(year_id) AS first_year_over_1b
FROM team_cumulative
WHERE cumulative_spending > 1000000000
GROUP BY team_id
ORDER BY first_year_over_1b, team_id;
