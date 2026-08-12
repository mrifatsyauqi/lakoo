# LAKOO — DATABASE SCHEMA BLUEPRINT

**Version:** 1.1  
**Status:** Database Architecture Baseline  
**Product:** Lakoo  
**Database:** PostgreSQL / Supabase initial implementation

---

## 1. PURPOSE

Dokumen ini mendefinisikan struktur database Lakoo berdasarkan PRD, Blueprint, dan Architecture.

Tujuan:

- Multi-tenant sejak awal.
- Tenant isolation.
- Relasi data jelas.
- Mudah di-index.
- Aman untuk RLS.
- Mendukung Commerce, CRM, Marketing, WhatsApp, Theme, Subscription.
- Tidak mengunci business logic pada Supabase.
- Mudah dimigrasikan ke PostgreSQL lain.

---

# 2. DATABASE PRINCIPLES

1. PostgreSQL sebagai source of truth untuk transactional data.
2. Setiap data tenant memiliki ownership yang jelas.
3. Jangan menyimpan business logic penting hanya di client.
4. Gunakan UUID untuk primary key.
5. Gunakan `created_at` dan `updated_at` pada entity utama.
6. Gunakan foreign key untuk menjaga referential integrity.
7. Gunakan index berdasarkan pola query nyata.
8. Gunakan soft delete hanya bila diperlukan.
9. Data sensitif tidak boleh diakses tenant lain.
10. RLS menjadi defense-in-depth bila menggunakan Supabase.
11. File binary tidak disimpan di PostgreSQL; gunakan object storage.
12. Webhook/event processing harus mendukung idempotency.

---

# 3. HIGH-LEVEL RELATIONSHIP

```text
users
  │
  ├── memberships ── tenants ── stores
  │                         │
  │                         ├── products
  │                         ├── categories
  │                         ├── inventory
  │                         ├── customers
  │                         ├── orders
  │                         ├── coupons
  │                         ├── campaigns
  │                         ├── themes
  │                         ├── domains
  │                         └── subscriptions
  │
  └── audit_logs

orders
 ├── order_items
 ├── payments
 ├── shipments
 └── invoices

customers
 ├── customer_segments
 ├── customer_notes
 └── customer_events

themes
 └── theme_versions

subscriptions
 └── plans
```

---

# 4. ID STANDARD

Use UUID:

```sql
id uuid primary key
```

Recommended:

```text
gen_random_uuid()
```

External provider IDs must be stored separately:

```text
provider_customer_id
provider_payment_id
provider_message_id
provider_event_id
```

Do not use external provider IDs as internal primary keys.

---

# 5. COMMON COLUMNS

Entity tables should generally use:

```text
id
created_at
updated_at
```

Where applicable:

```text
deleted_at
created_by
updated_by
```

Timestamps should use:

```text
timestamptz
```

---

# 6. USERS

Authentication identity.

```text
users
├── id
├── email
├── phone
├── full_name
├── avatar_url
├── status
├── created_at
└── updated_at
```

Important:

- Authentication provider identity should remain compatible with Supabase Auth.
- Do not store passwords in the application database if managed authentication is used.
- Phone/email uniqueness must follow the authentication strategy.

---

# 7. TENANTS

Tenant represents the SaaS customer/business boundary.

```text
tenants
├── id
├── name
├── slug
├── status
├── created_at
└── updated_at
```

Possible status:

```text
active
suspended
pending
```

Tenant is the primary isolation boundary.

---

# 8. STORES

A tenant may own one or more stores if the product strategy later supports it.

```text
stores
├── id
├── tenant_id
├── name
├── slug
├── description
├── logo_url
├── favicon_url
├── whatsapp_number
├── email
├── phone
├── address
├── currency
├── timezone
├── status
├── created_at
└── updated_at
```

Constraints:

```text
stores.tenant_id → tenants.id
```

Recommended index:

```text
(tenant_id)
(tenant_id, slug)
```

---

# 9. MEMBERSHIPS

Controls user access to tenants.

```text
memberships
├── id
├── tenant_id
├── user_id
├── role
├── status
├── created_at
└── updated_at
```

Roles initially:

```text
owner
admin
staff
```

Constraints:

```text
tenant_id → tenants.id
user_id → users.id
```

Recommended unique:

```text
unique(tenant_id, user_id)
```

---

# 10. STORE SETTINGS

Separate frequently accessed configuration from store identity.

