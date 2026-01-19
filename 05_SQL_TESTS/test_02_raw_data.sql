-- Test 02: Provjere RAW podataka (raw_tourism_data, raw_infrastructure_data, raw_product_data)
\set ON_ERROR_STOP on

SET search_path TO sava_tourism;

-- 1) Broj redaka po tablici
SELECT 'raw_tourism_data' AS table_name, COUNT(*) AS n FROM raw_tourism_data
UNION ALL
SELECT 'raw_infrastructure_data', COUNT(*) FROM raw_infrastructure_data
UNION ALL
SELECT 'raw_product_data', COUNT(*) FROM raw_product_data
ORDER BY table_name;

-- 2) Raspodjela po državama
SELECT country_code, COUNT(*) AS n_rows
FROM raw_tourism_data
GROUP BY country_code
ORDER BY country_code;

SELECT country_code, COUNT(*) AS n_rows
FROM raw_infrastructure_data
GROUP BY country_code
ORDER BY country_code;

SELECT country_code, COUNT(*) AS n_rows
FROM raw_product_data
GROUP BY country_code
ORDER BY country_code;

-- 3) Primjer nekoliko redova za vizualnu provjeru
SELECT * FROM raw_tourism_data
ORDER BY country_code, year, month
LIMIT 20;
