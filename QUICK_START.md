# SAVA_TOURISM_DB – Quick Start

Ovaj dokument je kratak vodič za brzi početak rada sa SAVA_TOURISM_DB.
Za detalje koristi dokumente u `04_DOCUMENTATION/`.

## 1. Što je SAVA_TOURISM_DB?

Jedinstvena baza za turizam u državama sliva rijeke Save (SI, HR, BA, RS, ME)
optimizirana za PostgreSQL + BI alate.

Glavne komponente:
- direktoriji s CSV podacima (RAW, PROCESSED),
- PostgreSQL shema `sava_tourism`,
- ETL skripte (`schema.sql`, `import_data.py`, `run_all.sh`),
- SQL testovi i agregacije (u `05_SQL_TESTS/`),
- dokumentacija (u `04_DOCUMENTATION/`).

## 2. Preduvjeti

- PostgreSQL baza (npr. `sava_tourism_db`).
- Python 3 + paket `psycopg2` ili `psycopg2-binary`.
- Kloniran/fizički dostupan direktorij `SAVA_TOURISM_DB/`.

## 3. Jednokratno postavljanje baze

1. Kreiraj praznu bazu u PostgreSQL-u:

```sql
CREATE DATABASE sava_tourism_db;
```

2. Pokreni shemu:

```bash
cd SAVA_TOURISM_DB
psql -d sava_tourism_db -f schema.sql
```

## 4. Postavljanje env varijabli

Prije uvoza podataka postavi PostgreSQL varijable:

```bash
export PGHOST=localhost
export PGPORT=5432
export PGDATABASE=sava_tourism_db
export PGUSER=your_user
export PGPASSWORD=your_password
```

## 5. Brzi uvoz podataka i testovi

Najbrži način je koristiti all-in-one skriptu:

```bash
cd SAVA_TOURISM_DB
chmod +x run_all.sh
./run_all.sh
```

Ona će:
1. pokrenuti `schema.sql` (ako postoji),
2. pokrenuti `import_data.py` (lookup + RAW + PROCESSED CSV-e),
3. pokrenuti sve SQL test skripte iz `05_SQL_TESTS/`.

## 6. (Opcionalno) Agregacije i materialized view-i

Za brže analize (godišnji/regionalni paneli):

```bash
psql -d sava_tourism_db -f 05_SQL_TESTS/aggregations.sql
```

To će popuniti:
- `tourism_country_year` i `tourism_region_year`,
- materialized view-e `tourism_country_year_mv` i `tourism_region_year_mv`.

## 7. (Opcionalno) Sava Corridor view-i

Ako želiš posebne view-e za Sava koridor:

```bash
psql -d sava_tourism_db -f 05_SQL_TESTS/sava_corridor_views.sql
```

Zatim napuni tablicu `sava_tourism.sava_corridor_regions` s popisom regija
(NUTS/LAU/turističke) koje pripadaju koridoru. Nakon toga možeš koristiti
view-e `sava_corridor_country_year`, `sava_corridor_region_year`, itd.

## 8. Gdje se nalaze podaci u bazi?

Shema: `sava_tourism`

- RAW tablice: `raw_tourism_data`, `raw_infrastructure_data`, `raw_product_data`.
- PROCESSED tablice: `accommodation_statistics`, `visitor_statistics`,
  `infrastructure_index`, `tourism_products_overview`.
- Lookup: `countries`, `regions`, `accommodation_types`, `markets`,
  `infrastructure_types`, `tourism_product_types`, `product_lifecycle_stages`, `seasons`.
- Agregirani paneli: `tourism_country_year`, `tourism_region_year` (+ `_mv` view-i).

## 9. Prvi SQL upiti

Primjer: broj dolazaka i noćenja po državi i godini:

```sql
SELECT *
FROM sava_tourism.tourism_country_year_mv
ORDER BY country_code, year;
```

Primjer: mjesečni panel posjeta po tržištima:

```sql
SELECT *
FROM sava_tourism.vw_visitor_statistics_enriched
ORDER BY country_code, year, month, market;
```

## 10. Prvi koraci u BI alatu

1. Dodaj PostgreSQL konekciju na `sava_tourism_db`.
2. Kao glavne tablice koristi:
   - `sava_tourism.tourism_country_year_mv`
   - `sava_tourism.tourism_region_year_mv`
   - `sava_tourism.vw_accommodation_statistics_enriched`
   - `sava_tourism.vw_visitor_statistics_enriched`
3. Lookup tablice koristi kao dimenzije (countries, regions, markets...).

Za detaljne primjere vidi: `04_DOCUMENTATION/methodology/BI_usage_examples.md`.

## 11. Gdje tražiti detalje?

- Arhitektura i scenariji: `04_DOCUMENTATION/methodology/system_overview.md`
- Sirovi podaci (01_RAW_DATA): `04_DOCUMENTATION/methodology/raw_data_collection.md`
- Procesirani podaci (02_PROCESSED_DATA): `processing_pipeline.md`
- Rječnik podataka: `04_DOCUMENTATION/data_dictionary/01_RAW_DATA_02_PROCESSED_DATA_03_ANALYSIS_OUTPUTS_data_dictionary.md`
- Kvaliteta i testovi: `04_DOCUMENTATION/quality_reports/validation_guidelines.md`
- BI primjeri: `04_DOCUMENTATION/methodology/BI_usage_examples.md`