```text
store_settings
├── id
├── store_id
├── settings_json
├── created_at
└── updated_at
```

Use JSON only for flexible configuration, not core relational business data.

---

# 11. PRODUCTS

```text
products
├── id
├── store_id
├── category_id
├── name
├── slug
├── description
├── sku
├── price
├── compare_at_price
├── cost_price
├── weight
├── status
├── seo_title
├── seo_description
├── created_at
└── updated_at
```

Status:

```text
draft
active
archived
```

Recommended indexes:

```text
(store_id)
(store_id, status)
(store_id, slug)
(store_id, sku)
```

---

# 12. PRODUCT IMAGES

```text
product_images
├── id
├── product_id
├── url
├── alt_text
├── sort_order
├── is_primary
├── created_at
└── updated_at
```

Binary files remain in R2/object storage.

---

# 13. PRODUCT VARIANTS

```text
product_variants
├── id
├── product_id
├── sku
├── name
├── price
├── compare_at_price
├── weight
├── attributes_json
├── status
├── created_at
└── updated_at
```

Examples:

```text
Size: M
Color: Black
```

Do not create unlimited columns for variant attributes.

---

# 14. CATEGORIES

```text
categories
├── id
├── store_id
├── parent_id
├── name
├── slug
├── description
├── image_url
├── sort_order
├── status
├── created_at
└── updated_at
```

Self-reference:

```text
parent_id → categories.id
```

---

# 15. INVENTORY

Inventory should represent stock state separately from product identity.

```text
inventory
├── id
├── store_id
├── product_id
├── variant_id
├── on_hand
├── reserved
├── low_stock_threshold
├── created_at
└── updated_at
```

Formula:

```text
available = on_hand - reserved
```

`available` may be calculated rather than persisted unless performance requires otherwise.

---

# 16. INVENTORY MOVEMENTS

For auditability:

```text
inventory_movements
├── id
├── store_id
├── product_id
├── variant_id
├── type
├── quantity
├── reference_type
├── reference_id
├── note
├── created_by
└── created_at
```

Types:

```text
purchase
sale
reservation
release
adjustment
return
```

Inventory changes should create a movement record.

---

# 17. CUSTOMERS

Customer belongs to a store.

```text
customers
├── id
├── store_id
├── user_id
├── name
├── email
├── whatsapp_number
├── phone
├── status
├── total_orders
├── total_spent
├── last_order_at
├── created_at
└── updated_at
```

`user_id` is nullable because guest customers may exist.

---

# 18. CUSTOMER ADDRESSES

```text
customer_addresses
├── id
├── customer_id
├── label
├── recipient_name
├── phone
├── address_line
├── city
├── province
├── postal_code
├── country
├── latitude
├── longitude
├── is_default
├── created_at
└── updated_at
```

Order should store a snapshot of the selected address.

---

# 19. CUSTOMER SEGMENTS

```text
customer_segments
├── id
├── store_id
├── name
├── description
├── criteria_json
├── status
├── created_at
└── updated_at
```

Customer membership:

```text
customer_segment_members
├── segment_id
├── customer_id
├── created_at
```

Unique:

```text
unique(segment_id, customer_id)
```

---

# 20. CUSTOMER NOTES

```text
customer_notes
├── id
├── store_id
├── customer_id
├── content
├── created_by
├── updated_by
├── created_at
└── updated_at
```

Notes are private merchant data.

---

# 21. CUSTOMER EVENTS

```text
customer_events
├── id
├── store_id
├── customer_id
├── event_type
├── reference_type
├── reference_id
├── payload_json
└── created_at
```

Examples:

```text
customer_created
order_created
payment_received
coupon_used
campaign_sent
order_delivered
```

---

# 22. CARTS

```text
carts
├── id
├── store_id
├── customer_id
├── session_id
├── status
├── created_at
└── updated_at
```

Cart may be associated with:

- authenticated customer
- guest session

---

# 23. CART ITEMS

```text
cart_items
├── id
├── cart_id
├── product_id
├── variant_id
├── quantity
├── unit_price
├── created_at
└── updated_at
```

Prices should be revalidated during checkout.

---

# 24. ORDERS

```text
orders
├── id
├── store_id
├── customer_id
├── order_number
├── status
├── payment_status
├── fulfillment_status
├── currency
├── subtotal
├── discount_total
├── shipping_total
├── tax_total
├── grand_total
├── customer_snapshot_json
├── shipping_address_snapshot_json
├── notes
├── created_at
└── updated_at
```

