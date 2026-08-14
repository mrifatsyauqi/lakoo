# BLUEPRINT
## Laaqo — Fashion Store SaaS Platform

**Dokumen:** Product & Technical Blueprint  
**Versi:** 2.0  
**Basis:** PRD Laaqo v2.0  
**Tanggal:** 12 Agustus 2026  
**Status:** Architecture Baseline v2.0 — Consolidated, Consistent Source of Truth

---

# 1. Tujuan Dokumen

Blueprint ini menerjemahkan PRD Laaqo v2.0 menjadi struktur produk, arsitektur, domain, modul, data ownership, workflow, security boundary, dan aturan implementasi tingkat tinggi.

Blueprint **bukan** dokumen SQL final dan bukan daftar endpoint API final.

Urutan dokumen setelah Blueprint (identik dengan `DEVELOPMENT_RULES_LAAQO_v2.0.md` §2):

```text
PRD_LAAQO_v2.0.md
   ↓
BLUEPRINT_LAAQO_v2.0.md
   ↓
ARCHITECTURE_LAAQO_v2.0.md
   ↓
MERCHANT_ONBOARDING_LAAQO_v2.0.md
   ↓
DATABASE_SCHEMA_LAAQO_v2.0.md
   ↓
API_SPEC_LAAQO_v2.0.md
   ↓
THEME_SYSTEM_LAAQO_v2.0.md
   ↓
UI_UX_DESIGN_BRIEF_LAAQO_v2.0.md
   ↓
SECURITY_LAAQO_v2.0.md
   ↓
DEVELOPMENT_RULES_LAAQO_v2.0.md
   ↓
MASTER_IMPLEMENTATION_PROMPT_LAAQO_v2.0.md
   ↓
Implementation
```

---

# 2. Product Definition

Laaqo adalah:

> **Multi-tenant Single-Seller Store SaaS untuk UMKM fashion dengan Commerce Core + CRM ringan + WordPress-like Theme Customizer.**

Model tenant:

```text
Laaqo Platform
│
├── Tenant / Store A
│   └── Merchant A
│
├── Tenant / Store B
│   └── Merchant B
│
└── Tenant / Store C
    └── Merchant C
```

Prinsip:

> **1 Merchant = 1 Tenant = 1 Store**

Namun secara arsitektur:

> **Laaqo = Multi-Tenant SaaS**

Bukan:

> satu deployment/server/database untuk setiap merchant.

---

# 3. Product Pillars

Laaqo memiliki 5 domain produk utama.

```text
                 Laaqo
                   │
      ┌────────────┼────────────┐
      │            │            │
  COMMERCE       CRM         EXPERIENCE
      │            │            │
 Products      Customers    Theme System
 Cart          Segments     Branding
 Checkout      Campaigns    Homepage
 Orders        Timeline     Navigation
 Payment       Notes        Mobile UX
 Shipping
      │
      └────────────┬────────────┘
                   │
                PLATFORM
                   │
          SaaS / Tenant / Billing
          Security / Observability
```

### Pillar A — Commerce

- Storefront
- Products
- Categories
- Variants
- Inventory
- Cart
- Checkout
- Orders
- Payment
- Shipping

### Pillar B — CRM

- Customer profile
- Customer timeline
- Segmentation
- Notes
- Coupons
- Promotions
- Campaign foundation

### Pillar C — Theme Experience

- Theme presets
- Branding
- Colors
- Typography
- Header
- Navigation
- Homepage sections
- Footer
- Mobile customization
- Live preview
- Draft/publish
- Theme versioning

### Pillar D — Communication

- Email
- WhatsApp authentication
- WhatsApp transactional notification
- WhatsApp invoice
- In-app notification

### Pillar E — SaaS Platform

- Tenant
- Store
- Subscription
- Plans
- Billing
- Custom domain
- Super Admin
- Usage limits
- Audit
- System health

---

# 4. Actor & Permission Model

## 4.1 Actors

`MERCHANT` dan `BUYER` adalah **istilah produk/UX**, bukan role database. Database dan API hanya mengenal role konkret berikut:

```text
Platform
└── Super Admin

Tenant (per membership)
├── Owner
├── Admin
└── Staff

Storefront
├── Customer
└── Guest
```

Mapping istilah produk → role database:

| Istilah Produk (UX/PRD) | Role Database |
|---|---|
| Super Admin | `super_admin` |
| Merchant | `owner` / `admin` / `staff` (lihat §4.2) |
| Buyer | `customer` |
| Guest | tidak ada row user — session/guest checkout |

"Merchant bukan role database" — sebuah tenant dapat memiliki lebih dari satu user dengan role berbeda (`owner`, `admin`, `staff`), dan kode/authorization check harus selalu memakai role konkret ini, bukan label "Merchant".

## 4.2 Permission Boundary

```text
SUPER_ADMIN
    │
    ├── All stores
    ├── Platform settings
    ├── Plans
    ├── Subscriptions
    ├── System health
    └── Audit

OWNER / ADMIN / STAFF (via membership)
    │
    └── Own tenant/store only
        ├── Products
        ├── Orders
        ├── Customers
        ├── Marketing
        ├── Theme
        └── Settings (Staff: read/limited write — lihat matrix di API_SPEC §57)

CUSTOMER
    │
    └── Own account/order data

GUEST
    │
    ├── Public storefront
    └── Guest checkout
```

Permission harus ditegakkan pada:

```text
UI
 ↓
Server/API
 ↓
Service Layer
 ↓
Database RLS
```

UI hiding bukan security boundary.

---

# 5. Tenant Resolution

Tenant harus dapat di-resolve melalui:

```text
tokobudi.laaqo.com
```

atau:

```text
budifashion.com
```

Flow:

```text
HTTP Request
    ↓
Read Host
    ↓
Domain Resolver
    ↓
Find Domain
    ↓
store_id
    ↓
Store Context
    ↓
Theme + Settings + Catalog
```

## Store Context

Setelah tenant berhasil ditemukan, request memiliki context:

```text
StoreContext
├── store_id
├── store_name
├── domain
├── theme
├── settings
├── subscription_status
└── feature_flags
```

Semua operasi tenant harus menggunakan StoreContext. Flow di atas diekspos sebagai satu endpoint publik `GET /api/v1/resolve?host={hostname}` — lihat `API_SPEC_LAAQO_v2.0.md` §15 "Resolve Store by Host". `theme` pada `StoreContext` merujuk pada `theme_version_id` yang published, bukan draft.

---

# 6. Domain Architecture

Laaqo menggunakan domain modular.

```text
src/
├── modules/
│   ├── auth/
│   ├── tenant/
│   ├── store/
│   ├── catalog/
│   ├── inventory/
│   ├── cart/
│   ├── checkout/
│   ├── order/
│   ├── payment/
│   ├── shipping/
│   ├── customer/
│   ├── crm/
│   ├── marketing/
│   ├── theme/
│   ├── content/
│   ├── notification/
│   ├── invoice/
│   ├── subscription/
│   ├── domain/
│   └── platform/
│
├── providers/
│   ├── auth/
│   ├── payment/
│   ├── shipping/
│   ├── storage/
│   └── notification/
│
├── shared/
│   ├── validation/
│   ├── errors/
│   ├── logging/
│   ├── security/
│   └── utils/
│
└── config/
```

Tujuan utama:

> Business logic tidak boleh bergantung langsung pada vendor/provider.

---

# 7. Application Layers

Setiap domain menggunakan konsep:

```text
UI / Route
    ↓
Application Service
    ↓
Domain Logic
    ↓
Repository / Data Access
    ↓
PostgreSQL
```

External integration:

```text
Application Service
    ↓
Provider Interface
    ↓
Provider Adapter
    ↓
External API
```

Contoh:

```text
OrderService
    ↓
PaymentService
    ↓
PaymentProvider
    ├── MidtransAdapter
    └── XenditAdapter
```

---

# 8. Flutter Architecture Standard

Laaqo menggunakan **feature-first modular Flutter architecture**.

```text
lib/
├── app/
├── core/
├── features/
├── data/
└── main.dart
```

Setiap feature:

```text
features/orders/
├── presentation/
├── application/
├── domain/
└── data/
```

### Dependency Direction

```text
Presentation
    ↓
Application
    ↓
Domain
    ↑
Data
    ↑
Infrastructure
```

Aturan:

- Domain tidak mengenal Flutter.
- Presentation tidak mengakses Supabase secara langsung.
- Feature tidak mengakses database/provider feature lain secara langsung.
- Komunikasi antar feature melalui application/domain contract.
- Shared utilities hanya ditempatkan di `core` jika benar-benar reusable.

### State Management

Riverpod menjadi standar state management.

Gunakan provider granular agar perubahan state tidak menyebabkan rebuild global.

### Performance

Target:

```text
60 FPS baseline
No unnecessary rebuild
Lazy rendering
Image caching
Pagination
Background processing
No blocking network call
```

Gunakan Flutter DevTools untuk profiling frame rendering, rebuilds, memory, network, dan startup.

# 9. Infrastructure Baseline

## 9.1 Initial Stack

```text
Application UI
Flutter + Dart

State Management
Riverpod

Navigation
go_router

Design System
Laaqo Design System

Database
Supabase PostgreSQL

Authentication
Supabase Auth
Google OAuth
WhatsApp OTP provider

Storage
Cloudflare R2

DNS/CDN
Cloudflare

Initial Hosting
Vercel / Netlify / compatible platform

Payment
Midtrans / Xendit

Shipping
Provider/Aggregator

Communication
Email provider
WhatsApp Business Platform/API
```

## 9.2 Infrastructure Principle

```text
Supabase
    ↓
Database + Auth

R2
    ↓
Files + Images

Cloudflare
    ↓
DNS + CDN

Application Hosting
    ↓
Next.js
```

---

# 10. Portability Architecture

Laaqo harus dapat berkembang:

```text
Supabase Free
    ↓
Supabase Pro
    ↓
Managed PostgreSQL
    ↓
VPS
    ↓
Optional Self-hosted
```

Portability dilakukan melalui:

- PostgreSQL-first.
- Repository abstraction.
- Storage abstraction.
- Payment abstraction.
- Shipping abstraction.
- Notification abstraction.
- Auth abstraction.
- Environment-based configuration.

Tidak boleh:

```text
Component
   ↓
Direct vendor-specific business logic
```

Yang benar:

```text
Component
   ↓
Application Service
   ↓
Provider Interface
```

---

# 11. Storefront Blueprint

Storefront adalah area customer-facing.

## 10.1 Global Layout

```text
┌─────────────────────────────┐
│ Header                      │
├─────────────────────────────┤
│ Page Content                │
├─────────────────────────────┤
│ Footer                      │
├─────────────────────────────┤
│ Mobile Bottom Navigation    │
└─────────────────────────────┘
```

Mobile-first.

## 10.2 Homepage

Default section order:

```text
Announcement
↓
Header
↓
Hero
↓
Categories
↓
Flash Sale
↓
Best Sellers
↓
New Products
↓
Promotion
↓
Testimonials
↓
Newsletter
↓
Footer
↓
Bottom Navigation
```

Namun urutan final dikendalikan Theme Customizer.

---

# 12. Catalog Blueprint

## Product

Entity utama:

```text
Product
├── id
├── store_id
├── name
├── slug
├── description
├── status
├── price
├── compare_at_price
├── sku
├── weight
├── seo
└── timestamps
```

## Variant

```text
Product
 └── Variants
      ├── Size
      ├── Color
      └── SKU
```

Variant harus memiliki inventory sendiri jika produk menggunakan stock per variant.

---

# 13. Inventory Blueprint

Inventory harus membedakan:

```text
On Hand
Reserved
Available
```

Formula:

```text
Available = On Hand - Reserved
```

Flow checkout:

```text
Cart
 ↓
Checkout
 ↓
Reserve Stock
 ↓
Payment
 ↓
Paid
 ↓
Commit Reservation
```

Jika pembayaran gagal/expired:

```text
Release Reservation
```

Tujuannya mencegah overselling.

---

# 14. Cart Blueprint

Cart dapat dimiliki:

```text
Authenticated Customer
```

atau:

```text
Guest Session
```

Cart harus tenant-scoped.

```text
Cart
├── store_id
├── customer_id / session_id
└── items
```

Cart tidak boleh mencampur produk dari dua tenant.

---

# 15. Checkout Blueprint

Checkout harus:

- Mobile-first.
- Minimal steps.
- Guest-friendly.
- Server validated.

Flow:

```text
Contact
 ↓
Address
 ↓
Shipping
 ↓
Coupon
 ↓
Payment
 ↓
Review
 ↓
Create Order
 ↓
Payment
```

Server harus menghitung ulang:

- Product price.
- Variant price.
- Discount.
- Coupon.
- Shipping.
- Total.

Jangan percaya total dari client.

---

# 16. Order Blueprint

Order menggunakan **tiga status field independen**, bukan satu state machine tunggal:

```text
order.status              → pending → confirmed → completed
                                            ↓
                                        cancelled

order.payment_status      → pending → paid → refunded
                                   ↓
                               failed

order.fulfillment_status  → unfulfilled → processing → packed → shipped → delivered
                                                              ↓
                                                          cancelled
```

Ketiganya berubah secara independen tetapi terikat aturan transisi bersama, bukan bebas tanpa aturan:

- `order.status` menjadi `confirmed` hanya setelah `payment_status = paid`.
- `order.status` menjadi `completed` hanya setelah `fulfillment_status = delivered`.
- `order.status` dapat menjadi `cancelled` dari `pending`/`confirmed` mengikuti kebijakan pembatalan; saat itu terjadi, `fulfillment_status` turut di-set `cancelled` jika belum shipped.
- `payment_status = refunded` tidak otomatis mengubah `fulfillment_status`.

Skema enum final dan constraint database ada di `DATABASE_SCHEMA_LAAQO_v2.0.md` §24.

## Order Status History

Setiap perubahan harus dicatat:

```text
order_status_history
```

Contoh:

```text
10:00 Pending Payment
10:03 Paid
10:20 Processing
12:00 Packed
15:00 Shipped
09:00 Delivered
```

---

# 17. Payment Blueprint

Payment adalah provider-independent.

```text
PaymentService
       ↓
PaymentProvider
       ├── Midtrans
       └── Xendit
```

Flow:

```text
Create Checkout
      ↓
Create Payment Transaction
      ↓
Customer Pays
      ↓
Provider Webhook
      ↓
Verify Signature
      ↓
Check Idempotency
      ↓
Update Payment
      ↓
Update Order
      ↓
Emit Domain Event
```

Frontend tidak boleh menentukan order sebagai PAID.

---

# 18. Shipping Blueprint

```text
ShippingService
      ↓
ShippingProvider
      ├── Aggregator
      ├── J&T
      ├── JNE
      └── Other
```

Capabilities:

- Calculate rates.
- Select service.
- Create shipment.
- Generate tracking data.
- Track shipment.

Order domain hanya mengetahui interface ShippingService.

---

# 19. Customer Blueprint

Customer profile:

```text
Customer
├── identity
├── contact
├── addresses
├── orders
├── spending
├── notes
├── segments
└── timeline
```

Identity:

```text
customer_identities
├── customer_id
├── provider
├── provider_subject
├── verified
└── metadata
```

Provider examples:

```text
google
whatsapp
email
```

Tidak menyimpan password/token provider.

---

# 20. Authentication Blueprint

## Google

```text
Login
 ↓
Google OAuth
 ↓
Provider callback
 ↓
Validate state/nonce
 ↓
Resolve identity
 ↓
Create/login user
 ↓
Create session
```

## WhatsApp OTP

```text
Enter phone
 ↓
Normalize number
 ↓
Rate limit
 ↓
Generate OTP
 ↓
Send OTP via WhatsApp
 ↓
Enter OTP
 ↓
Verify
 ↓
Create/login user
 ↓
Create session
```

OTP:

- Expiration.
- Attempt limit.
- Rate limit.
- One-time use.
- Server-side verification.

---

# 21. Account Linking

Account linking harus eksplisit.

Contoh:

```text
Google Account
      +
Verified WhatsApp
      ↓
Same Laaqo Account
```

Linking tidak boleh dilakukan hanya karena nama/email terlihat sama.

Ownership harus diverifikasi.

---

# 22. CRM Blueprint

CRM terdiri dari:

```text
Customer Profile
Customer Timeline
Customer Segments
Customer Notes
Campaign
```

## Customer Timeline

Event:

```text
CUSTOMER_CREATED
ORDER_CREATED
PAYMENT_RECEIVED
COUPON_USED
CAMPAIGN_SENT
ORDER_SHIPPED
ORDER_DELIVERED
```

Timeline digunakan untuk merchant insight.

---

# 23. Customer Segmentation

Initial automated segments:

```text
VIP
LOYAL
NEW
INACTIVE
POTENTIAL
```

Segment engine:

```text
Customer Data
    ↓
Rules
    ↓
Segment Membership
```

Rule engine harus dapat dikembangkan tanpa mengubah customer table.

---

# 24. Marketing Blueprint

## Coupon

```text
Coupon
├── type
├── value
├── minimum_purchase
├── maximum_discount
├── usage_limit
├── per_customer_limit
└── expiration
```

## Promotion

```text
FLASH_SALE
PRODUCT_DISCOUNT
BUY_X_GET_Y
FREE_SHIPPING
```

Campaign tidak boleh mencampur logic transactional notification.

---

# 25. Theme System Blueprint

Theme System adalah core differentiator.

Model data final (4 tabel — lihat `DATABASE_SCHEMA_LAAQO_v2.0.md` §40-43):

```text
theme_presets   → milik platform (Fashion, Minimal, Bold, UMKM)
themes          → theme aktif milik store (preset_id, current_version_id)
theme_versions  → immutable, published
theme_drafts    → draft merchant yang sedang diedit
```

