# Rječnik podataka – RAW, PROCESSED i ANALYSIS tablice

Ovaj dokument opisuje ključne kolone u tablicama unutar sheme `sava_tourism`.

## 1. Opći pojmovi i konvencije

- Sva imena kolona su `snake_case`.
- `year` je cijeli broj (npr. 2023).
- `month` je 1–12 (int), može biti NULL za godišnje podatke.
- `country_code` koristi ISO 3166-1 alpha-2 kodove (SI, HR, BA, RS, ME).
- `nuts_code` je kod regije (NUTS ili nacionalni), veza s tablicom `regions`.
- Monetarne vrijednosti su u EUR, osim ako nije drugačije naznačeno u `unit` ili `notes`.

## 2. Lookup tablice

### 2.1 `countries`

- `country_code` (PK) – ISO kod države.
- `country_name` – naziv države.

### 2.2 `regions`

- `region_code` (PK) – kod regije (NUTS, LAU, turistička regija...).
- `country_code` – referenca na `countries.country_code`.
- `region_name` – naziv regije.
- `level` – razina (NUTS2, NUTS3, LAU, Tourism_region...).
- `notes` – dodatne informacije.

### 2.3 `accommodation_types`

- `accommodation_type` (PK) – kod tipa smještaja (Hotel, Hostel, ...).
- `description` – opis tipa.

### 2.4 `markets`

- `market_code` (PK) – kod tržišta (DOMESTIC, AT, DE...).
- `market_name` – naziv tržišta.
- `group` – grupacija (Domestic, International_EU, International_nonEU).

### 2.5 `infrastructure_types`

- `infrastructure_type` (PK) – kod vrste infrastrukture.
- `description` – opis.

### 2.6 `tourism_product_types`

- `product_type` (PK) – kod tipa proizvoda (City_break, River_tourism...).
- `theme` – tema proizvoda (Urban, Nature, Culture...).
- `description` – opis.

### 2.7 `product_lifecycle_stages`

- `stage_in_lifecycle` (PK) – Idea, Pilot, Growth, Maturity, Decline.
- `description` – opis faze.

### 2.8 `seasons`

- `season` (PK) – Winter, Spring, Summer, Autumn, All_year.
- `description` – opis.

## 3. RAW tablice

### 3.1 `raw_tourism_data`

- `id` – interni ID reda.
- `source` – izvor podataka.
- `country_code` – kod države (dodaje se pri importu).
- `year` – godina.
- `month` – mjesec.
- `region` – naziv regije (tekstualni).
- `nuts_code` – kod regije.
- `location_name` – naziv destinacije/lokacije.
- `accommodation_type` – tip smještaja (FK na `accommodation_types`).
- `indicator_name` – naziv indikatora (arrivals, overnight_stays, capacity_beds...).
- `unit` – jedinica mjere.
- `value` – numerična vrijednost.
- `notes` – komentari.

### 3.2 `raw_infrastructure_data`

- `id` – interni ID.
- `source` – izvor.
- `country_code` – kod države.
- `year`, `month`, `region`, `nuts_code`, `location_name` – kao gore.
- `indicator_name` – npr. dužina staza, broj centara, broj marina.
- `unit` – npr. km, broj, m2.
- `value` – numerička vrijednost.
- `notes` – komentari.

### 3.3 `raw_product_data`

- `id` – interni ID.
- `source` – izvor.
- `country_code` – kod države.
- `year`, `month`, `region`, `nuts_code`, `location_name` – kao gore.
- `product_type` – FK na `tourism_product_types`.
- `indicator_name` – npr. visitors, revenues, events.
- `unit` – npr. persons, EUR.
- `value` – numerička vrijednost.
- `notes` – komentari.

## 4. PROCESSED tablice

### 4.1 `accommodation_statistics`

- `id` – interni ID.
- `country_code` – država.
- `year`, `month` – vremenska dimenzija.
- `region`, `nuts_code` – prostorna dimenzija.
- `location_name` – naziv destinacije.
- `accommodation_type` – tip smještaja.
- `capacity_beds` – broj ležajeva.
- `arrivals` – broj dolazaka.
- `overnight_stays` – broj noćenja.
- `occupancy_rate` – prosječna iskorištenost (0–100).
- `purpose_of_stay` – svrha putovanja (business/leisure/health...).
- `notes` – komentari.

### 4.2 `visitor_statistics`