Recommended status:

```text
pending
confirmed
processing
packed
shipped
delivered
cancelled
refunded
```

Unique:

```text
(store_id, order_number)
```

---

# 25. ORDER ITEMS

```text
order_items
├── id
├── order_id
├── product_id
├── variant_id
├── product_name_snapshot
├── sku_snapshot
├── variant_snapshot_json
├── unit_price
├── quantity
├── discount
├── subtotal
└── created_at
```

Snapshots are important because products can change after an order.

---

# 26. ORDER EVENTS

```text
order_events
├── id
├── order_id
├── event_type
├── previous_status
├── new_status
├── actor_type
├── actor_id
├── metadata_json
└── created_at
```

This supports order timeline and auditability.

---

# 27. PAYMENTS

```text
payments
├── id
├── store_id
├── order_id
├── provider
├── provider_payment_id
├── method
├── status
├── amount
├── currency
├── paid_at
├── expires_at
├── metadata_json
├── created_at
└── updated_at
```

Status:

```text
pending
paid
failed
expired
refunded
```

Provider IDs must be indexed.

---

# 28. PAYMENT EVENTS / WEBHOOKS

```text
payment_events
├── id
├── provider
├── provider_event_id
├── event_type
├── payload_json
├── signature_verified
├── processed_at
├── status
├── error_message
└── created_at
```

Unique:

```text
(provider, provider_event_id)
```

Used for idempotency.

---

# 29. SHIPMENTS

```text
shipments
├── id
├── store_id
├── order_id
├── provider
├── courier
├── service
├── tracking_number
├── status
├── shipping_cost
├── estimated_delivery
├── shipped_at
├── delivered_at
├── metadata_json
├── created_at
└── updated_at
```

---

# 30. INVOICES

```text
invoices
├── id
├── store_id
├── order_id
├── invoice_number
├── status
├── subtotal
├── discount_total
├── shipping_total
├── grand_total
├── issued_at
├── pdf_url
├── created_at
└── updated_at
```

Unique:

```text
(store_id, invoice_number)
```

---

# 31. COUPONS

```text
coupons
├── id
├── store_id
├── code
├── type
├── value
├── minimum_purchase
├── maximum_discount
├── usage_limit
├── usage_count
├── customer_limit
├── starts_at
├── expires_at
├── status
├── created_at
└── updated_at
```

Types:

```text
percentage
fixed
free_shipping
```

---

# 32. COUPON USAGE

```text
coupon_usages
├── id
├── coupon_id
├── customer_id
├── order_id
├── discount_amount
└── created_at
```

Prevent duplicate usage according to coupon policy.

---

# 33. PROMOTIONS

```text
promotions
├── id
├── store_id
├── name
├── type
├── configuration_json
├── starts_at
├── ends_at
├── status
├── created_at
└── updated_at
```

Types:

```text
flash_sale
product_discount
buy_x_get_y
free_shipping
```

---

# 34. CAMPAIGNS

```text
campaigns
├── id
├── store_id
├── name
├── channel
├── segment_id
├── message_template
├── status
├── scheduled_at
├── started_at
├── completed_at
├── created_at
└── updated_at
```

Channels:

```text
whatsapp
email
```

---

# 35. CAMPAIGN DELIVERIES

```text
campaign_deliveries
├── id
├── campaign_id
├── customer_id
├── channel
├── provider_message_id
├── status
├── sent_at
├── delivered_at
├── read_at
├── failed_at
├── error_message
└── created_at
```

---

# 36. WHATSAPP CONNECTIONS

```text
whatsapp_connections
├── id
├── store_id
├── provider
├── phone_number
├── display_name
├── status
├── provider_account_id
├── provider_phone_id
├── metadata_json
├── connected_at
├── created_at
└── updated_at
```

Never store provider secrets directly in normal application tables.

---

# 37. WHATSAPP TEMPLATES

```text
whatsapp_templates
├── id
├── store_id
├── provider
├── external_template_id
├── name
├── category
├── language
├── status
├── content_json
├── created_at
└── updated_at
```

Categories:

```text
transactional
marketing
```

---

# 38. WHATSAPP MESSAGES

```text
whatsapp_messages
├── id
├── store_id
├── customer_id
├── connection_id
├── template_id
├── order_id
├── campaign_id
├── direction
├── message_type
├── provider_message_id
├── status
├── payload_json
├── sent_at
├── delivered_at
├── read_at
├── failed_at
├── error_message
├── created_at
└── updated_at
```

