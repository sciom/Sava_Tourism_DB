<p align="center">
  <img src="stiss_logo1.jpg" alt="STISS - Sava Tourism Intelligence & Statistics System" width="400"/>
</p>

---

# SAVA_TOURISM_DB

**Ova baza podataka izrađena je u okviru projekta:**

> **Design of a Master Plan for Sustainable Tourism Development in the Sava River Basin**  
> Referentni broj: **HR-ISRBC-343723-CS-QCBS**  
> Program: Sava and Drina River Corridors Integrated Development Program (SDIP) – Phase 1, Part 4 – Regional Cooperation  
> Naručitelj: International Sava River Basin Commission (ISRBC)

---

SAVA_TOURISM_DB je zajednička baza podataka za analizu turizma u državama sliva
rijeke Save (Slovenija, Hrvatska, Bosna i Hercegovina, Srbija, Crna Gora),
optimizirana za PostgreSQL i integraciju s BI alatima.

## Ciljevi

- objediniti nacionalne i projektne podatke o turizmu u jedinstvenu strukturu,
- omogućiti usporedive analize po državama, regijama, tržištima i proizvodima,
- posebno podržati analize riječnog turizma (Sava corridor),
- pružiti stabilnu podlogu za izvještavanje, modeliranje i strateške analize.

## Struktura direktorija

- `00_LOOKUP_TABLES/` – kodne liste (tipovi smještaja, tržišta, infrastructura, proizvodi, sezone...).
- `01_RAW_DATA/` – sirovi podaci po državama (CSV, minimalno očišćeni).
- `02_PROCESSED_DATA/` – standardizirani paneli (smještaj, posjetitelji, infrastruktura, proizvodi).
- `03_ANALYSIS_OUTPUTS/` – rezultati modela i strateških analiza.
- `04_DOCUMENTATION/` – detaljna dokumentacija (metodologija, rječnik podataka, kvaliteta, BI primjeri).
- `05_SQL_TESTS/` – SQL skripte za testiranje i agregacije, uključujući Sava corridor view-e.
- `schema.sql` – definicija PostgreSQL sheme `sava_tourism` (tablice, indeksi, view-i).
- `import_data.py` – Python ETL skripta za import lookup, RAW i PROCESSED CSV datoteka u bazu.
- `load_raw_and_processed.sql` – alternativni import koristeći `\COPY` iz psql-a.
- `run_all.sh` – all-in-one skripta (shema → import → testovi).
- `QUICK_START.md` – kratki vodič za brzi početak.

## PostgreSQL shema

Sva logika u bazi nalazi se u shemi `sava_tourism`:

- Lookup tablice: `countries`, `regions`, `accommodation_types`, `markets`,
  `infrastructure_types`, `tourism_product_types`, `product_lifecycle_stages`, `seasons`.
- RAW tablice: `raw_tourism_data`, `raw_infrastructure_data`, `raw_product_data`.
- PROCESSED tablice: `accommodation_statistics`, `visitor_statistics`,
  `infrastructure_index`, `tourism_products_overview`.
- ANALYSIS tablice: `demand_models_index`, `strategic_analyses_index`,
  `visualizations_index`.
- Agregirani paneli: `tourism_country_year`, `tourism_region_year` +
  materialized view-i `tourism_country_year_mv`, `tourism_region_year_mv`.
- View-i za analitiku i BI: `vw_accommodation_statistics_enriched`,
  `vw_visitor_statistics_enriched`, te `sava_corridor_*` view-i za Sava koridor.

## Brzi početak

1. Kreiraj bazu u PostgreSQL-u (npr. `sava_tourism_db`).
2. U command line-u:

```bash
cd SAVA_TOURISM_DB
psql -d sava_tourism_db -f schema.sql
```

3. Postavi env varijable za konekciju:

```bash
export PGHOST=localhost
export PGPORT=5432
export PGDATABASE=sava_tourism_db
export PGUSER=your_user
export PGPASSWORD=your_password
```

4. Pokreni all-in-one skriptu:

```bash
chmod +x run_all.sh
./run_all.sh
```

Ona će pokrenuti shemu (ako je potrebno), uvesti lookup + RAW + PROCESSED podatke
pomoću `import_data.py` i izvršiti SQL testove iz `05_SQL_TESTS/`.

5. (Opcionalno) Pokreni agregacije za godišnje/regionalne panele:

```bash
psql -d sava_tourism_db -f 05_SQL_TESTS/aggregations.sql
```

6. (Opcionalno) Kreiraj Sava corridor view-e i napuni `sava_corridor_regions`:

```bash
psql -d sava_tourism_db -f 05_SQL_TESTS/sava_corridor_views.sql
```

## Prvi SQL upiti

- Godišnji panel po državi:

```sql
SELECT *
FROM sava_tourism.tourism_country_year_mv
ORDER BY country_code, year;
```

- Mjesečni panel posjetitelja po tržištima:

```sql
SELECT *
FROM sava_tourism.vw_visitor_statistics_enriched
ORDER BY country_code, year, month, market;
```

## Korištenje u BI alatima

Preporučeni "model" view-i za BI:
- `sava_tourism.tourism_country_year_mv`
- `sava_tourism.tourism_region_year_mv`
- `sava_tourism.vw_accommodation_statistics_enriched`
- `sava_tourism.vw_visitor_statistics_enriched`
- `sava_tourism.sava_corridor_country_year`
- `sava_tourism.sava_corridor_region_year`

Lookup tablice (`countries`, `regions`, `markets`, `accommodation_types`,
`tourism_product_types`, `product_lifecycle_stages`, `seasons`) služe kao
pomoćne dimenzije za joinove, filtre i nazive.

Za detaljne korake (Metabase, Power BI, Tableau) vidi
`04_DOCUMENTATION/methodology/BI_usage_examples.md`.

## Gdje pronaći detaljnu dokumentaciju

- **Quick Start**: `QUICK_START.md`
- **Pregled sustava i arhitekture**:
  - `04_DOCUMENTATION/methodology/system_overview.md`
- **Prikupljanje sirovih podataka (01_RAW_DATA)**:
  - `04_DOCUMENTATION/methodology/raw_data_collection.md`
- **Obrada i paneli (02_PROCESSED_DATA)**:
  - `04_DOCUMENTATION/methodology/processing_pipeline.md`
- **Rječnik podataka (RAW, PROCESSED, ANALYSIS)**:
  - `04_DOCUMENTATION/data_dictionary/01_RAW_DATA_02_PROCESSED_DATA_03_ANALYSIS_OUTPUTS_data_dictionary.md`
- **Kvaliteta i validacija**:
  - `04_DOCUMENTATION/quality_reports/validation_guidelines.md`
- **Primjeri za BI alate**:
  - `04_DOCUMENTATION/methodology/BI_usage_examples.md`

Ovaj README daje samo sažetak; za dublje razumijevanje preporuka je proći
kroz Quick Start i zatim detalje u `04_DOCUMENTATION/` direktoriju.

---

<p align="center">
  <em>© 2025 | Projekt HR-ISRBC-343723-CS-QCBS | ISRBC</em>
</p>
