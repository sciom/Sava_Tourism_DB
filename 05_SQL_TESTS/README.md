# SQL test skripte za SAVA_TOURISM_DB

Ovaj direktorij sadrži pomoćne SQL skripte za osnovnu provjeru da su podaci
ispravno uvezeni u PostgreSQL shemu `sava_tourism`.

## Skripte

- `test_01_lookups.sql` — provjera da lookup tablice imaju očekivan broj redaka
  i pregled prvih vrijednosti (accommodation_types, markets, tourism_product_types...).
- `test_02_raw_data.sql` — provjera broja redaka po RAW tablici i raspodjele
  po državama, te uzorak redaka.
- `test_03_processed_data.sql` — provjera broja redaka po PROCESSED tablicama,
  NULL vrijednosti za country_code, te uzorak redaka.
- `test_04_consistency.sql` — provjere konzistentnosti između glavnih tablica
  i lookup tablica (npr. accommodation_type, market, product_type,... izvan
  definiranih kodnih listi).

## Kako pokrenuti

Primjeri:

```bash
psql -d sava_tourism_db -f SAVA_TOURISM_DB/05_SQL_TESTS/test_01_lookups.sql
psql -d sava_tourism_db -f SAVA_TOURISM_DB/05_SQL_TESTS/test_02_raw_data.sql
psql -d sava_tourism_db -f SAVA_TOURISM_DB/05_SQL_TESTS/test_03_processed_data.sql
psql -d sava_tourism_db -f SAVA_TOURISM_DB/05_SQL_TESTS/test_04_consistency.sql
```

Preporuka je da ih pokreneš nakon `import_data.py` ili
`load_raw_and_processed.sql` kako bi potvrdio da je uvoz podataka uspio.