- `id` – interni ID.
- `country_code`, `year`, `month` – vrijeme.
- `region`, `nuts_code`, `location_name` – prostor.
- `market` – FK na `markets`.
- `arrivals` – broj dolazaka.
- `overnight_stays` – broj noćenja.
- `avg_length_of_stay` – prosječna dužina boravka (noćenja po dolasku).
- `season` – FK na `seasons`.
- `distribution_channel` – npr. Online, TO/TA, Direct.
- `notes` – komentari.

### 4.3 `infrastructure_index`

- `id` – interni ID.
- `country_code`, `year`, `region`, `nuts_code`, `location_name` – prostor/vrijeme.
- `infrastructure_type` – FK na `infrastructure_types`.
- `capacity` – npr. broj smještajnih jedinica, km staza.
- `quality_index` – indeks kvalitete (0–100).
- `accessibility_index` – indeks pristupačnosti (0–100).
- `seasonality_index` – indeks sezonalnosti (0–100).
- `notes` – komentari.

### 4.4 `tourism_products_overview`

- `id` – interni ID.
- `country_code`, `year`, `region`, `nuts_code`, `location_name` – prostor/vrijeme.
- `product_type` – FK na `tourism_product_types`.
- `theme` – tema proizvoda (tekstualno).
- `stage_in_lifecycle` – FK na `product_lifecycle_stages`.
- `visitors` – broj posjetitelja.
- `revenues` – prihodi (EUR).
- `pricing_category` – npr. Budget/Midrange/Premium.
- `notes` – komentari.

## 5. ANALYSIS tablice

### 5.1 `demand_models_index`

- `id` – interni ID.
- `model_name` – naziv modela (npr. SAVA_Demand_Elasticity).
- `version` – verzija (npr. v1.0, v1.1).
- `country_code` – država na koju se model odnosi (može biti NULL za multi-country).
- `level` – razina analize (national, regional, destination, attraction).
- `time_period` – tekstualni opis perioda (npr. 2015–2025).
- `assumptions_file` – putanja do dokumenta s pretpostavkama.
- `input_data_file` – putanja do ulaznih podataka.
- `output_file` – putanja do rezultata (CSV, RDS, pickle...).
- `created_by` – autor.
- `created_at` – datum/vrijeme kreiranja.
- `notes` – komentari.

### 5.2 `strategic_analyses_index`

- `id` – interni ID.
- `analysis_name` – naziv analize.
- `country_code` – država.
- `level` – razina (national/regional/... ).
- `time_period` – razdoblje.
- `input_data_files` – lista putanja (tekst, može biti CSV lista).
- `methods_used` – npr. SWOT, DEA, cluster analysis.
- `key_findings_file` – putanja do sažetka.
- `visuals_folder` – direktorij s vizualizacijama.
- `created_by`, `created_at`, `notes` – meta-podaci.

### 5.3 `visualizations_index`

- `id` – interni ID.
- `visual_name` – naziv vizuala.
- `country_code` – država (može biti NULL za multi-country).
- `topic` – tema (Arrivals, River_tourism...).
- `chart_type` – npr. line, bar, map, dashboard.
- `input_data_file` – putanja do input podataka.
- `output_file` – putanja do slike/dashboard link.
- `created_by`, `created_at`, `notes` – meta-podaci.

## 6. Agregirani paneli i view-i

### 6.1 `tourism_country_year`

- `country_code`, `year` – PK.
- `total_arrivals` – suma `visitor_statistics.arrivals` po državi/godini.
- `total_overnight_stays` – suma noćenja.
- `avg_length_of_stay` – noćenja/dolasci.
- `avg_occupancy_rate` – prosječna iskorištenost iz `accommodation_statistics`.
- `river_visitors`, `river_revenues` – agregati za `product_type = 'River_tourism'`.

### 6.2 `tourism_region_year`

- `country_code`, `nuts_code`, `year` – PK.
- `total_arrivals`, `total_overnight_stays`, `avg_length_of_stay`.
- `avg_occupancy_rate`.

### 6.3 `tourism_country_year_mv`, `tourism_region_year_mv`

Materialized view-i s dodatnim nazivima država i regija, za BI alate.

### 6.4 `vw_accommodation_statistics_enriched`, `vw_visitor_statistics_enriched`

View-i s pridruženim nazivima država/regija i tržišta.

### 6.5 `sava_corridor_*` view-i

Specifični pogledi za Sava koridor; koriste tablicu `sava_corridor_regions`
kao listu regija koje pripadaju koridoru.
