# Product Requirements Document (PRD)
## Laqoo — Fashion Store SaaS Platform

**Versi:** 2.0  
**Tanggal:** 12 Agustus 2026  
**Status:** Architecture Baseline v2.0 — Consolidated, Consistent Source of Truth

---

## 1. Ringkasan Eksekutif

Laqoo adalah platform **Single-Seller Store SaaS** yang berfokus pada niche fashion, di mana setiap merchant mendapatkan satu toko online sendiri (**1 Merchant = 1 Tenant = 1 Store**), sementara pemilik platform mengelola seluruh tenant secara terpusat melalui Super Admin.

Laqoo menggunakan pendekatan **shared application + shared PostgreSQL + logical tenant isolation**. Seluruh tenant menggunakan codebase dan infrastructure aplikasi yang sama, sementara data dipisahkan secara logis melalui dua lapis boundary yang berbeda peran (lihat §4):

```text
tenant  → authorization / subscription / ownership boundary (SaaS boundary)
store   → storefront / business boundary di dalam tenant
```

Karena kebijakan awal `1 Tenant = 1 Store`, isolasi data pada tabel bisnis praktis diterapkan melalui `store_id` (lihat `DATABASE_SCHEMA_LAQOO_v2.0.md` §11 dst.), tetapi `store_id` adalah **partition key teknis**, bukan boundary konseptual — boundary konseptual tetap `tenant`, agar saat multi-store aktif nanti, satu tenant dapat memiliki lebih dari satu `store_id` tanpa mengubah model kepemilikan/subscription. Isolasi ditegakkan melalui authorization dan Supabase Row Level Security (RLS) di kedua lapis.

Diferensiasi utama Laqoo bukan sekadar fitur e-commerce standar, melainkan kombinasi tiga hal:

1. **Commerce Core** — katalog, cart, checkout, order, payment, shipping.
2. **CRM ringan** — customer profile, timeline, segmentasi, campaign sederhana, dan marketing yang actionable untuk UMKM.
3. **Theme Customizer ala WordPress** — merchant dapat mengubah branding, warna, tipografi, header, navigasi, homepage sections, footer, dan pengaturan mobile tanpa coding, dengan live preview dan draft/publish workflow.

Pendekatan desain storefront: **mobile-first**, dengan desktop sebagai layout responsif turunan dari sistem desain yang sama.

Arsitektur juga dirancang **PostgreSQL-first dan service-layer based**, sehingga platform dapat berkembang dari Supabase ke managed PostgreSQL/VPS serta dapat dikembangkan menjadi versi self-hosted tanpa rewrite besar.

---

## 2. Latar Belakang & Masalah yang Dipecahkan

UMKM fashion di Indonesia umumnya menghadapi dua pilihan yang sama-sama tidak ideal:

- **Marketplace** — cepat mulai, tetapi kontrol branding terbatas, kompetisi harga tinggi, dan merchant tidak memiliki kontrol penuh atas customer relationship.
- **Custom website / theme generik** — memberikan kontrol penuh, tetapi membutuhkan developer, biaya lebih tinggi, dan tooling CRM/marketing sering harus ditambahkan sendiri.

Laqoo mengisi celah di tengah:

> **Toko sendiri, branding sendiri, customer data sendiri, tetapi semudah mengatur WordPress — tanpa perlu developer.**

---

## 3. Tujuan Produk

| Tujuan | Deskripsi |
|---|---|
| Kemudahan setup | Merchant dapat membuat toko dan mulai konfigurasi dalam hitungan jam, bukan minggu |
| Kendali branding | Theme Customizer dengan pendekatan ala WordPress |
| Mobile-first conversion | UX storefront dioptimalkan untuk pembeli mobile Indonesia |
| CRM sederhana | Segmentasi, customer timeline, notes, dan campaign yang actionable untuk UMKM |
| Skalabilitas SaaS | Multi-tenant dengan isolasi data yang aman |
| Portabilitas | PostgreSQL-first dan service-layer based agar mudah berpindah infrastructure |
| Operasional terpusat | Super Admin dapat mengelola tenant, subscription, sistem, dan kesehatan platform |
| Monetisasi berulang | Subscription SaaS dengan plan, trial, usage limits, dan add-on |

### Non-Goals Versi Awal

- Multi-vendor marketplace.
- B2B/wholesale ordering.
- Aplikasi mobile native.
- Page builder bebas seperti Elementor.
- CRM enterprise.
- Accounting/ERP kompleks.
- POS native.
- Social commerce automation kompleks.

Laqoo menggunakan **section-based builder yang terkurasi**, bukan drag-anywhere page builder.

---

## 4. Model Produk & Multi-Tenancy

### 4.1 Model Tenant

Laqoo adalah **multi-tenant SaaS** dengan aturan:

```text
Laqoo Platform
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

Aturan inti:

> **1 Merchant = 1 Tenant = 1 Store** pada versi awal.

Setiap tenant mempunyai:

- Branding
- Theme
- Products
- Categories
- Inventory
- Orders
- Customers
- Promotions
- Pages
- Menus
- Settings
- Subscription
- Domain

### 4.2 Isolasi Tenant

Tenant isolation tidak boleh hanya bergantung pada UI.

Minimal harus terdapat tiga lapisan:

```text
UI Permission
      +
API / Service Authorization
      +
Database RLS
```

Semua tabel bisnis yang membutuhkan isolasi tenant menggunakan `store_id` sebagai partition key teknis (MVP: satu `store_id` per tenant). Boundary otorisasi tetap `tenant` — `store_id` divalidasi kepemilikannya terhadap `tenant_id` di setiap layer (`User → Membership → Tenant → Store → Resource`, lihat `BLUEPRINT_LAQOO_v2.0.md` §5 dan `ARCHITECTURE_LAQOO_v2.0.md` §13), bukan dipercaya begitu saja dari request.

### 4.3 Store Resolver

Storefront harus mampu menentukan tenant berdasarkan:

```text
Subdomain
contoh: tokobudi.laaqo.com

