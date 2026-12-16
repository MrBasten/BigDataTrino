CREATE SCHEMA staging;

CREATE TABLE staging.mock_data (
    source_file          smallint NOT NULL CHECK (source_file BETWEEN 0 AND 9),
    id                   integer NOT NULL,
    customer_first_name  text NOT NULL,
    customer_last_name   text NOT NULL,
    customer_age         smallint NOT NULL,
    customer_email       text NOT NULL,
    customer_country     text NOT NULL,
    customer_postal_code text,
    customer_pet_type    text NOT NULL,
    customer_pet_name    text NOT NULL,
    customer_pet_breed   text NOT NULL,
    seller_first_name    text NOT NULL,
    seller_last_name     text NOT NULL,
    seller_email        text NOT NULL,
    seller_country      text NOT NULL,
    seller_postal_code  text,
    product_name        text NOT NULL,
    product_category    text NOT NULL,
    product_price       numeric(12, 2) NOT NULL,
    product_quantity    integer NOT NULL,
    sale_date           date NOT NULL,
    sale_customer_id    integer NOT NULL,
    sale_seller_id      integer NOT NULL,
    sale_product_id     integer NOT NULL,
    sale_quantity       integer NOT NULL,
    sale_total_price    numeric(12, 2) NOT NULL,
    store_name          text NOT NULL,
    store_location      text NOT NULL,
    store_city          text NOT NULL,
    store_state         text,
    store_country       text NOT NULL,
    store_phone         text NOT NULL,
    store_email         text NOT NULL,
    pet_category        text NOT NULL,
    product_weight      numeric(8, 1) NOT NULL,
    product_color       text NOT NULL,
    product_size        text NOT NULL,
    product_brand       text NOT NULL,
    product_material    text NOT NULL,
    product_description text NOT NULL,
    product_rating      numeric(2, 1) NOT NULL,
    product_reviews     integer NOT NULL,
    product_release_date date NOT NULL,
    product_expiry_date  date NOT NULL,
    supplier_name       text NOT NULL,
    supplier_contact    text NOT NULL,
    supplier_email      text NOT NULL,
    supplier_phone      text NOT NULL,
    supplier_address    text NOT NULL,
    supplier_city       text NOT NULL,
    supplier_country    text NOT NULL,
    PRIMARY KEY (source_file, id)
);

SET LOCAL DateStyle = 'ISO, MDY';

CREATE TEMP TABLE csv_batch (LIKE staging.mock_data) ON COMMIT DROP;
ALTER TABLE csv_batch DROP COLUMN source_file;

DO $$
DECLARE
    file_no integer;
    file_name text;
    imported_rows integer;
BEGIN
    FOR file_no IN 5..9 LOOP
        file_name := format('MOCK_DATA (%s).csv', file_no);

        TRUNCATE csv_batch;
        EXECUTE format(
            'COPY csv_batch FROM %L WITH (FORMAT CSV, HEADER MATCH, ENCODING ''UTF8'')',
            '/source-data/' || file_name
        );

        INSERT INTO staging.mock_data
        SELECT file_no, csv_batch.*
        FROM csv_batch;

        GET DIAGNOSTICS imported_rows = ROW_COUNT;
        IF imported_rows <> 1000 THEN
            RAISE EXCEPTION '%: expected 1000 rows, imported %', file_name, imported_rows;
        END IF;
    END LOOP;
END;
$$;
