# LAQOO — API SPECIFICATION

**Version:** 2.0  
**Status:** Architecture Baseline v2.0 — Consolidated, Consistent Source of Truth  
**Product:** Laqoo  
**Architecture:** Flutter + Riverpod + go_router + PostgreSQL/Supabase initial backend

---

## 1. PURPOSE

Dokumen ini mendefinisikan kontrak API Laqoo sebagai penghubung antara:

```text
Flutter Application
        ↓
API / Application Services
        ↓
Domain Logic
        ↓
Repository
        ↓
PostgreSQL / External Providers
```

API harus konsisten, aman, versioned, tenant-aware, dan mudah dikembangkan.

API contract harus tetap terpisah dari implementasi provider.

---

# 2. API PRINCIPLES

1. API harus tenant-aware.
2. Authentication dan authorization wajib dipisahkan.
3. Business rules tidak boleh bergantung pada UI.
4. Client tidak boleh mengakses database secara langsung untuk business operation.
5. Semua input harus divalidasi.
6. Semua response menggunakan format konsisten.
7. Error menggunakan error code yang stabil.
8. Pagination digunakan untuk collection besar.
9. Operation kritis mendukung idempotency.
10. Webhook harus diverifikasi dan diproses idempotently.
11. Secrets tidak pernah dikirim ke Flutter client.
12. API versioning harus backward-compatible selama masa migrasi.
13. External provider disembunyikan di balik service/adapter.
14. API harus dapat diuji tanpa provider production.

---

# 3. BASE URL

Production:

```text
https://api.laaqo.com
```

Staging:

```text
https://staging-api.laaqo.com
```

Development:

```text
http://localhost:<port>
```

Version:

```text
/api/v1
```

Contoh:

```text
GET /api/v1/products
```

---

# 4. CONTENT TYPE

Request:

```http
Content-Type: application/json
```

Response:

```http
Content-Type: application/json
```

File upload sebaiknya menggunakan:

```text
multipart/form-data
```

atau signed upload URL ke object storage.

---

# 5. AUTHENTICATION

Gunakan bearer token:

```http
Authorization: Bearer <access_token>
```

Authentication methods:

```text
Google OAuth
WhatsApp OTP
Email / Password
```

Access token tidak boleh disimpan secara insecure.

Flutter harus menggunakan secure storage sesuai platform.

---

# 6. AUTH ENDPOINTS

## Login with Google

```http
POST /api/v1/auth/google
```

Request:

```json
{
  "id_token": "..."
}
```

Response:

```json
{
  "data": {
    "access_token": "...",
    "refresh_token": "...",
    "user": {}
  }
}
```

---

## Request WhatsApp OTP

```http
POST /api/v1/auth/whatsapp/request-otp
```

Request:

```json
{
  "phone": "+628123456789"
}
```

Response:

```json
{
  "data": {
    "verification_id": "...",
    "expires_in": 300,
    "resend_after": 60
  }
}
```

Do not return OTP itself.

---

## Verify WhatsApp OTP

```http
POST /api/v1/auth/whatsapp/verify-otp
```

Request:

```json
{
  "verification_id": "...",
  "otp": "123456"
}
```

Response:

```json
{
  "data": {
    "access_token": "...",
    "refresh_token": "...",
    "user": {}
  }
}
```

---

## Email Login

```http
POST /api/v1/auth/login
```

Request:

```json
{
  "email": "user@example.com",
  "password": "..."
}
```

---

## Register

```http
POST /api/v1/auth/register
```

Request:

```json
{
  "full_name": "M Rifat",
  "email": "user@example.com",
  "phone": "+628123456789",
  "password": "..."
}
```

---

## Refresh Token

```http
POST /api/v1/auth/refresh
```

---

## Logout

```http
POST /api/v1/auth/logout
```

---

## Current User

```http
GET /api/v1/auth/me
```

---

## Forgot Password

```http
POST /api/v1/auth/forgot-password
```

Request:

```json
{
  "email": "user@example.com"
}
```

---

# 7. TENANT CONTEXT

Authenticated merchant requests must resolve:

```text
user
 ↓
membership
 ↓
tenant
 ↓
store
```

