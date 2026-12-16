#!/usr/bin/env bash
set -euo pipefail

trino_sql() {
    trino --server http://trino:8080 --user lab "$@"
}

clickhouse_sql() {
    curl --silent --show-error --fail-with-body --max-time 45 --user lab:lab \
        --data-binary "$1" "http://clickhouse:8123/?database=${2:-default}"
}

# The HTTP server can be ready before a worker can read both catalogs.
# Only retry this read-only query, before creating any tables.
deadline=$((SECONDS + 120))
while true; do
    if curl --fail --silent --max-time 3 http://trino:8080/v1/info | grep -q '"starting":false' &&
       counts=$(trino_sql --output-format TSV --execute "
           SELECT (SELECT count(*) FROM clickhouse.staging.mock_data),
                  (SELECT count(*) FROM postgresql.staging.mock_data)
       "); then
        break
    fi
    if (( SECONDS >= deadline )); then
        echo "Trino could not read both source catalogs within 120 seconds" >&2
        exit 1
    fi
    sleep 2
done

if [ "$counts" != "$(printf '5000\t5000')" ]; then
    echo "Expected 5000 source rows per catalog, got: $counts" >&2
    exit 1
fi

# Each invocation builds and checks its own tables before publishing anything.
run_id=$(tr -d '-' < /proc/sys/kernel/random/uuid)
mart="work_mart_$run_id"
reports="work_reports_$run_id"
cleanup() {
    clickhouse_sql "DROP DATABASE IF EXISTS $reports SYNC"
    clickhouse_sql "DROP DATABASE IF EXISTS $mart SYNC"
}
trap cleanup EXIT
clickhouse_sql "CREATE DATABASE $mart"
clickhouse_sql "CREATE DATABASE $reports"

echo "Trino: building the star and six reports"
{
    sed "s/clickhouse\.work_mart\./clickhouse.$mart./g" /etl/10_star.sql
    for file in /etl/reports/*.sql; do
        report=$(basename "$file" .sql)
        printf "CREATE TABLE clickhouse.%s.%s WITH (engine = 'MergeTree', order_by = ARRAY['section']) AS\n" "$reports" "$report"
        sed "s/clickhouse\.work_mart\./clickhouse.$mart./g" "$file"
        printf ';\n'
    done
    sed "s/USE clickhouse\.mart;/USE clickhouse.$mart;/" /etl/verify_star.sql
} | trino_sql --file /dev/stdin

clickhouse_sql "$(cat /checks/verify.sql)" "$reports"

publish() {
    local destination="$1" source="$2" table="$3"
    clickhouse_sql "CREATE TABLE IF NOT EXISTS $destination.$table AS $source.$table"
    clickhouse_sql "EXCHANGE TABLES $destination.$table AND $source.$table"
}
for table in dim_date dim_customer dim_seller dim_product dim_store dim_supplier fact_sale; do
    publish mart "$mart" "$table"
done
for table in product_sales customer_sales time_sales store_sales supplier_sales product_quality; do
    publish reports "$reports" "$table"
done

echo "ETL complete: 10000 sales, 54623 units, revenue 2529852.12, six ClickHouse reports"
