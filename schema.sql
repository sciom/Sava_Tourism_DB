-- =====================================================================
--  SAVA_TOURISM_DB – PostgreSQL shema
--  Ovo odgovara strukturama i skriptama koje smo definirali:
--   - import_data.py
--   - load_raw_and_processed.sql
--   - 00_LOOKUP_TABLES CSV datoteke
-- =====================================================================

\set ON_ERROR_STOP on

CREATE SCHEMA IF NOT EXISTS sava_tourism;
SET search_path TO sava_tourism;

-- =====================================================================
-- 0) POMOĆNE TABLICE / LOOKUP
-- =====================================================================

-- Države
CREATE TABLE IF NOT EXISTS countries (
    country_code  VARCHAR(2) PRIMARY KEY,
    country_name  TEXT NOT NULL
);

INSERT INTO countries (country_code, country_name) VALUES
('SI', 'Slovenia'),
('HR', 'Croatia'),
('BA', 'Bosnia and Herzegovina'),
('RS', 'Serbia'),
('ME', 'Montenegro')
ON CONFLICT (country_code) DO NOTHING;


-- Regije / NUTS ili nacionalna podjela
CREATE TABLE IF NOT EXISTS regions (
    region_code   TEXT PRIMARY KEY,
    country_code  VARCHAR(2) NOT NULL REFERENCES countries(country_code),
    region_name   TEXT NOT NULL,
    level         TEXT,
    notes         TEXT
);


-- accommodation_types
CREATE TABLE IF NOT EXISTS accommodation_types (
    accommodation_type   TEXT PRIMARY KEY,
    description          TEXT
);


-- markets
CREATE TABLE IF NOT EXISTS markets (
    market_code  TEXT PRIMARY KEY,
    market_name  TEXT NOT NULL,
    "group"      TEXT
);


-- infrastructure_types
CREATE TABLE IF NOT EXISTS infrastructure_types (
    infrastructure_type  TEXT PRIMARY KEY,
    description          TEXT
);


-- tourism_product_types
CREATE TABLE IF NOT EXISTS tourism_product_types (
    product_type  TEXT PRIMARY KEY,
    theme         TEXT,
    description   TEXT
);


-- product_lifecycle_stages
CREATE TABLE IF NOT EXISTS product_lifecycle_stages (
    stage_in_lifecycle  TEXT PRIMARY KEY,
    description         TEXT
);


-- seasons
CREATE TABLE IF NOT EXISTS seasons (
    season       TEXT PRIMARY KEY,
    description  TEXT
);


-- =====================================================================
-- 1) RAW DATA TABLICE
-- =====================================================================

-- raw_tourism_data
CREATE TABLE IF NOT EXISTS raw_tourism_data (
    id                  BIGSERIAL PRIMARY KEY,
    source              TEXT,
    country_code        VARCHAR(2) REFERENCES countries(country_code),
    year                INT,
    month               INT,
    region              TEXT,
    nuts_code           TEXT REFERENCES regions(region_code),
    location_name       TEXT,
    accommodation_type  TEXT REFERENCES accommodation_types(accommodation_type),
    indicator_name      TEXT,
    unit                TEXT,
    value               NUMERIC,
    notes               TEXT
);

CREATE INDEX IF NOT EXISTS raw_tourism_data_idx1
    ON raw_tourism_data (country_code, year, month, nuts_code, accommodation_type);


-- raw_infrastructure_data
CREATE TABLE IF NOT EXISTS raw_infrastructure_data (
    id              BIGSERIAL PRIMARY KEY,
    source          TEXT,
    country_code    VARCHAR(2) REFERENCES countries(country_code),
    year            INT,
    month           INT,
    region          TEXT,
    nuts_code       TEXT REFERENCES regions(region_code),
    location_name   TEXT,
    indicator_name  TEXT,
    unit            TEXT,
    value           NUMERIC,
    notes           TEXT
);

