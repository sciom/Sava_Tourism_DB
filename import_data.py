"""Automatski import CSV datoteka iz 01_RAW_DATA i 02_PROCESSED_DATA
u PostgreSQL bazu prema shemi `sava_tourism`.

Zahtjevi:
- Python 3
- paket psycopg2 (ili psycopg2-binary)

Primjer pokretanja:
    export PGHOST=localhost
    export PGDATABASE=sava_tourism_db
    export PGUSER=...; export PGPASSWORD=...
    python import_data.py
"""

import os
import sys
import csv
from pathlib import Path

import psycopg2
from psycopg2.extras import execute_batch

BASE_DIR = Path(__file__).resolve().parent
DB_SCHEMA = "sava_tourism"


def get_connection():
    """Kreira PostgreSQL konekciju iz env varijabli."""
    try:
        conn = psycopg2.connect(
            host=os.getenv("PGHOST", "localhost"),
            port=os.getenv("PGPORT", "5432"),
            dbname=os.getenv("PGDATABASE", "sava_tourism_db"),
            user=os.getenv("PGUSER"),
            password=os.getenv("PGPASSWORD"),
        )
        conn.autocommit = False
        return conn
    except Exception as exc:
        print(f"Ne mogu se spojiti na bazu: {exc}")
        sys.exit(1)