Section homepage **tidak** disimpan sebagai tabel terpisah. Section disimpan sebagai array terstruktur di dalam `config_json` milik `theme_drafts`/`theme_versions` — lihat §29 dan `THEME_SYSTEM_LAAQO_v2.0.md` §49.

## Theme Layers

```text
Global Design Tokens
       ↓
Theme Preset
       ↓
Store Customization
       ↓
Section Configuration
       ↓
Rendered Storefront
```

---

# 26. Theme Presets

Initial presets:

```text
Minimal
Fashion
Bold
UMKM
```

Preset menyediakan baseline:

- Colors.
- Typography.
- Spacing.
- Buttons.
- Card style.
- Header.
- Footer.

Merchant dapat mengubah setelah preset diterapkan.

---

# 27. Theme Customizer

Desktop:

```text
┌──────────────┬───────────────────────────┐
│ Settings     │                           │
│              │       Live Preview        │
│ Branding     │                           │
│ Colors       │       Storefront          │
│ Typography   │                           │
│ Header       │                           │
│ Navigation   │                           │
│ Homepage     │                           │
│ Footer       │                           │
│ Mobile       │                           │
└──────────────┴───────────────────────────┘
```

Mobile:

```text
Settings
   ↓
Preview
```

---

# 28. Theme Customizer Categories

## Branding

- Main logo.
- Mobile logo.
- Favicon.
- Primary.
- Secondary.
- Accent.
- Background.
- Text.
- Border.

## Header

- Logo position.
- Search.
- Cart.
- Account.
- Wishlist.
- Announcement.
- Sticky.

## Navigation

- Add.
- Remove.
- Reorder.
- Nested items.
- Page/category/product/external URL.

## Typography

Preset-based.

## Footer

- Columns.
- Social links.
- Contact.
- Copyright.
- Policies.

## Mobile

- Bottom navigation.
- Sticky cart.
- Product columns.
- Mobile hero.
- Section visibility.

---

# 29. Homepage Section Engine

Section schema:

```text
Section
├── id
├── store_id
├── type
├── position
├── enabled
├── visibility
└── config
```

Initial section types:

```text
hero
announcement
category_grid
flash_sale
product_collection
banner
text
image
testimonials
newsletter
custom_html
```

`config` disimpan sebagai structured JSON.

---

# 30. Section Visibility

```text
BOTH
MOBILE_ONLY
DESKTOP_ONLY
```

Contoh:

```text
Hero Desktop Image
Hero Mobile Image
```

Mobile dan desktop dapat memiliki asset berbeda.

---

# 31. Draft / Preview / Publish

Flow:

```text
Edit
 ↓
Save Draft
 ↓
Preview Draft
 ↓
Publish
 ↓
Published Theme
 ↓
Live Store
```

Draft tidak boleh mengubah live store.

Preview harus menggunakan draft configuration.

---

# 32. Theme Versioning

```text
Theme
├── v1.0
├── v1.1
└── v2.0
```

Rule:

> Theme update tidak boleh menghapus customization merchant secara diam-diam.

Jika schema berubah:

```text
Migration / Compatibility Layer
```

diperlukan.

---

# 33. Content Management

Content domain:

```text
Pages
Menus
Homepage Sections
Banners
SEO Metadata
```

Standard pages:

```text
About
Contact
Privacy
Terms
Shipping Policy
Return Policy
```

---

# 34. Notification Architecture

```text
Domain Event
     ↓
Notification Service
     ↓
Queue / Background Job
     ↓
Channel Provider
```

Channels:

```text
Email
WhatsApp
In-App
```

Notifikasi tidak boleh memperlambat checkout.

---

# 35. WhatsApp Notification

WhatsApp digunakan untuk transactional notification.

Events:

```text
ORDER_CREATED
PAYMENT_RECEIVED
ORDER_PROCESSING
ORDER_PACKED
ORDER_SHIPPED
ORDER_DELIVERED
ORDER_CANCELLED
INVOICE_READY
```

Provider:

> WhatsApp Business Platform/API resmi atau provider yang kompatibel.

---

# 36. WhatsApp Invoice

Flow:

```text
Payment Verified
      ↓
Invoice Generated
      ↓
Notification Job
      ↓
WhatsApp Provider
      ↓
Customer
```

Invoice:

```text
Invoice
├── store
├── customer
├── order
├── items
├── subtotal
├── discount
├── shipping
├── tax
├── total
└── payment status
```

Delivery:

```text
Secure Invoice URL
```

atau:

```text
PDF Document
```

jika provider mendukung.

---

# 37. Notification Idempotency

Satu event tidak boleh menghasilkan duplicate notification.

Contoh:

```text
Payment Webhook
      ↓
Event ID = ABC123
      ↓
Check processed_events
      ↓
Already processed?
      ├── YES → stop
      └── NO  → process
```

Untuk notification:

```text
notification_key
=
store_id + event_type + entity_id + channel
```

sesuai kebutuhan event.

---

# 38. Notification Delivery State

```text
QUEUED
 ↓
SENT
 ↓
DELIVERED
 ↓
READ
```

Failure:

```text
FAILED
 ↓
RETRYING
```

Simpan:

- Provider message ID.
- Failure reason.
- Timestamps.

---

# 39. Invoice Architecture

Invoice harus menjadi domain terpisah dari Order presentation.

```text
Order
  ↓
InvoiceService
  ↓
Invoice
  ↓
Invoice Renderer
  ├── HTML
  └── PDF
```

Invoice number harus unique per store.

Contoh:

```text
INV-MZ-20260810-00001
```

Format final configurable.

---

# 40. Storage Blueprint

```text
Application
     ↓
StorageService
     ↓
R2 Adapter
     ↓
Cloudflare R2
```

Object structure:

```text
stores/{store_id}/
├── branding/
├── products/
├── banners/
├── pages/
├── invoices/
└── miscellaneous/
```

Image pipeline:

```text
Upload
 ↓
Validate
 ↓
Resize
 ↓
Optimize
 ↓
WebP/AVIF
 ↓
R2
```

---

