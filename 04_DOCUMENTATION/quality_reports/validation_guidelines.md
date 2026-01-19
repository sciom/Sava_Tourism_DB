# Smjernice za provjeru kvalitete podataka

Ovaj dokument opisuje kako koristiti postojeće SQL skripte u `05_SQL_TESTS`
za provjeru kvalitete podataka, te dodatne preporuke za validaciju.

## 1. Postojeće SQL test skripte

Direktorij: `05_SQL_TESTS/`

- `test_01_lookups.sql` – provjera da lookup tablice imaju očekivan broj redaka
  i pregled prvih vrijednosti.
- `test_02_raw_data.sql` – provjera broja redaka u RAW tablicama i raspodjele
  po `country_code`.
- `test_03_processed_data.sql` – provjera broja redaka u PROCESSED tablicama i
  NULL vrijednosti za `country_code`.
- `test_04_consistency.sql` – provjera da vrijednosti u glavnim tablicama
  postoje u lookup tablicama (accommodation_type, market, product_type...).
- `example_analytics.sql` – primjeri analitičkih upita (nije test u užem smislu,
  ali pomaže detektirati neobične obrasce).
- `aggregations.sql` – kreira agregirane tablice i materialized view-e;
  i sam može otkriti nekonzistentnosti (npr. zbog grešaka u podacima).
- `sava_corridor_views.sql` – definira view-e za Sava koridor (nakon punjenja
  `sava_corridor_regions` možeš provjeriti ima li očekivan broj redaka).

## 2. Preporučeni redoslijed provjere

1. **Nakon uvoza podataka** (kroz `import_data.py` ili `run_all.sh`):

```bash
psql -d sava_tourism_db -f SAVA_TOURISM_DB/05_SQL_TESTS/test_01_lookups.sql
psql -d sava_tourism_db -f SAVA_TOURISM_DB/05_SQL_TESTS/test_02_raw_data.sql
psql -d sava_tourism_db -f SAVA_TOURISM_DB/05_SQL_TESTS/test_03_processed_data.sql
psql -d sava_tourism_db -f SAVA_TOURISM_DB/05_SQL_TESTS/test_04_consistency.sql
```

2. **Analiza rezultata**:
- provjeriti ima li tablica s neočekivano malo ili nula redaka,
- provjeriti je li distribucija po `country_code` logična,
- provjeriti postoje li vrijednosti u `test_04_consistency.sql` (ako ima
  bilo što u outputu, to znači da postoji vrijednost izvan lookup liste).

3. **Pokretanje `example_analytics.sql`** radi brze sanity-provjere trendova:

```bash
psql -d sava_tourism_db -f SAVA_TOURISM_DB/05_SQL_TESTS/example_analytics.sql
```

Ako rezultati pokazuju ekstremne vrijednosti (npr. apsurdno visoke noćenja,
negativne vrijednosti, nerealno kratke/duge prosječne boravke), potrebno je
se vratiti na sirove podatke i ispraviti izvore.

4. **Konačno, pokretanje `aggregations.sql`** radi popunjavanja
   `tourism_country_year` i `tourism_region_year` tablica i kreiranja
   materialized view-a.

## 3. Dodatne preporuke za validaciju

- **Kompletiranost:**
  - provjeriti da za svaku zemlju postoje podaci za sve godine i mjesece
    koji se smatraju obuhvaćenima projektom,
  - jednostavan test: broj jedinstvenih `(country_code, year, month)` u
    `visitor_statistics` i `accommodation_statistics`.

- **Konzistentnost:**
  - usporediti ukupne dolaske/noćenja u procesiranim tablicama s
    službeno objavljenim agregatima (npr. iz statističkih godišnjaka),
  - trebao bi postojati poseban dokument (npr. `external_totals_comparison`
    u quality_reports) gdje se evidentiraju razlike.

- **Točnost:**
  - ako su dostupne revizije serija, pratiti ih kroz `notes` i eventualno
    zasebnu tablicu `revisions_log`.

- **Pravovremenost:**
  - bilježiti datum zadnjeg uvoza podataka (npr. dodatna kolona ili
    tablica `load_log`).

## 4. Primjer dodatne tablice za revizije

Preporučuje se dodatna tablica (ako je potrebno detaljnije praćenje):

```sql
CREATE TABLE IF NOT EXISTS data_revisions (
    id           BIGSERIAL PRIMARY KEY,
    table_name   TEXT NOT NULL,
    country_code VARCHAR(2),
    year         INT,
    month        INT,
    revision_tag TEXT,        -- npr. rev_2024Q2
    description  TEXT,
    created_at   TIMESTAMP DEFAULT now()
);
```

Bilješka o reviziji tada se može evidentirati kroz INSERT u ovu tablicu
kad se ažurira određeni dataset.

## 5. Primjeri upita za dodatne provjere

- Provjera negativnih ili nerealno visokih vrijednosti:

```sql
SELECT *
FROM sava_tourism.visitor_statistics
WHERE arrivals < 0
   OR overnight_stays < 0
   OR avg_length_of_stay < 0
   OR avg_length_of_stay > 60;
```

- Provjera da postoji barem jedan zapis po zemlji/godini u `tourism_country_year`:

```sql
SELECT country_code, year, COUNT(*) AS n
FROM sava_tourism.tourism_country_year
GROUP BY country_code, year
ORDER BY country_code, year;
```
