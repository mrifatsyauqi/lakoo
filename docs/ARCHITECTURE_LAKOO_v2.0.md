# LAKOO — APPLICATION ARCHITECTURE

**Version:** 2.0  
**Status:** Architecture Baseline v2.0 — Consolidated, Consistent Source of Truth  
**Product:** Lakoo  
**Architecture Goal:** Modular, maintainable, scalable, secure, provider-agnostic, Flutter-first.

---

## 1. PURPOSE

Dokumen ini mengunci arsitektur teknis Lakoo setelah PRD, Blueprint, dan UI/UX foundation.

Tujuan utama:

- Modular dan mudah dikembangkan.
- Mudah di-maintain.
- Business logic terpisah dari UI.
- Provider dapat diganti tanpa mengubah domain.
- Multi-tenant dengan tenant isolation.
- Flutter-first dan native-like.
- Performance-oriented.
- Aman untuk berkembang dari MVP ke SaaS skala lebih besar.
- Tidak mengunci business logic pada Supabase, payment provider, shipping provider, WhatsApp provider, atau storage provider tertentu.

---

## 2. ARCHITECTURE PRINCIPLES

### 2.1 Business Value First, Architecture Second

Arsitektur harus mendukung kebutuhan bisnis tanpa membuat sistem terlalu kompleks sejak awal.

### 2.2 Modular by Domain

Setiap business capability memiliki module/boundary sendiri.

### 2.3 Separation of Concerns

UI, application logic, domain logic, data access, dan infrastructure tidak boleh bercampur.

### 2.4 Provider Agnostic

Payment, shipping, WhatsApp, storage, email, dan authentication harus diakses melalui abstraction/interface.

### 2.5 Multi-Tenant by Default

Setiap data bisnis tenant harus memiliki ownership yang jelas dan tidak boleh dapat diakses tenant lain.

### 2.6 Performance First

UI tidak boleh bergantung pada operasi network/database berat secara langsung.

### 2.7 Secure by Default

Authorization harus diverifikasi di backend/database boundary, bukan hanya di UI.

---

# 3. HIGH-LEVEL ARCHITECTURE

```text
                    LAKOO PLATFORM
                          │
              ┌───────────┴───────────┐
              │                       │
       Flutter Application       Backend Services
              │                       │
       ┌──────┴──────┐         ┌──────┴─────────────┐
       │             │         │                    │
   Presentation   Application  Domain           Infrastructure
       │             │         │                    │
       └─────────────┴─────────┴────────────────────┘
                              │
                    Repository / Service
                              │
              ┌───────────────┼────────────────┐
              │               │                │
          PostgreSQL       Storage          External APIs
          / Supabase       / R2          Payment/Shipping/
                                        WhatsApp/Email
```

Flutter adalah application/UI layer utama.

Backend/domain services tetap menjadi source of truth untuk business rules.

---

# 4. CLIENT ARCHITECTURE

Lakoo menggunakan Flutter dengan feature-first modular architecture.

```text
lib/
├── app/
├── core/
├── features/
├── data/
├── shared/
└── main.dart
```

---

# 5. APP LAYER

```text
app/
├── app.dart
├── bootstrap/
├── router/
├── configuration/
└── dependencies/
```

Tanggung jawab:

- Application startup.
- Environment configuration.
- Dependency injection/composition.
- Global routing.
- Global application lifecycle.

`main.dart` hanya bertanggung jawab terhadap bootstrap awal.

---

# 6. CORE LAYER

```text
core/
├── design_system/
├── networking/
├── authentication/
├── storage/
├── security/
├── logging/
├── analytics/
├── localization/
├── error/
└── utils/
```

Core hanya berisi capability yang benar-benar reusable lintas feature.

Jangan membuat `core/utils` menjadi tempat semua kode yang tidak memiliki owner.

---

# 7. FEATURE MODULES

Struktur awal:

