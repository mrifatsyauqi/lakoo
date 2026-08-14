# LAAQO — THEME SYSTEM

**Version:** 2.0  
**Status:** Architecture Baseline v2.0 — Consolidated, Consistent Source of Truth  
**Product:** Laaqo  
**Purpose:** Define the architecture, data model, customization rules, rendering strategy, versioning, preview, and publishing flow for the Laaqo Store Theme System.

---

## 1. PURPOSE

Laaqo Theme System memungkinkan merchant mengubah tampilan storefront tanpa mengubah source code aplikasi.

Target pengalaman:

> **Semudah WordPress Customizer, tetapi lebih terstruktur, aman, cepat, dan cocok untuk Flutter/web storefront.**

Theme System harus mendukung:

- Branding
- Logo
- Colors
- Typography
- Header
- Navigation
- Homepage sections
- Product listing
- Product detail
- Footer
- Mobile layout
- Desktop layout
- Theme presets
- Draft
- Preview
- Publish
- Versioning

---

# 2. CORE PRINCIPLES

1. Theme harus data-driven.
2. Theme configuration tidak boleh hardcoded per merchant.
3. Draft tidak boleh langsung mengubah storefront live.
4. Published version harus immutable.
5. Theme schema harus versioned.
6. Semua customization harus menggunakan design tokens.
7. Merchant tidak boleh memasukkan arbitrary code yang membahayakan platform.
8. Theme rendering harus ringan.
9. Mobile-first.
10. Theme system harus mudah dikembangkan tanpa rewrite.
11. Component capability harus dibatasi oleh schema.
12. Invalid configuration tidak boleh membuat storefront crash.

---

# 3. THEME ARCHITECTURE

```text
Merchant
   ↓
Theme Customizer
   ↓
Theme Editor State
   ↓
Theme Configuration
   ↓
Validation
   ↓
Draft Version
   ↓
Preview Renderer
   ↓
Publish
   ↓
Immutable Published Version
   ↓
Storefront Renderer
```

---

# 4. THEME STRUCTURE

Theme terdiri dari:

```text
Theme
├── Metadata
├── Branding
├── Colors
├── Typography
├── Layout
├── Header
├── Navigation
├── Homepage
├── Product
├── Cart
├── Checkout
├── Footer
├── Mobile
└── SEO
```

Tidak semua property harus tersedia pada semua theme preset.

---

# 5. THEME METADATA

```json
{
  "id": "theme-id",
  "name": "Fashion",
  "preset": "fashion",
  "schema_version": 1,
  "status": "draft"
}
```

Metadata minimal:

```text
id
name
preset
schema_version
status
created_at
updated_at
```

---

# 6. BRANDING

Configuration:

```json
{
  "branding": {
    "store_name": "Toko Saya",
    "logo": {
      "desktop": "...",
      "mobile": "...",
      "favicon": "..."
    },
    "social_links": {
      "instagram": "...",
      "tiktok": "...",
      "facebook": "..."
    }
  }
}
```

Support:

- Store name
- Desktop logo
- Mobile logo
- Favicon
- Social links

---

# 7. COLOR SYSTEM

Theme colors harus semantic.

```json
{
  "colors": {
    "primary": "#...",
    "primary_dark": "#...",
    "secondary": "#...",
    "accent": "#...",
    "background": "#...",
    "surface": "#...",
    "text_primary": "#...",
    "text_secondary": "#...",
    "border": "#...",
    "success": "#...",
    "warning": "#...",
    "error": "#..."
  }
}
```

Theme components harus menggunakan semantic tokens, bukan hardcoded color.

---

# 8. TYPOGRAPHY

```json
{
  "typography": {
    "font_family": "Inter",
    "heading": {
      "weight": 700
    },
    "body": {
      "weight": 400
    },
    "button": {
      "weight": 600
    }
  }
}
```

Typography harus menyediakan:

- Font family
- Heading style
- Body style
- Button style
- Price style
- Caption style

Font options harus berasal dari allowlist.

Jangan mengizinkan arbitrary remote fonts tanpa validasi.

---

# 9. LAYOUT TOKENS

Theme dapat mengontrol:

```text
container_width
page_padding
section_spacing
card_radius
button_radius
input_radius
grid_gap
```

Contoh:

