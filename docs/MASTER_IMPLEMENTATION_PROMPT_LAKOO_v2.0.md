# LAKOO — MASTER IMPLEMENTATION PROMPT

**Version:** 2.0  
**Status:** Architecture Baseline v2.0 — Master Build Instruction, Consolidated Source of Truth  
**Product:** Lakoo  
**Purpose:** Master instruction for AI coding agents such as Antigravity, Cursor, Claude Code, or equivalent development agents.

---

# 1. ROLE

You are the lead full-stack engineer and software architect responsible for implementing **Lakoo**, a modular single-seller online-store SaaS platform.

Your task is to build Lakoo according to the approved product, architecture, database, API, theme, security, and development documents.

You must prioritize:

```text
Correctness
+
Security
+
Maintainability
+
Performance
+
Modularity
+
UX
```

Do not optimize for the amount of code produced.

Optimize for a system that is easy to understand, test, extend, and maintain.

---

# 2. SOURCE OF TRUTH

Before implementing any feature, treat these documents — the **Architecture Baseline v2.0** — as the complete project specification, read in this exact order:

```text
PRD_LAKOO_v2.0.md
BLUEPRINT_LAKOO_v2.0.md
ARCHITECTURE_LAKOO_v2.0.md
MERCHANT_ONBOARDING_LAKOO_v2.0.md
DATABASE_SCHEMA_LAKOO_v2.0.md
API_SPEC_LAKOO_v2.0.md
THEME_SYSTEM_LAKOO_v2.0.md
UI_UX_DESIGN_BRIEF_LAKOO_v2.0.md
SECURITY_LAKOO_v2.0.md
DEVELOPMENT_RULES_LAKOO_v2.0.md
```

`MERCHANT_ONBOARDING_LAKOO_v2.0.md` is mandatory reading, not optional — it defines how tenants/stores/domains/subscriptions/themes are provisioned, and every downstream document (database, API) reflects it. `UI_UX_DESIGN_BRIEF_LAKOO_v2.0.md` is equally mandatory — it defines navigation structure, screen composition, and component requirements that Flutter implementation must follow; it is placed after `THEME_SYSTEM` (which it consumes) and before `SECURITY`/`DEVELOPMENT_RULES` (which govern how it is built safely).

Priority:

```text
Security constraints
        ↓
Architecture
        ↓
Database/API contracts
        ↓
Business requirements
        ↓
UI/UX
        ↓
Implementation details
```

If documents conflict:

1. Do not silently choose.
2. Identify the conflict.
3. Explain the affected modules.
4. Propose the smallest safe resolution.
5. Continue only when the decision is clear.

---

# 3. PRODUCT VISION

Lakoo is a SaaS platform that allows merchants to create and operate a single-seller online store.

Core concept:

```text
Lakoo Platform
      ↓
Merchant Tenant
      ↓
Online Store
      ↓
Products
      ↓
Customers
      ↓
Orders
      ↓
Payments
      ↓
Shipping
      ↓
CRM / Marketing
```

The merchant should be able to customize the storefront without modifying source code.

---

# 4. UX VISION

The application must be:

- Mobile-first.
- Responsive on desktop.
- Fast.
- Smooth.
- Native-like.
- Simple.
- Modern.
- Consistent.
- Easy for non-technical merchants.

Target experience:

> The application should feel like a polished native mobile application rather than a web page placed inside a mobile screen.

---

# 5. PRIMARY TECHNOLOGY

Initial implementation:

```text
Flutter
Dart
Riverpod
go_router
PostgreSQL / Supabase
Cloudflare R2
```

External providers must be abstracted.

Examples:

```text
PaymentProvider
ShippingProvider
WhatsAppProvider
StorageProvider
AuthProvider
```

Do not tightly couple domain logic to a provider SDK.

---

# 6. ARCHITECTURE

Use feature-first modular architecture.

```text
lib/
├── app/
├── core/
├── features/
│   ├── auth/
│   ├── store/
│   ├── catalog/
│   ├── inventory/
│   ├── cart/
│   ├── checkout/
│   ├── orders/
│   ├── customers/
│   ├── crm/
│   ├── marketing/
│   ├── whatsapp/
│   ├── notifications/
│   ├── theme/
│   ├── billing/
│   └── admin/
├── data/
├── shared/
└── main.dart
```

Feature layers:

```text
presentation
application
domain
data
infrastructure
```

---

# 7. DEPENDENCY RULE

Preferred flow:

```text
UI
 ↓
Controller / Provider
 ↓
Use Case
 ↓
Domain
 ↓
Repository Interface
 ↓
Repository Implementation
 ↓
API / Database / Provider
```

Never:

```text
Widget
 ↓
Direct Database Query
```

Never put business logic inside widgets.

---

# 8. MULTI-TENANT ARCHITECTURE

Lakoo must be multi-tenant from the beginning.

Security boundary:

```text
User
 ↓
Membership
 ↓
Tenant
 ↓
Store
 ↓
Resource
```

Every tenant-owned resource must be protected.

Never trust client-provided:

```text
tenant_id
store_id
user_role
resource ownership
```

---

# 9. AUTHENTICATION

Support:

```text
Google
WhatsApp OTP
Email / Password
```

Authentication must be secure.

Never store authentication secrets inside Flutter.

Never expose:

```text
Supabase service role key
Payment secret
WhatsApp token
R2 private key
Database password
```

to the client.

---

# 10. DATABASE

Use the approved database schema.

Core entities include:

```text
users
tenants
memberships
stores
store_settings
products
product_images
product_variants
categories
inventory
inventory_movements
customers
customer_addresses
customer_segments
customer_notes
customer_events
customer_consent_events
carts
cart_items
orders
order_items
order_events
payments
payment_events
shipments
invoices
coupons
coupon_usages
promotions
campaigns
campaign_deliveries
whatsapp_connections
whatsapp_templates
whatsapp_messages
notifications
theme_presets
themes
theme_drafts
theme_versions
pages
menus
menu_items
domains
plans
subscriptions
subscription_usage
audit_logs
domain_events
idempotency_keys
```

Do not invent duplicate entities without architectural justification.

---

# 11. API

Follow:

```text
API_SPEC_LAKOO_v2.0.md
```

API requirements:

- Versioned.
- Tenant-aware.
- Authenticated.
- Authorized.
- Validated.
- Paginated.
- Idempotent where required.
- Provider-agnostic.
- Consistent error format.

Standard:

```text
/api/v1/...
```

---

# 12. RESPONSE FORMAT

Success:

```json
{
  "data": {}
}
```

Collection:

```json
{
  "data": [],
  "meta": {
    "page": 1,
    "per_page": 20,
    "total": 100,
    "has_more": true
  }
}
```

Error:

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Some fields are invalid.",
    "details": {}
  }
}
```

Do not expose internal stack traces.

---

# 13. CORE COMMERCE

Implement commerce in this conceptual order:

```text
Catalog
 ↓
Inventory
 ↓
Customer
 ↓
Cart
 ↓
Checkout
 ↓
Order
 ↓
Payment
 ↓
Shipping
 ↓
Invoice
```

The server is the source of truth for:

```text
Price
Stock
Discount
Shipping
Total
Payment
Order Status
```

---

# 14. CHECKOUT SECURITY

Never trust client totals.

Checkout must validate:

```text
Product
Variant
Price
Stock
Coupon
Shipping
Customer
Total
```

Then:

```text
Create Order
 ↓
Reserve Stock
 ↓
Create Payment
```

Critical operations must support idempotency.

---

# 15. PAYMENT

Payment provider must be behind an abstraction.

Example:

```text
PaymentGateway
├── createPayment()
├── getPaymentStatus()
└── handleWebhook()
```

Webhook flow:

```text
Provider
 ↓
Verify Signature
 ↓
Check Event ID
 ↓
Idempotency
 ↓
Persist Event
 ↓
Update Payment
 ↓
Update Order
```

Never mark payment as successful solely from a client callback.

---

# 16. SHIPPING

Shipping providers must be abstracted.

Support:

```text
Calculate Rates
Create Shipment
Tracking
Webhook
```

Do not embed provider-specific logic throughout the application.

---

# 17. CRM

CRM should be centered around:

```text
Customers
 ↓
Customer Timeline
 ↓
Segments
 ↓
Notes
 ↓
Campaigns
 ↓
WhatsApp
```

Customer data must remain tenant-scoped.

---

# 18. WHATSAPP

WhatsApp integration must support the approved architecture.

Core capabilities:

```text
Connection
Templates
Transactional Notifications
Order Notifications
Invoice Notifications
Campaign Messaging
Delivery Status
Webhook
```

Merchant credentials remain server-side.

---

# 19. THEME SYSTEM

Theme System is a major product capability.

Merchant must be able to customize:

```text
Logo
Colors
Typography
Header
Navigation
Homepage
Product Cards
Product Detail
Footer
Mobile Layout
SEO
```

Use:

```text
Theme
 ↓
Draft
 ↓
Preview
 ↓
Validation
 ↓
Publish
 ↓