atau

Custom Domain
contoh: budifashion.com
```

Flow:

```text
Request Host
     ↓
Domain Resolver
     ↓
store_id
     ↓
Store Configuration
     ↓
Theme + Content + Products
```

Flow ini diimplementasikan sebagai endpoint publik (tanpa autentikasi) `GET /api/v1/resolve?host={hostname}` — lihat `API_SPEC_LAQOO_v2.0.md` §15 "Resolve Store by Host".

---

## 5. Target Pengguna, Authentication & Peran

### 5.1 Tiga Kategori Pengguna

```text
Super Admin → Pemilik platform Laqoo, akses platform dan seluruh tenant
Merchant    → Pemilik toko, akses tenant miliknya sendiri
Buyer       → Customer/pembeli, akses data dan order miliknya sendiri
```

Permission ketiga peran tidak boleh tercampur.

### 5.2 Authentication

Laqoo mendukung beberapa metode authentication:

- Email/password.
- Google Sign-In menggunakan OAuth resmi.
- WhatsApp OTP / phone-number authentication melalui WhatsApp Business Platform/API atau provider yang kompatibel.
- Guest checkout tanpa membuat akun.

Aturan:

- Google login harus menggunakan OAuth resmi dengan validasi state/nonce.
- WhatsApp login menggunakan OTP yang dikirim ke nomor WhatsApp terverifikasi.
- OTP harus memiliki expiration, attempt limit, dan rate limiting.
- Nomor WhatsApp yang telah diverifikasi dapat menjadi identifier/contact utama customer.
- Google identity, email, dan verified WhatsApp number dapat ditautkan ke satu account hanya setelah ownership dapat diverifikasi.
- Account linking tidak boleh memungkinkan account takeover.
- Credential, client secret, access token provider, dan service-role key tidak boleh disimpan di client.
- Session/token harus dikelola secara aman.
- Merchant dan Super Admin dapat menggunakan authentication yang lebih ketat sesuai kebutuhan platform.

### 5.3 Persona

**Merchant — Owner UMKM Fashion**

- Tidak bisa coding.
- Ingin toko terlihat profesional.
- Mengelola toko dari HP dan laptop.
- Membutuhkan setup cepat.
- Membutuhkan kontrol branding.
- Membutuhkan customer insight sederhana.

**Buyer — Pembeli Mobile**

- Mayoritas akses melalui smartphone.
- Ingin browsing cepat.
- Ingin checkout sederhana.
- Membutuhkan transparansi ongkir dan status pesanan.
- Guest checkout harus tersedia.

**Super Admin — Pemilik Platform**

- Mengelola merchant/store.
- Mengelola plan dan subscription.
- Memantau payment dan billing.
- Memantau kesehatan sistem.
- Mengelola konfigurasi platform.

---

## 6. Arsitektur Produk

### 6.1 Arsitektur Tingkat Tinggi

```text
                    Laqoo PLATFORM
                          │
             ┌────────────┴────────────┐
             │                         │
         SUPER ADMIN                MERCHANT
             │                         │
      Platform Management       Store Dashboard / CRM
                                       │
                              ┌────────┴────────┐
                              │                 │
                           COMMERCE         CUSTOMIZER
                              │                 │
                              └────────┬────────┘
                                       │
                                  STOREFRONT
                                       │
                                Buyer Mobile/Web
```

### 6.2 System Architecture

```text
CUSTOMER / MERCHANT
        │
        ▼
Cloudflare / DNS / CDN
        │
        ▼
Flutter Application
        │
        ├──────── Storefront
        ├──────── Merchant Dashboard
        └──────── Super Admin
        │
        ▼
Application / Service Layer
        │
   ┌────┼──────────────┬──────────────┐
   ▼    ▼              ▼              ▼
Postgres Auth       Storage        External APIs
   │    │              │              │
   │    │              ▼              ├── Payment
   │    │         Cloudflare R2       ├── Shipping
   │    │                              ├── WhatsApp
   │    │                              └── Email
   │    │
   ▼    ▼
Supabase PostgreSQL
Supabase Auth
RLS
```

### 6.3 Infrastructure Awal

Fase awal menggunakan:

- Flutter + Dart untuk application/frontend.
- Supabase PostgreSQL untuk database.
- Supabase Auth untuk authentication.
- Cloudflare R2 untuk object storage.
- Cloudflare untuk DNS/CDN.
- Vercel/Netlify atau hosting frontend yang kompatibel untuk deployment awal.

Arsitektur tidak boleh mengunci business logic ke provider tertentu.

---

## 7. Sasaran Portabilitas

Laqoo harus dirancang agar dapat berkembang melalui tahapan:

```text
MVP
Next.js + Supabase + R2
        ↓
Production
Supabase Pro + R2 + CDN
        ↓
Scale
Managed PostgreSQL / VPS + R2
        ↓
Advanced
VPS / Cloud infrastructure
        ↓
Optional
Self-hosted Edition
```

Prinsip:

- PostgreSQL-first.
- Service layer.
- Repository/data-access abstraction.
- Storage abstraction.
- Payment abstraction.
- Shipping abstraction.
- Notification abstraction.
- Jangan menyebarkan provider-specific logic ke seluruh UI.

---

# 8. Ruang Lingkup Fitur

## 8.1 Storefront Customer-Facing

### Homepage

Section dapat dikonfigurasi merchant:

- Hero Banner
- Announcement Bar
- Category Grid
- Flash Sale
- Best Sellers
- New Products
- Product Collection
- Promotional Banner
- Text
- Image
- Testimonials
- Newsletter
- Custom HTML
- Footer

### Katalog Produk

- Semua produk.
- Kategori.
- Subkategori.
- Search.
- Filter.
- Sorting.
- Pagination/infinite scroll.
- Status stok.
- Product badges.
- Promo display.

### Detail Produk

- Gallery.
- Zoom.
- Variant ukuran/warna.
- SKU.
- Stock.
- Weight.
- Quantity.
- Wishlist.
- Share.
- Description.
- Specification.
- Related products.
- Reviews.
- Add to cart.
- Buy now.
- SEO metadata.

### Cart

- Produk.
- Variant.
- Quantity.
- Harga.
- Diskon.
- Coupon.
- Estimasi ongkir.
- Grand total.
- Sticky checkout bar di mobile.

### Checkout

```text
Contact
   ↓
