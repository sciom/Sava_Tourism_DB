-- Primjeri analitičkih upita za SAVA_TOURISM_DB (PostgreSQL, shema sava_tourism)
\set ON_ERROR_STOP on

SET search_path TO sava_tourism;

-- 1) Ukupni dolasci i noćenja po državi i godini (iz PROCESSED podataka)
SELECT
    country_code,
    year,
    SUM(arrivals)        AS total_arrivals,
    SUM(overnight_stays) AS total_overnight_stays,
    CASE WHEN SUM(arrivals) > 0
         THEN ROUND(SUM(overnight_stays)::numeric / SUM(arrivals), 2)
         ELSE NULL
    END AS avg_length_of_stay
FROM visitor_statistics
GROUP BY country_code, year
ORDER BY country_code, year;


-- 2) Glavna emitivna tržišta po državi (top 5 po noćenjima u zadnjoj dostupnoj godini)
WITH last_year AS (
    SELECT MAX(year) AS y FROM visitor_statistics
), ranked AS (
    SELECT
        v.country_code,
        v.market,
        m.market_name,
        v.year,
        SUM(v.overnight_stays) AS nights,
        ROW_NUMBER() OVER (PARTITION BY v.country_code ORDER BY SUM(v.overnight_stays) DESC) AS rn
    FROM visitor_statistics v
    CROSS JOIN last_year ly
    LEFT JOIN markets m ON v.market = m.market_code
    WHERE v.year = ly.y
    GROUP BY v.country_code, v.market, m.market_name, v.year
)
SELECT *
FROM ranked
WHERE rn <= 5
ORDER BY country_code, rn;


-- 3) Iskorištenost smještajnih kapaciteta po državi i godini
SELECT
    country_code,
    year,
    AVG(occupancy_rate) AS avg_occupancy_rate,
    MIN(occupancy_rate) AS min_occupancy_rate,
    MAX(occupancy_rate) AS max_occupancy_rate
FROM accommodation_statistics
GROUP BY country_code, year
ORDER BY country_code, year;


-- 4) Indeks infrastrukture po tipu i državi (prosjek po godini)
SELECT
    country_code,
    year,
    infrastructure_type,
    AVG(quality_index)       AS avg_quality_index,
    AVG(accessibility_index) AS avg_accessibility_index,
    AVG(seasonality_index)   AS avg_seasonality_index
FROM infrastructure_index
GROUP BY country_code, year, infrastructure_type
ORDER BY country_code, year, infrastructure_type;


-- 5) Pregled turistidkih proizvoda po fazi eivotnog ciklusa i dreavi
SELECT
    country_code,
    year,
    stage_in_lifecycle,
    COUNT(*)               AS n_products,
    SUM(visitors)          AS total_visitors,
    SUM(revenues)          AS total_revenues
FROM tourism_products_overview
GROUP BY country_code, year, stage_in_lifecycle
ORDER BY country_code, year, stage_in_lifecycle;


-- 6) Primjer: fokus na rijednom turizmu (River_tourism) po dreavi i godini
SELECT
    country_code,
    year,
    COUNT(*)      AS n_river_products,
    SUM(visitors) AS river_visitors,
    SUM(revenues) AS river_revenues
FROM tourism_products_overview
WHERE product_type = 'River_tourism'
GROUP BY country_code, year
ORDER BY country_code, year;
