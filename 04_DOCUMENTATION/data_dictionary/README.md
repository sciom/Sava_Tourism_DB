# Data Dictionary

Ovaj direktorij sadrži rječnik podataka za sve tablice u `SAVA_TOURISM_DB`.

## Struktura
- `01_RAW_DATA_*.md` — opis kolona u sirovim podacima po državi.
- `02_PROCESSED_DATA_*.md` — opis kolona u agregiranim/procesiranim tablicama.
- `03_ANALYSIS_OUTPUTS_*.md` — opis kolona u tablicama s rezultatima modela i analiza.

## Konvencije
- Sva imena kolona su `snake_case`.
- Datumi su u formatu `YYYY-MM-DD`, godina `YYYY`, mjesec `1–12`.
- Valute su u EUR, osim ako nije drugačije navedeno u koloni `unit` ili `notes`.
