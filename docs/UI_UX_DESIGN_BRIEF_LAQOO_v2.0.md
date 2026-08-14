# LAQOO — FULL UI/UX DESIGN BRIEF

**Version:** 2.0  
**Status:** Architecture Baseline v2.0 — Consolidated, Consistent Source of Truth  
**Product:** Laqoo  
**Scope:** Merchant App, Customer Storefront, Theme Customizer  
**Primary Target:** Mobile-first Flutter, responsive desktop, native-like experience

This document is part of the Laqoo Architecture Baseline v2.0 reading order (`DEVELOPMENT_RULES_LAQOO_v2.0.md` §2), positioned **after `THEME_SYSTEM_LAQOO_v2.0.md` and before `SECURITY_LAQOO_v2.0.md`** — UI/UX decisions here consume the theme schema and data model already defined, and precede security/development rules since those govern how everything (including this UI) gets implemented safely.

## 1. DESIGN VISION

Laqoo harus terasa seperti aplikasi commerce modern, bukan website desktop yang diperkecil.

Prinsip:
- Mobile-first
- Native-like
- Fast and smooth
- Simple
- Clean
- Conversion-focused
- Consistent
- Accessible

Target device:
- Mobile: 390×844
- Tablet: 768×1024
- Desktop: 1440×900

These targets are identical to `DEVELOPMENT_RULES_LAQOO_v2.0.md` §14 "Responsive Design" and `MASTER_IMPLEMENTATION_PROMPT_LAQOO_v2.0.md` §25 "Responsive UI" — keep all three synchronized if targets change.

## 2. TWO PRIMARY EXPERIENCES

```text
Merchant App       → mengelola bisnis
Customer Storefront → berbelanja
```

Theme Customizer menghubungkan keduanya:

```text
Merchant Customizer
        ↓
Theme Configuration
        ↓
Customer Storefront
```

## 3. CUSTOMER STOREFRONT

Primary navigation:

```text
Home
Shop
Cart
Account
```

Secondary destinations:
- Search
- Category
- Product Detail
- Wishlist
- Checkout
- Order Confirmation
- Order Tracking
- Notifications
- Coupons
- Pages

### Mobile Bottom Navigation

Bottom navigation adalah navigasi utama storefront mobile.

```text
┌─────────────────────────────────────┐
│             Storefront              │
├─────────────────────────────────────┤
│  Home    Shop    Cart    Account    │
└─────────────────────────────────────┘
```

Rules:
- 4 primary items secara default — konsisten dengan batas maksimal 4–5 item di `BLUEPRINT_LAQOO_v2.0.md` §54 "Mobile-First Rules".
- Cart menampilkan badge jumlah item.
- Active state harus jelas.
- Touch target minimal 44×44 px.
- Respect safe area.
- Tidak menutupi konten.
- Tidak diganti hamburger menu pada mobile.
- Secondary destinations berada di halaman/header/menu sesuai konteks.
- Merchant hanya dapat mengustomisasi label/icon dari allowlist dan tidak dapat membuat unlimited items.

## 4. STOREFRONT HEADER

Home:

```text
Logo        Search        Cart
```

Inner pages:

```text
← Back       Page Title       Action
```

Header harus compact.

## 5. HOME

Recommended structure:

```text
Header
Announcement
Hero
Categories
Featured Products
Flash Sale
Promotional Banner
Product Collection
Social Proof
Footer
```

Section dapat dikelola Theme System: add, edit, reorder, enable/disable, duplicate, delete. Section list ini adalah rendering default; jenis section dan schema-nya mengikuti `THEME_SYSTEM_LAQOO_v2.0.md` §14 "Section Types" dan disimpan sebagai `config_json.sections[]` per `DATABASE_SCHEMA_LAQOO_v2.0.md` §42.

## 6. SHOP / PRODUCT LISTING

Mobile:
```text
Title
Filter / Sort
2-column Product Grid
```

Desktop:
```text
Breadcrumb
Title
Filter Sidebar
Product Grid
```

Product card:
```text
Image
Badge
Wishlist
Product Name
Rating
Price
Discount
```

## 7. PRODUCT DETAIL

```text
Gallery
Product Name
Rating
Price
Discount
Variant
Quantity
Description
Shipping
Reviews
Related Products
```

Mobile dapat menggunakan sticky purchase action:

```text
Add to Cart       Buy / Checkout
```

## 8. CART

```text
Cart Items
Coupon
Shipping Estimate
Order Summary
Checkout CTA
```

Empty state harus memiliki CTA `Mulai Belanja`.

## 9. CHECKOUT

```text
Contact
Address
Shipping
Items
Coupon
Payment
Order Summary
Place Order
```

Gunakan progressive disclosure; jangan membuat satu form panjang yang melelahkan. Server tetap menjadi sumber kebenaran untuk harga/stok/ongkir/total sesuai `API_SPEC_LAQOO_v2.0.md` §59 "Transaction Boundaries" — UI ini hanya mengatur presentasi, bukan validasi otoritatif.

