-- Idempotent database initialization executed once when the PostgreSQL
-- data directory is first created by the official entrypoint.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
BEGIN
    RAISE NOTICE 'Ad Spend Optimization database initialized successfully (pgcrypto enabled).';
END
$$;
