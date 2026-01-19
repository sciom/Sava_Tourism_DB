-- Učitavanje RAW i PROCESSED CSV datoteka u PostgreSQL koristeći \COPY
-- Pretpostavlja se da je shema `sava_tourism` već kreirana i da se ovaj skript
-- pokreće iz root direktorija projekta Sava_2026.

\set ON_ERROR_STOP on

-- =====================================================================
-- 1) RAW DATA – po državama
--    Mapiranje na:
--      - sava_tourism.raw_tourism_data
--      - sava_tourism.raw_infrastructure_data
--      - sava_tourism.raw_product_data
-- =====================================================================

-- Napomena: ovdje ručno zadavamo country_code po državi.

-- ---------------------------
-- Slovenia (SI)
-- ---------------------------
\COPY sava_tourism.raw_tourism_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    accommodation_type,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Slovenia/Slovenia_raw_tourism_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_tourism_data
SET country_code = 'SI'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL;

\COPY sava_tourism.raw_infrastructure_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Slovenia/Slovenia_raw_infrastructure_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_infrastructure_data
SET country_code = 'SI'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL;

\COPY sava_tourism.raw_product_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    product_type,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Slovenia/Slovenia_raw_product_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_product_data
SET country_code = 'SI'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL;


-- ---------------------------
-- Croatia (HR)
-- ---------------------------
\COPY sava_tourism.raw_tourism_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    accommodation_type,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Croatia/Croatia_raw_tourism_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_tourism_data
SET country_code = 'HR'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND nuts_code LIKE 'HR%';

\COPY sava_tourism.raw_infrastructure_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Croatia/Croatia_raw_infrastructure_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_infrastructure_data
SET country_code = 'HR'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND nuts_code LIKE 'HR%';

\COPY sava_tourism.raw_product_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    product_type,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Croatia/Croatia_raw_product_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_product_data
SET country_code = 'HR'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND nuts_code LIKE 'HR%';


-- ---------------------------
-- Bosnia and Herzegovina (BA)
-- ---------------------------
\COPY sava_tourism.raw_tourism_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    accommodation_type,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Bosnia_Herzegovina/Bosnia_Herzegovina_raw_tourism_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_tourism_data
SET country_code = 'BA'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND (nuts_code LIKE 'BA%' OR nuts_code IS NULL);

\COPY sava_tourism.raw_infrastructure_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Bosnia_Herzegovina/Bosnia_Herzegovina_raw_infrastructure_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_infrastructure_data
SET country_code = 'BA'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND (nuts_code LIKE 'BA%' OR nuts_code IS NULL);

\COPY sava_tourism.raw_product_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    product_type,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Bosnia_Herzegovina/Bosnia_Herzegovina_raw_product_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_product_data
SET country_code = 'BA'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND (nuts_code LIKE 'BA%' OR nuts_code IS NULL);


-- ---------------------------
-- Serbia (RS)
-- ---------------------------
\COPY sava_tourism.raw_tourism_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    accommodation_type,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Serbia/Serbia_raw_tourism_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_tourism_data
SET country_code = 'RS'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND (nuts_code LIKE 'RS%' OR nuts_code IS NULL);

\COPY sava_tourism.raw_infrastructure_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Serbia/Serbia_raw_infrastructure_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_infrastructure_data
SET country_code = 'RS'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND (nuts_code LIKE 'RS%' OR nuts_code IS NULL);

\COPY sava_tourism.raw_product_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    product_type,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Serbia/Serbia_raw_product_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_product_data
SET country_code = 'RS'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND (nuts_code LIKE 'RS%' OR nuts_code IS NULL);


-- ---------------------------
-- Montenegro (ME)
-- ---------------------------
\COPY sava_tourism.raw_tourism_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    accommodation_type,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Montenegro/Montenegro_raw_tourism_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_tourism_data
SET country_code = 'ME'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND (nuts_code LIKE 'ME%' OR nuts_code IS NULL);

\COPY sava_tourism.raw_infrastructure_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Montenegro/Montenegro_raw_infrastructure_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_infrastructure_data
SET country_code = 'ME'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND (nuts_code LIKE 'ME%' OR nuts_code IS NULL);

\COPY sava_tourism.raw_product_data (
    source,
    year,
    month,
    region,
    nuts_code,
    location_name,
    product_type,
    indicator_name,
    unit,
    value,
    notes
) FROM 'SAVA_TOURISM_DB/01_RAW_DATA/Montenegro/Montenegro_raw_product_data.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

UPDATE sava_tourism.raw_product_data
SET country_code = 'ME'
WHERE country_code IS NULL AND source IS NOT NULL AND location_name IS NOT NULL
  AND (nuts_code LIKE 'ME%' OR nuts_code IS NULL);


-- =====================================================================
-- 2) PROCESSED DATA – jedinstvene panel/tablice
--    Mapiranje na:
--      - sava_tourism.accommodation_statistics
--      - sava_tourism.visitor_statistics
--      - sava_tourism.infrastructure_index
--      - sava_tourism.tourism_products_overview
-- =====================================================================

\COPY sava_tourism.accommodation_statistics (
    country_code,
    year,
    month,
    region,
    nuts_code,
    location_name,
    accommodation_type,
    capacity_beds,
    arrivals,
    overnight_stays,
    occupancy_rate,
    purpose_of_stay,
    notes
) FROM 'SAVA_TOURISM_DB/02_PROCESSED_DATA/accommodation_statistics/accommodation_statistics_panel.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

\COPY sava_tourism.visitor_statistics (
    country_code,
    year,
    month,
    region,
    nuts_code,
    location_name,
    market,
    arrivals,
    overnight_stays,
    avg_length_of_stay,
    season,
    distribution_channel,
    notes
) FROM 'SAVA_TOURISM_DB/02_PROCESSED_DATA/visitor_statistics/visitor_statistics_panel.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

\COPY sava_tourism.infrastructure_index (
    country_code,
    year,
    region,
    nuts_code,
    location_name,
    infrastructure_type,
    capacity,
    quality_index,
    accessibility_index,
    seasonality_index,
    notes
) FROM 'SAVA_TOURISM_DB/02_PROCESSED_DATA/infrastructure_data/infrastructure_index.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');

\COPY sava_tourism.tourism_products_overview (
    country_code,
    year,
    region,
    nuts_code,
    location_name,
    product_type,
    theme,
    stage_in_lifecycle,
    visitors,
    revenues,
    pricing_category,
    notes
) FROM 'SAVA_TOURISM_DB/02_PROCESSED_DATA/product_specific/tourism_products_overview.csv'
  WITH (FORMAT csv, HEADER true, DELIMITER ',');