```text
features/
├── auth/
├── storefront/
├── catalog/
├── inventory/
├── cart/
├── checkout/
├── orders/
├── customers/
├── crm/
├── marketing/
├── whatsapp/
├── notification/
├── invoice/
├── theme/
├── content/
├── subscription/
├── domain/
└── settings/
```

Setiap feature memiliki boundary sendiri.

Contoh:

```text
features/orders/
├── presentation/
├── application/
├── domain/
└── data/
```

---

# 8. LAYER RESPONSIBILITIES

## Presentation

Berisi:

- Pages/screens.
- Widgets.
- UI state.
- Controllers/notifiers.
- Navigation-specific UI.

Presentation tidak boleh mengakses database secara langsung.

## Application

Berisi:

- Use cases.
- Feature orchestration.
- Application state.
- Commands/queries.
- Business workflow coordination.

## Domain

Berisi:

- Entities.
- Value objects.
- Domain rules.
- Repository interfaces.
- Domain services jika diperlukan.

Domain tidak boleh bergantung pada Flutter UI atau provider tertentu.

## Data

Berisi:

- Repository implementations.
- DTO/models.
- Remote data source.
- Local data source.
- Mapping.

## Infrastructure

Berisi adapter terhadap:

- Supabase.
- Cloudflare R2.
- Payment provider.
- Shipping provider.
- WhatsApp provider.
- Email provider.
- External APIs.

---

# 9. DEPENDENCY RULE

Dependency direction:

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

Aturan utama:

- Domain tidak import Flutter UI.
- Domain tidak import Supabase SDK.
- Presentation tidak memanggil Supabase langsung.
- Widget tidak berisi business rules.
- Feature tidak mengakses database feature lain secara langsung.
- Infrastructure tidak boleh menjadi dependency domain.
- Shared code tidak boleh menciptakan circular dependency.

---

# 10. FLUTTER STATE MANAGEMENT

Gunakan **Riverpod** sebagai standard state management.

Gunakan provider secara granular.

Contoh:

```text
AuthProvider
StoreProvider
ProductListProvider
ProductDetailProvider
CartProvider
CheckoutProvider
OrderProvider
CustomerProvider
ThemeEditorProvider
SubscriptionProvider
```

Jangan membuat satu global provider yang mengelola seluruh aplikasi.

State harus memiliki ownership yang jelas.

---

# 11. NAVIGATION

Gunakan **go_router**.

Route structure:

```text
/
├── storefront
│   ├── home
│   ├── search
│   ├── category/:slug
│   ├── product/:slug
│   ├── cart
│   ├── checkout
│   ├── order/:id
│   ├── tracking/:id
│   ├── invoice/:id
│   └── account
│
├── auth
│   ├── login
│   ├── whatsapp
│   ├── otp
│   ├── register
│   └── forgot-password
│
├── dashboard
│   ├── overview
│   ├── products
│   ├── categories
│   ├── inventory
│   ├── orders
│   ├── customers
│   ├── crm
│   ├── marketing
│   ├── whatsapp
│   ├── appearance
│   ├── content
│   ├── subscription
│   └── settings
│
└── super-admin
    ├── overview
    ├── stores
    ├── users
    ├── plans
    ├── subscriptions
    ├── domains
    ├── system-health
    └── audit
```

Navigation guards harus memvalidasi:

- Authentication.
- Tenant/store context.
- Role.
- Subscription entitlement.

---

# 12. MULTI-TENANT ARCHITECTURE

Konsep utama:

```text
Platform
  └── Tenant
       └── Store
            ├── Products
            ├── Orders
            ├── Customers
            ├── CRM
            ├── Theme
            └── Settings
```

Setiap business record harus memiliki tenant/store ownership yang jelas.

Tenant context tidak boleh hanya berasal dari parameter UI.

Backend/database harus memvalidasi ownership.

---

# 13. TENANT CONTEXT

Application memiliki context:

```text
TenantContext
├── tenantId
├── storeId
├── userId
└── role
```