Shipping Address
   ↓
Shipping Method
   ↓
Payment
   ↓
Review Order
   ↓
Place Order
```

Dukungan:

- Guest checkout.
- Login checkout.
- WhatsApp number.
- Email.
- Address.
- Shipping.
- Coupon.
- Order note.

### Order & Tracking

Order status **bukan satu field tunggal**. Order memiliki tiga status independen namun saling terkait:

```text
order.status              → pending / confirmed / completed / cancelled
order.payment_status      → pending / paid / failed / refunded
order.fulfillment_status  → unfulfilled / processing / packed / shipped / delivered / cancelled
```

Alasan pemisahan ini: status pembayaran dan status pengiriman berubah secara independen dan tidak selalu sinkron. Contoh kombinasi valid:

```text
status: confirmed
payment_status: paid
fulfillment_status: processing
```

```text
status: cancelled
payment_status: paid
fulfillment_status: cancelled
```

Aturan transisi lengkap dan kombinasi yang diperbolehkan didefinisikan di `DATABASE_SCHEMA_LAQOO_v2.0.md` §24 dan wajib divalidasi di service layer — ketiga status bukan tiga state machine independen tanpa aturan.

Fitur:

- Kurir.
- Nomor resi.
- Status.
- Timeline.
- Tracking URL.

### Customer Account

- Profil.
- Alamat.
- Riwayat order.
- Wishlist.
- Kupon.
- Reviews.
- Notifications.
- Logout.

---

## 8.2 Product & Inventory Management

Merchant dapat:

- Create product.
- Edit product.
- Archive product.
- Draft product.
- Manage category.
- Manage variants.
- Manage SKU.
- Manage price.
- Manage discount.
- Manage stock.
- Set low-stock threshold.
- Manage product images.
- Set product weight.
- Set SEO title/description.
- Set product slug.

### Inventory

MVP minimal:

- Stock quantity.
- Reserved stock.
- Available stock.
- Low stock.
- Out of stock.

Inventory movement harus dapat dilacak.

---

## 8.3 Order Management

Merchant dapat:

- Melihat order.
- Filter order.
- Search order.
- Melihat detail order.
- Mengubah status sesuai permission.
- Melihat payment.
- Melihat shipping.
- Melihat customer.
- Melihat order timeline.
- Memproses refund jika provider mendukung.
- Menambahkan internal note.

### Order Status History

Setiap perubahan status harus disimpan:

```text
Order #ORD-001

10:10 Pending Payment
10:20 Paid
10:25 Processing
13:10 Packed
15:20 Shipped
10 Aug Delivered
```

---

## 8.4 Merchant Dashboard

Overview:

- Today's Sales.
- Orders.
- Customers.
- Products.
- Revenue.
- Recent orders.
- Low-stock products.
- Basic sales chart.

Modul:

```text
Dashboard
Products
Categories
Inventory
Orders
Customers
Marketing
Content
Appearance
Settings
```

---

# 9. CRM Customer

CRM harus ringan dan actionable untuk UMKM.

### Customer Profile

- Nama.
- WhatsApp.
- Email.
- Alamat.
- Total order.
- Total spending.
- Average order value.
- Last order.
- Customer since.
- Status.
- Notes.

### Customer Timeline

Contoh:

```text
Budi
│
├── Order #001
├── Order #002
├── Coupon used
├── Campaign received
└── Order #003
```

### Segmentasi Otomatis

| Segmen | Kriteria awal |
|---|---|
| VIP | Spending > Rp5 juta |
| Loyal | >10 orders |
| New Customer | First order |
| Inactive | Tidak order >90 hari |
| Potential | Pernah order, spending relatif rendah |

Kriteria harus dibuat configurable pada tahap lanjutan.

---

# 10. Marketing

### Coupon

- Percentage.
- Fixed amount.
- Minimum purchase.
- Maximum discount.
- Expiration.
- Usage limit.
- Per-customer limit.

### Promotion

- Flash sale.
- Product discount.
- Buy X Get Y.
- Free shipping.

### Campaign

Campaign dapat ditargetkan ke customer segment.

Contoh:

```text
Segment:
Customer > 3 orders

Campaign:
10% OFF

Channel:
Email / WhatsApp
```

Pengiriman campaign harus menggunakan provider abstraction.

---

# 11. Theme Customizer

Theme Customizer adalah salah satu **core differentiator** Laqoo.

### UX Desktop

```text
┌──────────────────┬───────────────────────────┐
│ SETTINGS         │                           │
│                  │       LIVE PREVIEW        │
│ Branding         │                           │
│ Colors           │       Storefront          │
│ Typography       │                           │
│ Header           │                           │
│ Navigation       │                           │
│ Homepage         │                           │
│ Footer           │                           │
│ Mobile           │                           │
└──────────────────┴───────────────────────────┘
```

### UX Mobile

```text
Settings
   ↓