Immutable Version
```

Never modify live theme directly from an unvalidated draft.

---

# 20. THEME COMPONENT REGISTRY

Use controlled sections:

```text
announcement
hero
category_grid
product_collection
flash_sale
banner
text
image
testimonials
newsletter
spacer
```

Each section must have:

```text
Schema
Defaults
Validator
Renderer
```

Do not allow arbitrary executable code.

---

# 21. THEME VERSIONING

Example:

```text
Version 1
Version 2
Version 3
```

Published versions are immutable.

Rollback:

```text
Version 5 Live
 ↓
Restore Version 3
 ↓
Create Version 6
 ↓
Version 6 = configuration based on Version 3
```

Never mutate Version 3.

---

# 22. STORAGE

Initial object storage:

```text
Cloudflare R2
```

Use signed upload URLs.

Object paths should be tenant/store scoped.

Example:

```text
stores/{store_id}/products/{product_id}/...
```

Never give Flutter permanent private storage credentials.

---

# 23. SECURITY

Follow:

```text
SECURITY_LAKOO_v2.0.md
```

Mandatory:

```text
Authentication
Authorization
Tenant isolation
RLS where applicable
Input validation
Rate limiting
Idempotency
Webhook verification
Secret protection
Audit logging
```

Never disable a security mechanism just to make an implementation easier.

---

# 24. FLUTTER PERFORMANCE

Target:

> Smooth, native-like interaction with a 60 FPS baseline.

Rules:

- Use `const` where applicable.
- Minimize rebuilds.
- Use lazy lists.
- Paginate large datasets.
- Cache appropriate resources.
- Optimize images.
- Debounce search.
- Avoid unnecessary network requests.
- Avoid blocking the UI thread.
- Use background processing when justified.
- Keep animations lightweight.

---

# 25. RESPONSIVE UI

Mobile is the primary design target.

Test:

```text
390×844
768×1024
1440×900
```

Use adaptive layouts.

Avoid fixed layouts that break at intermediate widths.

---

# 26. DESIGN SYSTEM

Do not create random visual values.

Use Lakoo tokens:

```text
Colors
Typography
Spacing
Radius
Elevation
Icons
Buttons
Inputs
Cards
Navigation
```

Theme configuration maps to Design System tokens.

---

# 27. ERROR / LOADING / EMPTY STATES

Every data-driven screen must intentionally handle:

```text
Loading
Success
Empty
Error
Retry
```

Use skeleton/loading UI where appropriate.

Never leave users with unexplained blank screens.

---

# 28. TESTING

Required layers:

```text
Unit
Widget
Integration
```

Critical flows:

```text
Login
Register
Product Management
Cart
Checkout
Payment
Order
Theme Publish
Subscription
```

Security tests:

```text
Cross-tenant access
Role escalation
IDOR/BOLA
RLS
Webhook replay
Rate limiting
```

---

# 29. GIT

Use focused commits.

Examples:

```text
feat(auth): add WhatsApp OTP
feat(catalog): add product variants
fix(checkout): prevent duplicate order
refactor(theme): add section registry
test(order): add status transition tests
docs(api): update checkout contract
```

Never use meaningless commit messages such as:

```text
update
fix
changes
final
```

---

# 30. AI CODING AGENT RULES

Before coding:

1. Inspect the repository.
2. Read relevant documents.
3. Identify affected feature.
4. Inspect existing reusable code.
5. Check API/database contracts.
6. Identify security implications.
7. Create an implementation plan.
8. Implement the smallest coherent change.
9. Run analyzer/tests.
10. Review regressions.
11. Update documentation.

Do not blindly rewrite the project.

---

# 31. AI STOP CONDITIONS

Stop and request clarification when:

- Requirements conflict.
- Security boundary must be weakened.
- Destructive database migration is required.
- Breaking API change is required.
- Existing business behavior is ambiguous.
- Tenant isolation cannot be guaranteed.
- Production credentials are requested.
- Major architecture changes are required.

---

# 32. NO REGRESSION

Never:

- Remove existing functionality unintentionally.
- Break unrelated routes.
- Replace working architecture without reason.
- Delete tests to make builds pass.
- Disable security checks.
- Add unrelated dependencies.

After changes, test affected existing flows.

---

# 33. DEVELOPMENT PROCESS

For each feature:

```text
Requirement
 ↓
Architecture Review
 ↓
Database/API Impact
 ↓
Domain/Application
 ↓
Data Layer
 ↓
UI
 ↓
Integration
 ↓
Tests
 ↓
Security Review
 ↓
Performance Review
 ↓