The preferred API approach is to derive ownership from authenticated context.

Do not trust arbitrary client-supplied `tenant_id` or `store_id` for authorization.

Where store context is required, use a route such as:

```text
/api/v1/stores/{store_id}/...
```

and verify membership server-side.

---

# 8. STANDARD RESPONSE

Successful response:

```json
{
  "data": {},
  "meta": {}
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

Single resource:

```json
{
  "data": {}
}
```

---

# 9. STANDARD ERROR

Use:

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Some fields are invalid.",
    "details": {}
  }
}
```

Common codes:

```text
AUTHENTICATION_REQUIRED
AUTHORIZATION_DENIED
VALIDATION_ERROR
NOT_FOUND
CONFLICT
RATE_LIMITED
INVALID_OTP
OTP_EXPIRED
PAYMENT_FAILED
PROVIDER_ERROR
NETWORK_ERROR
IDEMPOTENCY_CONFLICT
INTERNAL_ERROR
```

Do not expose internal stack traces.

---

# 10. HTTP STATUS CODES

Use conventional status codes:

```text
200 OK
201 Created
202 Accepted
204 No Content
400 Bad Request
401 Unauthorized
403 Forbidden
404 Not Found
409 Conflict
422 Unprocessable Entity
429 Too Many Requests
500 Internal Server Error
502 Bad Gateway
503 Service Unavailable
```

---

# 11. PAGINATION

Default:

```text
?page=1&per_page=20
```

Maximum:

```text
per_page=100
```

Large or high-volume feeds may later use cursor pagination.

---

# 12. FILTERING

Example:

```text
GET /api/v1/products?status=active&category_id=xxx
```

Multiple filters should remain explicit.

Do not create arbitrary SQL-like filter syntax for public clients.

---

# 13. SORTING

Example:

```text
?sort=created_at&direction=desc
```

Only allow whitelisted sortable fields.

---

# 14. SEARCH

Example:

```text
GET /api/v1/products?search=daster
```

Search should be:

- Debounced in Flutter.
- Paginated.
- Scoped to tenant/store.
- Indexed appropriately.

---

# 15. STORES

## Resolve Store by Host

This is the entry point the storefront application calls on startup/navigation, **before** any authentication — it implements the Store Resolver flow defined in `PRD_LAQOO_v2.0.md` §4.3, `BLUEPRINT_LAQOO_v2.0.md` §5, and `ARCHITECTURE_LAQOO_v2.0.md` §13. Without this endpoint the Flutter storefront has no documented way to turn a hostname into a `StoreContext`.

```http
GET /api/v1/resolve?host={hostname}
```

Example: `GET /api/v1/resolve?host=budi-fashion.laaqo.com`

No authentication required — this must work for anonymous customers. The server looks up `host` against `domains.domain` (both `type = subdomain` and `type = custom_domain` rows, per `DATABASE_SCHEMA_LAQOO_v2.0.md` §46), and returns the resolved `StoreContext`:

```json
{
  "data": {
    "store_id": "...",
    "store_name": "Budi Fashion",
    "domain": "budi-fashion.laaqo.com",
    "theme_version_id": "...",
    "settings": {},
    "subscription_status": "active",
    "feature_flags": {}
  }
}
```

`theme_version_id` references the store's current **published** `theme_versions` row (`DATABASE_SCHEMA_LAQOO_v2.0.md` §42) — never a draft. If `host` does not match any verified domain, respond `404 NOT_FOUND`. If the store's subscription is `suspended`/`expired`, still resolve the store (so the app can show an appropriate suspended-store page) but set `subscription_status` accordingly — do not silently 404 a suspended store.

This response is safe to cache briefly client-side; it must be invalidated on theme publish and on domain/subscription changes.

## Get Current Store

```http
GET /api/v1/stores/{store_id}
```

## Create Store

```http
POST /api/v1/stores
```

Request:

```json
{
  "name": "Toko Laqoo",
  "slug": "toko-laqoo"
}
```

## Update Store

```http
PATCH /api/v1/stores/{store_id}
```

## Store Settings

```http
GET /api/v1/stores/{store_id}/settings
PATCH /api/v1/stores/{store_id}/settings
```

