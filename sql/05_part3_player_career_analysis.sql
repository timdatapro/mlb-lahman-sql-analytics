-- =====================================================================
-- MLB Final Project — Part III: Player Career Analysis
-- PostgreSQL (database: maven_advanced_sql, schema: public)
--
-- Source: SABR Lahman Database 2025
-- Tables used: people (query a), salaries (queries b, c)
--
-- Data note on (a): "people" is current through the 2025 season, so
-- this reflects the freshest data of any query in the project.
--
-- Data note on (b) and (c): team-by-year is sourced from "salaries"
-- (same approach as the original T-SQL version of this project, which
-- also worked from a 4-table scope). This means:
--   - Coverage is limited to the ~5,149 players who have salary data
--     (out of 24,270 total players in "people"), for years 1985-2016.
--   - "Starting/ending year" here means the first/last year a player
--     appears in the salary data, which may not exactly match their
--     true debut/final game from query (a) if their career started
--     before 1985 or included years without salary records.
-- =====================================================================

-- ---------------------------------------------------------------------
-- a) For each player, calculate their age at their first (debut) game,
--    their last game, and their career length (all in years).
--    Sort from longest career to shortest career.
-- ---------------------------------------------------------------------
SELECT
    p.player_id,
    p.name_first,
    p.name_last,
    make_date(p.birth_year, p.birth_month, p.birth_day) AS birth_date,
    p.debut,
    p.final_game,
    EXTRACT(YEAR FROM AGE(p.debut, make_date(p.birth_year, p.birth_month, p.birth_day))) AS age_at_debut,
    EXTRACT(YEAR FROM AGE(p.final_game, make_date(p.birth_year, p.birth_month, p.birth_day))) AS age_at_final_game,
    EXTRACT(YEAR FROM AGE(p.final_game, p.debut)) AS career_length_years
FROM public.people p
WHERE p.birth_year IS NOT NULL
  AND p.birth_month IS NOT NULL
  AND p.birth_day IS NOT NULL
  AND p.debut IS NOT NULL
  AND p.final_game IS NOT NULL
ORDER BY career_length_years DESC, p.player_id;


-- ---------------------------------------------------------------------
-- b) What team did each player play on for their starting and
--    ending years?
-- ---------------------------------------------------------------------
WITH first_year AS (
    SELECT
        player_id, team_id, year_id,
        ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY year_id) AS rn
    FROM public.salaries
),
last_year AS (
    SELECT
        player_id, team_id, year_id,
        ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY year_id DESC) AS rn
    FROM public.salaries
)
SELECT
    f.player_id,
    f.team_id AS starting_team,
    f.year_id AS starting_year,
    l.team_id AS ending_team,
    l.year_id AS ending_year
FROM first_year f
JOIN last_year l ON f.player_id = l.player_id
WHERE f.rn = 1 AND l.rn = 1
ORDER BY f.player_id;


-- ---------------------------------------------------------------------
-- c) How many players started and ended on the same team and also
--    played for over a decade?
-- ---------------------------------------------------------------------
WITH first_year AS (
    SELECT
        player_id, team_id, year_id,
        ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY year_id) AS rn
    FROM public.salaries
),
last_year AS (
    SELECT
        player_id, team_id, year_id,
        ROW_NUMBER() OVER (PARTITION BY player_id ORDER BY year_id DESC) AS rn
    FROM public.salaries
),
career AS (
    SELECT
        f.player_id,
        f.team_id AS starting_team,
        f.year_id AS starting_year,
        l.team_id AS ending_team,
        l.year_id AS ending_year,
        l.year_id - f.year_id AS career_length
    FROM first_year f
    JOIN last_year l ON f.player_id = l.player_id
    WHERE f.rn = 1 AND l.rn = 1
)
SELECT COUNT(*) AS num_players
FROM career
WHERE starting_team = ending_team
  AND career_length > 10;