## 10. ORDER TRACKING

```text
Order Placed
    ●
Payment Confirmed
    ●
Processing
    ●
Packed
    ●
Shipped
    ●
Delivered
```

Status harus berasal dari backend.

**Catatan rekonsiliasi:** tampilan di atas adalah **timeline gabungan customer-facing**, bukan representasi langsung dari satu enum database. Order memiliki tiga status field independen (`status`/`payment_status`/`fulfillment_status` — lihat `DATABASE_SCHEMA_LAQOO_v2.0.md` §24 dan `BLUEPRINT_LAQOO_v2.0.md` §16). Mapping tampilan ke data:

```text
Order Placed        → order.status = pending (order dibuat)
Payment Confirmed   → order.payment_status = paid
Processing          → order.fulfillment_status = processing
Packed              → order.fulfillment_status = packed
Shipped             → order.fulfillment_status = shipped
Delivered           → order.fulfillment_status = delivered (order.status = completed)
```

Timeline dirender dari `order_events`/`order_status_history`, bukan dari satu kolom status tunggal. Jangan menganggap enam label ini sebagai nilai enum `order.status` yang valid.

## 11. CUSTOMER ACCOUNT

```text
Profile
Orders
Wishlist
Addresses
Notifications
Coupons
Help
Legal
```

## 12. MERCHANT APP

Primary mobile navigation:

```text
Dashboard
Orders
Products
More
```

```text
┌─────────────────────────────────────┐
│             Dashboard               │
├─────────────────────────────────────┤
│ Home    Orders   Products    More   │
└─────────────────────────────────────┘
```

`More` membuka modul seperti:
- Inventory
- Customers
- CRM
- Marketing
- WhatsApp
- Theme
- Analytics
- Billing
- Store Settings

Jangan memasukkan semua modul ke bottom navigation. Modul-modul di atas tetap dapat diakses langsung via route penuh (`go_router`) di desktop/tablet sesuai `BLUEPRINT_LAQOO_v2.0.md` §53 "Flutter Navigation Blueprint" — pengelompokan ke `More` adalah keputusan navigasi mobile, bukan perubahan struktur route.

## 13. MERCHANT DASHBOARD

```text
Store Selector
Notifications
Profile

Sales Summary
Orders
Revenue
Customers

Recent Orders
Top Products
Quick Actions
```

Quick actions:
- Add Product
- View Orders
- Create Promo
- Customize Store

## 14. PRODUCT MANAGEMENT

```text
Search
Filter
Sort
Product List
```

Actions:
- Add
- Edit
- Duplicate
- Archive
- Delete

Editor:
```text
Basic Info
Images
Pricing
Variants
Inventory
Shipping
SEO
Status
```

## 15. ORDERS

Order list:
```text
Search
Filter
Status Tabs
Order Cards
```

Status Tabs merujuk pada kombinasi `status`/`payment_status`/`fulfillment_status` (lihat §10 di atas), bukan satu field tunggal — filter UI dapat menampilkan tab gabungan seperti "Menunggu Pembayaran", "Diproses", "Dikirim", "Selesai" yang di-map ke kombinasi field yang sesuai.

Order detail:
```text
Customer
Items
Payment
Shipping
Timeline
Invoice
Actions
```

## 16. CUSTOMERS / CRM

Customer list:
```text
Search
Segment
Customer
Orders
Total Spend
Last Order
```

Customer detail:
```text
Profile
Order History
Timeline
Notes
Segments
WhatsApp
```

CRM:
```text
Segments
Customer Timeline
Notes
Campaigns
Automation
```

## 17. WHATSAPP CENTER

```text
Connection
Templates
Messages
Campaigns
Usage
```

Campaign flow:
```text
Audience
Template
Schedule
Preview
Send
Results
```

Audience untuk campaign hanya boleh menyertakan customer dengan `whatsapp_opt_in = true` sesuai `DATABASE_SCHEMA_LAQOO_v2.0.md` §17 dan `SECURITY_LAQOO_v2.0.md` §18 — UI harus menampilkan status opt-in pada langkah Audience, bukan hanya memfilter secara silent.

## 18. THEME CUSTOMIZER

Desktop:

```text
┌──────────────────┬─────────────────────────────┐
│ Settings         │                             │
│ Branding         │        LIVE PREVIEW         │
│ Colors           │                             │
│ Typography       │        Storefront           │
│ Header           │                             │
│ Navigation       │                             │
│ Homepage         │                             │
│ Product          │                             │
│ Footer           │                             │
│ Mobile           │                             │
└──────────────────┴─────────────────────────────┘
```

Mobile:
```text
Live Preview
 ↓
Edit
 ↓
Bottom Sheet
 ↓
Setting
```