---

# 16. MEMBERSHIPS

```http
GET /api/v1/stores/{store_id}/members
POST /api/v1/stores/{store_id}/members
PATCH /api/v1/stores/{store_id}/members/{user_id}
DELETE /api/v1/stores/{store_id}/members/{user_id}
```

Roles:

```text
owner
admin
staff
```

---

# 17. PRODUCTS

## List

```http
GET /api/v1/stores/{store_id}/products
```

## Detail

```http
GET /api/v1/stores/{store_id}/products/{product_id}
```

## Create

```http
POST /api/v1/stores/{store_id}/products
```

## Update

```http
PATCH /api/v1/stores/{store_id}/products/{product_id}
```

## Delete / Archive

```http
DELETE /api/v1/stores/{store_id}/products/{product_id}
```

Product request:

```json
{
  "name": "Daster Premium",
  "description": "...",
  "category_id": "...",
  "sku": "DST-001",
  "price": 99000,
  "compare_at_price": 129000,
  "weight": 500,
  "status": "active"
}
```

---

# 18. PRODUCT IMAGES

Prefer signed upload:

```http
POST /api/v1/stores/{store_id}/uploads/sign
```

Request:

```json
{
  "filename": "product.webp",
  "content_type": "image/webp",
  "size": 250000
}
```

Response:

```json
{
  "data": {
    "upload_url": "...",
    "object_key": "...",
    "expires_at": "..."
  }
}
```

Flutter uploads directly to object storage using the signed URL.

Then attach the resulting object to the product.

---

# 19. PRODUCT VARIANTS

```http
GET /api/v1/stores/{store_id}/products/{product_id}/variants
POST /api/v1/stores/{store_id}/products/{product_id}/variants
PATCH /api/v1/stores/{store_id}/products/{product_id}/variants/{variant_id}
DELETE /api/v1/stores/{store_id}/products/{product_id}/variants/{variant_id}
```

---

# 20. CATEGORIES

```http
GET /api/v1/stores/{store_id}/categories
POST /api/v1/stores/{store_id}/categories
PATCH /api/v1/stores/{store_id}/categories/{category_id}
DELETE /api/v1/stores/{store_id}/categories/{category_id}
```

---

# 21. INVENTORY

## Inventory

```http
GET /api/v1/stores/{store_id}/inventory
```

## Adjust Stock

```http
POST /api/v1/stores/{store_id}/inventory/adjust
```

Request:

```json
{
  "product_id": "...",
  "variant_id": "...",
  "quantity": 10,
  "note": "Stock opname"
}
```

Inventory modification must be performed server-side.

---

# 22. CUSTOMERS

```http
GET /api/v1/stores/{store_id}/customers
POST /api/v1/stores/{store_id}/customers
GET /api/v1/stores/{store_id}/customers/{customer_id}
PATCH /api/v1/stores/{store_id}/customers/{customer_id}
```

## Consent

`PATCH .../customers/{customer_id}` must NOT be used to change `whatsapp_opt_in` directly — consent changes go through a dedicated endpoint so every change is guaranteed to write a `customer_consent_events` row (`DATABASE_SCHEMA_LAQOO_v2.0.md` §17.1), not just flip a boolean.

```http
GET  /api/v1/stores/{store_id}/customers/{customer_id}/consent
POST /api/v1/stores/{store_id}/customers/{customer_id}/consent
```

`GET` returns current opt-in state plus consent history (from `customer_consent_events`). `POST` request:

```json
{
  "channel": "whatsapp",
  "consent_type": "marketing",
  "status": "granted",
  "source": "checkout_form"
}
```

The server writes the `customer_consent_events` row and updates `customers.whatsapp_opt_in`/`whatsapp_opt_in_at`/`whatsapp_opt_out_at` atomically. This endpoint may be called by the customer themself (self-service) or by store staff on the customer's behalf (`source` reflects which).

---

# 23. CUSTOMER NOTES

```http
GET /api/v1/stores/{store_id}/customers/{customer_id}/notes
POST /api/v1/stores/{store_id}/customers/{customer_id}/notes
PATCH /api/v1/stores/{store_id}/customers/{customer_id}/notes/{note_id}
DELETE /api/v1/stores/{store_id}/customers/{customer_id}/notes/{note_id}
```

