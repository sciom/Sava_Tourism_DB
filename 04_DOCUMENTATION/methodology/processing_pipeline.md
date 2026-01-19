# Metodologija obrade podataka (02_PROCESSED_DATA)

Ovaj dokument opisuje kako se iz sirovih podataka (`01_RAW_DATA`) formiraju
procesirane tablice (`02_PROCESSED_DATA`) i na koji način se one povezuju
s PostgreSQL shemom.

## 1. Cilj obrade

Cilj je iz različitih nacionalnih i projektnim izvora dobiti:
- standardiziran panel smještajnih pokazatelja,
- standardiziran panel posjetitelja i tržišta,
- indeks infrastrukture i nosivih kapaciteta,
- pregled turističkih proizvoda i specifičnih segmenata (npr. riječnog turizma).

## 2. Glavne procesirane tablice

Direktorij `02_PROCESSED_DATA/` sadrži četiri ključna panela:

1. `accommodation_statistics/accommodation_statistics_panel.csv`
2. `visitor_statistics/visitor_statistics_panel.csv`
3. `infrastructure_data/infrastructure_index.csv`
4. `product_specific/tourism_products_overview.csv`

Ove CSV tablice se mapiraju 1:1 na PostgreSQL tablice:
- `sava_tourism.accommodation_statistics`
- `sava_tourism.visitor_statistics`
- `sava_tourism.infrastructure_index`
- `sava_tourism.tourism_products_overview`

## 3. Opća načela transformacije

### 3.1 Standardizacija koda države i regije

- `country_code` koristi ISO 3166-1 alpha-2 kodove (SI, HR, BA, RS, ME).
- `nuts_code` gdje je moguće koristi NUTS kodove (NUTS2/NUTS3), a gdje nije,
  nacionalne kodove koji se upisuju u tablicu `regions`.
- `region` je opisni naziv regije (u lokalnom ili engleskom jeziku).

### 3.2 Standardizacija vremena

- `year` – godina (INT), obavezna.
- `month` – 1–12; može biti NULL ako je podatak samo na godišnjoj razini.
- za kvartalne ili sezonske podatke preporuka je prebaciti ih ili na mjesečnu
  (distribucijom) ili godišnju razinu prije ulaska u ove panel tablice.

### 3.3 Kodiranje tipova i tržišta

- `accommodation_type` – koristi vrijednosti iz `accommodation_types.csv`.
- `market` – koristi vrijednosti iz `markets.csv`.
- `infrastructure_type` – koristi vrijednosti iz `infrastructure_types.csv`.
- `product_type` – koristi vrijednosti iz `tourism_product_types.csv`.
- `stage_in_lifecycle` – koristi vrijednosti iz `product_lifecycle_stages.csv`.
- `season` – koristi vrijednosti iz `seasons.csv`.

## 4. Definicije procesiranih panela

### 4.1 accommodation_statistics_panel.csv

Kolone:
- `country_code`
- `year`
- `month`
- `region`
- `nuts_code`
- `location_name`
- `accommodation_type`
- `capacity_beds`
- `arrivals`
- `overnight_stays`
- `occupancy_rate` – postotak iskorištenosti (0–100).
- `purpose_of_stay` – npr. `leisure`, `business`, `health`.
- `notes`

**Tipična transformacija:**
- iz sirovih podataka po objektu/destinaciji agregirati na razinu
  destinacija × mjesec × accommodation_type,
- iz `capacity_beds` i `overnight_stays` izračunati `occupancy_rate` kao:

```text
occupancy_rate = overnight_stays / (capacity_beds * broj_dana_u_mjesecu) * 100
```

### 4.2 visitor_statistics_panel.csv

Kolone:
- `country_code`
- `year`
- `month`
- `region`
- `nuts_code`
- `location_name`
- `market`
- `arrivals`
- `overnight_stays`
- `avg_length_of_stay`
- `season`
- `distribution_channel`
- `notes`

**Tipična transformacija:**
- iz sirovih dolazaka/noćenja po tržištu izračunati:

```text
avg_length_of_stay = overnight_stays / arrivals
```

- klasificirati mjesece u sezone prema `seasons` lookupu
  (npr. 12–2 → Winter, 3–5 → Spring, 6–8 → Summer, 9–11 → Autumn).

### 4.3 infrastructure_index.csv

Kolone:
- `country_code`
- `year`
- `region`
- `nuts_code`
- `location_name`
- `infrastructure_type`
- `capacity`
- `quality_index`
- `accessibility_index`
- `seasonality_index`
- `notes`

**Tipična transformacija:**
- kapacitet (npr. broj ležajeva, dužina staza) može doći iz sirovih tablica,
- `quality_index`, `accessibility_index`, `seasonality_index` su sintetizirani
  indikatori (0–100) iz različitih ulaznih varijabli (vidi dodatnu metodologiju
  ako je potrebna).

### 4.4 tourism_products_overview.csv

Kolone:
- `country_code`
- `year`
- `region`
- `nuts_code`
- `location_name`
- `product_type`
- `theme`
- `stage_in_lifecycle`
- `visitors`
- `revenues`
- `pricing_category`
- `notes`

**Tipična transformacija:**
- svaki redak je jedan proizvod ili skupina sličnih proizvoda u destinaciji,
- `stage_in_lifecycle` se određuje prema kriterijima (npr. broj godina prisutnosti
  na tržištu, trend posjetitelja, ulaganja),
- `pricing_category` (Budget/Midrange/Premium) se definira prema cjenovnim razredima.

## 5. Učitavanje procesiranih panela u PostgreSQL

Nakon što su paneli pripremljeni i spremljeni u `02_PROCESSED_DATA`, učitavanje
se radi pomoću:

1. Python skripte `import_data.py` (preporučeno), ili
2. SQL skripte `load_raw_and_processed.sql` s `\COPY` naredbama.

Primjer poziva Python skripte:

```bash
cd SAVA_TOURISM_DB
python import_data.py
```

## 6. Primjer transformacijskog workflowa (visoka razina)

1. Učitaj sirove podatke u Python/R (pandas / data.table).
2. Očisti abnormalne vrijednosti (npr. negativne noćenja, nerealni kapaciteti).
3. Mapiraj lokalne kodove regija na `nuts_code` i `region` gdje je moguće.
4. Mapiraj tipove smještaja i proizvoda na lookup tablice.
5. Izračunaj izvedene indikatore (`occupancy_rate`, `avg_length_of_stay`,
   indeksi infrastrukture).
6. Spremi rezultat u pripadajući `.csv` u `02_PROCESSED_DATA/`.
7. Pokreni `import_data.py` i `05_SQL_TESTS` skripte radi provjere.