```json
{
  "layout": {
    "container_width": 1200,
    "page_padding": 16,
    "section_spacing": 48,
    "card_radius": 12,
    "grid_gap": 16
  }
}
```

---

# 10. HEADER

Configuration:

```json
{
  "header": {
    "sticky": true,
    "show_search": true,
    "show_cart": true,
    "show_account": true,
    "show_wishlist": true,
    "announcement": {
      "enabled": true,
      "text": "Gratis ongkir hari ini"
    }
  }
}
```

Merchant dapat mengatur:

- Logo
- Search
- Cart
- Account
- Wishlist
- Announcement
- Sticky header

---

# 11. NAVIGATION

Navigation menu harus menggunakan menu entities dari database.

Theme menentukan:

- Position
- Style
- Visibility
- Mobile behavior

Menu items tetap dikelola melalui Menu Management.

---

# 12. HOMEPAGE SECTION SYSTEM

Homepage menggunakan section-based architecture.

```text
Homepage
├── Announcement
├── Hero
├── Categories
├── Product Collection
├── Flash Sale
├── Banner
├── Text
├── Image
├── Testimonials
├── Newsletter
└── Custom Content
```

Merchant dapat:

- Add
- Remove
- Reorder
- Enable/disable
- Duplicate
- Edit

---

# 13. SECTION SCHEMA

Setiap section:

```json
{
  "id": "section-123",
  "type": "hero",
  "enabled": true,
  "order": 1,
  "visibility": {
    "mobile": true,
    "tablet": true,
    "desktop": true
  },
  "settings": {}
}
```

Required:

```text
id
type
enabled
order
visibility
settings
```

---

# 14. SECTION TYPES

Initial allowlist:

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

New section types can be added through future schema versions.

---

# 15. HERO SECTION

Configuration:

```json
{
  "type": "hero",
  "settings": {
    "title": "Koleksi Terbaru",
    "subtitle": "Temukan produk favorit Anda",
    "image": "...",
    "mobile_image": "...",
    "cta_label": "Belanja Sekarang",
    "cta_url": "/shop",
    "alignment": "center",
    "overlay": 0.2
  }
}
```

Support:

- Title
- Subtitle
- Desktop image
- Mobile image
- CTA
- Link
- Alignment
- Overlay

---

# 16. PRODUCT COLLECTION

Configuration:

```json
{
  "type": "product_collection",
  "settings": {
    "title": "Produk Terlaris",
    "source": "best_sellers",
    "limit": 8,
    "columns_mobile": 2,
    "columns_desktop": 4
  }
}
```

Sources may include:

```text
manual
best_sellers
new_arrivals
category
discounted
```

---

# 17. CATEGORY GRID

Configuration:

```json
{
  "type": "category_grid",
  "settings": {
    "title": "Kategori",
    "category_ids": [],
    "columns_mobile": 2,
    "columns_desktop": 6
  }
}
```

Category data should be resolved from the store catalog.

---

# 18. FLASH SALE

Support:

- Product selection
- Discount
- Start time
- End time
- Countdown
- CTA

The theme renders campaign state but business validation remains server-side.

---

# 19. TESTIMONIALS

Configuration:

```json
{
  "type": "testimonials",
  "settings": {
    "title": "Kata Pelanggan",
    "items": []
  }
}
```

Testimonials should support:

- Name
- Avatar
- Text
- Rating
- Optional product reference

---

# 20. FOOTER

Support:

- Logo
- Store description
- Navigation
- Contact
- Social links
- Payment information
- Copyright
- Legal links

Footer should be responsive.

---

# 21. PRODUCT LISTING THEME SETTINGS

Allow:

```text
Grid columns
Card style
Image ratio
Show rating
Show discount
Show wishlist
Show stock
Price style
Pagination style
```

Do not allow merchant configuration that breaks the core storefront contract.

---

# 22. PRODUCT DETAIL THEME SETTINGS

Allow:

```text
Gallery layout
Image ratio
Price style
Variant selector style
Quantity selector
Sticky purchase action
Review display
Related products
```

Business functionality remains controlled by application logic.

---

# 23. CART & CHECKOUT THEME SETTINGS

Theme may control:

- Visual style
- Spacing
- Button appearance
- Summary layout
- Section ordering where supported

Theme must NOT control:

- Payment validation
- Order totals
- Inventory logic
- Authorization
- Security

---

# 24. MOBILE CONFIGURATION