Preview
```

Preview harus mendukung:

- Mobile.
- Tablet.
- Desktop.

---

## 11.1 Branding

- Logo utama.
- Logo mobile.
- Favicon.
- Primary color.
- Secondary color.
- Accent color.
- Background.
- Text.
- Border.
- Announcement bar.

---

## 11.2 Header

Merchant dapat mengatur:

- Logo position.
- Search.
- Cart.
- Account.
- Wishlist.
- Announcement bar.
- Sticky header.

---

## 11.3 Navigation Builder

Mendukung:

- Page.
- Category.
- Product.
- External URL.

Fitur:

- Add.
- Delete.
- Reorder.
- Nested menu sederhana.
- Drag and drop.
- Mobile menu.

---

## 11.4 Homepage Builder

Section-based builder.

Setiap section:

```text
☷  Section Name       ⋮
```

Fitur:

- Add.
- Delete.
- Duplicate.
- Reorder.
- Enable/disable.
- Configure.
- Device visibility.

Jenis awal:

- Hero.
- Category Grid.
- Product Collection.
- Flash Sale.
- Banner.
- Text.
- Image.
- Testimonials.
- Newsletter.
- Custom HTML.

---

## 11.5 Typography

Gunakan preset terkurasi:

- Modern.
- Elegant.
- Minimal.
- Bold.
- Classic.

Hindari terlalu banyak opsi font pada MVP.

---

## 11.6 Theme Presets

MVP:

- Minimal.
- Fashion.
- Bold.
- UMKM.

Preset dapat diterapkan lalu dikustomisasi.

---

## 11.7 Mobile Customizer

Merchant dapat mengatur:

- Bottom navigation.
- Sticky cart.
- Product columns.
- Button size.
- Mobile hero/banner.
- Mobile visibility section.

Bottom navigation maksimal 4–5 item.

---

# 12. Theme Draft, Preview & Publish

Theme tidak boleh langsung mengubah live store ketika merchant sedang melakukan editing.

Flow:

```text
Edit
 ↓
Save Draft
 ↓
Preview
 ↓
Publish
 ↓
Live Store
```

State:

```text
DRAFT
PUBLISHED
```

Preview harus menggunakan konfigurasi draft.

---

# 13. Theme Versioning

Theme harus memiliki version:

```text
Theme
   ├── v1.0
   ├── v1.1
   └── v2.0
```

Update theme tidak boleh secara otomatis menghapus customization merchant.

Struktur awal:

```text
themes
theme_versions
store_themes
theme_sections
theme_drafts
```

---

# 14. Content Management

Merchant dapat mengelola:

- Pages.
- Menus.
- Homepage sections.
- Banner.
- Basic SEO metadata.

Halaman standar:

- About.
- Contact.
- Privacy Policy.
- Terms & Conditions.
- Shipping Policy.
- Return Policy.

---

# 15. Payment

Payment harus menggunakan abstraction:

```text
PaymentService
     │
     ├── Midtrans
     ├── Xendit
     └── Other Provider
```

Flow payment:

```text
Checkout
   ↓
Payment Gateway
   ↓
Payment
   ↓
Verified Webhook
   ↓
Payment Transaction
   ↓
Order Status
```

Frontend tidak boleh menjadi sumber kebenaran status pembayaran.

Webhook wajib:

- Verify signature.
- Idempotency.
- Store raw event/reference.
- Update transaction.
- Update order.

---

# 16. Shipping

Gunakan abstraction:

```text
ShippingService
     │
     ├── J&T
     ├── JNE
     ├── SiCepat
     ├── AnterAja
     └── Aggregator
```

Fitur:

- Shipping rate.
- Courier.
- Service.
- Estimated delivery.
- Tracking.
- Resi.

Provider tidak boleh hard-coded ke order business logic.

---

# 17. Notification & WhatsApp

Channel abstraction:

```text
NotificationService
       │
       ├── Email
       ├── WhatsApp
       └── In-App
```

### 17.1 Notifikasi Pesanan

Notifikasi transactional utama:

- Order created.
- Payment pending.
- Payment received.
- Order processing.
- Order packed.
- Order shipped.
- Order delivered.
- Order cancelled.
- Refund processed jika tersedia.
- Password/account events.
- Subscription events.

### 17.2 WhatsApp Transactional Notification

Laqoo harus mendukung pengiriman notifikasi transaksi ke WhatsApp customer melalui **WhatsApp Business Platform/API resmi atau provider yang kompatibel**.

Minimum:

- Konfirmasi pesanan.
- Konfirmasi pembayaran.
- Update status pesanan.
- Informasi pesanan dikirim dan nomor resi.
- Pesanan selesai.
- Invoice pesanan.

Flow:

```text
Buyer Checkout
      ↓
Order Created
      ↓
Payment Verified
      ↓
NotificationService
      ↓
WhatsApp Provider
      ↓
Customer WhatsApp
```

### 17.3 Invoice via WhatsApp

Setelah pembayaran berhasil, sistem dapat mengirim invoice ke WhatsApp customer.

Invoice minimal berisi:

- Nama toko.
- Nomor invoice/order.
- Tanggal.
- Data customer.
- Daftar produk.
- Variant.
- Quantity.
- Subtotal.
- Discount.
- Shipping.
- Tax jika digunakan.
- Grand total.
- Payment status.
- Shipping information jika tersedia.
- Link invoice/receipt.

Invoice dapat dikirim sebagai:

1. Link invoice aman ke halaman invoice.
2. PDF invoice jika channel/provider mendukung pengiriman dokumen.

Jangan mengirim credential, secret, atau data sensitif yang tidak diperlukan melalui WhatsApp.

### 17.4 Consent & Delivery Rules

- Customer harus memberikan nomor WhatsApp yang valid.
- Penggunaan WhatsApp harus mengikuti consent/opt-in dan kebijakan WhatsApp Business Platform yang berlaku.
- Transactional messages dan marketing messages harus dibedakan.
- Campaign marketing tidak boleh otomatis menggunakan jalur transactional notification.
- Template/message category, opt-in, dan delivery status harus dapat dicatat. Status opt-in disimpan pada `customers.whatsapp_opt_in` (+ `whatsapp_opt_in_at`/`whatsapp_opt_out_at`), dan setiap perubahan consent dicatat sebagai audit trail di tabel `customer_consent_events` (lihat `DATABASE_SCHEMA_LAQOO_v2.0.md` §17).
- Campaign marketing via WhatsApp hanya boleh dikirim ke customer dengan `whatsapp_opt_in = true`. Transactional notification (order/payment/shipping) tidak memerlukan opt-in eksplisit karena merupakan bagian dari transaksi yang sudah disetujui customer.
- Jika WhatsApp gagal, order tidak boleh dianggap gagal; gunakan fallback seperti email atau in-app notification jika tersedia.

### 17.5 Notification Log

Status pengiriman:

```text
QUEUED
   ↓
