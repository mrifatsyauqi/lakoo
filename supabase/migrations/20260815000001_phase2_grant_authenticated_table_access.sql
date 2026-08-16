-- =============================================================================
-- Fix: grant base-level SELECT to `authenticated` for tables the Flutter
-- client reads directly via PostgREST.
-- =============================================================================
-- Root cause of "Anda tidak memiliki akses untuk aksi ini." on onboarding
-- Step 3 (Choose Theme -> theme_presets) and, once past that, on every other
-- screen that reads tenants/memberships/stores/subscriptions/themes/menus
-- directly: the Phase 2 foundation migration created RLS policies for these
-- tables but never issued the underlying table-level GRANT to `authenticated`.
--
-- Postgres checks GRANTs *before* RLS policies are ever evaluated. Without
-- the GRANT, every direct SELECT on these tables fails at the privilege
-- check itself (SQLSTATE 42501, insufficient_privilege) regardless of
-- whether the RLS policy would have allowed the row -- PostgREST surfaces
-- this as a PostgrestException with code 42501, which
-- `lib/core/networking/supabase_error_mapper.dart` correctly (and
-- intentionally) maps to `AuthorizationError('Anda tidak memiliki akses
-- untuk aksi ini.')`. The error mapping was never the bug; the missing
-- GRANTs were.
--
-- RLS remains the sole row-level gate on every table below -- each existing
-- policy already restricts to `authenticated` (see
-- 20260814000001_phase2_tenant_store_foundation.sql SS12) and continues to
-- scope rows by membership/ownership exactly as before. These GRANTs only
-- allow the operation to be attempted at all; they do not widen which rows
-- are visible.
--
-- `domains` and `idempotency_keys` are deliberately excluded: the Flutter
-- client never queries them directly (`git grep "\.from("` confirms this),
-- only through the `SECURITY DEFINER` RPCs (`resolve_store_by_host`,
-- `check_subdomain_availability`, `provision_merchant_onboarding`), which
-- run with the function owner's privileges and do not need these grants.
-- `store_settings`, `theme_versions`, and `theme_drafts` are similarly
-- excluded -- no current Flutter code reads them directly either.

grant select on tenants to authenticated;
grant select on memberships to authenticated;
grant select on stores to authenticated;
grant select on subscriptions to authenticated;
grant select on plans to authenticated;
grant select on theme_presets to authenticated;
grant select on themes to authenticated;
grant select on menus to authenticated;
grant select on menu_items to authenticated;