Mobile-first configuration:

```json
{
  "mobile": {
    "bottom_navigation": true,
    "sticky_cart": true,
    "product_columns": 2,
    "compact_header": true
  }
}
```

Desktop and mobile visibility must be configurable per section.

---

# 25. DEVICE VISIBILITY

Every section may have:

```json
{
  "visibility": {
    "mobile": true,
    "tablet": true,
    "desktop": true
  }
}
```

A hidden section must not unnecessarily load expensive assets.

---

# 26. THEME PRESETS

Initial presets:

```text
Minimal
Fashion
Bold
UMKM
```

Each preset defines:

- Color tokens
- Typography
- Layout
- Component defaults
- Section defaults

Preset application creates a draft.

It must not overwrite published theme immediately.

---

# 27. THEME CUSTOMIZER UX

Desktop:

```text
┌────────────────────┬──────────────────────────┐
│ CUSTOMIZATION      │       LIVE PREVIEW       │
│                    │                          │
│ Branding           │       Storefront         │
│ Colors             │                          │
│ Typography         │                          │
│ Header             │                          │
│ Navigation         │                          │
│ Homepage           │                          │
│ Product            │                          │
│ Footer             │                          │
│ Mobile             │                          │
└────────────────────┴──────────────────────────┘
```

Mobile editor may use:

```text
Editor
 ↓
Bottom Sheet
 ↓
Setting
 ↓
Live Preview
```

---

# 28. CUSTOMIZER NAVIGATION

Main groups:

```text
Branding
Colors
Typography
Header
Navigation
Homepage
Product
Footer
Mobile
SEO
```

Keep the number of top-level groups manageable.

---

# 29. SECTION EDITOR UX

Each section must support:

```text
Drag
Edit
Duplicate
Visibility
Delete
```

Use confirmation for destructive deletion when needed.

---

# 30. LIVE PREVIEW

Preview must update from draft configuration.

Flow:

```text
Change Setting
 ↓
Update Draft State
 ↓
Validate
 ↓
Render Preview
```

Preview should not require publishing.

---

# 31. PREVIEW MODES

Provide:

```text
Mobile
Tablet
Desktop
```

Preview should use the same rendering engine/schema as the storefront wherever practical.

This reduces mismatch between editor and production.

---

# 32. DRAFT SYSTEM

Theme states:

```text
Draft
Published
Archived
```

Draft can be edited freely.

Published version is immutable.

---

# 33. PUBLISH FLOW

```text
Edit
 ↓
Validate
 ↓
Preview
 ↓
Publish Confirmation
 ↓
Create Immutable Version
 ↓
Set Current Published Version
 ↓
Storefront Cache Invalidation
```

Publish must be atomic from the merchant's perspective.

---

# 34. VALIDATION

Validate:

- Schema version
- Required settings
- Allowed section types
- Allowed URLs
- Color formats
- Font allowlist
- Numeric ranges
- Image references
- Section limits
- Device visibility
- Duplicate IDs

Invalid configuration must not be published.

---

# 35. THEME SCHEMA VERSIONING

Example:

```text
schema_version: 1
```

Future:

```text
schema_version: 2
```

Migration:

```text
Theme v1
 ↓
Migration
 ↓
Theme v2
 ↓
Validation
```

Never silently reinterpret old configuration.

---

# 36. THEME VERSIONING

Each publish creates:

```text
Theme Version 1
Theme Version 2
Theme Version 3
```

Published version must be immutable.

Store:

```text
version_number
config_json
created_by
created_at
published_at
```

---

# 37. ROLLBACK

Merchant/Admin may restore a previous published version.

Flow:

```text
Version 5 Live
 ↓
Select Version 3
 ↓
Preview
 ↓
Restore
 ↓
Create New Version 6
 ↓
Version 6 contains Version 3 configuration
```

Do not mutate Version 3 itself.

---

# 38. AUTOSAVE

Customizer may autosave draft.

Requirements:

- Debounce writes.
- Avoid writing every keystroke.
- Recover unsaved draft.
- Show save state.

States:

```text
Saving...
Saved
Unsaved changes
Save failed
```

---

# 39. CONCURRENT EDITING

MVP does not require real-time multi-user editing.

However, the schema should retain:

```text
updated_at
version_number
updated_by
```

to detect stale edits.

Future implementation may use optimistic concurrency.

---