Tenant context digunakan untuk:

- Query filtering.
- Authorization.
- Theme resolution.
- Subscription entitlement.
- Audit log.
- Notification routing.

`TenantContext` di atas berbeda dari `StoreContext` (`BLUEPRINT_LAKOO_v2.0.md` §5): `StoreContext` dihasilkan dari resolusi host/domain publik tanpa autentikasi (`GET /api/v1/resolve?host=...` — `API_SPEC_LAKOO_v2.0.md` §15), sedangkan `TenantContext` dibentuk setelah user terautentikasi dan memiliki `userId`/`role`. Storefront anonim menggunakan `StoreContext`; dashboard merchant/staff yang sudah login menggunakan `TenantContext`.

---

# 14. AUTHENTICATION ARCHITECTURE

Authentication provider dapat menggunakan:

- Google OAuth.
- WhatsApp OTP.
- Email/password.

UI hanya mengetahui authentication contract.

Contoh:

```text
AuthRepository
├── signInWithGoogle()
├── requestWhatsAppOtp()
├── verifyWhatsAppOtp()
├── signInWithEmail()
├── register()
└── signOut()
```

Provider implementation tidak boleh tersebar di UI.

---

# 15. AUTHORIZATION

Authentication != Authorization.

Authorization harus diperiksa pada:

1. Flutter route guard.
2. Application/service layer.
3. Backend/API.
4. Database RLS bila menggunakan Supabase.

UI hiding bukan security mechanism.

---

# 16. DATA ACCESS

Flutter tidak boleh melakukan:

```dart
Supabase.instance.client
    .from('orders')
    .select();
```

langsung dari widget/page.

Gunakan:

```text
Widget
 ↓
Riverpod Controller
 ↓
Use Case
 ↓
Repository
 ↓
Data Source
 ↓
Supabase/API
```

---

# 17. REPOSITORY PATTERN

Contoh:

```text
ProductRepository
├── getProducts()
├── getProduct()
├── createProduct()
├── updateProduct()
└── deleteProduct()
```

Domain/application hanya bergantung pada interface.

Implementasi dapat diganti:

```text
SupabaseProductRepository
ApiProductRepository
MockProductRepository
```

Tanpa mengubah business logic.

---

# 18. PROVIDER ABSTRACTION

External service harus menggunakan adapter.

Contoh:

```text
PaymentGateway
├── createPayment()
├── getPaymentStatus()
└── refund()
```

Implementasi:

```text
MidtransGateway
XenditGateway
MockPaymentGateway
```

Shipping:

```text
ShippingProvider
```

WhatsApp:

```text
WhatsAppProvider
```

Storage:

```text
StorageProvider
```

Email:

```text
EmailProvider
```

---

# 19. COMMERCE DOMAIN

Commerce dibagi menjadi:

```text
catalog
inventory
cart
checkout
orders
payment
shipping
invoice
```

Jangan menjadikan seluruh commerce sebagai satu file/module besar.

---

# 20. ORDER DOMAIN

Order menggunakan tiga status field independen (bukan satu state machine tunggal):

```text
status              → pending / confirmed / completed / cancelled
payment_status      → pending / paid / failed / refunded
fulfillment_status  → unfulfilled / processing / packed / shipped / delivered / cancelled
```

Transisi antar field terikat aturan bersama (lihat `BLUEPRINT_LAKOO_v2.0.md` §16 dan `DATABASE_SCHEMA_LAKOO_v2.0.md` §24) — bukan tiga state machine yang bebas tanpa relasi.

Order state transition harus divalidasi oleh business logic.

UI tidak boleh menentukan state transition secara bebas.

---

# 21. INVENTORY

Inventory harus menangani:

```text
On Hand
Reserved
Available
```

Formula:

```text
Available = On Hand - Reserved
```

Stock-changing operation harus dilakukan melalui application/domain service.

Jangan mengubah stock hanya dari UI.

---