SENT
   ↓
DELIVERED
   ↓
READ
```

atau:

```text
FAILED
RETRYING
```

Data minimal:

- store_id.
- customer_id.
- order_id jika terkait order.
- channel.
- message type.
- provider message ID.
- status.
- sent_at.
- delivered_at.
- read_at.
- failure reason.

Pengiriman harus menggunakan idempotency agar retry webhook/job tidak menghasilkan invoice atau notifikasi transaksi ganda.

Pengiriman WhatsApp direkomendasikan melalui queue/background job agar proses checkout dan order tidak menunggu response provider.

# 18. Custom Domain

Arsitektur harus mendukung sejak awal:

```text
tokobudi.laaqo.com
```

dan:

```text
budifashion.com
```

Data:

```text
domains
├── id
├── store_id
├── domain
├── type
├── verified
├── status
└── created_at
```

Custom domain dapat menjadi fitur premium pada tahap monetisasi.

---

# 19. Super Admin

Super Admin dapat mengelola:

### Stores

- List tenant.
- Detail store.
- Merchant.
- Status.
- Domain.
- Plan.
- Usage.
- Suspend/activate.

### Plans

- Name.
- Price.
- Billing period.
- Features.
- Usage limits.

### Subscriptions

- Active.
- Trial.
- Past due.
- Cancelled.
- Expired.

### Users

- Merchant.
- Buyer.
- Platform admin.

### System Health

- API health.
- Database health.
- Storage usage.
- Payment webhook failures.
- Shipping errors.
- Notification failures.
- Application errors.

---

# 20. SaaS Monetization

SaaS foundation dibangun sejak Phase 0, tetapi monetization diaktifkan setelah Commerce Core stabil.

Model awal:

### Starter

Rp49.000/bulan

### Business

Rp99.000/bulan

### Pro

Rp199.000/bulan

Harga merupakan baseline awal dan dapat divalidasi setelah product-market testing.

Add-on potensial:

- Custom domain.
- WhatsApp.
- Premium theme.
- Extra storage.
- Additional staff.
- Setup service.

MVP sebaiknya menggunakan **flat subscription** dan tidak menggunakan transaction fee terlebih dahulu.

---

# 21. Subscription Lifecycle

Status minimal:

```text
TRIAL
ACTIVE
PAST_DUE
GRACE_PERIOD
SUSPENDED
CANCELLED
EXPIRED
```

Contoh:

```text
Trial
 ↓
Active
 ↓
Payment Failed
 ↓
Past Due
 ↓
Grace Period
 ↓
Suspended
```

Store tidak langsung dihapus ketika subscription berhenti.

Data harus mempunyai retention policy yang jelas.

---

# 22. Database Architecture

### Core

```text
users
tenants
memberships
stores
store_settings
domains
```

`tenants` adalah SaaS isolation boundary utama. `memberships` menghubungkan `users` ke `tenants` dengan role (`owner`, `admin`, `staff`). `stores` adalah storefront milik sebuah tenant — lihat §4 dan `DATABASE_SCHEMA_LAQOO_v2.0.md`.

### Catalog

```text
products
product_variants
product_images
categories
product_categories
```

### Inventory

```text
inventory
inventory_movements
stock_reservations
```

### Identity & Customer

```text
customers
customer_addresses
customer_identities
customer_segments
customer_segment_members
```

`customer_identities` menyimpan hubungan account dengan provider identity, misalnya Google atau verified WhatsApp number, tanpa menyimpan credential provider.

### Cart & Order

```text
carts
cart_items
orders
order_items
order_addresses
order_status_history
```

### Payment & Shipping

```text
payments
payment_transactions
payment_webhooks
shipments
shipping_rates
```

### Marketing

```text
coupons
promotions
campaigns
campaign_recipients
```

### Content & Theme

```text
pages
menus
menu_items
themes
theme_versions
store_themes
theme_drafts
theme_sections
```

### Subscription

```text
plans
subscriptions
subscription_events
```

### Notification & Invoice

```text
notifications
notification_deliveries
notification_templates
invoices
invoice_items
```

### Platform

```text
audit_logs
system_events
```

Hampir seluruh data tenant harus mempunyai `store_id` dan diamankan melalui authorization + RLS.

---

# 23. Theme Data Architecture

```text
themes
├── id
├── name
├── slug
└── current_version

theme_versions
├── id
├── theme_id
├── version
└── schema

store_themes
├── store_id
├── theme_id
├── active_version_id
└── settings

theme_drafts
├── store_id
├── theme_version_id
└── settings

theme_sections
├── id
├── store_id
├── type
├── position
├── enabled
├── visibility
└── config JSON
```

`config JSON` digunakan agar section dapat berkembang tanpa migration database setiap kali jenis section baru ditambahkan.

---

# 24. Storage Architecture

Aplikasi tidak boleh memanggil provider storage secara tersebar.

Gunakan:

```text
StorageService
      ↓
Cloudflare R2
```

Folder/object convention:

```text
stores/{store_id}/
├── branding/
├── products/
├── banners/
├── pages/
└── miscellaneous/
```

Image pipeline:

```text
Original Upload
      ↓
Validation
      ↓
Resize / Optimize
      ↓
WebP / AVIF
      ↓
R2
```

Storage harus mempunyai batas ukuran dan validasi file.

---

# 25. Security Requirements

Security menjadi requirement lintas seluruh fase.

Minimal:

- Supabase RLS.
- Role Based Access Control.
- API authorization.
- Tenant isolation.
- Input validation.
- Output encoding.
- XSS protection.
- SQL injection protection.
- CSRF protection sesuai architecture.
- Rate limiting.
- Session security.
- Secure password handling.
- OAuth state/nonce validation.
- OTP rate limiting and expiration.
- Account-linking protection.
- Secret management.
- Webhook signature verification.
- Payment idempotency.
- File upload validation.
- MIME/type validation.
- File size limits.
- Audit log.
- Security headers.
- HTTPS.
- Error messages tidak membocorkan secret/internal detail.

### Tenant Isolation Testing

Harus terdapat automated tests yang memastikan:

```text
Tenant A
   X