# 40. OPTIMISTIC CONCURRENCY

Publish/update should verify expected version.

Example:

```text
expected_version = 12
```

If server version is already 13:

```text
409 CONFLICT
```

Client should reload current draft before continuing.

---

# 41. THEME SECURITY

Never allow arbitrary server-side code execution through theme configuration.

Do not allow:

- Arbitrary backend code
- SQL
- Server-side scripts
- Unsanitized executable HTML
- JavaScript injection

Custom HTML, if introduced later, must have strict sanitization and explicit scope.

---

# 42. URL SECURITY

Theme links must support only approved URL patterns.

Allowed:

```text
/
 /shop
 /product/slug
 /category/slug
 https://trusted-domain.example
```

Validate external URLs.

Prevent unsafe schemes such as:

```text
javascript:
data:
vbscript:
```

where applicable.

---

# 43. IMAGE SECURITY

Images should be uploaded through the Laaqo storage pipeline.

Validate:

- File type
- File size
- Dimensions
- Ownership
- Object key

Generate optimized variants where possible.

---

# 44. PERFORMANCE

Theme renderer must be performance-oriented.

Rules:

- Lazy-load below-the-fold images.
- Use optimized image variants.
- Avoid huge JSON payloads.
- Avoid unnecessary preview reloads.
- Cache published theme configuration.
- Minimize widget rebuilds.
- Avoid deeply nested sections.
- Limit excessive homepage sections.

---

# 45. THEME CACHE

Published theme may be cached by:

```text
Storefront
 ↓
Theme Cache
 ↓
Published Theme Version
```

Cache invalidates after publish.

Draft must never overwrite published cache.

---

# 46. THEME RESOLUTION

Storefront request:

```text
Domain
 ↓
Resolve Store
 ↓
Resolve Published Theme
 ↓
Load Theme Configuration
 ↓
Render Storefront
```

Custom domain resolution must remain separate from theme rendering.

---

# 47. THEME FALLBACK

If theme configuration is invalid or unavailable:

```text
Store
 ↓
Published Theme
 ↓
Fallback Theme
```

The storefront should degrade gracefully rather than become blank.

Fallback must be platform-controlled.

---

# 48. THEME API CONTRACT

Required endpoints (draft and published are explicitly separate paths — see `API_SPEC_LAAQO_v2.0.md` §44 for full detail):

```text
GET    /stores/{store_id}/theme          → published (live) theme
GET    /stores/{store_id}/theme/draft    → editable draft
PATCH  /stores/{store_id}/theme/draft    → update draft only
POST   /stores/{store_id}/theme/preview  → render from draft
POST   /stores/{store_id}/theme/publish  → draft → new immutable version

GET    /theme-presets
GET    /theme-presets/{preset_id}
POST   /stores/{store_id}/theme/apply-preset
```

Versioning and authorization follow `API_SPEC_LAAQO_v2.0.md`.

---

# 49. THEME DATA OWNERSHIP

Theme configuration belongs to the store. Platform presets belong to Laaqo.

This is the **final, authoritative data model** — four tables, not five. It supersedes any earlier draft that listed a separate `store_themes` linking table or a standalone `theme_sections` table:

```text
Platform
└── theme_presets            (platform-owned: fashion, minimal, bold, umkm)

Tenant
└── Store
    └── themes               (one row per store: preset_id, current_version_id)
        ├── theme_drafts     (mutable, one per theme, editing surface)
        └── theme_versions   (immutable, one row per publish, source of truth for live storefront)
```

`store_themes` does not exist — `themes.store_id` already links a theme directly to its store, so a separate linking table adds no value. `theme_sections` does not exist as a table — homepage/product/footer sections are a structured array inside `theme_drafts.config_json` and `theme_versions.config_json` (`.sections[]`). This keeps new section types addable through schema versioning inside JSON rather than requiring a database migration for every new section type (see §13).

Full column definitions: `DATABASE_SCHEMA_LAAQO_v2.0.md` §40-43.

---

# 50. THEME COMPONENT REGISTRY

The renderer should use a controlled component registry:

```text
hero
category_grid
product_collection
flash_sale
banner
text
image
testimonials
newsletter
```

Each component has:

```text
type
schema
default_config
renderer
validator
```

Example:

```text
HeroSection
├── schema
├── defaults
├── validator
└── renderer
```