# 22. CRM ARCHITECTURE

CRM module:

```text
crm/
├── customers
├── segments
├── notes
├── timeline
└── customer-events
```

Customer timeline dapat menerima domain events dari:

- Order.
- Payment.
- Coupon.
- Campaign.
- Customer registration.

---

# 23. MARKETING ARCHITECTURE

Marketing module:

```text
marketing/
├── campaigns/
├── coupons/
├── promotions/
└── segments/
```

Marketing campaign tidak boleh bercampur dengan transactional notification.

---

# 24. WHATSAPP ARCHITECTURE

WhatsApp dibagi:

```text
whatsapp/
├── connection/
├── templates/
├── transactional/
├── campaigns/
└── delivery/
```

Transactional events:

```text
Order Created
Payment Received
Order Shipped
Invoice Generated
```

WhatsApp delivery status:

```text
Queued
Sent
Delivered
Read
Failed
```

Provider implementation harus berada di infrastructure layer.

---

# 25. NOTIFICATION ARCHITECTURE

Notification domain mendukung:

```text
In-App
WhatsApp
Email
```

Notification harus memiliki:

- Type.
- Recipient.
- Channel.
- Payload.
- Status.
- Provider message ID.
- Retry information.

Gunakan asynchronous processing untuk delivery yang tidak harus blocking UI.

---

# 26. INVOICE ARCHITECTURE

Invoice harus menjadi domain object yang memiliki:

- Invoice number.
- Order reference.
- Customer.
- Line items.
- Discount.
- Shipping.
- Total.
- Payment status.
- Issued date.

PDF generation tidak boleh memblokir Flutter UI.

---

# 27. THEME ARCHITECTURE

Theme system harus data-driven.

```text
Theme
├── Branding
├── Colors
├── Typography
├── Header
├── Navigation
├── Homepage sections
├── Product settings
├── Footer
└── Mobile settings
```

Theme tidak boleh hardcoded per merchant.

Gunakan schema/version.

Contoh:

```text
Theme
├── id
├── store_id
├── version
├── config
├── status
└── published_at
```

---

# 28. THEME DRAFT / PUBLISH

Theme memiliki:

```text
Draft
   ↓
Preview
   ↓
Publish
```

Published theme menjadi source of truth storefront.

Draft tidak boleh langsung mengubah storefront live.

---

# 29. SUBSCRIPTION ARCHITECTURE

Subscription terdiri dari:

```text
Plan
Subscription
Entitlement
Usage
Billing
```

Feature access harus menggunakan entitlement.

Contoh:

```text
canUseWhatsApp()
canUseCustomDomain()
canCreateProduct()
canUseCampaign()
```

UI hanya menampilkan state berdasarkan entitlement; authorization tetap divalidasi server-side.

---

# 30. STORAGE ARCHITECTURE

Gunakan abstraction:

```text
StorageProvider
```

Initial implementation:

```text
Cloudflare R2
```

Flow:

```text
Flutter
 ↓
Upload Service
 ↓
Storage Provider
 ↓
R2
 ↓
CDN
 ↓
Optimized Image
```

Jangan menyimpan file besar langsung di database.

---

# 31. IMAGE STRATEGY

Image pipeline:

```text
Original
 ↓
Validation
 ↓
Optimization
 ↓
WebP/AVIF
 ↓
R2
 ↓
CDN
 ↓
Flutter Cache
```

UI harus menggunakan ukuran gambar sesuai kebutuhan.

Jangan mengunduh original image jika thumbnail sudah cukup.

---

# 32. CACHING

Gunakan caching secara selektif untuk:

- Public storefront data.
- Product images.
- Categories.
- Theme configuration.
- Non-critical reference data.

Jangan cache data sensitif tanpa strategi invalidation yang jelas.

---

# 33. PERFORMANCE ARCHITECTURE

Target:

> 60 FPS baseline.

Rules:

- Use `const` widgets.
- Granular Riverpod providers.
- Avoid unnecessary rebuilds.
- Lazy lists.
- Pagination.
- Image caching.
- Debounced search.
- Avoid N+1 requests.
- Avoid blocking UI.
- Heavy computation dapat dipindahkan ke isolate/background processing.
- Network calls harus asynchronous.

---

# 34. LOADING / ERROR / EMPTY CONTRACT

Setiap asynchronous screen harus memiliki:

```text
Loading
Success
Empty
Error
Retry
```

Jangan membuat setiap feature memiliki pola loading/error yang berbeda.

Gunakan shared design system.

---

# 35. DOMAIN EVENTS

Gunakan internal domain events untuk decoupling.

Contoh:

```text
OrderCreated
PaymentSucceeded
OrderShipped
OrderDelivered
CustomerCreated
CouponUsed
InvoiceGenerated
SubscriptionChanged
```

Consumer dapat berupa:

- CRM.
- Notification.
- WhatsApp.
- Analytics.
- Audit.

Feature tidak boleh saling memanggil database secara langsung untuk sinkronisasi.

---

# 36. IDEMPOTENCY

Operation penting harus idempotent bila memungkinkan.

Contoh:

- Payment webhook.
- Order creation.
- Stock reservation.
- Invoice generation.
- WhatsApp delivery event.

Gunakan unique event/transaction identifiers.

---

# 37. WEBHOOK ARCHITECTURE

External webhook:

```text
Provider
 ↓
Webhook Endpoint
 ↓
Signature Verification
 ↓
Idempotency Check
 ↓
Persist Event
 ↓
Process
 ↓
Update Domain
 ↓
Emit Domain Event
```

Webhook processing tidak boleh bergantung pada Flutter client.

---

# 38. SECURITY

Minimum:

- TLS/HTTPS.
- Secure authentication.
- Server-side authorization.
- Database RLS.
- Tenant isolation.
- Input validation.
- Output validation.
- Rate limiting.
- Webhook signature verification.
- Secrets stored server-side.
- Audit logging.
- Secure file upload validation.

Jangan pernah menyimpan API secret provider di Flutter application.

---

# 39. LOGGING

Structured logging.

Levels:

```text
DEBUG
INFO
WARN
ERROR
```

Production logs tidak boleh mengandung:

- Password.
- OTP.
- API secrets.
- Payment secrets.
- Full personal sensitive data.

---

# 40. OBSERVABILITY

Monitor:

- API latency.
- Error rate.
- Database errors.
- Storage failures.
- Payment failures.
- Webhook failures.
- WhatsApp delivery failures.
- App crashes.

---

# 41. AUDIT LOG

Audit event minimal:

```text
actor
tenant
store
action
entity
entity_id
timestamp
metadata
```

Contoh:

```text
Merchant updated product
Admin suspended store
Merchant published theme
User changed payment settings
```

---

# 42. TESTING ARCHITECTURE

Testing layers:

### Unit Test

Domain rules, use cases, value objects.

### Widget Test

Critical reusable UI components.

### Integration Test

Critical user journeys.

### End-to-End

Critical flows:

```text
Login
Product creation
Checkout
Payment
Order processing
Theme publish
Subscription
```

---

# 43. ENVIRONMENT

Gunakan environment separation:

```text
Development
Staging
Production
```

Configuration tidak boleh hardcoded.

Secrets harus berada di secure environment configuration.

---

# 44. ERROR HANDLING

Gunakan typed/application errors.

Contoh:

```text
AuthenticationError
AuthorizationError
ValidationError
NetworkError
PaymentError
ShippingError
StorageError
ProviderError
NotFoundError
ConflictError
RateLimitError
```

UI menerima error yang sudah dipetakan menjadi user-friendly message.

---

# 45. OFFLINE / NETWORK RESILIENCE

Mobile app harus menangani:

- No connection.
- Slow connection.
- Timeout.
- Retry.
- Partial failure.