---

# 24. CUSTOMER SEGMENTS

```http
GET /api/v1/stores/{store_id}/segments
POST /api/v1/stores/{store_id}/segments
PATCH /api/v1/stores/{store_id}/segments/{segment_id}
DELETE /api/v1/stores/{store_id}/segments/{segment_id}
```

---

# 25. CUSTOMER TIMELINE

```http
GET /api/v1/stores/{store_id}/customers/{customer_id}/timeline
```

The server aggregates relevant customer events.

---

# 26. CART

For authenticated customers:

```http
GET /api/v1/stores/{store_id}/cart
POST /api/v1/stores/{store_id}/cart/items
PATCH /api/v1/stores/{store_id}/cart/items/{item_id}
DELETE /api/v1/stores/{store_id}/cart/items/{item_id}
```

For guests, use a secure session identifier.

Never trust client-submitted prices during checkout.

---

# 27. CHECKOUT

```http
POST /api/v1/stores/{store_id}/checkout/validate
```

Validates:

- Products.
- Prices.
- Stock.
- Coupon.
- Shipping.
- Customer information.

Create order:

```http
POST /api/v1/stores/{store_id}/checkout
```

The server calculates authoritative totals.

---

# 28. ORDERS

## List

```http
GET /api/v1/stores/{store_id}/orders
```

## Detail

```http
GET /api/v1/stores/{store_id}/orders/{order_id}
```

## Create

Normally created through checkout:

```text
POST /checkout
```

## Update Order Status

Orders carry three independent status fields — `status`, `payment_status`, `fulfillment_status` (see `DATABASE_SCHEMA_LAQOO_v2.0.md` §24). Fulfillment progression is updated through a dedicated endpoint; `payment_status` is only ever changed by the payment webhook flow (§32), never by this endpoint.

```http
POST /api/v1/stores/{store_id}/orders/{order_id}/fulfillment-status
```

Request:

```json
{
  "fulfillment_status": "packed"
}
```

Response includes the full order with all three status fields:

```json
{
  "data": {
    "status": "confirmed",
    "payment_status": "paid",
    "fulfillment_status": "packed"
  }
}
```

Server validates allowed state transitions per `DATABASE_SCHEMA_LAQOO_v2.0.md` §24 and recomputes `order.status` when applicable (e.g. `fulfillment_status = delivered` → `order.status = completed`).

---

# 29. ORDER TIMELINE

```http
GET /api/v1/stores/{store_id}/orders/{order_id}/timeline
```

---

# 30. PAYMENTS

## Create Payment

```http
POST /api/v1/stores/{store_id}/orders/{order_id}/payment
```

Request:

```json
{
  "provider": "payment_provider",
  "method": "..."
}
```

Response may contain provider checkout/payment URL or client-safe payment data.

Never expose provider secret keys.

---

# 31. PAYMENT STATUS

```http
GET /api/v1/stores/{store_id}/orders/{order_id}/payment
```

---

# 32. PAYMENT WEBHOOK

Provider callback:

```http
POST /api/v1/webhooks/payments/{provider}
```

Processing:

```text
Receive
 ↓
Verify signature
 ↓
Check provider event ID
 ↓
Idempotency check
 ↓
Persist event
 ↓
Update payment
 ↓
Update order
 ↓
Emit domain events
```

---

# 33. SHIPPING

## Calculate Rates

```http
POST /api/v1/stores/{store_id}/shipping/rates
```

## Create Shipment

```http
POST /api/v1/stores/{store_id}/orders/{order_id}/shipment
```

## Shipment Detail

```http
GET /api/v1/stores/{store_id}/orders/{order_id}/shipment
```

## Tracking

```http
GET /api/v1/stores/{store_id}/orders/{order_id}/tracking
```

---

# 34. SHIPPING WEBHOOK

```http
POST /api/v1/webhooks/shipping/{provider}
```

Must verify provider signature where supported.

---

# 35. INVOICES

## Get Invoice

```http
GET /api/v1/stores/{store_id}/orders/{order_id}/invoice
```

## Generate Invoice

