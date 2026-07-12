-- =====================================================================
-- MLB Final Project — data load script
-- Run with psql (uses \copy, so paths are resolved on YOUR machine,
-- not the server — this works even if psql and the server are on
-- different machines, and needs no special server-side permissions).
--
-- Usage:
--   psql -U postgres -d maven_advanced_sql -f 02_load_data.sql
--
-- IMPORTANT: replace the 4 file paths below (inside the single quotes)
-- with wherever you unzipped lahman_1871-2025_csv.zip on your machine.
-- Use forward slashes (/) even on Windows, e.g. 'C:/Temp/mlb/People.csv'
-- — Windows accepts forward slashes fine, and psql is more reliable
-- with them than with backslashes.
-- =====================================================================

-- ---------------------------------------------------------------------
-- people  (People.csv has a UTF-8 BOM — ENCODING 'UTF8' handles it)
-- ---------------------------------------------------------------------
\copy public.people (id, player_id, birth_year, birth_month, birth_day, birth_city, birth_country, birth_state, death_year, death_month, death_day, death_country, death_state, death_city, name_first, name_last, name_given, weight, height, bats, throws, debut, bbref_id, final_game, retro_id) FROM 'C:/Temp/mlb/People.csv' WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8')

-- ---------------------------------------------------------------------
-- schools  (Schools.csv also has a UTF-8 BOM)
-- ---------------------------------------------------------------------
\copy public.schools (school_id, name_full, city, state, country) FROM 'C:/Temp/mlb/Schools.csv' WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8')

-- ---------------------------------------------------------------------
-- college_playing  (plain ASCII, no BOM)
-- 337 of 17,687 rows have a blank yearID in the source data — NULL '' handles this
-- ---------------------------------------------------------------------
\copy public.college_playing (player_id, school_id, year_id) FROM 'C:/Temp/mlb/CollegePlaying.csv' WITH (FORMAT csv, HEADER true, NULL '')

-- ---------------------------------------------------------------------
-- salaries  (plain ASCII, no BOM)
-- ---------------------------------------------------------------------
\copy public.salaries (year_id, team_id, lg_id, player_id, salary) FROM 'C:/Temp/mlb/Salaries.csv' WITH (FORMAT csv, HEADER true, NULL '')

-- ---------------------------------------------------------------------
-- Row-count sanity check — expected: people 24270, schools 1287,
-- college_playing 17687, salaries 26428
-- ---------------------------------------------------------------------
SELECT 'people' AS table_name, COUNT(*) FROM public.people
UNION ALL
SELECT 'schools', COUNT(*) FROM public.schools
UNION ALL
SELECT 'college_playing', COUNT(*) FROM public.college_playing
UNION ALL
SELECT 'salaries', COUNT(*) FROM public.salaries;