Controls:
- Branding
- Colors
- Typography
- Header
- Navigation
- Homepage
- Product
- Footer
- Mobile
- SEO

Grup kontrol ini identik dengan `THEME_SYSTEM_LAQOO_v2.0.md` §28 "Customizer Navigation" — jangan menambah/mengurangi grup di salah satu dokumen tanpa memperbarui yang lain.

Homepage section manager supports drag, edit, duplicate, hide, delete.

Preview:
```text
Mobile
Tablet
Desktop
```

Publish:
```text
Edit → Autosave Draft → Preview → Validate → Publish → New Immutable Version
```

Flow ini merepresentasikan `theme_drafts` (autosave) → validasi → `theme_versions` baru yang immutable, persis seperti `DATABASE_SCHEMA_LAQOO_v2.0.md` §42-43 dan `THEME_SYSTEM_LAQOO_v2.0.md` §33 "Publish Flow".

## 19. STORE SETTINGS

```text
Store Profile
Domain
Contact
Business Information
Shipping
Payment
Notifications
SEO
Social
```

Sensitive provider settings must be separated from visual settings.

`Domain` di sini menampilkan subdomain default (dibuat otomatis oleh `DomainService` saat onboarding — lihat `MERCHANT_ONBOARDING_LAQOO_v2.0.md`) dan custom domain opsional; merchant tidak dapat menghapus subdomain default.

## 20. BILLING & ANALYTICS

Billing:
```text
Current Plan
Usage
Features
Invoices
Payment Method
Upgrade
Downgrade
```

Usage di sini merefleksikan `subscription_usage` yang dihitung di level tenant (lihat `DATABASE_SCHEMA_LAQOO_v2.0.md` §49), bukan per store — konsisten dengan kebijakan MVP `1 Tenant = 1 Store`.

Analytics:
```text
Revenue
Orders
Customers
Conversion
Top Products
```

## 21. FILTER / SORT / SHEET PATTERN

Mobile:
```text
Search
Filter
Sort
Bottom Sheet
```

Desktop:
```text
Search
Filter Bar / Sidebar
Sort
```

Mobile should prefer bottom sheets for filters, sort, selectors, and quick actions. Complex workflows use full-screen pages.

## 22. COMPONENT LIBRARY

Required reusable components:

```text
AppBar
BottomNavigation
Button
IconButton
TextField
SearchField
Card
ProductCard
OrderCard
StatusBadge
Avatar
Chip
FilterSheet
Modal
BottomSheet
Snackbar
Skeleton
EmptyState
ErrorState
LoadingIndicator
Price
QuantityStepper
SectionHeader
```

`StatusBadge` must support rendering all three order status dimensions (§10) without hardcoding label strings per screen — drive labels from a shared status-mapping table, not ad hoc per-page logic.

## 23. DESIGN TOKENS

Categories:

```text
Color
Typography
Spacing
Radius
Elevation
Icon Size
Touch Target
Animation
```

Initial spacing scale:

```text
4  8  12  16  20  24  32  40  48  64
```

Theme configuration must map into Laqoo Design System tokens rather than bypassing them.

## 24. STATES

Important screens must define where applicable:

```text
Default
Loading
Empty
Error
Success
Disabled
Long Content
```

Never leave users with a blank screen.

## 25. ACCESSIBILITY

- Touch target ≥44px.
- Sufficient contrast.
- Semantic labels.
- Accessible icon buttons.
- Focus states.
- Text scaling.
- Do not rely only on color.

## 26. MOTION

Use animation to communicate state:

```text
Fade
Scale
Slide
Shared Transition
Skeleton
```

Avoid excessive decoration. Prioritize smoothness.

## 27. PERFORMANCE UX

- Immediate interaction feedback.
- Lazy loading.
- Optimized images.
- Skeletons.
- Minimal rebuilds.
- Cached appropriate data.
- No unnecessary blocking.
- Optimistic updates only when safe.

## 28. FIGMA DELIVERABLES

```text
01 Foundations
02 Design Tokens
03 Components
04 Customer Storefront
05 Merchant Dashboard
06 Products
07 Orders
08 Customers / CRM
09 WhatsApp
10 Theme Customizer
11 Billing
12 Analytics
13 States
14 Responsive Desktop
15 Prototype
```

Critical journeys should be prototyped end-to-end.

## 29. DEFINITION OF DONE

UI/UX baseline is complete when:
- Customer mobile storefront has bottom navigation.
- Merchant mobile app has contextual bottom navigation.
- Desktop layouts are defined.
- Responsive behavior is defined.
- Theme Customizer is defined.
- Design tokens and component library exist.
- Loading/empty/error states exist.
- Commerce journeys are designed.
- Merchant journeys are designed.
- Figma components use consistent variants.
- Critical flows are prototyped.

## 30. FINAL PRINCIPLE

> **The customer should be able to shop comfortably with one hand, while the merchant should be able to run the store with minimal cognitive load.**