Status:

```text
queued
sent
delivered
read
failed
```

---

# 39. NOTIFICATIONS

```text
notifications
├── id
├── store_id
├── user_id
├── customer_id
├── type
├── channel
├── title
├── body
├── payload_json
├── status
├── read_at
├── sent_at
├── created_at
└── updated_at
```

Channels:

```text
in_app
whatsapp
email
```

---

# 40. THEMES

```text
themes
├── id
├── store_id
├── name
├── preset
├── status
├── current_version_id
├── created_at
└── updated_at
```

Status:

```text
draft
published
archived
```

---

# 41. THEME VERSIONS

```text
theme_versions
├── id
├── theme_id
├── version_number
├── config_json
├── status
├── published_at
├── created_by
├── created_at
└── updated_at
```

A published version must remain immutable.

---

# 42. PAGES

```text
pages
├── id
├── store_id
├── title
├── slug
├── content_json
├── status
├── seo_title
├── seo_description
├── published_at
├── created_at
└── updated_at
```

---

# 43. MENUS

```text
menus
├── id
├── store_id
├── name
├── location
├── created_at
└── updated_at
```

Menu items:

```text
menu_items
├── id
├── menu_id
├── parent_id
├── label
├── type
├── reference_id
├── url
├── sort_order
├── created_at
└── updated_at
```

---

# 44. DOMAINS

```text
domains
├── id
├── store_id
├── domain
├── type
├── verification_status
├── ssl_status
├── is_primary
├── verified_at
├── created_at
└── updated_at
```

Types:

```text
lakoo_subdomain
custom_domain
```

---

# 45. PLANS

```text
plans
├── id
├── name
├── slug
├── description
├── price_monthly
├── price_yearly
├── currency
├── features_json
├── limits_json
├── status
├── created_at
└── updated_at
```

Plans are platform-level data, not tenant data.

---

# 46. SUBSCRIPTIONS

```text
subscriptions
├── id
├── tenant_id
├── plan_id
├── status
├── billing_cycle
├── provider
├── provider_subscription_id
├── starts_at
├── renews_at
├── trial_ends_at
├── cancelled_at
├── created_at
└── updated_at
```

Status:

```text
trial
active
past_due
grace_period
cancelled
suspended
expired
```

---

# 47. SUBSCRIPTION USAGE

```text
subscription_usage
├── id
├── tenant_id
├── metric
├── period_start
├── period_end
├── value
├── created_at
└── updated_at
```

Metrics examples:

```text
products
storage
staff
whatsapp_messages
domains
campaigns
```

---

# 48. AUDIT LOGS

```text
audit_logs
├── id
├── tenant_id
├── store_id
├── actor_user_id
├── action
├── entity_type
├── entity_id
├── metadata_json
├── ip_address
├── user_agent
└── created_at
```

Super Admin actions may have nullable tenant/store IDs.

---

# 49. DOMAIN EVENTS

For durable asynchronous processing:

```text
domain_events
├── id
├── tenant_id
├── store_id
├── event_type
├── aggregate_type
├── aggregate_id
├── payload_json
├── status
├── attempts
├── processed_at
├── error_message
└── created_at
```

Status:

```text
pending
processing
processed
failed
```

---

# 50. IDEMPOTENCY KEYS

For critical operations:

```text
idempotency_keys
├── id
├── scope
├── key
├── request_hash
├── response_json
├── expires_at
└── created_at
```

Unique:

```text
(scope, key)
```

Use for operations such as:

- Payment
- Order creation
- Webhooks
- Invoice generation

---

# 51. RLS STRATEGY

If Supabase is used, RLS must be enabled for tenant-owned tables.

Concept:

```text
authenticated user
        ↓
membership
        ↓
tenant
        ↓
store
        ↓
owned records
```

A user must not gain access merely by changing:

```text
tenant_id
store_id
record_id
```

in a client request.

---

# 52. TENANT OWNERSHIP

Tenant-owned tables generally require:

```text
tenant_id
```

Store-owned tables require:

```text
store_id
```

Where both are needed:

```text
tenant_id
store_id
```

The database must validate that the store belongs to the tenant.

---

# 53. DATA SNAPSHOTS

Transactional records must preserve historical information.

Use snapshots for:

- Product name in order.
- SKU in order.
- Variant in order.
- Customer address.
- Customer contact.
- Price.
- Discount.

