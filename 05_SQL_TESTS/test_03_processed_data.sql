-- Test 03: Provjere PROCESSED podataka (accommodation_statistics, visitor_statistics, infrastructure_index, tourism_products_overview)
\set ON_ERROR_STOP on

SET search_path TO sava_tourism;

-- 1) Broj redaka po tablici
SELECT 'accommodation_statistics' AS table_name, COUNT(*) AS n FROM accommodation_statistics
UNION ALL
SELECT 'visitor_statistics', COUNT(*) FROM visitor_statistics
UNION ALL
SELECT 'infrastructure_index', COUNT(*) FROM infrastructure_index
UNION ALL
SELECT 'tourism_products_overview', COUNT(*) FROM tourism_products_overview
ORDER BY table_name;

-- 2) Provjera da country_code nije NULL
SELECT 'accommodation_statistics' AS table_name, COUNT(*) AS n_null_country
FROM accommodation_statistics
WHERE country_code IS NULL
UNION ALL
SELECT 'visitor_statistics', COUNT(*) FROM visitor_statistics WHERE country_code IS NULL
UNION ALL
SELECT 'infrastructure_index', COUNT(*) FROM infrastructure_index WHERE country_code IS NULL
UNION ALL
SELECT 'tourism_products_overview', COUNT(*) FROM tourism_products_overview WHERE country_code IS NULL
ORDER BY table_name;

-- 3) Primjer nekoliko redaka iz svake tablice
SELECT 'accommodation_statistics' AS table_name, *
FROM accommodation_statistics
ORDER BY country_code, year, month
LIMIT 15;

SELECT 'visitor_statistics' AS table_name, *
FROM visitor_statistics
ORDER BY country_code, year, month
LIMIT 15;

SELECT 'infrastructure_index' AS table_name, *
FROM infrastructure_index
ORDER BY country_code, year
LIMIT 15;

SELECT 'tourism_products_overview' AS table_name, *
FROM tourism_products_overview
ORDER BY country_code, year
LIMIT 15;