Data non-critical dapat menggunakan local cache.

Critical transaction tetap harus divalidasi server-side.

---

# 46. DEPENDENCY INJECTION

Dependency injection digunakan agar feature mudah ditest dan provider mudah diganti.

Contoh:

```text
ProductUseCase
      ↓
ProductRepository
      ↓
SupabaseProductRepository
```

Testing:

```text
ProductUseCase
      ↓
MockProductRepository
```

---

# 47. SHARED VS FEATURE CODE

Masukkan kode ke `core/shared` hanya jika:

- Dipakai oleh beberapa feature.
- Tidak memiliki business ownership khusus.
- API stabil.

Jika hanya digunakan satu feature, tetap berada di feature tersebut.

Hindari giant shared folder.

---

# 48. MODULARITY RULES

1. Satu feature memiliki satu business owner.
2. Tidak ada circular dependency.
3. UI tidak berisi business logic.
4. Repository interface berada dekat domain.
5. Provider adapter berada di infrastructure/data.
6. Database access tidak boleh tersebar di widget.
7. Shared code harus benar-benar reusable.
8. Setiap module harus dapat diuji secara independen.
9. Jangan membuat abstraction tanpa kebutuhan nyata.
10. Jangan melakukan major refactor tanpa alasan bisnis/teknis yang jelas.

---

# 49. MIGRATION STRATEGY

Lakoo dimulai menggunakan:

```text
Supabase PostgreSQL
Cloudflare R2
```

Tetapi business layer tidak boleh terkunci pada provider tersebut.

Target migration:

```text
Supabase
   ↓
Compatible PostgreSQL / Managed DB / Self-hosted PostgreSQL
```

Storage:

```text
R2
 ↓
S3-compatible storage
```

Provider payment/shipping/WhatsApp juga harus dapat diganti melalui adapter.

---

# 50. REPOSITORY STRUCTURE

Recommended:

```text
lakoo/
├── lib/
│   ├── app/
│   ├── core/
│   ├── features/
│   ├── data/
│   ├── shared/
│   └── main.dart
│
├── test/
│   ├── unit/
│   ├── widget/
│   └── integration/
│
├── docs/
│   ├── PRD_LAKOO_v2.0.md
│   ├── BLUEPRINT_LAKOO_v2.0.md
│   ├── ARCHITECTURE_LAKOO_v2.0.md
│   ├── MERCHANT_ONBOARDING_LAKOO_v2.0.md
│   ├── DATABASE_SCHEMA_LAKOO_v2.0.md
│   ├── API_SPEC_LAKOO_v2.0.md
│   ├── THEME_SYSTEM_LAKOO_v2.0.md
│   ├── UI_UX_DESIGN_BRIEF_LAKOO_v2.0.md
│   ├── SECURITY_LAKOO_v2.0.md
│   ├── DEVELOPMENT_RULES_LAKOO_v2.0.md
│   └── MASTER_IMPLEMENTATION_PROMPT_LAKOO_v2.0.md
│
├── assets/
├── pubspec.yaml
└── README.md
```

---

# 51. FEATURE DEVELOPMENT CONTRACT

Setiap feature baru harus mendefinisikan:

```text
Feature Name
Purpose
Owner
Routes
Entities
Use Cases
Repositories
Providers
Permissions
States
Events
Tests
```

Contoh:

```text
Feature: Orders

Purpose:
Manage order lifecycle.

Entities:
Order
OrderItem

Use Cases:
CreateOrder
GetOrder
ProcessOrder
PackOrder
ShipOrder
CancelOrder

Events:
OrderCreated
OrderPaid
OrderShipped
OrderDelivered
```

---

# 52. PERFORMANCE QUALITY GATE

Sebelum feature dianggap selesai:

- Tidak ada unnecessary rebuild.
- Tidak ada obvious jank.
- Long list menggunakan lazy rendering.
- Images optimized.
- Network calls asynchronous.
- Loading state tersedia.
- Error state tersedia.
- Empty state tersedia.
- Tidak ada unnecessary full-screen blocking.
- Critical screen diuji pada real mobile device.

