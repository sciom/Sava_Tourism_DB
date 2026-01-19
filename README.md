<p align="center">
  <img src="stiss_logo1.jpg" alt="STISS - Sava Tourism Intelligence & Statistics System" width="400"/>
</p>

---

# SAVA_TOURISM_DB

**This database was developed within the framework of the project:**

> **Design of a Master Plan for Sustainable Tourism Development in the Sava River Basin**  
> Reference number: **HR-ISRBC-343723-CS-QCBS**  
> Programme: Sava and Drina River Corridors Integrated Development Program (SDIP) – Phase 1, Part 4 – Regional Cooperation  
> Client: International Sava River Basin Commission (ISRBC)

---

SAVA_TOURISM_DB is a shared database for tourism analysis in the Sava River Basin countries (Slovenia, Croatia, Bosnia and Herzegovina, Serbia, Montenegro), optimised for PostgreSQL and integration with BI tools.

## Objectives

- consolidate national and project tourism data into a unified structure,
- enable comparable analyses by country, region, market and product,
- specifically support river tourism analyses (Sava corridor),
- provide a stable foundation for reporting, modelling and strategic analyses.

## Directory Structure

- `00_LOOKUP_TABLES/` – code lists (accommodation types, markets, infrastructure, products, seasons, etc.).
- `01_RAW_DATA/` – raw data by country (CSV, minimally cleansed).
- `02_PROCESSED_DATA/` – standardised panels (accommodation, visitors, infrastructure, products).
- `03_ANALYSIS_OUTPUTS/` – model results and strategic analyses.
- `04_DOCUMENTATION/` – detailed documentation (methodology, data dictionary, quality, BI examples).
- `05_SQL_TESTS/` – SQL scripts for testing and aggregations, including Sava corridor views.
- `schema.sql` – PostgreSQL schema definition `sava_tourism` (tables, indices, views).
- `import_data.py` – Python ETL script for importing lookup, RAW and PROCESSED CSV files into the database.
- `load_raw_and_processed.sql` – alternative import using `\COPY` from psql.
- `run_all.sh` – all-in-one script (schema → import → tests).
- `QUICK_START.md` – quick start guide.

## PostgreSQL Schema

All database logic resides in the `sava_tourism` schema:

- Lookup tables: `countries`, `regions`, `accommodation_types`, `markets`,
  `infrastructure_types`, `tourism_product_types`, `product_lifecycle_stages`, `seasons`.
- RAW tables: `raw_tourism_data`, `raw_infrastructure_data`, `raw_product_data`.
- PROCESSED tables: `accommodation_statistics`, `visitor_statistics`,
  `infrastructure_index`, `tourism_products_overview`.
- ANALYSIS tables: `demand_models_index`, `strategic_analyses_index`,
  `visualizations_index`.
- Aggregated panels: `tourism_country_year`, `tourism_region_year` +
  materialised views `tourism_country_year_mv`, `tourism_region_year_mv`.
- Views for analytics and BI: `vw_accommodation_statistics_enriched`,
  `vw_visitor_statistics_enriched`, and `sava_corridor_*` views for the Sava corridor.

## Quick Start

1. Create a database in PostgreSQL (e.g. `sava_tourism_db`).
2. In the command line:

```bash
cd SAVA_TOURISM_DB
psql -d sava_tourism_db -f schema.sql
```

3. Set environment variables for the connection:

```bash
export PGHOST=localhost
export PGPORT=5432
export PGDATABASE=sava_tourism_db
export PGUSER=your_user
export PGPASSWORD=your_password
```

4. Run the all-in-one script:

```bash
chmod +x run_all.sh
./run_all.sh
```

This will execute the schema (if required), import lookup + RAW + PROCESSED data
using `import_data.py` and run the SQL tests from `05_SQL_TESTS/`.

5. (Optional) Run aggregations for annual/regional panels:

```bash
psql -d sava_tourism_db -f 05_SQL_TESTS/aggregations.sql
```

6. (Optional) Create Sava corridor views and populate `sava_corridor_regions`:

```bash
psql -d sava_tourism_db -f 05_SQL_TESTS/sava_corridor_views.sql
```

## Initial SQL Queries

- Annual panel by country:

```sql
SELECT *
FROM sava_tourism.tourism_country_year_mv
ORDER BY country_code, year;
```

- Monthly visitor panel by market:

```sql
SELECT *
FROM sava_tourism.vw_visitor_statistics_enriched
ORDER BY country_code, year, month, market;
```

## Usage in BI Tools

Recommended model views for BI:
- `sava_tourism.tourism_country_year_mv`
- `sava_tourism.tourism_region_year_mv`
- `sava_tourism.vw_accommodation_statistics_enriched`
- `sava_tourism.vw_visitor_statistics_enriched`
- `sava_tourism.sava_corridor_country_year`
- `sava_tourism.sava_corridor_region_year`

Lookup tables (`countries`, `regions`, `markets`, `accommodation_types`,
`tourism_product_types`, `product_lifecycle_stages`, `seasons`) serve as
auxiliary dimensions for joins, filters and labels.

For detailed steps (Metabase, Power BI, Tableau) see
`04_DOCUMENTATION/methodology/BI_usage_examples.md`.

## Where to Find Detailed Documentation

- **Quick Start**: `QUICK_START.md`
- **System and architecture overview**:
  - `04_DOCUMENTATION/methodology/system_overview.md`
- **Raw data collection (01_RAW_DATA)**:
  - `04_DOCUMENTATION/methodology/raw_data_collection.md`
- **Processing and panels (02_PROCESSED_DATA)**:
  - `04_DOCUMENTATION/methodology/processing_pipeline.md`
- **Data dictionary (RAW, PROCESSED, ANALYSIS)**:
  - `04_DOCUMENTATION/data_dictionary/01_RAW_DATA_02_PROCESSED_DATA_03_ANALYSIS_OUTPUTS_data_dictionary.md`
- **Quality and validation**:
  - `04_DOCUMENTATION/quality_reports/validation_guidelines.md`
- **BI tool examples**:
  - `04_DOCUMENTATION/methodology/BI_usage_examples.md`

This README provides only a summary; for a deeper understanding, it is recommended to go through the Quick Start and then the details in the `04_DOCUMENTATION/` directory.

---

<p align="center">
  <em>© 2025 | Project HR-ISRBC-343723-CS-QCBS | ISRBC</em>
</p>
