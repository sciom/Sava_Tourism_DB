-- View-i fokusirani na Sava tourism corridor u shemi sava_tourism
\set ON_ERROR_STOP on

SET search_path TO sava_tourism;

-- =====================================================================
-- 1) Pomoćna lookup tablica: sava_corridor_regions
--    Ovdje se ručno održava popis regija (NUTS/LAU/turističke) koje
--    se smatraju dijelom Sava koridora.
-- =====================================================================

CREATE TABLE IF NOT EXISTS sava_corridor_regions (
    region_code   TEXT PRIMARY KEY,   -- referenca na regions.region_code
    region_name   TEXT,               -- opisni naziv (može se preuzeti i iz regions)
    country_code  VARCHAR(2) REFERENCES countries(country_code),
    notes         TEXT
);

-- Napomena: punjenje ove tablice radiš ručno ili kroz poseban CSV,
-- npr. svi NUTS/LAU koji leže uz Savu i ključne destinacije uz rijeku.


-- =====================================================================
-- 2) View: sava_corridor_visitor_stats
--    Posjetiteljska statistika za regije u Sava koridoru (mjesečna razina)
-- =====================================================================

CREATE OR REPLACE VIEW sava_corridor_visitor_stats AS
SELECT
    v.id,
    v.country_code,
    c.country_name,
    v.year,
    v.month,
    v.region,
    v.nuts_code,
    r.region_name,
    sc.region_code    AS corridor_region_code,
    v.location_name,
     v.market,
     m.market_name,
     m."market_group"        AS market_group,
    v.arrivals,
    v.overnight_stays,
    v.avg_length_of_stay,
    v.season,
    v.distribution_channel,
    v.notes
FROM visitor_statistics v
JOIN sava_corridor_regions sc
  ON v.nuts_code = sc.region_code
LEFT JOIN countries c ON v.country_code = c.country_code
LEFT JOIN regions   r ON v.nuts_code    = r.region_code
LEFT JOIN markets   m ON v.market       = m.market_code;


-- =====================================================================
-- 3) View: sava_corridor_accommodation_stats
--    Smještajna statistika za Sava koridor (mjesečna razina)
-- =====================================================================

CREATE OR REPLACE VIEW sava_corridor_accommodation_stats AS
SELECT
    a.id,
    a.country_code,
    c.country_name,
    a.year,
    a.month,
    a.region,
    a.nuts_code,
    r.region_name,
    sc.region_code    AS corridor_region_code,
    a.location_name,
    a.accommodation_type,
    at.description    AS accommodation_type_desc,
    a.capacity_beds,
    a.arrivals,
    a.overnight_stays,
    a.occupancy_rate,
    a.purpose_of_stay,
    a.notes
FROM accommodation_statistics a
JOIN sava_corridor_regions sc
  ON a.nuts_code = sc.region_code
LEFT JOIN countries            c  ON a.country_code        = c.country_code
LEFT JOIN regions              r  ON a.nuts_code           = r.region_code
LEFT JOIN accommodation_types  at ON a.accommodation_type  = at.accommodation_type;


-- =====================================================================
-- 4) View: sava_corridor_country_year
--    Godišnji panel po državi za Sava koridor
-- =====================================================================

CREATE OR REPLACE VIEW sava_corridor_country_year AS
SELECT
    vs.country_code,
    c.country_name,
    vs.year,
    SUM(vs.arrivals)        AS total_arrivals,
    SUM(vs.overnight_stays) AS total_overnight_stays,
    CASE WHEN SUM(vs.arrivals) > 0
         THEN ROUND(SUM(vs.overnight_stays)::numeric / SUM(vs.arrivals), 2)
         ELSE NULL
    END AS avg_length_of_stay
FROM visitor_statistics vs
JOIN sava_corridor_regions sc
  ON vs.nuts_code = sc.region_code
LEFT JOIN countries c ON vs.country_code = c.country_code
GROUP BY vs.country_code, c.country_name, vs.year
ORDER BY vs.country_code, vs.year;


-- =====================================================================
-- 5) View: sava_corridor_region_year
--    Godišnji panel po regiji u Sava koridoru
-- =====================================================================

CREATE OR REPLACE VIEW sava_corridor_region_year AS
SELECT
    vs.country_code,
    c.country_name,
    vs.nuts_code,
    r.region_name,
    r.level          AS region_level,
    vs.year,
    SUM(vs.arrivals)        AS total_arrivals,
    SUM(vs.overnight_stays) AS total_overnight_stays,
    CASE WHEN SUM(vs.arrivals) > 0
         THEN ROUND(SUM(vs.overnight_stays)::numeric / SUM(vs.arrivals), 2)
         ELSE NULL
    END AS avg_length_of_stay
FROM visitor_statistics vs
JOIN sava_corridor_regions sc
  ON vs.nuts_code = sc.region_code
LEFT JOIN countries c ON vs.country_code = c.country_code
LEFT JOIN regions   r ON vs.nuts_code    = r.region_code
GROUP BY vs.country_code, c.country_name, vs.nuts_code, r.region_name, r.level, vs.year
ORDER BY vs.country_code, vs.nuts_code, vs.year;


-- =====================================================================
-- 6) Napomene za korištenje u BI alatima
-- =====================================================================
--  - Popuni tablicu sava_corridor_regions s listom region_code vrijednosti
--    koje definiraju Sava koridor (npr. insertom ili COPY iz CSV-a).
--  - Zatim koristi:
--      * sava_corridor_country_year  – za usporedbe država unutar koridora
--      * sava_corridor_region_year   – za karte i regionalne analize koridora
--      * sava_corridor_visitor_stats – za detaljnije mjesečne serije po tržištima
--      * sava_corridor_accommodation_stats – za smještajne kapacitete i noćenja
--  - U BI alatu ove view-e možeš označiti kao posebne "Sava Corridor" modele.