CREATE INDEX IF NOT EXISTS raw_infrastructure_data_idx1
    ON raw_infrastructure_data (country_code, year, month, nuts_code);


-- raw_product_data
CREATE TABLE IF NOT EXISTS raw_product_data (
    id              BIGSERIAL PRIMARY KEY,
    source          TEXT,
    country_code    VARCHAR(2) REFERENCES countries(country_code),
    year            INT,
    month           INT,
    region          TEXT,
    nuts_code       TEXT REFERENCES regions(region_code),
    location_name   TEXT,
    product_type    TEXT REFERENCES tourism_product_types(product_type),
    indicator_name  TEXT,
    unit            TEXT,
    value           NUMERIC,
    notes           TEXT
);

CREATE INDEX IF NOT EXISTS raw_product_data_idx1
    ON raw_product_data (country_code, year, month, nuts_code, product_type);


-- =====================================================================
-- 2) PROCESSED DATA TABLICE
-- =====================================================================

-- accommodation_statistics
CREATE TABLE IF NOT EXISTS accommodation_statistics (
    id                  BIGSERIAL PRIMARY KEY,
    country_code        VARCHAR(2) REFERENCES countries(country_code),
    year                INT,
    month               INT,
    region              TEXT,
    nuts_code           TEXT REFERENCES regions(region_code),
    location_name       TEXT,
    accommodation_type  TEXT REFERENCES accommodation_types(accommodation_type),
    capacity_beds       NUMERIC,
    arrivals            NUMERIC,
    overnight_stays     NUMERIC,
    occupancy_rate      NUMERIC,
    purpose_of_stay     TEXT,
    notes               TEXT
);

CREATE INDEX IF NOT EXISTS accommodation_statistics_idx1
    ON accommodation_statistics (country_code, year, month, nuts_code, accommodation_type);


-- visitor_statistics
CREATE TABLE IF NOT EXISTS visitor_statistics (
    id                   BIGSERIAL PRIMARY KEY,
    country_code         VARCHAR(2) REFERENCES countries(country_code),
    year                 INT,
    month                INT,
    region               TEXT,
    nuts_code            TEXT REFERENCES regions(region_code),
    location_name        TEXT,
    market               TEXT REFERENCES markets(market_code),
    arrivals             NUMERIC,
    overnight_stays      NUMERIC,
    avg_length_of_stay   NUMERIC,
    season               TEXT REFERENCES seasons(season),
    distribution_channel TEXT,
    notes                TEXT
);

CREATE INDEX IF NOT EXISTS visitor_statistics_idx1
    ON visitor_statistics (country_code, year, month, nuts_code, market);


-- infrastructure_index
CREATE TABLE IF NOT EXISTS infrastructure_index (
    id                   BIGSERIAL PRIMARY KEY,
    country_code         VARCHAR(2) REFERENCES countries(country_code),
    year                 INT,
    region               TEXT,
    nuts_code            TEXT REFERENCES regions(region_code),
    location_name        TEXT,
    infrastructure_type  TEXT REFERENCES infrastructure_types(infrastructure_type),
    capacity             NUMERIC,
    quality_index        NUMERIC,
    accessibility_index  NUMERIC,
    seasonality_index    NUMERIC,
    notes                TEXT
);

CREATE INDEX IF NOT EXISTS infrastructure_index_idx1
    ON infrastructure_index (country_code, year, nuts_code, infrastructure_type);


-- tourism_products_overview
CREATE TABLE IF NOT EXISTS tourism_products_overview (
    id                  BIGSERIAL PRIMARY KEY,
    country_code        VARCHAR(2) REFERENCES countries(country_code),
    year                INT,
    region              TEXT,
    nuts_code           TEXT REFERENCES regions(region_code),
    location_name       TEXT,
    product_type        TEXT REFERENCES tourism_product_types(product_type),
    theme               TEXT,
    stage_in_lifecycle  TEXT REFERENCES product_lifecycle_stages(stage_in_lifecycle),
    visitors            NUMERIC,
    revenues            NUMERIC,
    pricing_category    TEXT,
    notes               TEXT
);

