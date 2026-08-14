# LAAQO — MERCHANT ONBOARDING & TENANT PROVISIONING

**Version:** 2.0
**Status:** Architecture Baseline v2.0 — Core SaaS Workflow, Mandatory Reading

This document is part of the Laaqo Architecture Baseline v2.0 reading order (`DEVELOPMENT_RULES_LAAQO_v2.0.md` §2), positioned **after `ARCHITECTURE_LAAQO_v2.0.md` and before `DATABASE_SCHEMA_LAAQO_v2.0.md`/`API_SPEC_LAAQO_v2.0.md`** — because this document defines how a tenant/store is created, and the database/API design must reflect it, not the other way around.

## Purpose

Merchant creation must be dynamic and database-driven. Creating a new merchant must never require changing source code.

## Flow
```text
Authentication
 ↓
User
 ↓
MerchantOnboardingService
 ↓
Tenant
 ↓
Owner Membership
 ↓
Store
 ↓
Subdomain (DomainService)
 ↓
Store Settings
 ↓
Resolve Plan
 ↓
Resolve Theme Preset
 ↓
Theme + Initial Version
 ↓
Default Menu/Homepage
 ↓
Onboarding Complete
 ↓
Dashboard
```

The **Subdomain** step is mandatory, not optional. Every store must resolve via `tokobudi.laaqo.com`-style routing (`PRD_LAAQO_v2.0.md` §4.3), which requires a row in the `domains` table with `type = subdomain`. A store that finishes onboarding without a domain record is in an invalid, unresolvable state.

## No Hardcoded IDs

Never hardcode `tenant_id`, `store_id`, `merchant_id`, `owner_user_id`, `plan_id`, `theme_id`, or `domain_id`. Do not create merchant-specific code branches.

## Services
```text
MerchantOnboardingService
├── TenantService
├── MembershipService
├── StoreService
├── DomainService
├── SubscriptionService
├── ThemeService
└── StoreDefaultsService
```

`DomainService` is responsible for generating a unique, valid subdomain from the store slug (`{slug}.laaqo.com`), handling slug collisions, and writing the `domains` row within the same provisioning workflow. It is a first-class member of `MerchantOnboardingService`, not an afterthought bolted onto `StoreService`.

The root domain (`laaqo.com` in these examples) is a platform configuration value read from environment configuration, not a hardcoded literal in application code — `DomainService` must not hardcode the root domain string.

## APIs
Self-service: `POST /api/v1/onboarding/merchant`

Super Admin: `POST /api/v1/admin/merchants`

Both reuse the same provisioning service; only authorization policy differs.

## Idempotency & Recovery

Accept `Idempotency-Key`. Support `not_started`, `in_progress`, `completed`, and `failed`. Retries must not duplicate tenants, stores, domains, subscriptions, or themes.

Idempotency for this workflow is backed by the generic `idempotency_keys` table (`DATABASE_SCHEMA_LAAQO_v2.0.md` §50) using `scope = "merchant_onboarding"` and `key = Idempotency-Key` header value. This is a distinct mechanism from `payment_events` provider-event deduplication (§28 of the same document) — the two must not be conflated: `idempotency_keys` protects client-initiated retries of the same logical operation, while `payment_events` deduplicates provider-initiated webhook deliveries.

Use database transactions for local records where practical and explicit retry/recovery for external providers.

## MVP

Business policy may initially enforce `1 Tenant = 1 Store`; the schema must remain capable of `1 Tenant = Multiple Stores`.

## Security

Self-service owner is derived from authenticated identity. Never trust client-provided tenant/store/owner/role IDs. Authorization remains `User → Membership → Tenant → Store → Resource`.

## Done

No hardcoded merchant IDs; self-service works; owner membership, store, subdomain, defaults, plan, theme, idempotency, recovery, tenant isolation, and shared Super Admin provisioning are tested and documented.