Tenant B data
```

Tidak dapat diakses meskipun request dimanipulasi.

---

# 26. Backup & Disaster Recovery

Production harus memiliki:

- Database backup.
- Backup verification.
- Storage recovery strategy.
- Restore procedure.
- Disaster recovery documentation.

Target RPO/RTO ditentukan sebelum production scale.

---

# 27. Observability

Platform harus memiliki:

- Application logs.
- Error tracking.
- API latency.
- Database health.
- Payment webhook monitoring.
- Storage usage.
- Subscription events.
- Failed notifications.
- System health dashboard.

---

# 28. Tech Stack

Laqoo menggunakan pendekatan **Flutter-first** untuk menghasilkan pengalaman aplikasi yang cepat, smooth, touch-friendly, dan mendekati native app.

| Layer | Teknologi |
|---|---|
| Application UI | Flutter + Dart |
| State Management | Riverpod |
| Navigation | go_router |
| UI Architecture | Feature-first modular architecture |
| Design System | Custom Laqoo Design System |
| Database | Supabase PostgreSQL |
| Authentication | Supabase Auth + Google OAuth + WhatsApp OTP/provider abstraction |
| Storage | Cloudflare R2 |
| Image Processing | WebP/AVIF pipeline |
| Initial Backend/API | Supabase + server-side service layer |
| Server-side Functions | Supabase Edge Functions / compatible backend services |
| DNS/CDN | Cloudflare |
| Payment | Midtrans / Xendit |
| Shipping | Provider/aggregator abstraction |
| Email | Transactional email provider |
| WhatsApp | WhatsApp Business Platform/API/provider abstraction |

### Platform Strategy

Flutter digunakan sebagai UI/application layer utama untuk:

- Merchant App.
- Super Admin App.
- Buyer App bila native mobile app disediakan.
- Responsive web/storefront jika Flutter Web digunakan.

Untuk storefront publik yang membutuhkan SEO sangat kuat, arsitektur harus mempertimbangkan kebutuhan SEO dan dapat menggunakan rendering/web layer khusus tanpa mengubah backend/domain layer. Business logic tetap shared melalui API/service contracts.

### Performance Principle

Target UX:

> **Native-app feel, bukan sekadar responsive web.**

Prinsip:

- 60 FPS sebagai baseline UX.
- Animasi ringan dan konsisten.
- Hindari rebuild widget yang tidak diperlukan.
- Lazy loading.
- Image caching.
- Pagination/infinite scrolling.
- Skeleton loading.
- Optimistic UI hanya untuk operasi yang aman.
- Background processing untuk task berat.
- Network calls tidak boleh memblokir UI thread.
- Semua list besar menggunakan virtualized/lazy rendering.

---

# 29. Modular & Maintainable Application Architecture

Laqoo harus dibangun sebagai **modular monolith pada level business domain**, bukan sebagai satu codebase besar yang saling bergantung.

Tujuan:

- Mudah dikembangkan.
- Mudah diuji.
- Mudah di-maintain.
- Mudah mengganti provider.
- Minim regression.
- Tim/developer dapat bekerja per feature.
- Business logic tidak bercampur dengan UI.

### Architecture Layers

```text
Presentation
    ↓
Application
    ↓
Domain
    ↓
Data
    ↓
Infrastructure
```

### Feature Module

Setiap feature memiliki boundary sendiri:

```text
features/
├── auth/
├── store/
├── catalog/
├── inventory/
├── cart/
├── checkout/
├── orders/
├── customers/
├── crm/
├── marketing/
├── theme/
├── content/
├── notification/
├── invoice/
├── subscription/
└── settings/
```

Setiap module dapat memiliki:

```text
presentation/
application/
domain/
data/
```

### Dependency Rule

```text
Presentation → Application → Domain
Data → Domain
Infrastructure → Data/Domain interfaces
```

Domain tidak boleh mengimpor Flutter UI.

UI tidak boleh memanggil Supabase/R2/provider secara langsung.

### Shared Core

```text
core/
├── routing/
├── networking/
├── auth/
├── storage/
├── error/
├── logging/
├── analytics/
├── security/
├── localization/
├── design_system/
└── utils/
```

### State Management

Riverpod digunakan untuk:

- Authentication state.
- Store context.
- Product state.
- Cart state.
- Checkout state.
- Order state.
- Theme customization state.
- Subscription state.

State harus scoped agar perubahan satu feature tidak menyebabkan rebuild seluruh aplikasi.

### Flutter Performance Rules

- Gunakan `const` widget jika memungkinkan.
- Hindari `setState` pada parent tree yang besar.
- Gunakan provider/watch secara granular.
- Gunakan lazy list (`ListView.builder`, slivers).
- Cache image dan data yang sesuai.
- Hindari synchronous heavy work pada UI isolate.
- Gunakan isolate/background processing untuk pekerjaan berat.
- Hindari nested rebuild yang tidak diperlukan.
- Animasi harus menggunakan Flutter animation primitives yang efisien.
- Gunakan skeleton/loading state daripada blocking spinner untuk list/content.
- Gunakan pagination pada data besar.

# 30. Flutter Application Structure

Recommended repository structure:

```text
lib/
├── app/
│   ├── app.dart
│   ├── router/
│   ├── bootstrap/
│   └── app_config/
│
├── core/
│   ├── design_system/
│   ├── networking/
│   ├── authentication/
│   ├── storage/
│   ├── logging/
│   ├── error/
│   ├── security/
│   ├── analytics/
│   ├── localization/
│   └── utils/
│
├── features/
│   ├── auth/
│   ├── storefront/
│   ├── catalog/
│   ├── cart/
│   ├── checkout/
│   ├── orders/
│   ├── customers/
│   ├── crm/
│   ├── marketing/
│   ├── theme/
│   ├── content/
│   ├── notification/
│   ├── invoice/
│   ├── subscription/
│   └── settings/
│
├── data/
│   ├── repositories/
│   └── datasources/
│
└── main.dart
```

Backend/domain services remain independent from Flutter UI.

# 31. UX & Design Principles

## Storefront

- Mobile-first.
- Clean.
- Premium.
- Conversion-oriented.
- Fast loading.
- Touch-friendly.
- Sticky actions di mobile.
- Tidak terasa seperti dashboard.

Mobile structure:

```text
Header
↓
Hero
↓
Categories
↓
Products
↓
Promotion
↓
Products
↓
Content
↓
Footer
↓
Bottom Navigation
```

Desktop menggunakan komponen dan content structure yang sama dengan responsive layout.

## Merchant Dashboard

Boleh lebih information-dense.

Tetap:

- Responsive.
- Touch-friendly.
- Bisa digunakan dari HP.
- Navigation jelas.
- Form sederhana.

---

# 32. Onboarding Merchant

Flow target:

```text
Register
   ↓
