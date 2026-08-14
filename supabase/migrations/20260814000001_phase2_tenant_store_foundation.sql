-- Phase 2: Tenant, Membership, Store, Domain, Subscription, Theme foundation.
-- Schema and constraints per DATABASE_SCHEMA_LAAQO_v2.0.md SS7-10, SS40-52.
-- RLS strategy per DATABASE_SCHEMA_LAAQO_v2.0.md SS53-54.

-- =============================================================================
-- 1. TENANTS
-- =============================================================================

create table if not exists tenants (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null,
  status text not null default 'active'
    check (status in ('active', 'suspended', 'pending')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists tenants_slug_key on tenants (slug);

-- =============================================================================
-- 2. MEMBERSHIPS
-- =============================================================================

create table if not exists memberships (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references tenants (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  role text not null check (role in ('owner', 'admin', 'staff')),
  status text not null default 'active'
    check (status in ('active', 'invited', 'suspended')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, user_id)
);

create index if not exists memberships_user_id_idx on memberships (user_id);

-- =============================================================================
-- 3. STORES
-- =============================================================================

create table if not exists stores (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references tenants (id) on delete cascade,
  name text not null,
  slug text not null,
  description text,
  logo_url text,
  favicon_url text,
  whatsapp_number text,
  email text,
  phone text,
  address text,
  currency text not null default 'IDR',
  timezone text not null default 'Asia/Jakarta',
  status text not null default 'active'
    check (status in ('active', 'suspended', 'pending')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, slug)
);

create index if not exists stores_tenant_id_idx on stores (tenant_id);

-- =============================================================================
-- 4. STORE SETTINGS
-- =============================================================================

create table if not exists store_settings (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references stores (id) on delete cascade,
  settings_json jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (store_id)
);

-- =============================================================================
-- 5. PLANS (platform-owned, not tenant-scoped)
-- =============================================================================

create table if not exists plans (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null,
  description text,
  price_monthly numeric(18, 2) not null default 0,
  price_yearly numeric(18, 2) not null default 0,
  currency text not null default 'IDR',
  features_json jsonb not null default '{}'::jsonb,
  limits_json jsonb not null default '{}'::jsonb,
  status text not null default 'active' check (status in ('active', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists plans_slug_key on plans (slug);

insert into plans (name, slug, description, price_monthly, price_yearly, currency, features_json, limits_json)
values ('Starter', 'starter', 'Default onboarding plan with a 14-day trial.', 0, 0, 'IDR', '{}'::jsonb, '{}'::jsonb)
on conflict (slug) do nothing;

-- =============================================================================
-- 6. SUBSCRIPTIONS
-- =============================================================================

create table if not exists subscriptions (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references tenants (id) on delete cascade,
  plan_id uuid not null references plans (id),
  status text not null
    check (status in ('trial', 'active', 'past_due', 'grace_period', 'cancelled', 'suspended', 'expired')),
  billing_cycle text check (billing_cycle in ('monthly', 'yearly')),
  provider text,
  provider_subscription_id text,
  starts_at timestamptz not null default now(),
  renews_at timestamptz,
  trial_ends_at timestamptz,
  cancelled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists subscriptions_tenant_id_idx on subscriptions (tenant_id);

-- =============================================================================
-- 7. THEME PRESETS (platform-owned, not tenant-scoped)
-- =============================================================================

create table if not exists theme_presets (
  id uuid primary key default gen_random_uuid(),
  slug text not null,
  name text not null,
  default_config_json jsonb not null default '{}'::jsonb,
  status text not null default 'active' check (status in ('active', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists theme_presets_slug_key on theme_presets (slug);

insert into theme_presets (slug, name, default_config_json)
values (
  'minimal',
  'Minimal',
  '{"branding":{},"colors":{},"typography":{},"header":{},"sections":[],"footer":{},"mobile":{}}'::jsonb
)
on conflict (slug) do nothing;

-- =============================================================================
-- 8. THEMES / THEME VERSIONS / THEME DRAFTS
-- =============================================================================

create table if not exists themes (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references stores (id) on delete cascade,
  preset_id uuid not null references theme_presets (id),
  name text not null,
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  current_version_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (store_id)
);

create table if not exists theme_versions (
  id uuid primary key default gen_random_uuid(),
  theme_id uuid not null references themes (id) on delete cascade,
  version_number integer not null,
  config_json jsonb not null,
  published_at timestamptz,
  created_by uuid references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists theme_versions_theme_id_idx on theme_versions (theme_id);

alter table themes
  add constraint themes_current_version_id_fkey
  foreign key (current_version_id) references theme_versions (id);

create table if not exists theme_drafts (
  id uuid primary key default gen_random_uuid(),
  theme_id uuid not null references themes (id) on delete cascade,
  config_json jsonb not null default '{}'::jsonb,
  updated_by uuid references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (theme_id)
);

-- =============================================================================
-- 9. DOMAINS
-- =============================================================================

create table if not exists domains (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references stores (id) on delete cascade,
  domain text not null,
  type text not null check (type in ('subdomain', 'custom_domain')),
  verification_status text not null default 'pending'
    check (verification_status in ('pending', 'verified', 'failed')),
  ssl_status text not null default 'pending'
    check (ssl_status in ('pending', 'active', 'failed')),
  is_primary boolean not null default true,
  verified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists domains_domain_key on domains (domain);
create unique index if not exists domains_store_id_subdomain_key
  on domains (store_id) where type = 'subdomain';

-- =============================================================================
-- 10. MENUS / MENU ITEMS (minimal store-defaults foundation)
-- =============================================================================

create table if not exists menus (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references stores (id) on delete cascade,
  name text not null,
  location text not null default 'main',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists menu_items (
  id uuid primary key default gen_random_uuid(),
  menu_id uuid not null references menus (id) on delete cascade,
  parent_id uuid references menu_items (id) on delete cascade,
  label text not null,
  type text not null default 'link',
  reference_id uuid,
  url text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- =============================================================================
-- 11. IDEMPOTENCY KEYS
-- =============================================================================

create table if not exists idempotency_keys (
  id uuid primary key default gen_random_uuid(),
  scope text not null
    check (scope in (
      'merchant_onboarding', 'checkout', 'payment_creation',
      'invoice_generation', 'subscription_operation', 'message_sending'
    )),
  key text not null,
  request_hash text not null,
  response_json jsonb,
  expires_at timestamptz not null,
  created_at timestamptz not null default now(),
  unique (scope, key)
);

-- =============================================================================
-- 12. ROW LEVEL SECURITY
-- =============================================================================
-- Defense-in-depth: authenticated user -> membership -> tenant -> store ->
-- owned records. A user must not gain access by changing tenant_id/store_id
-- in a client request. All policy checks require an ACTIVE membership.

alter table tenants enable row level security;
alter table memberships enable row level security;
alter table stores enable row level security;
alter table store_settings enable row level security;
alter table subscriptions enable row level security;
alter table themes enable row level security;
alter table theme_versions enable row level security;
alter table theme_drafts enable row level security;
alter table domains enable row level security;
alter table menus enable row level security;
alter table menu_items enable row level security;

-- plans and theme_presets are platform-owned, readable by any authenticated
-- user (needed to list plan/theme choices during onboarding), never writable
-- by tenants.
alter table plans enable row level security;
alter table theme_presets enable row level security;

create policy plans_select_authenticated on plans
  for select to authenticated using (status = 'active');

create policy theme_presets_select_authenticated on theme_presets
  for select to authenticated using (status = 'active');

create policy tenants_select_member on tenants
  for select to authenticated using (
    exists (
      select 1 from memberships m
      where m.tenant_id = tenants.id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

create policy tenants_update_owner_admin on tenants
  for update to authenticated using (
    exists (
      select 1 from memberships m
      where m.tenant_id = tenants.id
        and m.user_id = auth.uid()
        and m.status = 'active'
        and m.role in ('owner', 'admin')
    )
  );

create policy memberships_select_self_tenant on memberships
  for select to authenticated using (
    user_id = auth.uid()
    or exists (
      select 1 from memberships m
      where m.tenant_id = memberships.tenant_id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

create policy stores_select_member on stores
  for select to authenticated using (
    exists (
      select 1 from memberships m
      where m.tenant_id = stores.tenant_id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

create policy stores_update_owner_admin on stores
  for update to authenticated using (
    exists (
      select 1 from memberships m
      where m.tenant_id = stores.tenant_id
        and m.user_id = auth.uid()
        and m.status = 'active'
        and m.role in ('owner', 'admin')
    )
  );

create policy store_settings_select_member on store_settings
  for select to authenticated using (
    exists (
      select 1 from stores s
      join memberships m on m.tenant_id = s.tenant_id
      where s.id = store_settings.store_id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

create policy store_settings_update_owner_admin on store_settings
  for update to authenticated using (
    exists (
      select 1 from stores s
      join memberships m on m.tenant_id = s.tenant_id
      where s.id = store_settings.store_id
        and m.user_id = auth.uid()
        and m.status = 'active'
        and m.role in ('owner', 'admin')
    )
  );

create policy subscriptions_select_member on subscriptions
  for select to authenticated using (
    exists (
      select 1 from memberships m
      where m.tenant_id = subscriptions.tenant_id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

create policy themes_select_member on themes
  for select to authenticated using (
    exists (
      select 1 from stores s
      join memberships m on m.tenant_id = s.tenant_id
      where s.id = themes.store_id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

create policy themes_update_owner_admin on themes
  for update to authenticated using (
    exists (
      select 1 from stores s
      join memberships m on m.tenant_id = s.tenant_id
      where s.id = themes.store_id
        and m.user_id = auth.uid()
        and m.status = 'active'
        and m.role in ('owner', 'admin')
    )
  );

create policy theme_versions_select_member on theme_versions
  for select to authenticated using (
    exists (
      select 1 from themes t
      join stores s on s.id = t.store_id
      join memberships m on m.tenant_id = s.tenant_id
      where t.id = theme_versions.theme_id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

create policy theme_drafts_select_member on theme_drafts
  for select to authenticated using (
    exists (
      select 1 from themes t
      join stores s on s.id = t.store_id
      join memberships m on m.tenant_id = s.tenant_id
      where t.id = theme_drafts.theme_id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

create policy theme_drafts_update_owner_admin on theme_drafts
  for update to authenticated using (
    exists (
      select 1 from themes t
      join stores s on s.id = t.store_id
      join memberships m on m.tenant_id = s.tenant_id
      where t.id = theme_drafts.theme_id
        and m.user_id = auth.uid()
        and m.status = 'active'
        and m.role in ('owner', 'admin')
    )
  );

create policy domains_select_member on domains
  for select to authenticated using (
    exists (
      select 1 from stores s
      join memberships m on m.tenant_id = s.tenant_id
      where s.id = domains.store_id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

create policy menus_select_member on menus
  for select to authenticated using (
    exists (
      select 1 from stores s
      join memberships m on m.tenant_id = s.tenant_id
      where s.id = menus.store_id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

create policy menu_items_select_member on menu_items
  for select to authenticated using (
    exists (
      select 1 from menus mn
      join stores s on s.id = mn.store_id
      join memberships m on m.tenant_id = s.tenant_id
      where mn.id = menu_items.menu_id
        and m.user_id = auth.uid()
        and m.status = 'active'
    )
  );

-- idempotency_keys is never accessed by client-supplied filters directly; it
-- is only ever read/written from within SECURITY DEFINER RPC functions
-- (below), so it stays RLS-enabled with no policies, i.e. inaccessible to
-- ordinary authenticated/anon roles.
alter table idempotency_keys enable row level security;

-- =============================================================================
-- 13. RPC: check_subdomain_availability
-- =============================================================================
-- Public (callable by anon + authenticated): returns ONLY a boolean, never
-- leaks which store owns a taken subdomain. p_platform_domain is supplied by
-- the caller (Flutter reads it from AppConfig / PLATFORM_STORE_DOMAIN) so the
-- platform root domain is never hardcoded inside this function.

create or replace function check_subdomain_availability(
  p_subdomain text,
  p_platform_domain text
)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_full_domain text;
begin
  if p_subdomain is null or p_subdomain !~ '^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$' then
    return false;
  end if;

  v_full_domain := p_subdomain || '.' || p_platform_domain;

  return not exists (
    select 1 from domains d where d.domain = v_full_domain
  );
end;
$$;

grant execute on function check_subdomain_availability(text, text) to anon, authenticated;

-- =============================================================================
-- 14. RPC: resolve_store_by_host
-- =============================================================================
-- Public Store Resolver (API_SPEC_LAAQO_v2.0.md "Resolve Store by Host").
-- Returns only public-safe StoreContext fields. Resolves against verified
-- domains only.

create or replace function resolve_store_by_host(p_host text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_result jsonb;
begin
  select jsonb_build_object(
    'store_id', s.id,
    'store_name', s.name,
    'domain', d.domain,
    'theme_version_id', t.current_version_id,
    'settings', coalesce(ss.settings_json, '{}'::jsonb),
    'subscription_status', sub.status,
    'feature_flags', coalesce(pl.features_json, '{}'::jsonb)
  )
  into v_result
  from domains d
  join stores s on s.id = d.store_id
  left join store_settings ss on ss.store_id = s.id
  left join themes t on t.store_id = s.id
  left join subscriptions sub on sub.tenant_id = s.tenant_id
  left join plans pl on pl.id = sub.plan_id
  where d.domain = p_host
    and d.verification_status = 'verified'
  order by d.is_primary desc
  limit 1;

  return v_result;
end;
$$;

grant execute on function resolve_store_by_host(text) to anon, authenticated;

-- =============================================================================
-- 15. RPC: provision_merchant_onboarding
-- =============================================================================
-- Atomic merchant onboarding (MERCHANT_ONBOARDING_LAAQO_v2.0.md). Runs as
-- SECURITY DEFINER to cross the RLS "bootstrap" gap: a brand-new user has no
-- membership yet, so a membership-gated INSERT policy cannot authorize their
-- own first tenant/membership/store rows. auth.uid() is still read from the
-- caller's JWT, so the created owner is always the authenticated caller, not
-- a client-supplied user id. Idempotent on (scope='merchant_onboarding', key).
--
-- p_platform_domain is supplied by the caller so the platform root domain is
-- never hardcoded inside this function (PROMPT_02 SS13 / PLATFORM_STORE_DOMAIN).

create or replace function provision_merchant_onboarding(
  p_idempotency_key text,
  p_store_name text,
  p_store_slug text,
  p_subdomain text,
  p_platform_domain text,
  p_theme_preset_slug text default 'minimal',
  p_plan_slug text default 'starter'
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_cached jsonb;
  v_existing_tenant_id uuid;
  v_tenant_id uuid;
  v_store_id uuid;
  v_plan_id uuid;
  v_subscription_id uuid;
  v_preset_id uuid;
  v_theme_id uuid;
  v_theme_version_id uuid;
  v_domain text;
  v_menu_id uuid;
  v_result jsonb;
  v_request_hash text;
begin
  if v_user_id is null then
    raise exception 'AUTHENTICATION_REQUIRED' using errcode = '28000';
  end if;

  v_request_hash := encode(
    digest(p_store_name || '|' || p_store_slug || '|' || p_subdomain, 'sha256'),
    'hex'
  );

  -- Idempotency replay: return the first successful response verbatim.
  select response_json into v_cached
  from idempotency_keys
  where scope = 'merchant_onboarding'
    and key = p_idempotency_key
    and expires_at > now();

  if v_cached is not null then
    return v_cached;
  end if;

  -- MVP policy: 1 user = 1 tenant. If this user already owns a tenant,
  -- treat re-onboarding as idempotent and return their existing context
  -- instead of provisioning a second one.
  select m.tenant_id into v_existing_tenant_id
  from memberships m
  where m.user_id = v_user_id and m.role = 'owner'
  limit 1;

  if v_existing_tenant_id is not null then
    select jsonb_build_object(
      'tenant_id', s.tenant_id,
      'store_id', s.id,
      'domain', d.domain,
      'role', 'owner',
      'onboarding_status', 'completed'
    )
    into v_result
    from stores s
    join domains d on d.store_id = s.id and d.type = 'subdomain'
    where s.tenant_id = v_existing_tenant_id
    limit 1;

    if v_result is not null then
      insert into idempotency_keys (scope, key, request_hash, response_json, expires_at)
      values ('merchant_onboarding', p_idempotency_key, v_request_hash, v_result, now() + interval '24 hours')
      on conflict (scope, key) do nothing;
      return v_result;
    end if;
  end if;

  v_domain := p_subdomain || '.' || p_platform_domain;

  if exists (select 1 from domains d where d.domain = v_domain) then
    raise exception 'CONFLICT: subdomain already taken' using errcode = '23505';
  end if;

  select id into v_plan_id from plans where slug = p_plan_slug and status = 'active';
  if v_plan_id is null then
    select id into v_plan_id from plans where slug = 'starter' and status = 'active';
  end if;

  select id into v_preset_id from theme_presets where slug = p_theme_preset_slug and status = 'active';
  if v_preset_id is null then
    select id into v_preset_id from theme_presets where slug = 'minimal' and status = 'active';
  end if;

  -- 1. Tenant
  insert into tenants (name, slug, status)
  values (p_store_name, p_store_slug, 'active')
  returning id into v_tenant_id;

  -- 2. Membership (owner)
  insert into memberships (tenant_id, user_id, role, status)
  values (v_tenant_id, v_user_id, 'owner', 'active');

  -- 3. Store
  insert into stores (tenant_id, name, slug, currency, timezone, status)
  values (v_tenant_id, p_store_name, p_store_slug, 'IDR', 'Asia/Jakarta', 'active')
  returning id into v_store_id;

  -- 4. Store settings
  insert into store_settings (store_id, settings_json)
  values (v_store_id, '{}'::jsonb);

  -- 5. Subscription (14-day trial)
  insert into subscriptions (tenant_id, plan_id, status, billing_cycle, starts_at, trial_ends_at)
  values (v_tenant_id, v_plan_id, 'trial', 'monthly', now(), now() + interval '14 days')
  returning id into v_subscription_id;

  -- 6. Theme: insert theme row first (current_version_id nullable), then the
  -- initial published version, then close the circular reference.
  insert into themes (store_id, preset_id, name, status)
  values (v_store_id, v_preset_id, p_store_name || ' Theme', 'published')
  returning id into v_theme_id;

  insert into theme_versions (theme_id, version_number, config_json, published_at, created_by)
  select v_theme_id, 1, tp.default_config_json, now(), v_user_id
  from theme_presets tp where tp.id = v_preset_id
  returning id into v_theme_version_id;

  update themes set current_version_id = v_theme_version_id, updated_at = now()
  where id = v_theme_id;

  insert into theme_drafts (theme_id, config_json, updated_by)
  select v_theme_id, tp.default_config_json, v_user_id
  from theme_presets tp where tp.id = v_preset_id;

  -- 7. Domain (we own DNS for the platform subdomain, so mark verified).
  insert into domains (store_id, domain, type, verification_status, ssl_status, is_primary, verified_at)
  values (v_store_id, v_domain, 'subdomain', 'verified', 'active', true, now());

  -- 8. Default menu (store defaults foundation).
  insert into menus (store_id, name, location)
  values (v_store_id, 'Main Menu', 'main')
  returning id into v_menu_id;

  insert into menu_items (menu_id, label, type, url, sort_order)
  values (v_menu_id, 'Home', 'link', '/', 0);

  v_result := jsonb_build_object(
    'tenant_id', v_tenant_id,
    'store_id', v_store_id,
    'domain', v_domain,
    'role', 'owner',
    'onboarding_status', 'completed',
    'theme_id', v_theme_id,
    'subscription_id', v_subscription_id
  );

  insert into idempotency_keys (scope, key, request_hash, response_json, expires_at)
  values ('merchant_onboarding', p_idempotency_key, v_request_hash, v_result, now() + interval '24 hours')
  on conflict (scope, key) do nothing;

  return v_result;
end;
$$;

grant execute on function provision_merchant_onboarding(text, text, text, text, text, text, text) to authenticated;