```http
POST /api/v1/stores/{store_id}/orders/{order_id}/invoice
```

## Download / Signed URL

```http
GET /api/v1/stores/{store_id}/invoices/{invoice_id}/download
```

Response:

```json
{
  "data": {
    "url": "https://...",
    "expires_at": "..."
  }
}
```

The server generates a short-lived signed URL from `invoices.pdf_object_key` on every call (see `DATABASE_SCHEMA_LAQOO_v2.0.md` §30) — no permanent URL is stored or returned from a prior request. PDF generation may be asynchronous; if not yet generated, respond `202 Accepted` and let the client poll.

---

# 36. COUPONS

```http
GET /api/v1/stores/{store_id}/coupons
POST /api/v1/stores/{store_id}/coupons
GET /api/v1/stores/{store_id}/coupons/{coupon_id}
PATCH /api/v1/stores/{store_id}/coupons/{coupon_id}
DELETE /api/v1/stores/{store_id}/coupons/{coupon_id}
```

Validate coupon:

```http
POST /api/v1/stores/{store_id}/coupons/validate
```

Server must validate:

- Active period.
- Usage limit.
- Customer limit.
- Minimum purchase.
- Maximum discount.
- Eligibility.

---

# 37. PROMOTIONS

```http
GET /api/v1/stores/{store_id}/promotions
POST /api/v1/stores/{store_id}/promotions
PATCH /api/v1/stores/{store_id}/promotions/{promotion_id}
DELETE /api/v1/stores/{store_id}/promotions/{promotion_id}
```

---

# 38. CAMPAIGNS

```http
GET /api/v1/stores/{store_id}/campaigns
POST /api/v1/stores/{store_id}/campaigns
GET /api/v1/stores/{store_id}/campaigns/{campaign_id}
PATCH /api/v1/stores/{store_id}/campaigns/{campaign_id}
POST /api/v1/stores/{store_id}/campaigns/{campaign_id}/send
POST /api/v1/stores/{store_id}/campaigns/{campaign_id}/cancel
```

Campaign execution should be asynchronous.

---

# 39. WHATSAPP CONNECTION

```http
GET /api/v1/stores/{store_id}/whatsapp
POST /api/v1/stores/{store_id}/whatsapp/connect
POST /api/v1/stores/{store_id}/whatsapp/disconnect
```

Connection response must not expose secrets.

---

# 40. WHATSAPP TEMPLATES

```http
GET /api/v1/stores/{store_id}/whatsapp/templates
POST /api/v1/stores/{store_id}/whatsapp/templates/sync
```

Templates may be synchronized from the provider.

---

# 41. WHATSAPP MESSAGES

```http
GET /api/v1/stores/{store_id}/whatsapp/messages
GET /api/v1/stores/{store_id}/customers/{customer_id}/whatsapp/messages
```

Sending:

```http
POST /api/v1/stores/{store_id}/whatsapp/messages
```

Request:

```json
{
  "customer_id": "...",
  "template_id": "...",
  "variables": {}
}
```

---

# 42. WHATSAPP WEBHOOK

```http
POST /api/v1/webhooks/whatsapp/{provider}
```

Must process:

```text
sent
delivered
read
failed
```

Use provider message ID for correlation.

---

# 43. NOTIFICATIONS

## List

```http
GET /api/v1/notifications
```

## Mark Read

```http
POST /api/v1/notifications/{notification_id}/read
```

## Mark All Read

```http
POST /api/v1/notifications/read-all
```

---

# 44. THEME

Theme has three distinct backing tables (`DATABASE_SCHEMA_LAQOO_v2.0.md` §40-43: `theme_presets`, `themes`, `theme_versions`, `theme_drafts`) — the endpoints below map to them explicitly rather than sharing one ambiguous `/theme` path for both draft and published data.

## Published Theme

Returns the currently **live/published** theme (`themes.current_version_id → theme_versions`). This is what the storefront renders and what `GET /api/v1/resolve?host=...` (§15) references.

```http
GET /api/v1/stores/{store_id}/theme
```

## Draft Theme

Returns the merchant's current **editable draft** (`theme_drafts`), separate from the published version. This is what the Theme Customizer reads/writes.