CREATE INDEX IF NOT EXISTS tourism_products_overview_idx1
    ON tourism_products_overview (country_code, year, nuts_code, product_type);


-- =====================================================================
-- 3) ANALYSIS OUTPUTS TABLICE
-- =====================================================================

-- demand_models_index
CREATE TABLE IF NOT EXISTS demand_models_index (
    id               BIGSERIAL PRIMARY KEY,
    model_name       TEXT NOT NULL,
    version          TEXT,
    country_code     VARCHAR(2) REFERENCES countries(country_code),
    level            TEXT,
    time_period      TEXT,
    assumptions_file TEXT,
    input_data_file  TEXT,
    output_file      TEXT,
    created_by       TEXT,
    created_at       TIMESTAMP,
    notes            TEXT
);

CREATE INDEX IF NOT EXISTS demand_models_index_idx1
    ON demand_models_index (model_name, version, country_code);


-- strategic_analyses_index
CREATE TABLE IF NOT EXISTS strategic_analyses_index (
    id                BIGSERIAL PRIMARY KEY,
    analysis_name     TEXT NOT NULL,
    country_code      VARCHAR(2) REFERENCES countries(country_code),
    level             TEXT,
    time_period       TEXT,
    input_data_files  TEXT,
    methods_used      TEXT,
    key_findings_file TEXT,
    visuals_folder    TEXT,
    created_by        TEXT,
    created_at        TIMESTAMP,
    notes             TEXT
);

CREATE INDEX IF NOT EXISTS strategic_analyses_index_idx1
    ON strategic_analyses_index (country_code, level);


-- visualizations_index
CREATE TABLE IF NOT EXISTS visualizations_index (
    id               BIGSERIAL PRIMARY KEY,
    visual_name      TEXT NOT NULL,
    country_code     VARCHAR(2) REFERENCES countries(country_code),
    topic            TEXT,
    chart_type       TEXT,
    input_data_file  TEXT,
    output_file      TEXT,
    created_by       TEXT,
    created_at       TIMESTAMP,
    notes            TEXT
);

CREATE INDEX IF NOT EXISTS visualizations_index_idx1
    ON visualizations_index (country_code, topic, chart_type);


-- =====================================================================
-- 4) VIEW-ovi (pregledi)
-- =====================================================================

-- vw_accommodation_statistics_enriched
CREATE OR REPLACE VIEW vw_accommodation_statistics_enriched AS
SELECT
    a.id,
    a.country_code,
    c.country_name,
    a.year,
    a.month,
    a.region,
    a.nuts_code,
    r.region_name,
    r.level AS region_level,
    a.location_name,
    a.accommodation_type,
    a.capacity_beds,
    a.arrivals,
    a.overnight_stays,
    a.occupancy_rate,
    a.purpose_of_stay,
    a.notes
FROM accommodation_statistics a
LEFT JOIN countries c ON a.country_code = c.country_code
LEFT JOIN regions   r ON a.nuts_code = r.region_code;


-- vw_visitor_statistics_enriched
CREATE OR REPLACE VIEW vw_visitor_statistics_enriched AS
SELECT
    v.id,
    v.country_code,
    c.country_name,
    v.year,
    v.month,
    v.region,
    v.nuts_code,
    r.region_name,
    v.location_name,
    v.market,
    m.market_name,
    m."group" AS market_group,
    v.arrivals,
    v.overnight_stays,
    v.avg_length_of_stay,
    v.season,
    v.distribution_channel,
    v.notes
FROM visitor_statistics v
LEFT JOIN countries c ON v.country_code = c.country_code
LEFT JOIN regions   r ON v.nuts_code    = r.region_code
LEFT JOIN markets   m ON v.market       = m.market_code;


-- =====================================================================
-- KRAJ SHEME
-- =====================================================================
