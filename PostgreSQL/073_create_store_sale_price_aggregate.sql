-- Cross-tenant store-sale price statistics per GameDB game (RSM-1). The daily fn-mystore job
-- aggregates sales across all stores into one row per GameDB game + bucket + look-back window
-- and sends them to GameDB. The table deliberately has no company_id, location, customer,
-- user or sale column and no foreign key: it holds only anonymous aggregates, so it is not a
-- tenant table and is NOT in 061's RLS list. app_user gets read/write via 062's default
-- privileges, which the job needs since it writes with no tenant context.
--
-- Inventory had no GameDB id (game_inventory.game_id is a VARCHAR key into game_encyclopedia),
-- so this also adds a nullable game_inventory.gamedb_game_id for the app to set when the user
-- picks a GameDB game. No FK (GameDB lives in another database) and no backfill.

CREATE TABLE IF NOT EXISTS store_sale_price_aggregate (
    id                   SERIAL PRIMARY KEY,
    gamedb_game_id       INTEGER NOT NULL,
    bucket_code          VARCHAR(50) NOT NULL,
    window_days          INTEGER NOT NULL,
    median_cents         INTEGER NOT NULL,
    p25_cents            INTEGER NOT NULL,
    p75_cents            INTEGER NOT NULL,
    sample_size          INTEGER NOT NULL,
    distinct_store_count INTEGER NOT NULL,
    computed_at          TIMESTAMPTZ NOT NULL,
    CONSTRAINT uq_store_sale_price_aggregate_game_bucket_window UNIQUE (gamedb_game_id, bucket_code, window_days),
    CONSTRAINT ck_store_sale_price_aggregate_bucket_code CHECK (bucket_code IN ('cart_disc_only', 'cart_disc_and_manual', 'cart_disc_and_case', 'complete', 'case_only', 'manual_only')),
    CONSTRAINT ck_store_sale_price_aggregate_window_days_positive CHECK (window_days > 0),
    CONSTRAINT ck_store_sale_price_aggregate_sample_size_non_negative CHECK (sample_size >= 0),
    CONSTRAINT ck_store_sale_price_aggregate_distinct_store_count_non_negative CHECK (distinct_store_count >= 0),
    CONSTRAINT ck_store_sale_price_aggregate_prices_non_negative CHECK (median_cents >= 0 AND p25_cents >= 0 AND p75_cents >= 0),
    CONSTRAINT ck_store_sale_price_aggregate_percentile_order CHECK (p25_cents <= median_cents AND median_cents <= p75_cents)
);

COMMENT ON TABLE store_sale_price_aggregate IS 'Cross-tenant aggregate store-sale price statistics keyed by GameDB game, bucket and look-back window. Contains no per-company rows and is intentionally not tenant-scoped or RLS-protected. Populated by the daily fn-mystore job and sent to GameDB.';
COMMENT ON COLUMN store_sale_price_aggregate.median_cents IS 'Median sale price, in integer USD cents.';
COMMENT ON COLUMN store_sale_price_aggregate.p25_cents IS '25th percentile sale price, in integer USD cents.';
COMMENT ON COLUMN store_sale_price_aggregate.p75_cents IS '75th percentile sale price, in integer USD cents.';
COMMENT ON COLUMN store_sale_price_aggregate.distinct_store_count IS 'Number of distinct stores whose sales contributed to this row (a count only; no store identity is kept).';

ALTER TABLE game_inventory ADD COLUMN IF NOT EXISTS gamedb_game_id INTEGER;
CREATE INDEX IF NOT EXISTS ix_game_inventory_gamedb_game_id ON game_inventory(gamedb_game_id);
COMMENT ON COLUMN game_inventory.gamedb_game_id IS 'GameDB Game.Id chosen by the user for this item. Separate from the legacy game_id (VARCHAR key into game_encyclopedia). Nullable; no FK.';