```http
GET /api/v1/stores/{store_id}/theme/draft
```

## Update Draft

Updates `theme_drafts.config_json` only — never touches the published `theme_versions` row.

```http
PATCH /api/v1/stores/{store_id}/theme/draft
```

## Preview

Renders using the **draft** configuration, not the published one.

```http
POST /api/v1/stores/{store_id}/theme/preview
```

## Publish

Validates `theme_drafts.config_json`, creates a new immutable `theme_versions` row, and updates `themes.current_version_id` to point at it. The draft row itself is not deleted — it remains the starting point for the next edit session (`THEME_SYSTEM_LAQOO_v2.0.md` §33).

```http
POST /api/v1/stores/{store_id}/theme/publish
```

Publishing creates an immutable theme version.

---

# 45. THEME PRESETS

```http
GET /api/v1/theme-presets
GET /api/v1/theme-presets/{preset_id}
POST /api/v1/stores/{store_id}/theme/apply-preset
```

Preset application must create/update draft, not silently alter live theme.

---

# 46. PAGES

```http
GET /api/v1/stores/{store_id}/pages
POST /api/v1/stores/{store_id}/pages
GET /api/v1/stores/{store_id}/pages/{page_id}
PATCH /api/v1/stores/{store_id}/pages/{page_id}
DELETE /api/v1/stores/{store_id}/pages/{page_id}
POST /api/v1/stores/{store_id}/pages/{page_id}/publish
```

---

# 47. MENUS

```http
GET /api/v1/stores/{store_id}/menus
POST /api/v1/stores/{store_id}/menus
PATCH /api/v1/stores/{store_id}/menus/{menu_id}
DELETE /api/v1/stores/{store_id}/menus/{menu_id}
```

Menu item ordering must be validated server-side.

---

# 48. CUSTOM DOMAINS

The default `subdomain` domain is created automatically by `DomainService` during merchant onboarding (`MERCHANT_ONBOARDING_LAQOO_v2.0.md`) — it is never created through this endpoint. This endpoint is only for adding a `custom_domain`.

## Add Domain

```http
POST /api/v1/stores/{store_id}/domains
```

Request:

```json
{
  "domain": "budifashion.com",
  "type": "custom_domain"
}
```

`type` accepts only `subdomain` or `custom_domain` (lowercase — see `DATABASE_SCHEMA_LAQOO_v2.0.md` §46).

## List

```http
GET /api/v1/stores/{store_id}/domains
```

## Verify

```http
POST /api/v1/stores/{store_id}/domains/{domain_id}/verify
```

## Set Primary

```http
POST /api/v1/stores/{store_id}/domains/{domain_id}/primary
```

Domain verification must not be based only on a client-provided flag.

---

# 49. SUBSCRIPTIONS

## Current Subscription

```http
GET /api/v1/billing/subscription
```

## Plans

```http
GET /api/v1/billing/plans
```

## Create/Change Subscription

```http
POST /api/v1/billing/subscription
```

## Cancel

```http
POST /api/v1/billing/subscription/cancel
```

---

# 50. USAGE / ENTITLEMENTS

```http
GET /api/v1/billing/usage
GET /api/v1/billing/entitlements
```

Example:

```json
{
  "data": {
    "products": {
      "used": 80,
      "limit": 100
    },
    "storage": {
      "used": 700,
      "limit": 1024,
      "unit": "MB"
    }
  }
}
```

Entitlements determine which features the tenant may use.

---

# 51. BILLING WEBHOOK

```http
POST /api/v1/webhooks/billing/{provider}
```

Must support idempotent processing.

---

# 52. STORE ANALYTICS

Merchant dashboard:

```http
GET /api/v1/stores/{store_id}/analytics/overview
```

Optional filters:

```text
from
to
period
```

Metrics may include:

- Revenue.
- Orders.
- Customers.
- Average order value.
- Products sold.

Analytics endpoints should not execute expensive unbounded queries.

---

# 53. SUPER ADMIN

Super Admin APIs require a separate elevated role/permission.

## Platform Overview

```http
GET /api/v1/admin/overview
```

## Stores

