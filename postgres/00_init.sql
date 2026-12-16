\set ON_ERROR_STOP on
BEGIN;
SELECT pg_advisory_xact_lock(41004);
SELECT to_regclass('staging.mock_data') IS NULL AS needs_import \gset
\if :needs_import
\ir scripts/01_import.sql
\else
UPDATE staging.mock_data SET product_description = replace(product_description, E'\r\n', E'\n')
WHERE strpos(product_description, E'\r\n') > 0;
\endif
COMMIT;
