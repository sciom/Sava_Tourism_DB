#!/usr/bin/env bash

# All-in-one skripta za postavljanje i provjeru SAVA_TOURISM_DB u PostgreSQL-u.
#
# Koraci:
# 1) Kreira shemu i tablice (moraš imati schema.sql ili prilagoditi naziv)
# 2) Pokreće Python import (lookup, raw, processed podaci)
# 3) Pokreće sve SQL test skripte iz 05_SQL_TESTS
#
# Prije pokretanja postavi env varijable za PostgreSQL, npr.:
#   export PGHOST=localhost
#   export PGPORT=5432
#   export PGDATABASE=sava_tourism_db
#   export PGUSER=your_user
#   export PGPASSWORD=your_password
#
# Pokretanje:
#   chmod +x run_all.sh
#   ./run_all.sh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SCHEMA_FILE="${ROOT_DIR}/schema.sql"  # prilagodi ako se shema zove drukčije
IMPORT_SCRIPT="${ROOT_DIR}/import_data.py"
TEST_DIR="${ROOT_DIR}/05_SQL_TESTS"

if [[ -z "${PGDATABASE:-}" ]]; then
  echo "[ERROR] PGDATABASE nije postavljen. Postavi PostgreSQL env varijable prije pokretanja."
  exit 1
fi

echo "[INFO] Korištena baza: ${PGDATABASE} (host=${PGHOST:-localhost}, port=${PGPORT:-5432})"

# 1) Shema
if [[ -f "${SCHEMA_FILE}" ]]; then
  echo "[STEP 1/3] Kreiranje sheme i tablica iz ${SCHEMA_FILE} ..."
  psql -d "${PGDATABASE}" -f "${SCHEMA_FILE}"
  echo "[OK] Shema kreirana."
else
  echo "[WARN] Nije pronađen schema.sql (${SCHEMA_FILE}), preskačem ovaj korak."
fi

# 2) Python import
if [[ -f "${IMPORT_SCRIPT}" ]]; then
  echo "[STEP 2/3] Pokrećem Python import skriptu ${IMPORT_SCRIPT} ..."
  python "${IMPORT_SCRIPT}"
  echo "[OK] Import podataka dovršen."
else
  echo "[ERROR] Import skripta ne postoji: ${IMPORT_SCRIPT}"
  exit 1
fi

# 3) SQL testovi
if [[ -d "${TEST_DIR}" ]]; then
  echo "[STEP 3/3] Pokrećem SQL test skripte iz ${TEST_DIR} ..."
  for test_sql in "${TEST_DIR}"/test_*.sql; do
    if [[ -f "${test_sql}" ]]; then
      echo "[TEST] Pokrećem $(basename "${test_sql}") ..."
      psql -d "${PGDATABASE}" -f "${test_sql}"
      echo "[OK] $(basename "${test_sql}")"
    fi
  done
  echo "[DONE] Svi testovi odrađeni."
else
  echo "[WARN] Direktorij s testovima ne postoji: ${TEST_DIR}"
fi

echo "[SUCCESS] run_all.sh završio bez grešaka (osim eventualnih WARN poruka)."