def load_csv_to_table(conn, csv_path: Path, table: str, columns: list, fixed_values: dict | None = None, batch_size: int = 500):
    """Učita CSV u zadanu tablicu koristeći parametrizirani INSERT.

    :param conn: psycopg2 konekcija
    :param csv_path: putanja do CSV datoteke
    :param table: puno ime tablice, npr. 'sava_tourism.raw_tourism_data'
    :param columns: lista kolona iz CSV-a koje se mapiraju 1-1
    :param fixed_values: dodatne fiksne vrijednosti po retku (npr. country_code="SI")
    :param batch_size: veličina batch insert-a
    """
    if not csv_path.exists():
        print(f"[WARN] CSV ne postoji, preskačem: {csv_path}")
        return

    print(f"[INFO] Učitavam {csv_path} u {table} ...")

    fixed_values = fixed_values or {}
    all_columns = columns + list(fixed_values.keys())
    placeholders = ", ".join(["%s"] * len(all_columns))
    col_list = ", ".join(all_columns)
    sql = f"INSERT INTO {table} ({col_list}) VALUES ({placeholders})"

    with conn.cursor() as cur, csv_path.open(newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        rows = []
        for row in reader:
            values = [row.get(col) for col in columns] + [fixed_values[k] for k in fixed_values.keys()]
            # Prazni stringovi -> None
            values = [v if v not in ("", None) else None for v in values]
            rows.append(values)

            if len(rows) >= batch_size:
                execute_batch(cur, sql, rows)
                rows.clear()

        if rows:
            execute_batch(cur, sql, rows)

    print(f"[INFO] Gotovo: {csv_path}")


def import_raw_data(conn):
    """Prolazi kroz 01_RAW_DATA i učitava sve države u raw_* tablice."""
    raw_root = BASE_DIR / "01_RAW_DATA"

    country_map = {
        "Slovenia": ("SI",),
        "Croatia": ("HR",),
        "Bosnia_Herzegovina": ("BA",),
        "Serbia": ("RS",),
        "Montenegro": ("ME",),
    }

    for country_dir, (country_code,) in country_map.items():
        cpath = raw_root / country_dir
        if not cpath.exists():
            print(f"[WARN] Nedostaje direktorij: {cpath}")
            continue

        # raw_tourism_data
        tourism_csv = cpath / f"{country_dir}_raw_tourism_data.csv"
        load_csv_to_table(
            conn,
            tourism_csv,
            f"{DB_SCHEMA}.raw_tourism_data",
            columns=[
                "source",
                "year",
                "month",
                "region",
                "nuts_code",
                "location_name",
                "accommodation_type",
                "indicator_name",
                "unit",
                "value",
                "notes",
            ],
            fixed_values={"country_code": country_code},
        )

        # raw_infrastructure_data
        infra_csv = cpath / f"{country_dir}_raw_infrastructure_data.csv"
        load_csv_to_table(
            conn,
            infra_csv,
            f"{DB_SCHEMA}.raw_infrastructure_data",
            columns=[
                "source",
                "year",
                "month",
                "region",
                "nuts_code",
                "location_name",
                "indicator_name",
                "unit",
                "value",
                "notes",
            ],
            fixed_values={"country_code": country_code},
        )

        # raw_product_data
        product_csv = cpath / f"{country_dir}_raw_product_data.csv"
        load_csv_to_table(
            conn,
            product_csv,
            f"{DB_SCHEMA}.raw_product_data",
            columns=[
                "source",
                "year",
                "month",
                "region",
                "nuts_code",
                "location_name",
                "product_type",
                "indicator_name",
                "unit",
                "value",
                "notes",
            ],
            fixed_values={"country_code": country_code},
        )


def import_processed_data(conn):
    """Učitava CSV-e iz 02_PROCESSED_DATA u procesirane tablice."""
    proc_root = BASE_DIR / "02_PROCESSED_DATA"

    # accommodation_statistics_panel.csv
    acc_csv = proc_root / "accommodation_statistics" / "accommodation_statistics_panel.csv"
    load_csv_to_table(
        conn,
        acc_csv,
        f"{DB_SCHEMA}.accommodation_statistics",
        columns=[
            "country_code",
            "year",
            "month",
            "region",
            "nuts_code",
            "location_name",
            "accommodation_type",
            "capacity_beds",
            "arrivals",
            "overnight_stays",
            "occupancy_rate",
            "purpose_of_stay",
            "notes",
        ],
    )

    # visitor_statistics_panel.csv
    vis_csv = proc_root / "visitor_statistics" / "visitor_statistics_panel.csv"
    load_csv_to_table(
        conn,
        vis_csv,
        f"{DB_SCHEMA}.visitor_statistics",
        columns=[
            "country_code",
            "year",
            "month",
            "region",
            "nuts_code",
            "location_name",
            "market",
            "arrivals",
            "overnight_stays",
            "avg_length_of_stay",
            "season",
            "distribution_channel",
            "notes",
        ],
    )

    # infrastructure_index.csv
    infra_idx_csv = proc_root / "infrastructure_data" / "infrastructure_index.csv"
    load_csv_to_table(
        conn,
        infra_idx_csv,
        f"{DB_SCHEMA}.infrastructure_index",
        columns=[
            "country_code",
            "year",
            "region",
            "nuts_code",
            "location_name",
            "infrastructure_type",
            "capacity",
            "quality_index",
            "accessibility_index",
            "seasonality_index",
            "notes",
        ],
    )

    # tourism_products_overview.csv
    prod_overview_csv = proc_root / "product_specific" / "tourism_products_overview.csv"
    load_csv_to_table(
        conn,
        prod_overview_csv,
        f"{DB_SCHEMA}.tourism_products_overview",
        columns=[
            "country_code",
            "year",
            "region",
            "nuts_code",
            "location_name",
            "product_type",
            "theme",
            "stage_in_lifecycle",
            "visitors",
            "revenues",
            "pricing_category",
            "notes",
        ],
    )


def import_lookup_tables(conn):
    """Učitava lookup CSV tablice iz 00_LOOKUP_TABLES u odgovarajuće tablice.

    Očekuje se da su tablice:
      - accommodation_types
      - markets
      - infrastructure_types
      - tourism_product_types
      - product_lifecycle_stages
      - seasons
    već kreirane u shemi `sava_tourism`.
    """
    lookup_root = BASE_DIR / "00_LOOKUP_TABLES"

    # accommodation_types.csv
    acc_types_csv = lookup_root / "accommodation_types.csv"
    load_csv_to_table(
        conn,
        acc_types_csv,
        f"{DB_SCHEMA}.accommodation_types",
        columns=["accommodation_type", "description"],
    )

    # markets.csv
    markets_csv = lookup_root / "markets.csv"
    load_csv_to_table(
        conn,
        markets_csv,
        f"{DB_SCHEMA}.markets",
        columns=["market_code", "market_name", "market_group"],
    )

    # infrastructure_types.csv
    infra_types_csv = lookup_root / "infrastructure_types.csv"
    load_csv_to_table(
        conn,
        infra_types_csv,
        f"{DB_SCHEMA}.infrastructure_types",
        columns=["infrastructure_type", "description"],
    )

    # tourism_product_types.csv
    product_types_csv = lookup_root / "tourism_product_types.csv"
    load_csv_to_table(
        conn,
        product_types_csv,
        f"{DB_SCHEMA}.tourism_product_types",
        columns=["product_type", "theme", "description"],
    )

    # product_lifecycle_stages.csv
    lifecycle_csv = lookup_root / "product_lifecycle_stages.csv"
    load_csv_to_table(
        conn,
        lifecycle_csv,
        f"{DB_SCHEMA}.product_lifecycle_stages",
        columns=["stage_in_lifecycle", "description"],
    )

    # seasons.csv
    seasons_csv = lookup_root / "seasons.csv"
    load_csv_to_table(
        conn,
        seasons_csv,
        f"{DB_SCHEMA}.seasons",
        columns=["season", "description"],
    )


def main():
    conn = get_connection()
    try:
        # 1) prvo lookup tablice (bez kojih FK-ovi mogu pucati)
        import_lookup_tables(conn)
        # 2) zatim raw i processed podaci
        import_raw_data(conn)
        import_processed_data(conn)
        conn.commit()
        print("[SUCCESS] Svi podaci (lookup, raw, processed) uspješno uvezeni.")
    except Exception as exc:
        conn.rollback()
        print(f"[ERROR] Došlo je do greške, napravljen rollback: {exc}")
        raise
    finally:
        conn.close()


if __name__ == "__main__":
    main()
