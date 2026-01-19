-- Agregirane tablice i materialized view-i za brže analize u SAVA_TOURISM_DB
\set ON_ERROR_STOP on

SET search_path TO sava_tourism;

-- =====================================================================
-- 1) Godišnji panel po državi (tourism_country_year)
-- =====================================================================

CREATE TABLE IF NOT EXISTS tourism_country_year (
    country_code           VARCHAR(2) REFERENCES countries(country_code),
    year                   INT,
    total_arrivals         NUMERIC,
    total_overnight_stays  NUMERIC,
    avg_length_of_stay     NUMERIC,
    avg_occupancy_rate     NUMERIC,
    river_visitors         NUMERIC,
    river_revenues         NUMERIC,
    PRIMARY KEY (country_code, year)
);

-- Procedura popunjavanja (TRUNCATE + INSERT)
TRUNCATE TABLE tourism_country_year;

INSERT INTO tourism_country_year (
    country_code,
    year,
    total_arrivals,
    total_overnight_stays,
    avg_length_of_stay,
    avg_occupancy_rate,
    river_visitors,
    river_revenues
)
SELECT
    vs.country_code,
    vs.year,
    SUM(vs.arrivals) AS total_arrivals,
    SUM(vs.overnight_stays) AS total_overnight_stays,
    CASE WHEN SUM(vs.arrivals) > 0
         THEN ROUND(SUM(vs.overnight_stays)::numeric / SUM(vs.arrivals), 2)
         ELSE NULL
    END AS avg_length_of_stay,
    (
        SELECT AVG(a.occupancy_rate)
        FROM accommodation_statistics a
        WHERE a.country_code = vs.country_code
          AND a.year = vs.year
    ) AS avg_occupancy_rate,
    (
        SELECT SUM(p.visitors)
        FROM tourism_products_overview p
        WHERE p.country_code = vs.country_code
          AND p.year = vs.year
          AND p.product_type = 'River_tourism'
    ) AS river_visitors,
    (
        SELECT SUM(p.revenues)
        FROM tourism_products_overview p
        WHERE p.country_code = vs.country_code
          AND p.year = vs.year
          AND p.product_type = 'River_tourism'
    ) AS river_revenues
FROM visitor_statistics vs
GROUP BY vs.country_code, vs.year
ORDER BY vs.country_code, vs.year;


-- =====================================================================
-- 2) Regionalni godišnji panel (tourism_region_year)
-- =====================================================================

CREATE TABLE IF NOT EXISTS tourism_region_year (
    country_code           VARCHAR(2) REFERENCES countries(country_code),
    nuts_code              TEXT REFERENCES regions(region_code),
    year                   INT,
    total_arrivals         NUMERIC,
    total_overnight_stays  NUMERIC,
    avg_length_of_stay     NUMERIC,
    avg_occupancy_rate     NUMERIC,
    PRIMARY KEY (country_code, nuts_code, year)
);

TRUNCATE TABLE tourism_region_year;

INSERT INTO tourism_region_year (
    country_code,
    nuts_code,
    year,
    total_arrivals,
    total_overnight_stays,
    avg_length_of_stay,
    avg_occupancy_rate
)
SELECT
    vs.country_code,
    vs.nuts_code,
    vs.year,
    SUM(vs.arrivals) AS total_arrivals,
    SUM(vs.overnight_stays) AS total_overnight_stays,
    CASE WHEN SUM(vs.arrivals) > 0
         THEN ROUND(SUM(vs.overnight_stays)::numeric / SUM(vs.arrivals), 2)
         ELSE NULL
    END AS avg_length_of_stay,
    (
        SELECT AVG(a.occupancy_rate)
        FROM accommodation_statistics a
        WHERE a.country_code = vs.country_code
          AND a.year = vs.year
          AND a.nuts_code = vs.nuts_code
    ) AS avg_occupancy_rate
FROM visitor_statistics vs
WHERE vs.nuts_code IS NOT NULL
GROUP BY vs.country_code, vs.nuts_code, vs.year
ORDER BY vs.country_code, vs.nuts_code, vs.year;


-- =====================================================================
-- 3) Materialized view: tourism_country_year_mv
-- =====================================================================

DROP MATERIALIZED VIEW IF EXISTS tourism_country_year_mv;

CREATE MATERIALIZED VIEW tourism_country_year_mv AS
SELECT
    tcy.country_code,
    c.country_name,
    tcy.year,
    tcy.total_arrivals,
    tcy.total_overnight_stays,
    tcy.avg_length_of_stay,
    tcy.avg_occupancy_rate,
    tcy.river_visitors,
    tcy.river_revenues
FROM tourism_country_year tcy
LEFT JOIN countries c ON tcy.country_code = c.country_code
WITH DATA;

CREATE INDEX ON tourism_country_year_mv (country_code, year);


-- =====================================================================
-- 4) Materialized view: tourism_region_year_mv
-- =====================================================================

DROP MATERIALIZED VIEW IF EXISTS tourism_region_year_mv;

CREATE MATERIALIZED VIEW tourism_region_year_mv AS
SELECT
    try.country_code,
    c.country_name,
    try.nuts_code,
    r.region_name,
    r.level AS region_level,
    try.year,
    try.total_arrivals,
    try.total_overnight_stays,
    try.avg_length_of_stay,
    try.avg_occupancy_rate
FROM tourism_region_year try
LEFT JOIN countries c ON try.country_code = c.country_code
LEFT JOIN regions   r ON try.nuts_code    = r.region_code
WITH DATA;

CREATE INDEX ON tourism_region_year_mv (country_code, nuts_code, year);


-- =====================================================================
-- 5) Kako osvježiti (komentar)
-- =====================================================================
--  Kada se promijene osnovne tablice (npr. dodatne godine), dovoljno je ponovno
--  pokrenuti ovaj skript ili ručno:
--    TRUNCATE tourism_country_year;
--    INSERT ... (gore definirano);
--    TRUNCATE tourism_region_year;
--    INSERT ...;
--    REFRESH MATERIALIZED VIEW tourism_country_year_mv;
--    REFRESH MATERIALIZED VIEW tourism_region_year_mv;

