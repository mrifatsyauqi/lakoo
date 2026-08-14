# LAAQO — SECURITY ARCHITECTURE

**Version:** 2.0  
**Status:** Architecture Baseline v2.0 — Consolidated, Consistent Source of Truth  
**Product:** Laaqo

## 1. PURPOSE

Dokumen ini menetapkan baseline keamanan Laaqo untuk Flutter, API, database, storage, authentication, payment, WhatsApp, SaaS tenant isolation, Theme System, infrastructure, dan operations.

Tujuan:
- Melindungi data merchant dan customer.
- Mencegah cross-tenant access.
- Mengamankan authentication dan authorization.
- Mengamankan payment, shipping, WhatsApp, webhook, dan storage.
- Mencegah API abuse.
- Menjaga secrets tetap server-side.
- Menyediakan audit trail.
- Siap berkembang dari MVP ke production.

> **Security must be enforced at the server and data boundary, not only in the UI.**

## 2. SECURITY PRINCIPLES

1. Least privilege.
2. Defense in depth.
3. Secure by default.
4. Never trust client input.
5. Server is the source of truth.
6. Tenant isolation by default.
7. Secrets stay server-side.
8. Authentication != authorization.
9. External webhooks must be verified.
10. Critical operations must be idempotent.
11. Sensitive data must be minimized.
12. Fail securely.
13. Security controls must be testable.
14. Production access must be auditable.

## 3. SECURITY ARCHITECTURE

```text
Flutter
  ↓
HTTPS/TLS
  ↓
API / Application Boundary
  ↓
Authentication
  ↓
Authorization
  ↓
Tenant Context
  ↓
Business Rules
  ↓
Repository
  ↓
PostgreSQL / Storage
```

External providers:

```text
Payment / Shipping / WhatsApp / Email / OAuth / Storage
                         ↓
               Verified Adapter / Webhook
                         ↓
                    Laaqo Domain
```

## 4. TRUST BOUNDARIES

Protect every boundary:

```text
Client → API
API → Database
API → External Provider
Provider → Webhook
Merchant → Theme Configuration
User → File Upload
Super Admin → Platform Data
```

Every boundary must validate and authorize data.

## 5. AUTHENTICATION

Supported:
- Google OAuth
- WhatsApp OTP
- Email/Password

Never implement custom password cryptography inside Flutter.

### Passwords

- Never store plaintext passwords.
- Never log passwords.
- Use strong password hashing when managed by Laaqo.
- Reset tokens must be short-lived and single-use.
- Rate-limit login and reset endpoints.
- If Supabase Auth is used, do not duplicate password storage in application tables.

### Google

```text
Flutter → Google OAuth → Identity Verification → Laaqo Session
```

Never trust an unverified identity token.

### WhatsApp OTP

Requirements:
- 6 digits.
- Short expiration.
- Single-use.
- Attempt limit.
- Resend cooldown.
- Rate limiting.
- Unpredictable verification ID.
- OTP never returned by API.
- OTP never logged.

## 6. SESSION SECURITY

Access/refresh tokens:
- Store securely on device.
- Never place tokens in URLs.
- Never log tokens.
- Revoke/invalidate sessions on logout where supported.
- Refresh tokens should be rotated/revoked according to provider capability.

## 7. AUTHORIZATION

Server-side flow:

```text
Authenticated User
 ↓
Membership
 ↓
Role
 ↓
Tenant
 ↓
Store
 ↓
Resource Ownership
 ↓
Permission
```

Never trust a client-provided role or tenant ID.

## 8. ROLES

Initial roles (database/API values — see mapping to product terminology "Merchant"/"Buyer" in `BLUEPRINT_LAAQO_v2.0.md` §4.1):

```text
Owner
Admin
Staff
Customer
Super Admin
```

Use explicit permissions such as:

```text
products.read
products.write
orders.read
orders.write
customers.read
customers.write
crm.manage
marketing.manage
theme.manage
billing.manage
store.manage
```

## 9. TENANT ISOLATION