# 41. Domain & Custom Domain

Domain model:

```text
Domain
├── id
├── store_id
├── hostname
├── type
├── status
└── verified_at
```

Types (nilai database — lowercase, sama persis di semua layer termasuk enum Dart):

```text
subdomain
custom_domain
```

Setiap store **wajib** memiliki minimal satu row `subdomain` yang dibuat otomatis saat provisioning oleh `DomainService` (lihat §85). `custom_domain` bersifat opsional dan dapat menjadi premium feature.

Resolution:

```text
Host
 ↓
Domain table
 ↓
Store ID
```

Custom domain dapat menjadi premium feature.

---

# 42. Subscription Blueprint

Plan:

```text
Starter
Business
Pro
```

Subscription lifecycle:

```text
TRIAL
 ↓
ACTIVE
 ↓
PAST_DUE
 ↓
GRACE_PERIOD
 ↓
SUSPENDED
 ↓
CANCELLED / EXPIRED
```

Suspension tidak langsung menghapus store/data.

---

# 43. Usage Limits

Feature entitlements harus berasal dari plan.

Contoh:

```text
Plan
 ├── max_products
 ├── max_staff
 ├── storage_limit
 ├── custom_domain
 ├── whatsapp
 ├── premium_theme
 └── campaign_limit
```

Application:

```text
FeatureGate
     ↓
Subscription
     ↓
Plan Entitlement
```

Jangan hard-code plan check di banyak halaman.

---

# 44. Super Admin Blueprint

Super Admin dashboard:

```text
Overview
Stores
Merchants
Users
Plans
Subscriptions
Payments
Domains
System Health
Audit Logs
```

## Store Management

- Search.
- Filter.
- View.
- Activate.
- Suspend.
- Subscription status.
- Usage.

## System Health

```text
API
Database
Storage
Payment
Shipping
WhatsApp
Email
```

---

# 45. Security Blueprint

Security layers:

```text
Browser Security
      ↓
Authentication
      ↓
Authorization
      ↓
Tenant Context
      ↓
Service Authorization
      ↓
RLS
      ↓
Database
```

Minimum:

- RLS.
- RBAC.
- Tenant isolation.
- Input validation.
- Rate limiting.
- Secure sessions.
- OAuth state/nonce validation.
- OTP expiry.
- OTP rate limiting.
- Secret management.
- Webhook signature verification.
- Payment idempotency.
- File validation.
- Security headers.
- HTTPS.
- Audit logging.

---

# 46. Tenant Isolation Rules

Rule absolut:

> Tidak ada query tenant business data tanpa tenant context kecuali operasi Super Admin yang memang diizinkan.

Contoh:

```text
Merchant A
store_id = A
     ↓
Product Query
     ↓
WHERE store_id = A
```

Database RLS menjadi final defense.

Automated tests wajib menguji:

```text
Tenant A → cannot read Tenant B
Tenant A → cannot update Tenant B
Tenant A → cannot delete Tenant B
```

---

# 47. Audit Log

Audit event minimal:

```text
USER_LOGIN
STORE_CREATED
PRODUCT_CREATED
PRODUCT_UPDATED
ORDER_STATUS_CHANGED
PAYMENT_STATUS_CHANGED
THEME_PUBLISHED
SUBSCRIPTION_CHANGED
DOMAIN_CHANGED
ADMIN_ACTION
```

Data:

```text
actor
store_id
action
entity
entity_id
metadata
timestamp
```

Audit log tidak boleh dapat diubah oleh Merchant.

---

# 48. Backup & Recovery

Production requirement:

```text
Database Backup
Storage Recovery
Restore Procedure
Backup Verification
```

RPO/RTO harus ditentukan sebelum production scale.

---

# 49. Observability

Metrics:

```text
Request latency
Error rate
Database health
Storage usage
Payment failures
Webhook failures
WhatsApp failures
Email failures
Subscription events
```

Log harus mempunyai correlation ID.

Contoh:

```text
request_id = req_123
order_id = ORD_001
payment_id = PAY_001
```

---

# 50. Event-Driven Internal Workflow

Laaqo tidak harus menjadi event-sourcing system.

Namun business-critical actions menggunakan internal domain events.

Contoh:

```text
PaymentVerified
      ↓
OrderPaid
      ↓
Reserve/Commit Inventory
      ↓
Generate Invoice
      ↓
Send WhatsApp
      ↓
Send Email
```

Event handler harus idempotent.

---

# 51. Recommended Internal Events

```text
StoreCreated
CustomerCreated
OrderCreated
PaymentPending
PaymentVerified
OrderProcessing
OrderPacked
OrderShipped
OrderDelivered
OrderCancelled
InvoiceGenerated
SubscriptionActivated
SubscriptionPastDue
SubscriptionSuspended
ThemePublished
```

---

# 52. API Boundary

API dikelompokkan berdasarkan domain:

```text
/auth
/stores
/products
/categories
/inventory
/cart
/checkout
/orders
/customers
/crm
/marketing
/themes
/content
/payments
/shipping
/notifications
/invoices
/subscriptions
/domains
/admin
```

Endpoint final ditentukan di API_SPEC.md.

---

# 53. Flutter Navigation Blueprint

Use `go_router` with route groups:

```text
/
├── storefront
│   ├── home
│   ├── products
│   ├── product/:slug
│   ├── category/:slug
│   ├── cart
│   ├── checkout
│   ├── order/:id
│   ├── account
│   └── auth
│
├── dashboard
│   ├── overview
│   ├── products
│   ├── categories
│   ├── inventory
│   ├── orders
│   ├── customers
│   ├── marketing
│   ├── content
│   ├── appearance
│   ├── subscriptions
│   └── settings
│
└── super-admin
    ├── overview
    ├── stores
    ├── users
    ├── plans
    ├── subscriptions
    ├── payments
    ├── domains
    ├── system
    └── audit
```

Navigation must not recreate the entire application tree unnecessarily.

---

# 54. Mobile-First Rules

Storefront:

- Touch target minimum 44px.
- Sticky actions untuk conversion-critical actions.
- Bottom navigation maksimal 4–5 items.
- Image optimization wajib.
- Avoid oversized desktop-first components.
- Loading state harus ringan.
- Checkout harus dapat digunakan satu tangan.

Dashboard:

- Responsive.
- Table berubah menjadi card/list pada mobile.
- Filter menggunakan bottom sheet/drawer.
- Form tidak terlalu padat.

---

# 55. Performance Rules

Prioritas:

```text
Fast First Load
Fast Product Browse
Fast Checkout
```

Teknik:

- Server rendering sesuai kebutuhan.
- Image optimization.
- Lazy loading non-critical media.
- CDN.
- Pagination.
- Indexed queries.
- Avoid N+1 query.
- Cache public storefront configuration.
- Cache theme configuration.
- Background jobs untuk notification/invoice processing.

---

# 56. SEO Blueprint

Storefront harus mendukung:

- Store metadata.
- Product metadata.
- Category metadata.
- Open Graph.
- Twitter/X card metadata jika diperlukan.
- Canonical URL.
- Sitemap.
- Robots.
- Structured product data pada tahap lanjutan.

Custom domain harus menghasilkan canonical URL yang benar.

---

# 57. File & Image Rules

Allowed image formats:

```text
JPEG
PNG
WebP
AVIF
```

Validation:

- MIME.
- Extension.
- File size.
- Image dimensions.
- Ownership by store.

Object key harus mengandung `store_id`.

---

# 58. Onboarding Blueprint

```text
Register
 ↓
Verify Account
 ↓
Create Store
 ↓
Store Name
 ↓
Subdomain
 ↓
Choose Theme
 ↓
Upload Logo
 ↓
Add First Product
 ↓
Configure Shipping/Payment
 ↓
Preview
 ↓
Publish
```

Progress indicator:

```text
1 Account
2 Store
3 Theme
4 Product
5 Settings
6 Publish
```

Target:

> Store dapat live dalam waktu kurang dari satu hari.

---

# 59. Admin Onboarding Assistance

Super Admin dapat melihat onboarding progress:

```text
Store: Budi Fashion

Account       ✓
Store         ✓
Theme         ✓
Product       ✓
Payment       !
Shipping      !
Publish       -
```

Ini membantu support dan activation analytics.

---

# 60. Phase Dependency Map

Penomoran fase ini **identik** dengan `PRD_LAAQO_v2.0.md` §32 dan `MASTER_IMPLEMENTATION_PROMPT_LAAQO_v2.0.md` §34. Ketiga dokumen wajib diperbarui bersamaan jika urutan berubah.

```text
PHASE 0
SaaS & Platform Foundation
       │
       ▼
PHASE 1
Merchant Onboarding, Store & Theme Foundation
       │
       ▼
PHASE 2
Catalog & Inventory
       │
       ▼
PHASE 3
Commerce (Cart/Checkout/Orders/Payment/Shipping/Invoice)
       │
       ▼
PHASE 4
CRM & Marketing
       │
       ▼
PHASE 5
WhatsApp & Notification
       │
       ▼
PHASE 6
Advanced Theme Customizer
       │
       ▼
PHASE 7
Monetization & SaaS Operations
       │
       ▼
PHASE 8
Super Admin & Platform Operations
       │
       ▼
PHASE 9
Scale & Portability
```

Theme Foundation sengaja masuk Phase 1 (bersama onboarding) karena merupakan core differentiator; Advanced Theme Customizer disempurnakan di Phase 6 setelah Commerce/CRM/WhatsApp stabil.

---

# 61. Phase 0 Definition — SaaS & Platform Foundation

Output:

- Project foundation.
- Authentication (email/password, Google OAuth, WhatsApp OTP foundation).
- User identity.
- Roles.
- RLS.
- RBAC.
- Basic Super Admin.
- Service layer.
- Provider interfaces.
- Logging.
- Error handling.
- Environment management.
- Security baseline.

Tidak boleh membangun fitur commerce besar sebelum tenant isolation bekerja.

---

# 62. Phase 1 Definition — Merchant Onboarding, Store & Theme Foundation

Output:

- `MerchantOnboardingService` (orchestrates `TenantService`, `MembershipService`, `StoreService`, `DomainService`, `SubscriptionService`, `ThemeService`, `StoreDefaultsService`).
- Dynamic tenant/store/subdomain provisioning.
- Store resolver.
- Store settings.
- Theme presets, tokens, assignment, basic customization, preview foundation.

Acceptance:

```text
User registers
  ↓
MerchantOnboardingService provisions Tenant + Owner Membership + Store + Subdomain + Subscription + Theme
  ↓
Merchant reaches Dashboard with a live (unpublished) store
```

Tenant B tidak boleh melihat data Tenant A. Retry onboarding tidak boleh membuat tenant/store duplikat (idempotency).

---

# 63. Phase 2 Definition — Catalog & Inventory

Output:

- Storefront shell.
- Products.
- Categories.
- Variants.
- Inventory (on hand/reserved/available).
- Inventory movements.

Acceptance:

```text
Merchant A
  ↓
Create Product
  ↓
Product visible on Merchant A storefront only
```

---

# 64. Phase 3 Definition — Commerce

Output:

- Customers.
- Cart.
- Checkout.
- Orders (status/payment_status/fulfillment_status — lihat §16).
- Payment + webhook.
- Shipping + tracking.
- Invoice.
- Basic merchant dashboard.

Acceptance:

```text
Buyer purchases
  ↓
Order created (status=pending)
  ↓
Payment verified (payment_status=paid, status=confirmed)
  ↓
Merchant sees order
```

---

# 65. Phase 4 Definition — CRM & Marketing

Output:

- Customer timeline.
- Segments.
- Notes.
- Coupons.
- Promotions.
- Campaign foundation.
- Basic analytics.

Acceptance:

```text
Customer orders
 ↓
Timeline updated
 ↓
Segment updated
 ↓
Merchant can target segment
```

---

# 66. Phase 5 Definition — WhatsApp & Notification

Output:

- WhatsApp connection, templates.
- WhatsApp transactional notification.
- WhatsApp consent/opt-in tracking (`customer_consent_events`).
- WhatsApp invoice.
- Email.
- In-app notification.
- Notification queue/log.

Acceptance:

```text
Payment verified
 ↓
fulfillment_status updated
 ↓
Invoice generated
 ↓
WhatsApp notification sent (only if opt-in for marketing; transactional always allowed)
 ↓
Delivery status recorded
```

---

# 67. Phase 6 Definition — Advanced Theme Customizer

Output:

- Full navigation builder.
- Complete homepage section library.
- Footer customizer.
- Mobile customizer.
- Live preview across devices.
- Full draft/publish workflow.
- Theme versioning + rollback.

Acceptance:

```text
Merchant changes theme
 ↓
Save Draft
 ↓
Preview
 ↓
Publish
 ↓
Storefront changes (immutable version created)
```

---

# 68. Phase 7 Definition — Monetization & SaaS Operations

Output:

- Plans.
- Trial.
- Subscription.
- Billing.
- Usage limits (tenant-level quota).
- Custom domain as premium add-on.
- Tenant management.
- Super Admin billing.

Acceptance:

```text
Merchant subscribes
 ↓
Payment verified
 ↓
Subscription ACTIVE
 ↓
Features enabled
```

---

# 69. Phase 8 Definition — Super Admin & Platform Operations

Output:

- Store/tenant management.
- User management.
- Plan management.
- Subscription management.
- System health dashboard.
- Audit log viewer.

---

# 70. Phase 9 Definition — Scale & Portability

Output:

- Infrastructure migration path.
- Managed PostgreSQL/VPS.
- Redis if required.
- CDN optimization.
- Advanced monitoring.
- Cost optimization.
- Optional self-hosted edition.

No Phase 9 rewrite should require changing business domain logic.

---

# 71. Flutter Performance & Smoothness Standard

Performance is a product requirement, not a later optimization task.

### Rendering

- Target 60 FPS.
- Avoid unnecessary widget rebuilds.
- Prefer const widgets.
- Use slivers/lazy lists for long collections.
- Keep animation duration consistent and lightweight.
- Avoid expensive layout work inside scrolling lists.

### Data

- Pagination.
- Query only required fields.
- Cache appropriate public/store data.
- Debounce search.
- Prefetch only when beneficial.
- Avoid N+1 requests.

### Images

```text
R2
 ↓
CDN
 ↓
Optimized Image
 ↓
Flutter Cache
```

Use appropriate dimensions rather than downloading original images unnecessarily.

### Background Work

Move expensive tasks away from UI isolate where required:

- Image processing.
- Large JSON transformation.
- PDF generation where applicable.
- Heavy local computation.

### Network

Never block the UI waiting for a network request.

Every async screen must have:

```text
Loading
Success
Empty
Error
Retry
```

### Profiling

Before release, test on representative Android/iOS mid-range devices using Flutter DevTools.


# 72. Definition of Done

Fitur tidak dianggap selesai hanya karena UI terlihat benar.

Minimum:

```text
UI
✓ Responsive
✓ Mobile-first
✓ Loading state
✓ Empty state
✓ Error state

Security
✓ Authorization
✓ RLS jika tenant data
✓ Validation
✓ Secret safety

Data
✓ Tenant scope
✓ Proper indexes
✓ Transaction handling

Reliability
✓ Idempotency bila relevan
✓ Error handling
✓ Logging

Quality
✓ Automated tests untuk critical flow
✓ No obvious tenant leak
✓ Documentation
```

---

# 73. Critical User Journeys

## Journey 1 — Merchant Signup

```text
Register
 → Verify
 → Create Store
 → Choose Theme
 → Add Product
 → Publish
```

## Journey 2 — Buyer Purchase

```text
Storefront
 → Product
 → Cart
 → Checkout
 → Payment
 → Order
```

## Journey 3 — Payment Success

```text
Payment Gateway
 → Webhook
 → Verify
 → Order Paid
 → Invoice
 → Notification
```

## Journey 4 — Theme Publishing

```text
Customizer
 → Draft
 → Preview
 → Publish
 → Live Store
```

## Journey 5 — WhatsApp Login

```text
Phone Number
 → OTP
 → Verify
 → Account
 → Session
```

## Journey 6 — Google Login

```text
Google
 → OAuth Callback
 → Validate
 → Identity
 → Account
 → Session
```

---

# 74. Critical Failure Scenarios

Laaqo harus memiliki behavior jelas ketika:

### Payment webhook gagal

```text
Webhook retry
```

Order tidak boleh dianggap paid hanya karena frontend.

### WhatsApp gagal

```text
Order tetap valid
Notification = FAILED
Fallback Email/In-App
```

### Stock reservation expired

```text
Release reservation
```

### Theme publish gagal

```text
Draft tetap tersedia
Published theme tidak berubah
```

### Database provider unavailable

```text
Show graceful error
Log incident
Do not partially process critical transaction
```

---

# 75. Business Rules yang Tidak Boleh Dilakukan di Client

Client tidak boleh menjadi sumber kebenaran untuk:

- Final product price.
- Discount.
- Coupon validity.
- Shipping cost.
- Payment status.
- Stock availability.
- Subscription status.
- User role.
- Tenant identity.

Semua harus diverifikasi server-side.

---

# 76. Feature Flags

Gunakan feature flag untuk:

- Premium theme.
- WhatsApp.
- Custom domain.
- Campaign.
- New checkout.
- Experimental features.

Format konsep:

```text
Feature
 ↓
Store
 ↓
Plan
 ↓
Feature Flag
 ↓
Enabled / Disabled
```

Jangan menyebarkan:

```text
if plan === "pro"
```

ke seluruh codebase.

---

# 77. Recommended Testing Pyramid

```text
              E2E
             /   \
        Integration
          /       \
       Unit       RLS
```

Critical E2E:

- Merchant signup.
- Store creation.
- Product creation.
- Guest checkout.
- Payment webhook.
- Order lifecycle.
- Theme publish.
- WhatsApp notification workflow.
- Subscription activation.

