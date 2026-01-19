# Metodologija prikupljanja sirovih podataka (01_RAW_DATA)

Ovaj dokument opisuje kako se prikupljaju i organiziraju sirovi podaci
u direktoriju `01_RAW_DATA` i kako se oni kasnije učitavaju u PostgreSQL
shemu `sava_tourism`.

## 1. Struktura direktorija

`01_RAW_DATA/`
- `Slovenia/`
- `Croatia/`
- `Bosnia_Herzegovina/`
- `Serbia/`
- `Montenegro/`

U svakoj državi nalaze se tri CSV fajla:

- `<Country>_raw_tourism_data.csv`
- `<Country>_raw_infrastructure_data.csv`
- `<Country>_raw_product_data.csv`

Primjer: `01_RAW_DATA/Slovenia/Slovenia_raw_tourism_data.csv`

## 2. Izvori podataka

Mogući izvori:
- nacionalni statistički uredi (turizam, smještaj, noćenja,
  dolasci, kapaciteti),
- ministarstva turizma ili nacionalne turističke organizacije,
- lokalne/regionalne turističke zajednice,
- specifični projekti (npr. projekti financirani iz EU fondova),
- drugi administrativni izvori (npr. registri smještajnih objekata).

Za svaki dataset preporučuje se u koloni `source` navesti opis izvora,
npr.:

- `SURS_official_stats_2024`
- `CBS_Croatia_monthly_overnights_2023`
- `TourismMinistry_RS_registry_2022`

## 3. Struktura CSV fajlova

### 3.1 `<Country>_raw_tourism_data.csv`

Kolone:
- `source` – identifikator izvora.
- `year` – godina (npr. 2023).
- `month` – mjesec (1–12), može biti NULL ako je samo godišnja agregacija.
- `region` – tekstualni opis regije (npr. statistička ili turistička regija).
- `nuts_code` – kod regije, usklađen s tablicom `regions.region_code` gdje je moguće.
- `location_name` – naziv destinacije/municipaliteta/lokacije.
- `accommodation_type` – kod iz `00_LOOKUP_TABLES/accommodation_types.csv`.
- `indicator_name` – npr. `arrivals`, `overnight_stays`, `capacity_beds`.
- `unit` – npr. `persons`, `nights`, `beds`.
- `value` – numerična vrijednost.
- `notes` – komentari (revizije, posebne metodologije, procjene, itd.).

### 3.2 `<Country>_raw_infrastructure_data.csv`

Kolone:
- `source`
- `year`
- `month` – može biti NULL (često se vodi godišnje).
- `region`
- `nuts_code`
- `location_name`
- `indicator_name` – npr. broj objekata, duljina staza, broj parkirališta.
- `unit`
- `value`
- `notes`

### 3.3 `<Country>_raw_product_data.csv`

Kolone:
- `source`
- `year`
- `month`
- `region`
- `nuts_code`
- `location_name`
- `product_type` – kod iz `tourism_product_types.csv`.
- `indicator_name` – npr. broj posjetitelja, broj tura, broj događanja.
- `unit`
- `value`
- `notes`

## 4. Minimalni standard kvalitete prije importa

Prije nego što se CSV fajl stavi u `01_RAW_DATA`, preporučuje se:

- provjeriti da `year` i `month` imaju konzistentne vrijednosti,
- provjeriti da `nuts_code` odgovara stvarnim kodovima (po potrebi
  upisati nove u `regions` tablicu),
- provjeriti da su `accommodation_type` i `product_type` unutar
  dopuštenih vrijednosti iz lookup tablica,
- ukloniti duplikate redaka ili ih označiti u `notes`.

## 5. Učitavanje u PostgreSQL

Učitavanje se obavlja na dva načina:

1. Korištenjem Python skripte `import_data.py`:

```bash
cd SAVA_TOURISM_DB
python import_data.py
```

   Skripta će:
   - parsirati sve fajlove u `01_RAW_DATA`,
   - pridružiti ispravan `country_code` ovisno o državi,
   - upisati podatke u tablice `raw_tourism_data`,
     `raw_infrastructure_data`, `raw_product_data`.

2. Alternativno, korištenjem `load_raw_and_processed.sql` i `\COPY` naredbi.

## 6. Praćenje verzija i revizija

Preporučuje se:
- u `notes` koloni pisati oznake tipa `rev_2024Q2` ako je serija
  revidirana,
- voditi zaseban dokument ili tablicu (npr. `revisions_log`) u
  `04_DOCUMENTATION/quality_reports` za veće revizije.

## 7. Primjeri

Primjer reda u `Slovenia_raw_tourism_data.csv`:

```csv
source,year,month,region,nuts_code,location_name,accommodation_type,indicator_name,unit,value,notes
SURS_official_stats_2024,2023,7,Osrednjeslovenska,SI041,Ljubljana,Hotel,arrivals,persons,152340,""
```

Primjer reda u `Croatia_raw_product_data.csv`:

```csv
source,year,month,region,nuts_code,location_name,product_type,indicator_name,unit,value,notes
CBS_Croatia_project_SAVA,2023,,Continental_Croatia,HR04,Zagreb,River_tourism,visitors,persons,23450,"estimated"
```
