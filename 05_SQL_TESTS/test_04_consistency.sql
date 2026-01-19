-- Test 04: Konzistentnost između lookup tablica i glavnih tablica
\set ON_ERROR_STOP on

SET search_path TO sava_tourism;

-- 1) accommodation_type izvan lookup-a
SELECT DISTINCT t.accommodation_type
FROM accommodation_statistics t
LEFT JOIN accommodation_types a
    ON t.accommodation_type = a.accommodation_type
WHERE t.accommodation_type IS NOT NULL
  AND a.accommodation_type IS NULL;

-- 2) market izvan lookup-a
SELECT DISTINCT v.market
FROM visitor_statistics v
LEFT JOIN markets m
    ON v.market = m.market_code
WHERE v.market IS NOT NULL
  AND m.market_code IS NULL;

-- 3) product_type i stage_in_lifecycle izvan lookup-a
SELECT DISTINCT p.product_type
FROM tourism_products_overview p
LEFT JOIN tourism_product_types t
    ON p.product_type = t.product_type
WHERE p.product_type IS NOT NULL
  AND t.product_type IS NULL;

SELECT DISTINCT p.stage_in_lifecycle
FROM tourism_products_overview p
LEFT JOIN product_lifecycle_stages s
    ON p.stage_in_lifecycle = s.stage_in_lifecycle
WHERE p.stage_in_lifecycle IS NOT NULL
  AND s.stage_in_lifecycle IS NULL;