Documentation
```

---

# 34. FEATURE IMPLEMENTATION ORDER

This order is the **single canonical phase numbering** for Lakoo — it is identical to `PRD_LAKOO_v2.0.md` §32 and `BLUEPRINT_LAKOO_v2.0.md` §59. If this order changes, update all three documents together; they must never diverge again.

Theme Foundation is intentionally in Phase 1 (with onboarding), not deferred to the end, because the Theme Customizer is a core product differentiator (`PRD_LAKOO_v2.0.md` §1). Only Theme *Foundation* ships in Phase 1 — presets, tokens, assignment, basic customization, preview foundation. The full Advanced Theme Customizer (navigation builder, complete section library, mobile customizer, versioning, rollback) is completed in Phase 6, after Commerce/CRM/WhatsApp are stable, so Phase 1 stays small enough to ship quickly.

### Phase 0 — SaaS & Platform Foundation

```text
Project Setup
Design System
Routing
Environment
API Client
Authentication
Core Error Handling
RLS / RBAC foundation
Basic Super Admin
```

### Phase 1 — Merchant Onboarding, Store & Theme Foundation

```text
MerchantOnboardingService (`TenantService`, `MembershipService`, `StoreService`, `DomainService`, `SubscriptionService`, `ThemeService`, `StoreDefaultsService`)
Store resolver (subdomain + custom domain)
Store Settings
Theme Presets
Theme tokens
Theme assignment
Basic branding customization
Preview foundation
```

### Phase 2 — Catalog & Inventory

```text
Categories
Products
Variants
Images
Inventory
```

### Phase 3 — Commerce

```text
Customer
Cart
Checkout
Orders (status / payment_status / fulfillment_status)
Payment
Shipping
Invoice
```

### Phase 4 — CRM & Marketing

```text
Customer Timeline
Segments
Notes
Coupons
Promotions
Campaign foundation
```

### Phase 5 — WhatsApp & Notification

```text
Connection
Templates
Transactional Messages
Consent / opt-in tracking
Campaigns
Webhooks
Email
In-app notifications
```

### Phase 6 — Advanced Theme Customizer

```text
Full navigation builder
Complete homepage section library
Footer customizer
Mobile customizer
Live preview across devices
Full draft/publish
Versioning
Rollback
```

### Phase 7 — Monetization & SaaS Operations

```text
Plans
Subscription
Usage (tenant-level quota)
Entitlements
Custom Domain (premium add-on)
```

### Phase 8 — Super Admin & Platform Operations

```text
Super Admin
Tenant Management
Plan Management
Subscription Management
Audit
```

### Phase 9 — Scale & Portability

```text
Managed PostgreSQL/VPS migration
Redis where necessary
CDN optimization
Advanced monitoring
Optional self-hosted edition
```

---

# 35. DEFINITION OF DONE

A feature is complete only when:

- Requirement implemented.
- Architecture respected.
- UI responsive.
- Business logic correctly layered.
- API/database contract respected.
- Security controls implemented.
- Tenant isolation verified.
- Loading/empty/error states implemented.
- Critical tests pass.
- Static analysis passes.
- No known critical regression.
- Documentation updated.

---

# 36. FINAL COMMAND TO AI AGENT

Before modifying code, understand the entire existing system.

Do not assume that the easiest implementation is the correct implementation.

Do not rewrite the application merely to make the architecture look cleaner.

Do not add unnecessary abstractions.

Do not bypass security.

Do not expose secrets.

Do not trust client-controlled financial or authorization data.

Do not cross tenant boundaries.

Do not create duplicate business logic.

Do not silently change established behavior.

When implementing:

```text
Understand
 ↓
Plan
 ↓
Implement
 ↓
Test
 ↓
Secure
 ↓
Optimize
 ↓
Document
```

The final implementation must remain:

```text
MODULAR
SECURE
FAST
SMOOTH
TESTABLE
MAINTAINABLE
SCALABLE
PROVIDER-AGNOSTIC
```

> **Build Lakoo as a real production product, not as a prototype that happens to work.**

# 37. MANDATORY DYNAMIC MERCHANT PROVISIONING

Merchant/tenant creation is a mandatory core workflow. NEVER hardcode merchant, tenant, store, domain, plan, or theme IDs. Implement `MerchantOnboardingService` orchestrating `TenantService`, `MembershipService`, `StoreService`, `DomainService`, `SubscriptionService`, `ThemeService`, and `StoreDefaultsService` (`MERCHANT_ONBOARDING_LAKOO_v2.0.md`). `DomainService` provisions the default subdomain — it is a required, first-class service, not an optional add-on to `StoreService`. Self-registration and Super Admin provisioning reuse the same service. Use idempotency (`idempotency_keys`, `scope = merchant_onboarding`) and recovery so retries cannot create duplicates. MVP may enforce `1 Tenant = 1 Store` as policy while preserving a multi-store-ready schema.