Critical security:

- Tenant isolation.
- Role escalation.
- Unauthorized order access.
- Unauthorized customer access.
- Unauthorized theme access.

---

# 78. Migration Strategy

Database:

```text
Supabase PostgreSQL
       ↓
pg_dump / compatible migration
       ↓
Managed PostgreSQL / VPS
```

Storage:

```text
R2
 ↓
S3-compatible destination
```

Provider migration:

```text
PaymentProvider Interface
ShippingProvider Interface
NotificationProvider Interface
StorageProvider Interface
```

Business logic tetap.

---

# 79. Blueprint Constraints

Developer/AI coding agent tidak boleh:

1. Mengubah stack tanpa alasan dan approval.
2. Menghapus tenant isolation.
3. Membypass RLS.
4. Menyimpan secret di client.
5. Membuat direct provider dependency di UI.
6. Membuat free-form page builder.
7. Mengubah payment status dari client.
8. Menganggap WhatsApp delivery failure sebagai order failure.
9. Menghapus published theme ketika draft gagal.
10. Membuat satu database/project per merchant tanpa keputusan arsitektur baru.
11. Menambahkan fitur besar di luar PRD tanpa approval.
12. Mengubah business rule hanya demi kemudahan implementasi.

---

# 80. Prioritas Produk

Urutan prioritas:

```text
P0 — Security & Tenant Isolation
P0 — Commerce Core
P0 — Theme Foundation
P1 — Payment & Order Reliability
P1 — CRM
P1 — WhatsApp Transactional
P1 — Subscription
P2 — Advanced Marketing
P2 — Advanced Analytics
P2 — Self-hosted
```

---

# 81. Modular Maintenance Rules

1. One feature owns its own business behavior.
2. Shared code must be genuinely shared.
3. Avoid a giant `utils` folder.
4. Avoid circular dependencies.
5. Avoid feature-to-feature database access.
6. Provider integrations live behind interfaces/adapters.
7. UI widgets do not contain business rules.
8. Business rules are testable without Flutter widgets.
9. Each critical module has unit/integration tests.
10. Refactoring must not change public behavior without an explicit requirement.
11. New features must state their domain owner.
12. Deprecation and migration must be documented.

Recommended ownership:

```text
catalog       → product/category/variant
inventory     → stock/reservation
checkout      → pricing/checkout orchestration
orders        → order lifecycle (status/payment_status/fulfillment_status)
payment       → payment transaction
domain        → subdomain/custom domain provisioning & resolution
notification  → delivery channels
theme         → theme schema/rendering
subscription  → plan/entitlement
```


# 82. Final Architecture Vision

```text
                         Laaqo PLATFORM
                              │
             ┌────────────────┼────────────────┐
             │                │                │
         SUPER ADMIN       MERCHANT          BUYER
             │                │                │
             │          Dashboard/CRM       Storefront
             │                │                │
             └────────────────┼────────────────┘
                              │
                        TENANT CONTEXT
                              │
                    ┌─────────┼─────────┐
                    │         │         │
                 Commerce    CRM      Theme
                    │         │         │
                    └─────────┼─────────┘
                              │
                       SERVICE LAYER
                              │
             ┌────────────────┼─────────────────┐
             │                │                 │
          PostgreSQL        Storage           Providers
             │                │                 │
          Supabase            R2        Payment/Shipping/
          + RLS                         WhatsApp/Email
             │
             ▼
          Multi-Tenant
```

---

# 83. Platform Strategy

Laaqo is **Flutter-first**.

Primary application targets:

```text
Android
iOS
Web
```

The same domain contracts and service boundaries should be reused across targets.

However, platform-specific behavior may use adapters:

```text
PlatformService
├── Android
├── iOS
└── Web
```

Public storefront SEO requirements must be evaluated independently from merchant/admin app UX. If SEO requires a specialized web rendering layer, it must consume the same backend/domain contracts and must not duplicate business logic.

# 84. Blueprint Completion Criteria

Blueprint dianggap siap diturunkan ke technical specification apabila:

- Domain boundaries disetujui.
- Tenant model disetujui.
- Authentication flow disetujui.
- Theme architecture disetujui.
- Payment/webhook architecture disetujui.
- WhatsApp architecture disetujui.
- Database entities disetujui.
- Provider abstraction disetujui.
- Security boundary disetujui.
- Phase dependencies disetujui.

Setelah ini, dokumen berikutnya adalah:

```text
ARCHITECTURE_LAAQO_v2.0.md
```

yang akan mendefinisikan deployment topology, folder architecture final, module boundaries, request lifecycle, data access pattern, caching, queue/background jobs, environment variables, dan migration strategy secara teknis.

---

# 85. Merchant Provisioning as a Core Module

Merchant Onboarding adalah core module, bukan tambahan opsional:

```text
Authentication → MerchantOnboardingService → Tenant → Owner Membership → Store → Subdomain → Store Settings → Subscription → Theme Preset → Default Menu/Homepage → Dashboard
```

`MerchantOnboardingService` mengorkestrasi:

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

`DomainService` membuat subdomain default (`{slug}.laaqo.com`) sebagai bagian dari provisioning — bukan langkah terpisah yang bisa diabaikan, karena Store Resolver (§5) bergantung pada row `domains` yang valid untuk setiap store.

Self-registration dan Super Admin merchant creation **wajib** menggunakan workflow provisioning yang sama. MVP dapat menegakkan satu store per tenant sebagai kebijakan bisnis, bukan sebagai asumsi hardcoded di database. Detail lengkap flow, idempotency, dan recovery ada di `MERCHANT_ONBOARDING_LAAQO_v2.0.md`.

---

# 86. Final Direction

Laaqo is not designed as a monolithic UI project.

The target architecture is:

```text
Flutter-first
+
Feature-first modular
+
Domain-oriented
+
Provider-agnostic
+
Multi-tenant
+
Secure
+
Performance-first
```

The primary engineering objective is:

> **Fast to use, easy to extend, easy to maintain, and safe to scale.**

---

## End of Blueprint