Create Store
   ↓
Choose Store Name
   ↓
Choose Subdomain
   ↓
Choose Theme Preset
   ↓
Upload Logo
   ↓
Add First Product
   ↓
Configure Basic Settings
   ↓
Preview Store
   ↓
Publish
   ↓
Store Live
```

Target:

> Merchant dapat membuat toko live dalam waktu kurang dari satu hari.

---

# 33. Roadmap Pengembangan

Penomoran fase berikut adalah **satu-satunya urutan implementasi kanonik** dan digunakan identik di `MASTER_IMPLEMENTATION_PROMPT_LAQOO_v2.0.md` §34. Kedua dokumen tidak boleh berbeda urutan — jika salah satu direvisi, dokumen yang lain wajib diperbarui bersamaan.

Theme System dipindahkan lebih awal (Phase 1, digabung dengan Merchant/Store Onboarding) karena Theme Customizer adalah core differentiator produk (lihat §1). Namun hanya **Theme Foundation** yang masuk Phase 1 — Advanced Theme Customizer (navigation builder penuh, mobile customizer, rollback) baru disempurnakan di Phase 6 setelah Commerce, CRM, dan WhatsApp stabil, agar Phase 1 tidak menjadi terlalu besar.

## Phase 0 — SaaS & Platform Foundation

Output:

- Flutter project foundation.
- Modular architecture foundation.
- Design system foundation.
- Authentication (email/password, Google Sign-In, WhatsApp OTP foundation).
- Secure account linking.
- User roles.
- RLS.
- RBAC.
- Basic Super Admin.
- Security foundation.
- Service/repository structure.

## Phase 1 — Merchant Onboarding, Store & Theme Foundation

Output:

- `MerchantOnboardingService` (lihat `MERCHANT_ONBOARDING_LAQOO_v2.0.md`).
- Dynamic tenant/store/domain provisioning (tidak ada ID hardcoded).
- Store resolver (subdomain + custom domain).
- Store settings.
- Theme presets (platform data).
- Theme tokens (colors, typography, layout).
- Theme assignment saat onboarding.
- Basic branding customization.
- Preview foundation (belum full customizer).

## Phase 2 — Catalog & Inventory

Output:

- Storefront shell.
- Products.
- Categories.
- Variants.
- Inventory (on hand/reserved/available).
- Inventory movements.

## Phase 3 — Commerce

Output:

- Customers.
- Cart.
- Checkout.
- Orders (status/payment_status/fulfillment_status).
- Payment gateway + webhook.
- Shipping + tracking.
- Invoice.
- Basic merchant dashboard.

## Phase 4 — CRM & Marketing

Output:

- Customer profile.
- Customer timeline.
- Segmentation.
- Notes.
- Coupons.
- Promotions.
- Campaign foundation.
- Basic analytics.

## Phase 5 — WhatsApp & Notification

Output:

- WhatsApp connection.
- WhatsApp templates.
- WhatsApp transactional notification (order/payment/shipping/invoice).
- WhatsApp consent/opt-in tracking.
- Email.
- In-app notifications.
- Notification delivery log.
- Notification retry/queue.

## Phase 6 — Advanced Theme Customizer

Output:

- Full navigation builder.
- Homepage section library lengkap.
- Footer customizer.
- Mobile customizer.
- Live preview lintas device.
- Draft/Publish penuh.
- Theme versioning + rollback.

## Phase 7 — Monetization & SaaS Operations

Output:

- Plans.
- Trial.
- Subscription.
- Billing.
- Usage limits (tenant-level quota — lihat §21).
- Custom domains sebagai add-on premium.
- Merchant subscription management.
- Super Admin billing management.
- Suspension/grace-period workflow.

## Phase 8 — Super Admin & Platform Operations

Output:

- Store/tenant management penuh.
- User management.
- Plan management.
- Subscription management.
- System health dashboard.
- Audit log viewer.

## Phase 9 — Scale & Portability

Output:

- Managed PostgreSQL/VPS migration.
- Redis where necessary.
- CDN optimization.
- Advanced monitoring.
- Cost optimization.
- Optional self-hosted edition.

---

# 34. Success Metrics

| Metric | Target Awal |
|---|---|
| Signup → Store created | < 10 menit |
| Signup → Store live | < 1 hari |
| Merchant completes first product | > 70% |
| Merchant publishes store | > 60% |
| Merchant uses Theme Customizer | > 60% |
| Merchant changes branding | > 50% |
| Checkout completion | Ditetapkan setelah baseline |
| Merchant retention M3 | Ditetapkan setelah baseline |
| Support tickets terkait setup | Terus menurun setelah onboarding diperbaiki |

Target dapat direvisi berdasarkan data production.

---

# 35. Risiko & Mitigasi

| Risiko | Mitigasi |
|---|---|
| RLS/tenant isolation bocor | Automated RLS tests + API authorization + audit |
| Theme Customizer terlalu kompleks | Preset + section-based builder + schema JSON |
| Merchant kesulitan onboarding | Setup wizard + template + demo content |
| Provider lock-in | Service/provider abstraction |
| Biaya storage meningkat | R2 + image optimization + usage limits |
| Payment webhook bermasalah | Signature verification + idempotency + monitoring |
| Customer membatalkan subscription | Grace period + retention workflow |
| Database berkembang terlalu cepat | Indexing + query monitoring + archival strategy |
| Theme update merusak customization | Theme versioning + draft/publish |
| Server/infrastructure gagal | Backup + restore procedure + monitoring |

---

# 36. Pricing & Business Model — Initial Direction

Model utama:

**Subscription SaaS**

Contoh baseline:

```text
STARTER
Rp49.000 / bulan

