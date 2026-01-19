-- Test 01: Osnovne provjere lookup tablica u shemi sava_tourism
\set ON_ERROR_STOP on

SET search_path TO sava_tourism;

-- 1) Broj redaka u svakoj lookup tablici
SELECT 'accommodation_types' AS table_name, COUNT(*) AS n FROM accommodation_types
UNION ALL
SELECT 'markets', COUNT(*) FROM markets
UNION ALL
SELECT 'infrastructure_types', COUNT(*) FROM infrastructure_types
UNION ALL
SELECT 'tourism_product_types', COUNT(*) FROM tourism_product_types
UNION ALL
SELECT 'product_lifecycle_stages', COUNT(*) FROM product_lifecycle_stages
UNION ALL
SELECT 'seasons', COUNT(*) FROM seasons
ORDER BY table_name;

-- 2) Primjer sadržaja po tablici (prvih nekoliko redaka)

SELECT 'accommodation_types' AS table_name, *
FROM accommodation_types
ORDER BY accommodation_type
LIMIT 10;

SELECT 'markets' AS table_name, *
FROM markets
ORDER BY market_code
LIMIT 10;

SELECT 'tourism_product_types' AS table_name, *
FROM tourism_product_types
ORDER BY product_type
LIMIT 10;
