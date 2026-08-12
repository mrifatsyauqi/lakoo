# LAKOO — MERCHANT ONBOARDING & TENANT PROVISIONING

**Version:** 1.0
**Status:** Core SaaS Workflow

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

## No Hardcoded IDs

Never hardcode `tenant_id`, `store_id`, `merchant_id`, `owner_user_id`, `plan_id`, or `theme_id`. Do not create merchant-specific code branches.

## Services
```text
MerchantOnboardingService
├── TenantService
├── MembershipService
├── StoreService
├── SubscriptionService
├── ThemeService
└── StoreDefaultsService
```

## APIs
Self-service: `POST /api/v1/onboarding/merchant`

Super Admin: `POST /api/v1/admin/merchants`

Both reuse the same provisioning service; only authorization policy differs.

## Idempotency & Recovery

Accept `Idempotency-Key`. Support `not_started`, `in_progress`, `completed`, and `failed`. Retries must not duplicate tenants, stores, subscriptions, or themes. Use database transactions for local records where practical and explicit retry/recovery for external providers.

## MVP

Business policy may initially enforce `1 Tenant = 1 Store`; the schema must remain capable of `1 Tenant = Multiple Stores`.

## Security

Self-service owner is derived from authenticated identity. Never trust client-provided tenant/store/owner/role IDs. Authorization remains `User → Membership → Tenant → Store → Resource`.

## Done

No hardcoded merchant IDs; self-service works; owner membership, store, defaults, plan, theme, idempotency, recovery, tenant isolation, and shared Super Admin provisioning are tested and documented.