```http
GET /api/v1/admin/stores
GET /api/v1/admin/stores/{store_id}
POST /api/v1/admin/stores/{store_id}/suspend
POST /api/v1/admin/stores/{store_id}/activate
```

## Users

```http
GET /api/v1/admin/users
GET /api/v1/admin/users/{user_id}
```

## Plans

```http
GET /api/v1/admin/plans
POST /api/v1/admin/plans
PATCH /api/v1/admin/plans/{plan_id}
```

## Subscriptions

```http
GET /api/v1/admin/subscriptions
```

## Audit Logs

```http
GET /api/v1/admin/audit-logs
```

---

# 54. FILE UPLOAD SECURITY

Upload endpoint must validate:

- MIME type.
- File extension.
- File size.
- User ownership.
- Store ownership.

Images should be processed before public delivery.

Do not trust the filename or MIME type supplied by the client.

---

# 55. RATE LIMITING

Rate limit sensitive endpoints:

```text
/auth/*
/webhooks/*
/checkout
/payment
/whatsapp
/campaigns/send
/uploads/sign
```

OTP endpoints require especially strict rate limits.

Return:

```http
429 Too Many Requests
```

with:

```json
{
  "error": {
    "code": "RATE_LIMITED",
    "message": "Too many requests. Please try again later."
  }
}
```

---

# 56. IDEMPOTENCY

Critical POST requests may accept:

```http
Idempotency-Key: <unique-key>
```

Required/recommended for the operations below, using the `idempotency_keys.scope` values finalized in `DATABASE_SCHEMA_LAQOO_v2.0.md` §52 — do not invent additional per-feature scope strings:

| Operation | `scope` value |
|---|---|
| Merchant onboarding (`POST /onboarding/merchant`) | `merchant_onboarding` |
| Checkout (`POST /stores/{store_id}/checkout`) | `checkout` |
| Payment creation | `payment_creation` |
| Invoice generation | `invoice_generation` |
| Subscription operations | `subscription_operation` |
| External message sending (WhatsApp/email) | `message_sending` |

Order creation is not a separate scope: orders are only ever created through checkout (`POST /stores/{store_id}/checkout` — §27), so it shares the `checkout` scope. There is no standalone order-creation endpoint to protect separately.

The server must safely return the previous result for repeated identical requests.

---

# 57. AUTHORIZATION MATRIX

Example:

| Resource | Owner | Admin | Staff | Customer |
|---|---:|---:|---:|---:|
| Store Settings | CRUD | CRUD | Read | - |
| Products | CRUD | CRUD | Read/Update | Read |
| Orders | CRUD | CRUD | CRUD | Own |
| Customers | CRUD | CRUD | CRUD | Own |
| CRM | CRUD | CRUD | CRUD | - |
| Marketing | CRUD | CRUD | Limited | - |
| Theme | CRUD | CRUD | Read | - |
| Billing | CRUD | Read | - | - |
| Super Admin | - | - | - | - |

Actual permissions must be enforced server-side.

---

# 58. API SECURITY RULES

Never:

- Trust client prices.
- Trust client totals.
- Trust client role.
- Trust client tenant ownership.
- Trust client payment status.
- Trust client shipment status.
- Trust client domain verification.
- Expose provider secrets.
- Expose database credentials.

Always verify sensitive state server-side.

---

# 59. TRANSACTION BOUNDARIES

Checkout should be treated as a transactional workflow:

```text
Validate Cart
 ↓
Validate Product
 ↓
Validate Price
 ↓
Validate Stock
 ↓
Validate Coupon
 ↓
Calculate Shipping
 ↓
Calculate Total
 ↓
Create Order
 ↓
Reserve Stock
 ↓
Create Payment
```

The exact transaction boundary depends on the payment provider, but order creation and inventory consistency must remain server-controlled.

---

# 60. ASYNC JOBS

Use background jobs for:

- WhatsApp delivery.
- Email.
- Campaign sending.
- Invoice PDF generation.
- Image processing.
- Shipping synchronization.
- Analytics aggregation.
- Webhook retries.

Do not make the Flutter client wait for long-running jobs.

---

# 61. WEBHOOK PROCESSING

Generic flow:

```text
Provider
 ↓
Webhook Endpoint
 ↓
Signature Verification
 ↓
Event ID Validation
 ↓
Idempotency Check
 ↓
Persist Raw Event
 ↓
Queue / Process
 ↓
Update Domain
 ↓
Emit Domain Event
```

Raw provider payload should be retained only according to security and retention policy.

---

# 62. API VERSIONING

Current:

```text
/v1
```

Breaking changes require a new major API version.

Non-breaking changes may include:

- Adding optional response fields.
- Adding optional request fields.
- Adding new endpoints.

Do not silently change field meaning.

---

# 63. DEPRECATION

Deprecated endpoints must have:

- Deprecation notice.
- Migration documentation.
- Replacement endpoint.
- Sunset timeline.

Avoid breaking mobile clients without a migration period.

---

# 64. FLUTTER INTEGRATION CONTRACT

Flutter architecture:

```text
Screen
 ↓
Riverpod Controller
 ↓
Use Case
 ↓
Repository
 ↓
API Client
 ↓
HTTP
```

API DTOs must be mapped into domain models.

Do not spread raw JSON access throughout widgets.

---

# 65. API CLIENT

Create a shared API client responsible for:

- Base URL.
- Authentication headers.
- Refresh token.
- Serialization.
- Error mapping.
- Timeout.
- Retry where safe.
- Request IDs.

Feature repositories should not duplicate HTTP configuration.

---

# 66. REQUEST ID / CORRELATION

Each request should support a correlation identifier:

```http
X-Request-ID: <uuid>
```

Server logs should use this identifier for troubleshooting.

Do not expose internal debugging information to customers.

---

# 67. TIMEOUT & RETRY

Timeouts must be explicit.

Retry only safe/idempotent operations automatically.

Do not blindly retry:

- Payment creation.
- Order creation.
- Stock-changing operations.

Unless protected by idempotency.

---

# 68. API DEFINITION OF DONE

An endpoint is complete when:

- Request schema defined.
- Response schema defined.
- Error codes defined.
- Authentication requirement defined.
- Authorization requirement defined.
- Tenant scope defined.
- Pagination defined if collection.
- Validation defined.
- Idempotency defined where required.
- Rate limit defined where sensitive.
- Tests exist.
- Documentation updated.

---

# 69. DOCUMENTATION RULE

Whenever API behavior changes:

```text
API_SPEC.md
+
Database schema if affected
+
Architecture if affected
+
Flutter repository contract
```

must be updated together.

---

# 70. FINAL API VISION

Laqoo API must be:

```text
Consistent
+
Secure
+
Tenant-aware
+
Versioned
+
Idempotent
+
Provider-agnostic
+
Flutter-friendly
+
Easy to test
+
Easy to evolve
```

Primary principle:

> **The API is a stable contract between Laqoo clients, business logic, database, and external providers.**

# 71. MERCHANT ONBOARDING API

Full flow and provisioning rules: `MERCHANT_ONBOARDING_LAQOO_v2.0.md`.

```http
POST /api/v1/onboarding/merchant
```

Example:
```json
{"store_name":"Budi Fashion","store_slug":"budi-fashion","theme_preset":"fashion"}
```

The authenticated user becomes owner. Client must not submit authoritative `tenant_id`, `owner_user_id`, or role. `DomainService` provisions the default `subdomain` (`budi-fashion.laaqo.com`) as part of the same request — it is not a separate call. Response returns the generated `tenant_id`, `store_id`, `domain`, membership role, and onboarding status.

```json
{
  "data": {
    "tenant_id": "...",
    "store_id": "...",
    "domain": "budi-fashion.laaqo.com",
    "role": "owner",
    "onboarding_status": "completed"
  }
}
```

Support `Idempotency-Key` (backed by `idempotency_keys` with `scope = merchant_onboarding` — see `DATABASE_SCHEMA_LAQOO_v2.0.md` §52). Repeated requests with the same key must not create duplicate tenant/store/domain/subscription/theme records, and must return the same response as the original successful attempt.

Super Admin may use `POST /api/v1/admin/merchants`, but must reuse the same provisioning service. Existing users/workspaces must be detected; partial failures must be recoverable.