Every tenant operation must resolve:

```text
User → Membership → Tenant → Store → Resource
```

Changing IDs in a request must never grant access to another tenant.

Protect against IDOR/BOLA by verifying ownership on every resource lookup.

## 10. DATABASE RLS

When Supabase is used:
- Enable RLS on tenant-owned tables.
- Policies must resolve ownership through authenticated identity/membership.
- Test cross-tenant access explicitly.
- RLS is defense-in-depth, not a replacement for application authorization.

### Service Role

Supabase service-role credentials bypass normal RLS.

Therefore:
- Never ship service-role keys in Flutter/browser code.
- Keep them server-side.
- Restrict production secret access.

## 11. API SECURITY

Every protected endpoint:

```text
Authenticate
 ↓
Resolve Tenant
 ↓
Authorize
 ↓
Validate Input
 ↓
Apply Business Rules
 ↓
Return Allowed Data
```

Never trust client:
- price
- total
- discount
- stock
- payment status
- shipment status
- role
- ownership
- domain verification

## 12. INPUT / OUTPUT SECURITY

Validate:
- type
- required fields
- length
- ranges
- enums
- IDs
- URLs
- file metadata
- date ranges

Client validation is for UX; server validation is mandatory.

Use explicit response DTOs. Never expose passwords, OTPs, provider secrets, internal credentials, or unnecessary private metadata.

## 13. RATE LIMITING

Strict limits for:

```text
Login
OTP request/verification
Password reset
Checkout
Payment creation
WhatsApp sending
Campaign sending
Upload signing
Domain verification
Webhooks
```

Return `429 Too Many Requests`.

Protect against brute force using cooldowns, progressive delay, temporary locks, and monitoring.

## 14. WEB SECURITY

Production requires HTTPS.

For browser/API environments:
- Configure restricted CORS.
- Use CSRF protection for cookie-based authentication.
- Use CSP for browser storefronts where applicable.
- Consider HSTS, X-Content-Type-Options, Referrer-Policy, and Permissions-Policy.
- CORS and CSP solve different security problems.

## 15. PAYMENT SECURITY

Server must recalculate:

```text
Product price
Variant
Stock
Coupon
Shipping
Tax
Grand total
```

Never trust client-submitted totals or payment status.

Prefer provider-hosted/tokenized payment flows. Do not store unnecessary card data.

### Payment Webhook

```text
Provider
 ↓
HTTPS Webhook
 ↓
Signature Verification
 ↓
Event ID Validation
 ↓
Idempotency
 ↓
Persist Event
 ↓
Update Payment
 ↓
Update Order
```

An order must never be marked paid only from a Flutter callback.

## 16. INVENTORY & CHECKOUT

Stock changes must be server-controlled and create inventory movements.

Checkout must validate product, price, stock, coupon, shipping, customer data, and total before creating the authoritative order.

Use database transactions/locking where required to prevent overselling.

## 17. IDEMPOTENCY

Use `Idempotency-Key` for:
- Checkout
- Payment creation
- Invoice generation
- Subscription operations
- Message sending
- Webhook processing

Repeated requests must not create duplicate transactions.

## 18. WHATSAPP SECURITY

Protect:
- Provider credentials
- Phone identifiers
- Customer data
- Message content
- Delivery metadata

Never expose provider access tokens to Flutter. Sending must use a server-side provider adapter.

Marketing campaign messages must check `customers.whatsapp_opt_in = true` server-side before sending — client-side filtering is not sufficient. Every consent change must be written to `customer_consent_events` (`DATABASE_SCHEMA_LAAQO_v2.0.md` §17.1) as an append-only audit trail via `POST /api/v1/stores/{store_id}/customers/{customer_id}/consent` (`API_SPEC_LAAQO_v2.0.md` §22 "Consent") — never by a generic customer-update endpoint — so consent can be proven with a channel, timestamp, and source, not just a mutable boolean. Transactional messages (order/payment/shipping/invoice) are not gated by opt-in.

