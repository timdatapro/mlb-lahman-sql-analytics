-- =====================================================================
-- MLB Final Project — PostgreSQL rebuild
-- Database: maven_advanced_sql  |  Schema: public
--
-- Source: SABR Lahman Baseball Database 2025 (comma-delimited release)
--         https://sabr.org/lahman-database/
--
-- Tables created here (named after their source CSV files):
--   people           <- People.csv           (fresh through 2025 season)
--   salaries         <- Salaries.csv         (last updated 2016 — SABR limitation)
--   schools          <- Schools.csv          (last updated 2014 — SABR limitation)
--   college_playing  <- CollegePlaying.csv   (last updated 2014 — SABR limitation)
--
-- Note on naming: in the SABR 2025 release, "Schools.csv" is the school
-- reference table (id, name, city, state, country) and "CollegePlaying.csv"
-- is the player-school-year link table. This is the OPPOSITE pairing from
-- the old course convention (tblAdvSQL_schools was the link table,
-- tblAdvSQL_school_details held school info). Tables here are named to
-- match the actual CSV source files, not the old course convention.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Drop tables if re-running (children before parents, since FKs exist)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS public.salaries;
DROP TABLE IF EXISTS public.college_playing;
DROP TABLE IF EXISTS public.schools;
DROP TABLE IF EXISTS public.people;

-- ---------------------------------------------------------------------
-- people  (from People.csv)
-- ---------------------------------------------------------------------
CREATE TABLE public.people (
    id            INTEGER PRIMARY KEY,       -- surrogate key, new in this release
    player_id     VARCHAR(9)  NOT NULL UNIQUE,
    birth_year    SMALLINT,
    birth_month   SMALLINT,
    birth_day     SMALLINT,
    birth_city    VARCHAR(40),
    birth_country VARCHAR(25),
    birth_state   VARCHAR(30),
    death_year    SMALLINT,
    death_month   SMALLINT,
    death_day     SMALLINT,
    death_country VARCHAR(25),
    death_state   VARCHAR(30),
    death_city    VARCHAR(30),
    name_first    VARCHAR(20),
    name_last     VARCHAR(25),
    name_given    VARCHAR(50),
    weight        SMALLINT,
    height        SMALLINT,
    bats          CHAR(1),
    throws        CHAR(1),
    debut         DATE,
    bbref_id      VARCHAR(9),
    final_game    DATE,
    retro_id      VARCHAR(9)
);

-- ---------------------------------------------------------------------
-- schools  (from Schools.csv) — school reference table
-- ---------------------------------------------------------------------
CREATE TABLE public.schools (
    school_id   VARCHAR(15) PRIMARY KEY,
    name_full   VARCHAR(100),
    city        VARCHAR(30),
    state       VARCHAR(15),
    country     VARCHAR(10)
);

-- ---------------------------------------------------------------------
-- college_playing  (from CollegePlaying.csv) — player/school/year link
--
-- NOTE: year_id is nullable — 337 of 17,687 rows (~1.9%) in the source
-- CSV have a blank yearID. Since a PRIMARY KEY can't contain a nullable
-- column, this table uses a surrogate SERIAL id instead. No uniqueness
-- constraint is enforced on (player_id, school_id, year_id): the source
-- data does contain some repeated combinations, and preserving every
-- row as-is is safer than silently dropping "duplicates" during load.
-- ---------------------------------------------------------------------
CREATE TABLE public.college_playing (
    id        SERIAL      PRIMARY KEY,
    player_id VARCHAR(9)  NOT NULL REFERENCES public.people(player_id),
    school_id VARCHAR(15) NOT NULL REFERENCES public.schools(school_id),
    year_id   SMALLINT
);

-- ---------------------------------------------------------------------
-- salaries  (from Salaries.csv)
-- ---------------------------------------------------------------------
CREATE TABLE public.salaries (
    year_id   SMALLINT    NOT NULL,
    team_id   VARCHAR(3)  NOT NULL,
    lg_id     VARCHAR(2)  NOT NULL,
    player_id VARCHAR(9)  NOT NULL REFERENCES public.people(player_id),
    salary    INTEGER     NOT NULL,
    PRIMARY KEY (year_id, team_id, player_id)
);

-- ---------------------------------------------------------------------
-- Helpful indexes for the final-project queries (joins/filters/sorts)
-- ---------------------------------------------------------------------
CREATE INDEX idx_college_playing_school ON public.college_playing(school_id);
CREATE INDEX idx_college_playing_year   ON public.college_playing(year_id);
CREATE INDEX idx_salaries_team_year     ON public.salaries(team_id, year_id);
CREATE INDEX idx_people_debut           ON public.people(debut);
CREATE INDEX idx_people_final_game      ON public.people(final_game);
