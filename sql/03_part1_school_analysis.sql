-- =====================================================================
-- MLB Final Project — Part I: School Analysis
-- PostgreSQL (database: maven_advanced_sql, schema: public)
--
-- Source: SABR Lahman Database 2025
-- Tables used: schools, college_playing
-- Data note: schools / college_playing are last updated 2014 in the
-- source data (SABR limitation, not a load issue) — decades after the
-- 2010s will show zero or near-zero counts, which is expected.
-- =====================================================================

-- ---------------------------------------------------------------------
-- a) In each decade, how many schools were there that produced
--    MLB players?
-- ---------------------------------------------------------------------
SELECT
    (cp.year_id / 10) * 10 AS decade,
    COUNT(DISTINCT cp.school_id) AS schools_count
FROM public.college_playing AS cp
WHERE cp.year_id IS NOT NULL
GROUP BY (cp.year_id / 10) * 10
ORDER BY decade;


-- ---------------------------------------------------------------------
-- b) What are the names of the top 5 schools that produced the
--    most players?
-- ---------------------------------------------------------------------
SELECT
    s.name_full,
    COUNT(DISTINCT cp.player_id) AS players_produced
FROM public.college_playing AS cp
JOIN public.schools AS s
    ON cp.school_id = s.school_id
GROUP BY s.name_full
ORDER BY players_produced DESC
LIMIT 5;


-- ---------------------------------------------------------------------
-- c) For each decade, what were the names of the top 3 schools that
--    produced the most players?
-- ---------------------------------------------------------------------
WITH decade_school_counts AS (
    SELECT
        (cp.year_id / 10) * 10 AS decade,
        s.name_full,
        COUNT(DISTINCT cp.player_id) AS players_produced
    FROM public.college_playing AS cp
    JOIN public.schools AS s
        ON cp.school_id = s.school_id
    WHERE cp.year_id IS NOT NULL
    GROUP BY (cp.year_id / 10) * 10, s.name_full
),
ranked AS (
    SELECT
        decade,
        name_full,
        players_produced,
        RANK() OVER (
            PARTITION BY decade
            ORDER BY players_produced DESC
        ) AS school_rank
    FROM decade_school_counts
)
SELECT
    decade,
    name_full,
    players_produced,
    school_rank
FROM ranked
WHERE school_rank <= 3
ORDER BY decade, school_rank, name_full;
