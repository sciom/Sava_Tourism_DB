# SAVA_TOURISM_DB – Pregled sustava

Ovaj dokument daje cjeloviti pregled arhitekture sustava SAVA_TOURISM_DB,
od fizičke strukture direktorija do PostgreSQL sheme, ETL procesa i BI sloja.

## 1. Cilj sustava

Sustav je zamišljen kao zajednička baza podataka za analiziranje turizma u državama
sliva rijeke Save (Slovenija, Hrvatska, Bosna i Hercegovina, Srbija, Crna Gora).

Glavni ciljevi:
- objediniti podatke iz različitih nacionalnih izvora u standardiziran panel,
- omogućiti usporedive analize po državama, regijama, tržištima i proizvodima,
- posebno pratiti i analizirati razvoj riječnog turizma (Sava corridor),
- pružiti stabilnu podlogu za BI alate (Metabase, Power BI, Tableau).

## 2. Arhitektura po slojevima

### 2.1 Fizička struktura (datotečni sustav)

Root direktorij: `SAVA_TOURISM_DB/`

- `00_LOOKUP_TABLES/` – kodne liste (tipovi smještaja, tržišta, infrastruktura, proizvodi...).
- `01_RAW_DATA/` – sirovi podaci po državama.
- `02_PROCESSED_DATA/` – očišćeni/agregirani paneli (smještaj, posjeti, infrastruktura, proizvodi).
- `03_ANALYSIS_OUTPUTS/` – rezultati modela i strateških analiza.
- `04_DOCUMENTATION/` – dokumentacija (rječnik podataka, metodologija, kvaliteta).
- `05_SQL_TESTS/` – SQL skripte za testiranje i primjere analiza.
- `schema.sql` – definicija PostgreSQL sheme.
- `import_data.py` – Python ETL skripta za učitavanje CSV-ova u bazu.
- `load_raw_and_processed.sql` – alternativni uvoz koristeći \COPY.
- `run_all.sh` – all-in-one skripta za shemu, import i testove.

### 2.2 Logička struktura (PostgreSQL shema)

Shema: `sava_tourism`

Glavne cjeline:
- Lookup tablice: `countries`, `regions`, `accommodation_types`, `markets`,
  `infrastructure_types`, `tourism_product_types`, `product_lifecycle_stages`, `seasons`.
- RAW tablice: `raw_tourism_data`, `raw_infrastructure_data`, `raw_product_data`.
- PROCESSED tablice: `accommodation_statistics`, `visitor_statistics`,
  `infrastructure_index`, `tourism_products_overview`.
- ANALYSIS tablice: `demand_models_index`, `strategic_analyses_index`,
  `visualizations_index`.
- Agregirani paneli: `tourism_country_year`, `tourism_region_year`.
- Pogledi i materialized view-i: `vw_accommodation_statistics_enriched`,
  `vw_visitor_statistics_enriched`, `tourism_country_year_mv`,
  `tourism_region_year_mv`, *Sava corridor* view-i.

### 2.3 ETL/ELT proces

1. **Prikupljanje podataka** – CSV datoteke se odlažu u `01_RAW_DATA` i `02_PROCESSED_DATA`.
2. **Učitavanje lookup tablica** – `00_LOOKUP_TABLES` → PostgreSQL lookup tablice.
3. **Učitavanje RAW podataka** – `raw_*` CSV-i po državama → `raw_*` tablice.
4. **Učitavanje PROCESSED podataka** – panel CSV-i → procesirane tablice.
5. **Agregacije** – skripta `05_SQL_TESTS/aggregations.sql` puni godišnje panele
   i materialized view-e.
6. **Analize i BI** – view-i (`vw_*`, `*_mv`, `sava_corridor_*`) se koriste u BI alatima.

## 3. Tipični scenariji korištenja

### 3.1 Potpuno postavljanje nove baze

1. Kreirati praznu PostgreSQL bazu `sava_tourism_db`.
2. U command line-u:

```bash
cd SAVA_TOURISM_DB
psql -d sava_tourism_db -f schema.sql
```

3. Postaviti env varijable za PostgreSQL:

```bash
export PGHOST=localhost
export PGPORT=5432
export PGDATABASE=sava_tourism_db
export PGUSER=your_user
export PGPASSWORD=your_password
```

4. Pokrenuti all-in-one skriptu:

```bash
./run_all.sh
```

5. (Opcionalno) Pokrenuti agregacije:

```bash
psql -d sava_tourism_db -f 05_SQL_TESTS/aggregations.sql
```

6. (Opcionalno) Postaviti *Sava corridor* regije i view-e:

```bash
psql -d sava_tourism_db -f 05_SQL_TESTS/sava_corridor_views.sql
-- zatim ručno napuniti tablicu sava_corridor_regions
```

### 3.2 Dodavanje novih godina podataka

1. Dodati/azurirati CSV-e u `01_RAW_DATA` i `02_PROCESSED_DATA`.
2. Pokrenuti ponovno `./run_all.sh` (automatizira import i testove).
3. Ponovno pokrenuti `aggregations.sql` za osvježavanje godišnjih panela
   i materialized view-a.

### 3.3 Rad analitičara u SQL-u

Analitičar može:
- koristiti RAW tablice za ad-hoc provjere i naprednije metode,
- koristiti PROCESSED tablice za standardne analize (npr. panel regresije),
- koristiti view-e i materialized view-e za brzo izvještavanje ili feeding u modele.

## 4. BI sloj

Za BI alate preporučuje se koristiti sljedeće view-e kao glavne izvore:
- `tourism_country_year_mv` – država–godina, strateški pregled.
- `tourism_region_year_mv` – država–regija–godina, regionalne analize.
- `vw_accommodation_statistics_enriched` – mjesečni panel smještajnih pokazatelja.
- `vw_visitor_statistics_enriched` – mjesečni panel posjetitelja i tržišta.
- `sava_corridor_*` view-i – fokusirani pogledi na Sava koridor.

Lookup tablice (`countries`, `regions`, `markets`, `accommodation_types`,
`tourism_product_types`, `product_lifecycle_stages`, `seasons`) koriste se
kao dimenzije za filtriranje, grupiranje i pravilne nazive u vizualizacijama.

## 5. Daljnji razvoj

Moguće nadogradnje sustava:
- integracija dodatnih izvora (airbnb, booking.com, mobilnost, kartični promet),
- automatski jobovi (cron, Airflow) za periodični import,
- napredni modeli potražnje (elasticities, scenario analysis),
- verzioniranje inputa i modela (dodatne kolone u `demand_models_index`).