BUSINESS
Rp99.000 / bulan

PRO
Rp199.000 / bulan
```

Add-on:

- Custom Domain.
- WhatsApp.
- Premium Theme.
- Extra Storage.
- Additional Staff.
- Setup Service.

Pada tahap awal, gunakan **flat subscription**.

Transaction fee tidak menjadi model utama sampai ada alasan bisnis dan data yang cukup.

---

# 37. Open Questions

Hal yang tetap perlu divalidasi sebelum production:

1. Harga final tiap plan.
2. Durasi trial.
3. Feature limits tiap plan.
4. Custom domain masuk plan mana.
5. Payment gateway utama.
6. Shipping provider/aggregator utama.
7. WhatsApp provider/API model.
8. Storage limit per plan.
9. Product limit per plan.
10. Apakah merchant dapat memiliki staff tambahan pada plan tertentu.
11. Retention period data setelah subscription expired.
12. Target RPO/RTO production.
13. Apakah self-hosted edition akan dijual setelah SaaS mendapatkan product-market fit.
14. Provider WhatsApp Business Platform/API resmi yang digunakan.
15. Apakah WhatsApp OTP authentication dan WhatsApp transactional notification menggunakan provider yang sama.
16. Kebijakan opt-in/consent dan template message WhatsApp yang akan digunakan.

---

# 38. Definition of Done — Prinsip Umum

Fitur dianggap selesai jika:

- UI responsive.
- Mobile-first requirement terpenuhi.
- Authorization diterapkan.
- RLS diterapkan jika menyentuh tenant data.
- Validation tersedia.
- Error state tersedia.
- Loading state tersedia.
- Empty state tersedia.
- Audit/logging tersedia jika relevan.
- Automated tests untuk business-critical flow.
- Tidak membocorkan data tenant lain.
- Tidak menyimpan secret di client.
- Dokumentasi teknis tersedia untuk bagian penting.
- Tidak mengunci business logic pada provider tertentu tanpa abstraction.

---

## 39. Dokumentasi Turunan

PRD ini menjadi sumber requirement produk. Dokumen berikut adalah **Architecture Baseline v2.0** — satu paket dokumen yang konsisten dan menjadi source of truth tunggal untuk implementasi:

```text
/docs
├── PRD_LAQOO_v2.0.md
├── BLUEPRINT_LAQOO_v2.0.md
├── ARCHITECTURE_LAQOO_v2.0.md
├── MERCHANT_ONBOARDING_LAQOO_v2.0.md
├── DATABASE_SCHEMA_LAQOO_v2.0.md
├── API_SPEC_LAQOO_v2.0.md
├── THEME_SYSTEM_LAQOO_v2.0.md
├── UI_UX_DESIGN_BRIEF_LAQOO_v2.0.md
├── SECURITY_LAQOO_v2.0.md
├── DEVELOPMENT_RULES_LAQOO_v2.0.md
└── MASTER_IMPLEMENTATION_PROMPT_LAQOO_v2.0.md
```

Urutan baca wajib (identik dengan `DEVELOPMENT_RULES_LAQOO_v2.0.md` §2):

```text
PRD
 ↓
Blueprint
 ↓
Architecture
 ↓
Merchant Onboarding
 ↓
Database Schema
 ↓
API Spec
 ↓
Theme System
 ↓
UI/UX Design Brief
 ↓
Security
 ↓
Development Rules
 ↓
Master Implementation Prompt
```

`MERCHANT_ONBOARDING` sengaja diletakkan sebelum `DATABASE_SCHEMA` dan `API_SPEC` karena ia menjelaskan **bagaimana tenant/store dibuat**, yang kemudian tercermin langsung dalam desain tabel dan endpoint provisioning. `UI_UX_DESIGN_BRIEF` diletakkan setelah `THEME_SYSTEM` karena mengonsumsi schema tema yang sudah didefinisikan, dan sebelum `SECURITY`/`DEVELOPMENT_RULES` karena kedua dokumen tersebut mengatur implementasi yang aman untuk seluruh permukaan produk termasuk UI ini.

---

**Dokumen ini adalah PRD produk, bukan technical implementation specification.** Keputusan detail seperti schema SQL final, endpoint API, component architecture, deployment topology, dan migration procedure diturunkan dalam dokumen teknis pada paket yang sama.

# 40. Dynamic Merchant / Tenant Onboarding (Mandatory)

Merchant creation adalah core SaaS capability dan **tidak boleh pernah** memerlukan perubahan source code. Produk mewajibkan self-service merchant registration, dynamic tenant creation, automatic owner membership, dynamic store provisioning, dynamic subdomain provisioning, dynamic subscription/plan assignment, dynamic theme preset assignment, default store configuration provisioning, onboarding status/recovery, duplicate onboarding protection, dan kesiapan multi-store di masa depan.

Kebijakan awal adalah `1 User → 1 Tenant → 1 Store`, tetapi arsitektur database dan service **wajib** mendukung `1 Tenant → Multiple Stores` tanpa rewrite. UUID tenant/store/plan/theme milik merchant tertentu tidak boleh pernah di-hardcode. Detail lengkap flow provisioning ada di `MERCHANT_ONBOARDING_LAQOO_v2.0.md`.