This makes new section types easier to add.

---

# 51. THEME DESIGN SYSTEM INTEGRATION

Theme settings must map into Laaqo Design System tokens.

```text
Theme Config
 ↓
Theme Tokens
 ↓
Laaqo Components
 ↓
Storefront
```

Theme should customize the system, not bypass it.

---

# 52. FLUTTER IMPLEMENTATION

Flutter storefront should use:

```text
ThemeRepository
 ↓
ThemeProvider
 ↓
ThemeConfig
 ↓
ThemeTokenResolver
 ↓
Reusable Components
```

Do not make every screen parse raw JSON independently.

Convert configuration into typed models.

---

# 53. TYPED THEME MODELS

Example conceptual model:

```text
ThemeConfig
├── BrandingConfig
├── ColorConfig
├── TypographyConfig
├── LayoutConfig
├── HeaderConfig
├── NavigationConfig
├── HomepageConfig
├── ProductConfig
├── FooterConfig
└── MobileConfig
```

Sections:

```text
ThemeSection
├── id
├── type
├── enabled
├── order
├── visibility
└── settings
```

Section settings may use typed configuration per section type.

---

# 54. DEFAULT VALUES

Every configurable property should have a safe default.

If:

```text
hero.image = null
```

the renderer should still render a valid layout.

Never assume optional theme data exists.

---

# 55. BACKWARD COMPATIBILITY

When a new property is introduced:

```text
old theme
 ↓
missing property
 ↓
default value
```

Do not require merchants to manually configure every new property.

---

# 56. THEME LIMITS

Protect performance and platform stability.

Potential limits:

```text
Maximum homepage sections
Maximum images per section
Maximum menu depth
Maximum menu items
Maximum text length
Maximum uploaded image size
Maximum theme configuration size
```

Exact limits should be finalized during implementation.

---

# 57. ANALYTICS

Theme system may track:

- Theme selected
- Theme previewed
- Theme published
- Theme preset applied
- Section added
- Section removed

Analytics must not collect sensitive customer information unnecessarily.

---

# 58. AUDIT

Important theme actions:

```text
theme_created
theme_updated
theme_published
theme_restored
theme_preset_applied
theme_section_added
theme_section_removed
```

Write relevant actions to audit logs.

---

# 59. TESTING

Test:

### Unit

- Theme schema validation.
- Token resolution.
- Version migration.
- Section validation.

### Widget

- Theme components.
- Responsive behavior.
- Visibility.
- Empty configuration.

### Integration

- Edit theme.
- Autosave.
- Preview.
- Publish.
- Rollback.

### Security

- Unauthorized theme access.
- Cross-tenant access.
- Malicious URLs.
- Unsafe configuration.
- Invalid upload references.

---

# 60. DEFINITION OF DONE

Theme System is complete when:

- Theme schema is versioned.
- Theme data is store-scoped.
- Draft and published versions are separated.
- Published versions are immutable.
- Preview works without publishing.
- Validation exists.
- Presets work.
- Rollback works.
- RLS/authorization protects tenant data.
- Storefront has fallback behavior.
- Theme configuration is cached appropriately.
- Components use Laaqo Design System.
- Flutter models are typed.
- Critical flows are tested.
- API documentation matches implementation.

---

# 61. FINAL VISION

Laaqo Theme System should provide:

```text
WordPress-like Customization
+
Modern SaaS UX
+
Typed Configuration
+
Version Control
+
Live Preview
+
Safe Publishing
+
Responsive Design
+
Flutter Performance
```

Primary principle:

> **Merchants control the appearance, while Laaqo remains in control of the platform, business logic, security, and performance.**

# 62. DYNAMIC THEME PRESET PROVISIONING

Theme presets are platform configuration, not hardcoded merchant data. A preset has a stable business identifier (`theme_presets.slug`) such as `fashion`, `minimal`, `bold`, or `umkm`.

During onboarding (`MERCHANT_ONBOARDING_LAAQO_v2.0.md`): resolve preset by slug → validate → create `themes` row (Phase 1 scope: presets, tokens, assignment, basic customization, preview foundation only — see `PRD_LAAQO_v2.0.md` §32) → create initial `theme_versions` row from the preset's `default_config_json`. If omitted, resolve the configured platform default preset. Never hardcode a theme UUID in Flutter or merchant provisioning — reference presets only by `slug`.