Do not depend entirely on mutable master records to render historical orders.

---

# 54. MONEY STORAGE

Use `numeric`, not floating point.

Example:

```sql
numeric(18,2)
```

All monetary records should include currency where necessary.

Initial currency:

```text
IDR
```

---

# 55. SOFT DELETE

Use `deleted_at` selectively.

Recommended for:

- Products
- Categories
- Customers
- Pages
- Themes

Avoid soft delete on transactional records such as completed payments/orders unless there is a strong business requirement.

---

# 56. INDEXING STRATEGY

Every tenant/store query should be considered for composite indexes.

Examples:

```text
products(store_id, status)
products(store_id, slug)
orders(store_id, created_at)
orders(store_id, status)
customers(store_id, created_at)
notifications(user_id, read_at)
whatsapp_messages(store_id, status)
```

Do not create indexes blindly. Validate with query patterns and database explain plans.

---

# 57. CONSTRAINTS

Use database constraints for:

- Foreign keys.
- Unique values.
- Non-null required fields.
- Valid ranges where practical.
- Status consistency where appropriate.

Database constraints are a defense layer, not a replacement for domain validation.

---

# 58. MIGRATIONS

All schema changes must be migration-based.

Never manually change production schema without a migration.

Migration rules:

1. Small and reversible where possible.
2. Backward-compatible during rolling changes.
3. Data migration separated from schema migration when complex.
4. Destructive changes require explicit approval.
5. Update `DATABASE_SCHEMA.md` after schema changes.

---

# 59. SEED DATA

Development seed data should include:

- Demo tenant.
- Demo store.
- Demo merchant.
- Demo categories.
- Demo products.
- Demo customers.
- Demo orders.
- Demo campaigns.
- Demo theme.
- Demo subscription.

Never use real customer data.

---

# 60. BACKUP & RECOVERY

Database must have:

- Automated backups.
- Point-in-time recovery where available.
- Tested restore procedure.
- Migration history.
- Recovery documentation.

Backup strategy must be verified before production launch.

---

# 61. DATABASE SECURITY RULES

Never store:

- Passwords in plaintext.
- OTP values in plaintext unless strictly required and short-lived.
- Payment provider secrets.
- WhatsApp provider secrets.
- Storage access keys.

Secrets belong in secure server-side configuration/secret management.

---

# 62. FUTURE MIGRATION

Initial:

```text
Supabase PostgreSQL
```

Target-compatible:

```text
Managed PostgreSQL
Self-hosted PostgreSQL
Other PostgreSQL providers
```

The schema should remain PostgreSQL-standard wherever practical.

Do not introduce provider-specific database features unless they provide clear value and a migration strategy exists.

---

# 63. DATABASE DEFINITION OF DONE

A schema change is complete when:

- Relationships are defined.
- Foreign keys are defined.
- Required indexes are defined.
- Tenant ownership is defined.
- RLS strategy is defined.
- Migration exists.
- Seed/test data is updated if needed.
- API contracts are updated if needed.
- Tests cover critical constraints.
- Documentation is updated.

---

# 64. NEXT DOCUMENT

After this document is approved, create:

```text
API_SPEC_LAKOO.md
```

API specification should define:

- Authentication
- Tenant context
- REST/RPC/service endpoints
- Request/response contracts
- Pagination
- Filtering
- Sorting
- Validation
- Error codes
- Idempotency
- Webhooks
- Provider callbacks
- Authorization
- Rate limits

---

# 65. FINAL DATABASE VISION

Lakoo database architecture must remain:

```text
Multi-tenant
+
Secure
+
Relational
+
Auditable
+
Indexable
+
Migration-friendly
+
Provider-agnostic
```

Primary principle:

> **Protect tenant data, preserve transaction history, and keep the schema understandable.**

# REVISION — DYNAMIC TENANT PROVISIONING

Merchant creation is database-driven. Provisioning creates/configures `tenants`, `memberships` (owner), `stores`, `store_settings`, `subscriptions`, `themes`, `theme_versions`, and default menu/homepage configuration. Plans come from `plans`; theme presets come from platform configuration. Never hardcode UUIDs.

Recommended constraints:
```text
unique(tenant_id, user_id) on memberships
unique(tenant_id, slug) on stores
```

MVP may enforce one store per tenant through application policy. Use a transaction for local provisioning where practical; external provider actions require retry/recovery.