Webhook flow:

```text
Provider → Verify → Idempotency → Persist → Update Message → Domain Event
```

## 19. CUSTOMER DATA

Minimize PII such as:

```text
Name
Email
Phone/WhatsApp
Address
Location
Order history
```

Customers may access only their own profile, addresses, orders, invoices, and notifications.

Merchant access follows role and store ownership.

## 20. FILE & STORAGE SECURITY

Initial storage: **Cloudflare R2**.

Use signed upload URLs.

Validate:
- ownership
- tenant/store
- MIME
- extension
- size
- dimensions
- object path

Never trust client filenames.

Recommended path:

```text
stores/{store_id}/products/{product_id}/...
```

Flutter must never receive permanent storage credentials.

## 21. THEME SECURITY

Theme configuration is data, not executable code.

Never allow:
- SQL
- server-side scripts
- arbitrary backend code
- unsanitized executable HTML
- JavaScript injection

Allow only controlled schema values.

Validate URLs and reject unsafe schemes such as:

```text
javascript:
vbscript:
data:
```

where applicable.

Sanitize any user-generated HTML/content and use safe allowlists.

## 22. SQL / CODE INJECTION

Use parameterized queries or safe query builders.

Never concatenate user input into SQL.

Search, filter, and sort fields must use allowlists.

Never execute user content as shell, SQL, Dart, JavaScript, PHP, or template code.

## 23. SECRETS MANAGEMENT

Secrets include:

```text
Database credentials
Supabase service key
Payment secrets
WhatsApp tokens
OAuth secrets
R2 credentials
Email credentials
JWT signing secrets
```

Store only in secure server-side secret management/environment configuration.

Never commit secrets to Git.

## 24. MOBILE SECURITY

Flutter must never contain:
- database service-role keys
- payment secret keys
- WhatsApp provider secrets
- R2 private access keys
- backend master credentials

Use platform secure storage for sensitive session tokens. Do not store them in ordinary preferences, logs, or analytics.

## 25. LOGGING & AUDIT

Never log passwords, OTPs, tokens, secrets, or full sensitive customer payloads.

Audit important actions:

```text
Login/security events
Store setting changes
Product changes
Order status changes
Payment changes
Theme publish/rollback
Subscription changes
Staff permission changes
Super Admin actions
```

Audit logs should be append-oriented and protected from ordinary merchant modification.

## 26. SUPER ADMIN

Super Admin is high-risk.

Require:
- Strong authentication.
- Least privilege.
- Separate permissions.
- Audit every action.
- No shared accounts.
- MFA when available.
- Confirmation for destructive operations.

## 27. ABUSE PREVENTION

Protect against:

```text
Spam
Bot registration
OTP abuse
WhatsApp abuse
Campaign abuse
Storage abuse
API scraping
Fake orders
Coupon abuse
```

Use rate limits, quotas, entitlements, validation, monitoring, and account restrictions.

## 28. SUBSCRIPTION SECURITY

Feature access must be server-side:

```text
Authenticate
 ↓
Tenant
 ↓
Subscription
 ↓
Entitlement
 ↓
Usage Limit
 ↓
Execute
```

A hidden/disabled Flutter button is not a security control.

## 29. BACKUP & DATA RETENTION

Backups must:
- Be encrypted.
- Have restricted access.
- Have retention policy.
- Be tested through restore procedures.
- Never be public.

Define retention for audit logs, webhook payloads, customer data, deleted records, backups, and application logs.

## 30. INCIDENT RESPONSE

Process:

```text
Detect
 ↓
Contain
 ↓
Investigate
 ↓
Eradicate
 ↓
Recover
 ↓
Review
```

Maintain incident owner, timeline, impact assessment, evidence, remediation, and post-incident review.

## 31. DEPENDENCY & CI/CD SECURITY

Dependencies must be reviewed, version controlled, regularly updated, and vulnerability-scanned.

Pipeline:

```text
Format
 ↓
Static Analysis
 ↓
Unit Tests
 ↓
Security Checks
 ↓
Build
 ↓
Integration Tests
 ↓
Deploy
```

