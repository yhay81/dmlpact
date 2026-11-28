\set ON_ERROR_STOP on
BEGIN;
-- Keep all fixtures in this connection's temporary schema, even if a table
-- of the same name exists in the database.
CREATE TEMP TABLE dmlpact_benchmark (id bigint);
SET LOCAL search_path = pg_temp;

\ir setup.sql
\ir update-10k.sql
DO $$
BEGIN
  IF (SELECT count(*) FROM dmlpact_benchmark WHERE selected AND benchmark_value = 1) <> 10000
     OR (SELECT count(*) FROM dmlpact_benchmark WHERE NOT selected AND benchmark_value = 0) <> 90000 THEN
    RAISE EXCEPTION '10k workload changed the wrong rows';
  END IF;
END $$;

\ir update-100k.sql
DO $$
BEGIN
  IF (SELECT count(*) FROM dmlpact_benchmark WHERE benchmark_value = 2) <> 100000 THEN
    RAISE EXCEPTION '100k workload changed the wrong rows';
  END IF;
END $$;

\ir update-lock.sql
DO $$
BEGIN
  IF (SELECT benchmark_value FROM dmlpact_benchmark WHERE id = 1) IS DISTINCT FROM 3
     OR (SELECT count(*) FROM dmlpact_benchmark WHERE benchmark_value = 2) <> 99999 THEN
    RAISE EXCEPTION 'lock workload changed the wrong rows';
  END IF;
END $$;
ROLLBACK;