---

# 53. SECURITY QUALITY GATE

Sebelum release:

- Authorization diuji.
- Tenant isolation diuji.
- RLS diuji jika Supabase digunakan.
- Secrets tidak berada di client.
- Webhook signature diverifikasi.
- Input validation aktif.
- Rate limiting tersedia untuk endpoint sensitif.
- Audit log aktif untuk action penting.

---

# 54. DEFINITION OF DONE

Feature dianggap selesai apabila:

- UI sesuai Lakoo Design System.
- UX sesuai prototype.
- Business logic berada di application/domain layer.
- Data access melalui repository.
- Provider melalui adapter.
- Authorization tersedia.
- Loading/empty/error state tersedia.
- Unit test untuk business rules tersedia.
- Critical flow memiliki integration test.
- Tidak menimbulkan circular dependency.
- Tidak merusak feature lain.
- Performance acceptable pada mobile.
- Documentation diperbarui.

---

# 55. AI CODING AGENT RULES

AI coding agent seperti Antigravity/Cursor harus mengikuti aturan:

1. Baca PRD sebelum coding.
2. Baca Blueprint sebelum coding.
3. Baca Architecture sebelum membuat module.
4. Jangan mengubah architecture tanpa alasan.
5. Jangan membuat direct database call dari UI.
6. Jangan membuat business logic di widget.
7. Jangan membuat duplicate component jika reusable component sudah tersedia.
8. Jangan menambah dependency tanpa alasan.
9. Jangan menghapus feature existing untuk menyelesaikan feature baru.
10. Jangan mengubah database schema tanpa migration plan.
11. Jangan mengubah API contract tanpa dokumentasi.
12. Setiap feature baru harus memiliki test.
13. Prioritaskan maintainability.
14. Prioritaskan performance.
15. Security tidak boleh dikorbankan demi kecepatan development.

---

# 56. ARCHITECTURE DECISION RULE

Jika terdapat beberapa pilihan implementasi:

Prioritas:

```text
1. Security
2. Correctness
3. Maintainability
4. Modularity
5. Performance
6. Developer Experience
7. Simplicity
```

Jangan memilih solusi hanya karena paling cepat dibuat jika membuat sistem sulit di-maintain.

---

# 57. FINAL ARCHITECTURE VISION

Lakoo harus berkembang dari:

```text
MVP
 ↓
Growing SaaS
 ↓
Multi-tenant Platform
```

tanpa harus melakukan rewrite total.

Target akhir:

```text
Flutter-first
+
Feature-first
+
Domain-oriented
+
Multi-tenant
+
Provider-agnostic
+
Secure
+
Performance-first
+
Maintainable
```

Prinsip utama:

> **Build simple, keep boundaries clear, and make future change cheap.**

# 58. Dynamic Tenant & Merchant Provisioning

Tenant/merchant creation is a core SaaS capability and MUST NOT be hardcoded.

```text
Authentication → User → MerchantOnboardingService → Tenant → Owner Membership → Store → Subdomain → Settings → Subscription → Theme → Defaults → Dashboard
```

Services:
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

`DomainService` provisions the default `subdomain` record for every store as part of the same transaction/workflow — the Store Resolver (`PRD_LAKOO_v2.0.md` §4.3, `BLUEPRINT_LAKOO_v2.0.md` §5) cannot function without it, so it is not an optional step. Full flow, idempotency, and recovery rules are defined in `MERCHANT_ONBOARDING_LAKOO_v2.0.md`.

Never hardcode tenant/store/merchant/plan/theme IDs. Plans and theme presets are data/configuration. Self-registration and Super Admin provisioning reuse the same provisioning service. Provisioning must be idempotent or safely recoverable. MVP may enforce one store per tenant while keeping the architecture multi-store-ready.