Never print secrets in CI logs.

Separate:

```text
Development
Staging
Production
```

with separate credentials and infrastructure.

## 32. SECURITY TESTING

Minimum tests:

### Authentication
- Invalid credentials
- Expired session
- OTP brute force
- Password reset abuse

### Authorization
- Cross-tenant access
- Cross-store access
- Role escalation
- IDOR/BOLA

### API
- Invalid input
- Rate limits
- Token misuse
- Replay/idempotency

### Database
- RLS
- Tenant isolation
- Privilege escalation

### Files
- Invalid MIME
- Oversized files
- Unsafe extensions
- Unauthorized object access

### Theme
- XSS
- Unsafe URLs
- Invalid schema
- Cross-tenant theme access

## 33. PRODUCTION SECURITY CHECKLIST

Before production:

- [ ] HTTPS enabled
- [ ] Authentication verified
- [ ] Authorization verified
- [ ] Tenant isolation tested
- [ ] RLS tested where applicable
- [ ] No secrets in client
- [ ] No secrets in Git
- [ ] Rate limits enabled
- [ ] OTP protected
- [ ] Payment webhook verified
- [ ] Shipping webhook verified
- [ ] WhatsApp webhook verified
- [ ] Idempotency implemented
- [ ] File uploads validated
- [ ] XSS protection tested
- [ ] SQL injection protections verified
- [ ] Audit logging enabled
- [ ] Backups verified
- [ ] Restore procedure tested
- [ ] Dependency security checked
- [ ] Production separated from staging/development

## 34. AI CODING AGENT RULES

Antigravity/Cursor and other coding agents must:

1. Never expose secrets.
2. Never put service-role keys in Flutter.
3. Never bypass authorization for convenience.
4. Never disable RLS simply to fix an error.
5. Never trust client prices/status.
6. Never cross tenant boundaries.
7. Never add arbitrary code execution to Theme System.
8. Never log credentials.
9. Never silently modify security boundaries.
10. Never remove security checks to make tests pass.
11. Add security tests for sensitive features.
12. Document security-impacting changes.

## 35. SECURITY CHANGE POLICY

Changes affecting:

```text
Authentication
Authorization
Tenant isolation
RLS
Payment
Webhooks
Storage
Secrets
Super Admin
Subscription entitlement
```

must document:

```text
Security impact
Affected modules
Migration impact
Test plan
Rollback plan
```

## 36. DEFINITION OF DONE

A security-sensitive feature is complete when:
- Threats are identified.
- Authentication is defined.
- Authorization is defined.
- Tenant scope is defined.
- Input validation exists.
- Sensitive data is minimized.
- Rate limiting is considered.
- Audit logging is considered.
- Idempotency exists where needed.
- Unauthorized-access tests exist.
- Documentation is updated.

## 37. FINAL SECURITY VISION

```text
Secure Authentication
+
Strict Authorization
+
Tenant Isolation
+
RLS Defense-in-Depth
+
Secure APIs
+
Verified Webhooks
+
Idempotency
+
Safe Storage
+
Protected Secrets
+
Abuse Prevention
+
Auditability
+
Continuous Testing
```

> **Never trust the client, never cross tenant boundaries, and never expose secrets.**

## 38. MERCHANT PROVISIONING SECURITY

For self-service onboarding, authenticated identity determines the initial owner. Never trust client-provided `tenant_id`, `owner_user_id`, or membership role. Authorization remains `User → Membership → Tenant → Store → Resource`. Protect provisioning against duplicate/replay requests, cross-tenant assignment, privilege escalation, and partial failure. Use idempotency (`idempotency_keys`, `scope = merchant_onboarding`) and safe recovery; do not expose internal provisioning errors. Subdomain provisioning by `DomainService` follows the same rule: never trust a client-supplied subdomain/hostname as already verified. Full flow: `MERCHANT_ONBOARDING_LAAQO_v2.0.md`.
