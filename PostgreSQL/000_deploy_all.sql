-- PostgreSQL Database Setup Script for MyStore
-- Execute this script to create all tables and functions

-- Run migrations in order
-- 1. Create all tables
\i 001_create_company_table.sql
\i 002_create_customer_table.sql
\i 003_create_employee_table.sql
\i 004_create_game_table.sql
\i 005_create_inventory_item_table.sql
\i 006_create_sale_table.sql
\i 007_create_sale_item_table.sql
\i 015_create_payment_method_table.sql
\i 016_add_company_stripe_customer_id.sql
\i 020_create_subscription_table.sql
\i 068_create_subscription_addon_table.sql

-- 2. Migrate existing data/schema
\i 011_migrate_company_to_timestamptz.sql
\i 012_migrate_company_varchar_to_text.sql
\i 013_add_company_password_hash.sql
\i 014_add_company_password_reset.sql

-- 3. Drop and recreate functions with correct signatures
\i 009_drop_company_functions.sql
\i 010_create_company_functions.sql

-- 4. Schema cleanup (stripe_customer_id only in payment_method)
\i 019_drop_company_stripe_customer_id.sql

-- 5. Trial expiration notification tracking (EPIC-0-006-003)
\i 021_add_trial_notification_tracking.sql

-- 6. Trial-to-paid conversion function (EPIC-0-006-004)
\i 022_add_trial_conversion_function.sql

-- 7. Trial suspension function (EPIC-0-006-005)
\i 023_add_trial_suspension_function.sql

-- 8. Company profile schema (EPIC-0-007-001)
\i 024_add_company_profile_columns.sql
\i 025_create_location_table.sql
\i 026_create_location_functions.sql
\i 027_add_company_profile_functions.sql
\i 028_add_company_name.sql
\i 030_fix_company_get_profile.sql

-- 9. User/Role/Permission schema (EPIC-0-008-001)
\i 031_add_user_role_permission_schema.sql

-- 10. Migrate employee to user, drop employee table
\i 032_migrate_employee_to_user_drop_employee.sql

-- 11. User password invite (employee set-password flow)
\i 036_add_user_password_invite.sql

-- 11. Multi-location: Add location_id to inventory_item (EPIC-1-001)
\i 033_add_inventory_item_location_id.sql

-- 12. Rename game -> game_encyclopedia, inventory_item -> game_inventory
\i 034_rename_game_to_game_encyclopedia_inventory_to_game_inventory.sql

-- 13. Add company slug for path-based login (/{slug}/login)
\i 035_add_company_slug.sql

-- 14. Reserved slugs: avoid conflicts with system routes
\i 037_reserved_company_slugs.sql

-- 15. User invitation_expired status
\i 038_add_invitation_expired_status.sql

-- 16. Revamp built-in role permissions
\i 039_revamp_builtin_role_permissions.sql

-- 17. One role per user
\i 040_one_role_per_user.sql

-- 18. Customer portal user type + nullable customer email
\i 041_customer_portal_user_and_nullable_customer_email.sql

-- 19. Fix sale table missing subtotal/tax/total columns (idempotent)
\i 042_fix_sale_missing_columns.sql

-- 20. Fix sale_item table missing total_price column (idempotent)
\i 043_fix_sale_item_missing_columns.sql

-- 21. Give sale.total_amount a DEFAULT 0 so INSERTs without it succeed
\i 044_fix_sale_total_amount_default.sql

-- 22. Consignment tables
\i 045_create_consignment_tables.sql

-- 23. Seed consignment permissions for system roles
\i 046_seed_consignment_permissions.sql

-- 24. Promotion table with type, scope, and date range support
\i 055_create_promotion_table.sql

-- 25. Seed promotion permissions for system roles
\i 056_seed_promotion_permissions.sql

-- 26. Align consignment schema with acceptance criteria (status values, company_id index, FK ON DELETE)
\i 057_align_consignment_schema.sql

