from pathlib import Path
from datetime import date
from decimal import Decimal
import csv
import os
import pyodbc

BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"

SERVER = os.getenv(
    "NOVATECH_SQL_SERVER",
    r".\SQLEXPRESS"
)

DATABASE = "NovaTech_Revenue"
DRIVER = "ODBC Driver 18 for SQL Server"

def get_connection():

    connection_string = (
        f"DRIVER={{{DRIVER}}};"
        f"SERVER={SERVER};"
        f"DATABASE={DATABASE};"
        "Trusted_Connection=yes;"
        "Encrypt=yes;"
        "TrustServerCertificate=yes;"
    )

    return pyodbc.connect(
        connection_string,
        autocommit=False
    )

TABLES = [
    "date_dimension",
    "customers",
    "plans",
    "subscriptions",
    "subscription_events",
    "monthly_revenue"
]

INTEGER_COLUMNS = {
    "customer_id",
    "subscription_id",
    "plan_id",
    "initial_plan_id",
    "previous_plan_id",
    "new_plan_id",
    "event_id",
    "year",
    "month",
    "quarter",
    "discount_pct",
    "is_active"
}

DECIMAL_COLUMNS = {
    "monthly_base_price",
    "previous_mrr",
    "new_mrr",
    "mrr_change",
    "mrr"
}

DATE_COLUMNS = {
    "date",
    "acquisition_date",
    "start_date",
    "event_date",
    "month_start",
    "next_renewal_date"
}

def convert_value(column, value):

    if value == "":
        return None

    if column in INTEGER_COLUMNS:
        return int(value)

    if column in DECIMAL_COLUMNS:
        return Decimal(value)

    if column in DATE_COLUMNS:
        return date.fromisoformat(value)

    return value

def load_table(cursor, table_name):

    file_path = DATA_DIR / f"{table_name}.csv"

    with open(
        file_path,
        mode="r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.DictReader(file)

        columns = reader.fieldnames

        rows = [
            tuple(
                convert_value(column, row[column])
                for column in columns
            )
            for row in reader
        ]

    column_names = ", ".join(
        f"[{column}]" for column in columns
    )

    placeholders = ", ".join(
        ["?"] * len(columns)
    )

    insert_query = (
        f"INSERT INTO dbo.[{table_name}] "
        f"({column_names}) "
        f"VALUES ({placeholders})"
    )

    cursor.executemany(insert_query, rows)

    cursor.execute(
        f"SELECT COUNT(*) FROM dbo.[{table_name}]"
    )

    loaded_count = cursor.fetchone()[0]

    if loaded_count != len(rows):
        raise ValueError(
            f"Record count mismatch: {table_name}"
        )

    print(
        f"{table_name}: "
        f"{loaded_count:,} records validated"
    )

def main():

    connection = get_connection()

    try:
        cursor = connection.cursor()

        print("Connected to SQL Server.")

        for table_name in TABLES:

            cursor.execute(
                f"SELECT COUNT(*) FROM dbo.[{table_name}]"
            )

            if cursor.fetchone()[0] > 0:
                raise ValueError(
                    f"Table {table_name} is not empty."
                )

        for table_name in TABLES:
            load_table(cursor, table_name)

        connection.commit()

        print("\nETL completed successfully.")
        print("All transactions committed.")

    except Exception as error:

        connection.rollback()

        print("\nETL failed.")
        print("All changes rolled back.")
        print(f"Error: {error}")

        raise

    finally:

        connection.close()

        print("Connection closed.")


if __name__ == "__main__":
    main()