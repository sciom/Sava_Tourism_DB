# Primjeri korištenja SAVA_TOURISM_DB u BI alatima

Ovaj dokument daje praktične primjere kako koristiti postojeće view-e i tablice
za izradu dashboarda u BI alatima (Metabase, Power BI, Tableau ili slični).

## 1. Preporučeni "model" view-i

Za većinu BI potreba preporučuje se koristiti sljedeće view-e:

- `sava_tourism.tourism_country_year_mv`
- `sava_tourism.tourism_region_year_mv`
- `sava_tourism.vw_accommodation_statistics_enriched`
- `sava_tourism.vw_visitor_statistics_enriched`
- `sava_tourism.sava_corridor_country_year`
- `sava_tourism.sava_corridor_region_year`

Lookup tablice (`countries`, `regions`, `markets`, `accommodation_types`,
`tourism_product_types`, `product_lifecycle_stages`, `seasons`) koriste se kao
pomoćne dimenzije.

## 2. Primjer – Metabase

### 2.1 Povezivanje baze

1. U Metabase Admin sučelju dodati novu bazu tipa PostgreSQL.
2. Unijeti:
   - host, port (npr. `localhost`, `5432`),
   - baza: `sava_tourism_db`,
   - korisnik i lozinka.
3. Označiti shemu `sava_tourism` kao vidljivu.

### 2.2 Označavanje view-a kao modela

U Metabase:

1. U kartici `Data` pronaći tablice/view-e u shemi `sava_tourism`.
2. Označiti sljedeće kao "model" tablice (ako je opcija dostupna):
   - `tourism_country_year_mv`
   - `tourism_region_year_mv`
   - `vw_accommodation_statistics_enriched`
   - `vw_visitor_statistics_enriched`
   - `sava_corridor_country_year`
   - `sava_corridor_region_year`

3. U "Metadata" editoru:
   - definirati relacije (Foreign keys), npr.:
     - `country_code` → `countries.country_code`
     - `nuts_code` → `regions.region_code`
     - `market` → `markets.market_code`
     - `accommodation_type` → `accommodation_types.accommodation_type`
     - `product_type` → `tourism_product_types.product_type`
     - `stage_in_lifecycle` → `product_lifecycle_stages.stage_in_lifecycle`
   - označiti `year` kao polje tipa Year (gdje je moguće),
     `month` kao broj ili kategoriju.

### 2.3 Primjer dashboarda: "SAVA – Country Overview"

1. Kao glavni izvor odabrati `tourism_country_year_mv`.
2. Dodati vizuale:
   - Line chart: `total_arrivals` po `year`, segmentirano po `country_code`.
   - Line chart: `total_overnight_stays` po `year` i `country_code`.
   - Bar chart: `river_visitors` po `year` i `country_code`.
   - KPI kartice: zadnja dostupna godina za svaku državu s ključnim
     indikatorima (arrivals, overnight_stays, avg_length_of_stay).
3. Dodati filtre:
   - filter po `year` (raspon godina),
   - (opcionalno) filter po državi.

### 2.4 Primjer dashboarda: "SAVA – Regional Performance"

1. Izvor: `tourism_region_year_mv`.
2. Vizuali:
   - Map chart (ako Metabase podržava reference na zemljopisne kodove):
     - `nuts_code` → geografski kodovi,
     - vrijednost: `total_overnight_stays` ili `total_arrivals`.
   - Heatmap: `region_name` po `year` s bojom = `total_overnight_stays`.
   - Bar chart: top 10 regija po `total_overnight_stays` za odabranu godinu.
3. Filtri:
   - `country_code`, `year`.

## 3. Primjer – Power BI

### 3.1 Povezivanje

1. U Power BI Desktopu odabrati `Get Data` → `PostgreSQL database`.
2. Unijeti server i bazu (`sava_tourism_db`).
3. U Navigatoru odabrati željene tablice/view-e iz `sava_tourism` sheme.

### 3.2 Modeliranje

U "Model" prikazu:
- definirati relacije:
  - `tourism_country_year_mv.country_code` → `countries.country_code`.
  - `tourism_region_year_mv.nuts_code` → `regions.region_code`.
  - `vw_visitor_statistics_enriched.market` → `markets.market_code`.
- označiti:
  - `year` kao tip `Whole Number`,
  - `month` kao `Whole Number` ili `Text` (1–12 ili naziv).

### 3.3 Primjer vizuala

- Page 1 – "Country Trends":
  - linijski graf `total_arrivals` vs `year` po `country_name`.
  - linijski graf `avg_occupancy_rate` vs `year` po `country_name`.
  - tablica s svim ključnim indikatorima po `country_name` i `year`.

- Page 2 – "River Tourism":
  - graf `river_visitors` i `river_revenues` po `year` i `country_name`.
  - filter po državi.

## 4. Primjer – Tableau

### 4.1 Povezivanje

1. U Tableau Desktopu odabrati `PostgreSQL` kao izvor podataka.
2. Unijeti podatke za `sava_tourism_db`.
3. U Data Source view-u odabrati view-e `tourism_country_year_mv`,
   `tourism_region_year_mv` i joinati ih s lookup tablicama po ključevima.

### 4.2 Vizuali

- Map sheet: koristiti `region_name` i geografske kodove (ako postoje shapefileovi
  ili mapiranje NUTS kodova), vizualizirati `total_overnight_stays`.
- Time series sheet: `total_arrivals` i `total_overnight_stays` vs `year`.
- Dashboard: kombinacija karte, time series i KPIs.

## 5. Sava Corridor dashboardi

Korištenjem view-a:
- `sava_corridor_country_year`
- `sava_corridor_region_year`
- `sava_corridor_visitor_stats`
- `sava_corridor_accommodation_stats`

mogu se izraditi specijalizirani dashboardi:

- **"Sava Corridor – Country Comparison"**
  - koristi `sava_corridor_country_year`,
  - vizualizira dolaske/noćenja i prosječnu dužinu boravka po državi.

- **"Sava Corridor – Regional Hotspots"**
  - koristi `sava_corridor_region_year`,
  - karta i ranking regija duž Save po noćenjima.

- **"Sava Corridor – Markets"**
  - koristi `sava_corridor_visitor_stats`,
  - top tržišta za koridor, sezonalnost i struktura potražnje.

## 6. Dodatni savjeti

- U BI alatima je korisno definirati hijerarhije:
  - Država → Regija → Destinacija (location_name).
  - Godina → Mjesec → Sezona.
- Za vremenske serije preporučuje se kreirati dodatnu dimenzijsku tablicu
  `dim_date` ako će se raditi složenije analize (npr. YOY, rolling sums).
- Kod rada s velikim količinama podataka, osloniti se na materialized view-e
  i agregirane tablice (`tourism_country_year`, `tourism_region_year`) kako bi
  performanse u BI alatima bile bolje.
