import json
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import Request, urlopen
from uuid import uuid4

from csv_sales import read_batch


def clickhouse(statement):
    request = Request(
        "http://clickhouse:8123/", data=statement.encode(),
        headers={"X-ClickHouse-User": "lab", "X-ClickHouse-Key": "lab"},
    )
    try:
        with urlopen(request, timeout=30) as response:
            return response.read().decode().strip()
    except HTTPError as error:
        raise RuntimeError(error.read().decode(errors="replace")) from error


def main():
    batch = f"staging.mock_data_load_{uuid4().hex}"
    schema = Path(__file__).with_name("schema.sql").read_text(encoding="utf-8")
    clickhouse(schema.format(table=batch))
    try:
        for number in range(5):
            rows = "\n".join(json.dumps(row, ensure_ascii=False) for row in read_batch("/source-data", number))
            clickhouse(f"INSERT INTO {batch} FORMAT JSONEachRow\n{rows}")
            print(f"ClickHouse source: file {number}, 1000 rows")

        count = clickhouse(f"SELECT count() FROM {batch}")
        if count != "5000":
            raise RuntimeError(f"ClickHouse source has {count} rows, expected 5000")
        clickhouse(f"CREATE TABLE IF NOT EXISTS staging.mock_data AS {batch}")
        clickhouse(f"EXCHANGE TABLES staging.mock_data AND {batch}")
    finally:
        clickhouse(f"DROP TABLE IF EXISTS {batch} SYNC")
    for database in ("mart", "reports"):
        clickhouse(f"CREATE DATABASE IF NOT EXISTS {database}")


if __name__ == "__main__":
    main()
