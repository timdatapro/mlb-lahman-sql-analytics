-- =====================================================================
-- MLB Final Project — Part IV: Player Comparison Analysis
-- PostgreSQL (database: maven_advanced_sql, schema: public)
--
-- Source: SABR Lahman Database 2025
-- Tables used: people (queries a, c), salaries + people (query b)
--
-- Data note: "people" is current through the 2025 season, so (a) and
-- (c) reflect the freshest data of any queries in the project. Query
-- (b) sources team-by-player from "salaries" (1985-2016 only), same
-- approach as Part III.
-- =====================================================================

-- ---------------------------------------------------------------------
-- a) Which players have the same birthday?
--
-- "Same birthday" = same calendar month/day, regardless of birth year
-- (matching the same day across 150+ years of data is far more
-- analytically interesting than matching the exact same year too).
-- ---------------------------------------------------------------------
SELECT
    birth_month,
    birth_day,
    COUNT(*) AS num_players,
    STRING_AGG(name_first || ' ' || name_last, ', ' ORDER BY name_last, name_first) AS players
FROM public.people
WHERE birth_month IS NOT NULL
  AND birth_day IS NOT NULL
GROUP BY birth_month, birth_day
ORDER BY num_players DESC, birth_month, birth_day;


-- ---------------------------------------------------------------------
-- b) Create a summary table that shows for each team, what percent of
--    players bat right, left and both.
--
-- Team-by-player is sourced from "salaries" (same limitation as
-- Part III: covers 5,149 salaried players, 1985-2016, not all 24,270
-- players in "people").
-- ---------------------------------------------------------------------
WITH player_teams AS (
    SELECT DISTINCT s.team_id, s.player_id
    FROM public.salaries s
),
player_bats AS (
    SELECT
        pt.team_id,
        p.bats
    FROM player_teams pt
    JOIN public.people p ON pt.player_id = p.player_id
    WHERE p.bats IS NOT NULL
)
SELECT
    team_id,
    ROUND(100.0 * COUNT(*) FILTER (WHERE bats = 'R') / COUNT(*), 1) AS pct_right,
    ROUND(100.0 * COUNT(*) FILTER (WHERE bats = 'L') / COUNT(*), 1) AS pct_left,
    ROUND(100.0 * COUNT(*) FILTER (WHERE bats = 'B') / COUNT(*), 1) AS pct_both,
    COUNT(*) AS total_players
FROM player_bats
GROUP BY team_id
ORDER BY team_id;


-- ---------------------------------------------------------------------
-- c) How have average height and weight at debut game changed over
--    the years, and what's the decade-over-decade difference?
-- ---------------------------------------------------------------------
WITH debut_decade AS (
    SELECT
        (EXTRACT(YEAR FROM debut)::INT / 10) * 10 AS decade,
        height,
        weight
    FROM public.people
    WHERE debut IS NOT NULL
      AND height IS NOT NULL
      AND weight IS NOT NULL
),
decade_stats AS (
    SELECT
        decade,
        ROUND(AVG(height), 2) AS avg_height,
        ROUND(AVG(weight), 2) AS avg_weight
    FROM debut_decade
    GROUP BY decade
)
SELECT
    decade,
    avg_height,
    avg_weight,
    ROUND(avg_height - LAG(avg_height) OVER (ORDER BY decade), 2) AS height_diff_from_prev_decade,
    ROUND(avg_weight - LAG(avg_weight) OVER (ORDER BY decade), 2) AS weight_diff_from_prev_decade
FROM decade_stats
ORDER BY decade;
