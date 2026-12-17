-- Run in psql for one customer schema at a time.
\prompt 'Customer schema: ' tenant
ALTER TABLE :"tenant"."CustSOC"
    ADD COLUMN IF NOT EXISTS "isFavorite" boolean NOT NULL DEFAULT false;

SELECT table_schema, column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = :'tenant' AND table_name = 'CustSOC' AND column_name = 'isFavorite';