-- 26b. Align consignment schema with issue #357 acceptance criteria
--      (status default 'active', updated_at NOT NULL, NO ACTION FKs, renamed indexes)
\i 063_align_consignment_constraints.sql

-- 26c. Consignment schema retry (issue #373): assert the full ConsignmentItems
--      and ConsignmentPayouts schema (columns, NOT NULLs, defaults, CHECKs,
--      FKs with CASCADE on payouts, and required indexes) idempotently so the
--      migration applies cleanly on both fresh and existing databases.
\i 066_consignment_schema_retry.sql

-- 27. Trade-in tables (TradeIns and TradeInItems)
\i 048_create_trade_in_tables.sql

-- 28. Seed trade-in permissions for system roles
\i 049_seed_trade_in_permissions.sql

-- 29. Make trade-in payment_type nullable
\i 050_make_trade_in_payment_type_nullable.sql

-- 30. Align trade-in permissions with acceptance criteria (remove trade_in.complete from Employee)
\i 058_align_trade_in_permissions.sql

-- 31. Align promotion schema with acceptance criteria (dedicated company_id index)
\i 060_align_promotion_schema.sql

-- 31b. Promotion schema retry: re-assert table, columns, NOT NULLs, FKs, CHECKs, and both
--      required indexes idempotently so the migration applies cleanly on clean and existing DBs.
\i 064_align_promotion_schema_retry.sql

-- 31c. Migrations never added to this deploy-all script (discovered 2026-11-21 while
--      adding tests/schema_tests.sql: the real deploy workflow auto-discovers every
--      numbered file instead of using this script, so these silently drifted out of sync
--      and a fresh bootstrap from this file alone was missing sale_item.subtotal, tax
--      settings, the entire loyalty feature, company_address2, and payment_method.brand).
--      Ordered to satisfy real dependencies: 053 needs 031's role/permission tables; 067
--      supersedes 055/060/064 above and must run after them; both 052 and 067 must run
--      before 061 below, which already assumes loyalty_transaction/loyalty_settings/
--      promotion exist when it builds its tenant_tables RLS list.
\i 047_add_sale_item_subtotal.sql
\i 051_add_tax_settings.sql
\i 052_create_loyalty_tables.sql
\i 053_seed_loyalty_permissions.sql
\i 054_add_company_address2.sql
\i 059_add_brand_to_payment_method.sql
\i 067_promotion_schema_retry.sql

-- 32. Enable Row-Level Security on tenant tables (database-level multi-tenant backstop).
--     ORDER-CRITICAL: only deploy once the app sets app.current_company_id on its connections
--     (fn-mystore TenantConnection). Runs LAST so every tenant table already exists. See the
--     file header for the full rollout caveat.
\i 061_enable_row_level_security.sql

-- 33. Create the dedicated app_user login role (NOBYPASSRLS) so RLS actually enforces.
--     The app's connection string must be switched to this role; sqladmin (BYPASSRLS) keeps
--     working until then. Password is set out-of-band (secret), not in this migration.
\i 062_create_app_user_role.sql

-- 34. Add company_country column and update company profile functions (issue #380)
\i 065_add_company_country.sql

-- 35. Backfill Owner user/user_role rows missing since 031 for companies registered after it.
\i 069_backfill_missing_owner_users.sql

-- 36. Make game_inventory.name/category nullable (app never populates them post-034).
\i 070_make_game_inventory_name_category_nullable.sql

-- 37. Add location.timezone and republish location_create/location_update/
--     location_get_by_company_id to accept/return it (finishes commit 184571f, which
--     shipped the app side without this migration).
\i 071_add_location_timezone.sql

-- 38. Add sale.discount_total, sale_item promotion columns, and the sale_promotion table
--     (SalesRepository has always referenced these; checkout has always 500'd).
\i 072_add_sale_promotion_application_columns.sql

-- 39. Add the cross-tenant store_sale_price_aggregate table and game_inventory.gamedb_game_id.
\i 073_create_store_sale_price_aggregate.sql

-- Deployment complete
SELECT 'Database schema and functions created successfully!' AS status;
