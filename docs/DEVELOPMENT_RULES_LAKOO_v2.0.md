# LAKOO — DEVELOPMENT RULES

**Version:** 2.0  
**Status:** Architecture Baseline v2.0 — Consolidated, Consistent Source of Truth  
**Product:** Lakoo  
**Primary Stack:** Flutter + Dart + Riverpod + go_router + PostgreSQL/Supabase + Cloudflare R2

---

## 1. PURPOSE

Dokumen ini menjadi aturan kerja development Lakoo agar seluruh codebase:

- Modular
- Konsisten
- Mudah di-maintain
- Mudah di-test
- Cepat dan smooth
- Aman
- Mudah dikembangkan
- Tidak bergantung pada satu developer atau AI agent

Aturan ini berlaku untuk developer maupun AI coding agent seperti Antigravity/Cursor.

---

# 2. SOURCE OF TRUTH

Sebelum coding, baca **seluruh** Architecture Baseline v2.0 sesuai urutan berikut — tidak boleh melewati satu pun, termasuk `MERCHANT_ONBOARDING`:

```text
PRD_LAKOO_v2.0.md
 ↓
BLUEPRINT_LAKOO_v2.0.md
 ↓
ARCHITECTURE_LAKOO_v2.0.md
 ↓
MERCHANT_ONBOARDING_LAKOO_v2.0.md
 ↓
DATABASE_SCHEMA_LAKOO_v2.0.md
 ↓
API_SPEC_LAKOO_v2.0.md
 ↓
THEME_SYSTEM_LAKOO_v2.0.md
 ↓
UI_UX_DESIGN_BRIEF_LAKOO_v2.0.md
 ↓
SECURITY_LAKOO_v2.0.md
 ↓
DEVELOPMENT_RULES_LAKOO_v2.0.md
 ↓
MASTER_IMPLEMENTATION_PROMPT_LAKOO_v2.0.md
```

`MERCHANT_ONBOARDING` diletakkan sebelum `DATABASE_SCHEMA`/`API_SPEC` secara sengaja: dokumen itu menjelaskan bagaimana tenant/store dibuat, dan desain tabel/endpoint provisioning diturunkan darinya — bukan sebaliknya. `UI_UX_DESIGN_BRIEF` diletakkan setelah `THEME_SYSTEM` karena UI/UX mengonsumsi schema tema yang sudah didefinisikan, dan sebelum `SECURITY`/`DEVELOPMENT_RULES` karena kedua dokumen tersebut mengatur bagaimana seluruh permukaan produk (termasuk UI ini) diimplementasikan secara aman.

Jika implementation bertentangan dengan dokumen, jangan diam-diam memilih salah satunya.

Identifikasi conflict dan dokumentasikan perubahan.

---

# 3. CORE DEVELOPMENT PRINCIPLES

1. Business Value First, Architecture Second.
2. Keep boundaries clear.
3. Prefer simple solutions.
4. Avoid premature abstraction.
5. Reuse stable components.
6. Never sacrifice security for speed.
7. Never sacrifice correctness for convenience.
8. Performance is a feature.
9. Test business-critical behavior.
10. Small changes are preferred over large uncontrolled refactors.

---

# 4. PROJECT STRUCTURE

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
├── assets/
├── docs/
├── pubspec.yaml
└── README.md
```

Feature structure:

```text
features/orders/
├── presentation/
├── application/
├── domain/
└── data/
```

---

# 5. LAYER RULES

## Presentation

Contains:

- Screens
- Widgets
- UI state
- Controllers/Notifiers

Must NOT:

- Query database directly.
- Contain complex business rules.
- Contain provider secrets.
- Calculate authoritative financial totals.

## Application

Contains:

- Use cases
- Commands
- Queries
- Workflow orchestration

## Domain

Contains:

- Entities
- Value objects
- Repository interfaces
- Domain rules

Domain must not depend on Flutter UI or Supabase SDK.

## Data

Contains:

- DTOs
- Repository implementations
- Data sources
- Mappers

## Infrastructure

Contains external provider adapters.

---

# 6. DEPENDENCY DIRECTION

Allowed:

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

Never create circular dependencies.

Never make domain depend on infrastructure.

---

# 7. FEATURE-FIRST RULE

Business functionality belongs inside its feature.

Examples:

```text
features/catalog
features/orders
features/customers
features/crm
features/marketing
features/theme
```

Do not put feature-specific business logic into `shared/`.

---

# 8. SHARED CODE RULE

Code belongs in shared/core only when:

- Used by multiple features.
- Has stable ownership.
- Has no feature-specific business rules.

Do not create a giant:

```text
shared/utils/
```

folder containing unrelated code.

---

# 9. RIVERPOD RULES

Use Riverpod for application state.

Rules:

- Prefer small providers.
- Providers should have clear ownership.
- Avoid one global application state.
- Avoid unnecessary rebuilds.
- Keep asynchronous state explicit.
- Dispose temporary state when appropriate.

Example:

```text
ProductListProvider
ProductDetailProvider
CartProvider
CheckoutProvider
OrderProvider
ThemeEditorProvider
```

---

# 10. UI STATE

Every asynchronous feature should represent:

```text
Initial
Loading
Success
Empty
Error
```

Where relevant:

```text
Refreshing
Submitting
Saving
Offline
```

Do not use arbitrary booleans such as:

```text
isLoading
isLoading2
isError
isErrorAgain
```

when a typed state model is clearer.

---

# 11. GO_ROUTER RULES

Use go_router for application navigation.

Rules:

- Centralize route definitions.
- Use route guards for authentication.
- Validate tenant/store context.
- Validate role/entitlement where necessary.
- Do not put sensitive data into URL parameters.
- Deep links must be handled safely.

---

# 12. WIDGET RULES

Widgets should be:

- Small.
- Reusable where appropriate.
- Predictable.
- Easy to test.

Avoid:

- Giant build methods.
- Business logic inside widgets.
- Direct API/database calls.
- Excessive nesting.

Extract a widget when it improves readability or reuse.

Do not create tiny components only to increase file count.

---

# 13. DESIGN SYSTEM RULES

All UI must use Lakoo Design System.

Use:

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

Do not create random values such as:

```text
Color(0x...)
padding: 13
radius: 17
```

when an existing design token applies.

---

# 14. RESPONSIVE DESIGN

Mobile is the source of truth.

Required targets:

```text
390×844
768×1024
1440×900
```

Rules:

- Avoid fixed widths that break on smaller screens.
- Use adaptive layouts.
- Respect safe areas.
- Support keyboard interaction.
- Use responsive navigation.
- Test real mobile devices.

---

# 15. PERFORMANCE RULES

Target:

> Smooth, native-like interaction with 60 FPS baseline.

Rules:

- Prefer `const` widgets.
- Minimize rebuilds.
- Use lazy lists.
- Paginate large datasets.
- Optimize images.
- Cache appropriate resources.
- Debounce search.
- Avoid unnecessary network calls.
- Avoid blocking the UI thread.
- Move heavy work to background/isolate processing when justified.
- Avoid unnecessary animations.

---

# 16. IMAGE RULES

Never load unnecessarily large images.

Use:

```text
Thumbnail
Medium
Large
Original
```

according to context.

Use optimized formats where supported.

Images below the fold should be lazy-loaded.

Use caching for repeated images.

---

# 17. NETWORK RULES

All network calls must:

- Have timeout.
- Handle errors.
- Support cancellation where appropriate.
- Map server errors to application errors.
- Avoid duplicate requests.

Retry only operations that are safe to retry.

Critical writes require idempotency.

---

# 18. API ACCESS RULE

Flutter must NOT directly execute business database queries.

Forbidden:

```dart
Supabase.instance.client
    .from('orders')
    .select();
```

inside widgets/pages.

Correct:

```text
Widget
 ↓
Controller
 ↓
Use Case
 ↓
Repository
 ↓
API/Data Source
```

---

# 19. REPOSITORY RULE

Domain/application code depends on interfaces.

Example:

```text
ProductRepository
```

Implementation:

```text
SupabaseProductRepository
ApiProductRepository
MockProductRepository
```

Changing the provider should not require rewriting business logic.

---

# 20. DTO / DOMAIN MODEL RULE

Do not expose raw API JSON throughout the UI.

Use:

```text
API DTO
 ↓
Mapper
 ↓
Domain Model
 ↓
Presentation Model if needed
```

This prevents backend contract details from spreading throughout the app.

---

# 21. BUSINESS LOGIC RULE

Business rules belong in application/domain/backend boundaries.

Examples:

- Order status transitions.
- Coupon eligibility.
- Stock reservation.
- Payment status.
- Subscription entitlement.
- Invoice totals.

Do not implement authoritative business rules only in Flutter.

---

# 22. MONEY RULE

Never use floating point for authoritative money calculations.

Use server/database numeric values.

Client formatting may convert values for display.

Server is the source of truth.

---

# 23. SECURITY RULES

Never:

- Store secrets in Flutter.
- Store service-role keys in client.
- Trust client role.
- Trust client price.
- Trust client payment status.
- Trust client tenant ID for authorization.
- Disable RLS as a shortcut.
- Log credentials.
- Commit `.env` secrets.

Follow `SECURITY_LAKOO_v2.0.md`.

---

# 24. MULTI-TENANT RULE

Every tenant-owned operation must verify:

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

Never assume an ID supplied by the client is authorized.

Test cross-tenant access for every sensitive feature.

---

# 25. DATABASE RULES

All schema changes must use migrations.

Never manually alter production schema.

Rules:

1. Define migration.
2. Test migration.
3. Test rollback/recovery strategy.
4. Update database documentation.
5. Update API contract if affected.
6. Update seed data when necessary.

---

# 26. RLS RULES

When using Supabase:

- RLS must remain enabled on protected tables.
- Policies must be tested.
- Never bypass RLS simply to make a feature work.
- Service-role access must remain server-side.

Any RLS change is a security-impacting change.

---

# 27. THEME SYSTEM RULES

Theme configuration is data.

Never allow arbitrary executable code.

Theme must use:

```text
Typed schema
Validation
Versioning
Draft
Preview
Publish
Rollback
```

Published versions are immutable.

Follow `THEME_SYSTEM_LAKOO_v2.0.md`.

---

# 28. FORM RULES

Every important form must include:

```text
Label
Input
Validation
Error
Loading
Success where applicable
```

Rules:

- Do not rely only on placeholder text.
- Validate client-side for UX.
- Validate server-side for security.
- Prevent duplicate submissions.
- Preserve input where safe after recoverable errors.

---

# 29. ERROR HANDLING

Use typed application errors:

```text
AuthenticationError
AuthorizationError
ValidationError
NotFoundError
ConflictError
NetworkError
PaymentError
ShippingError
StorageError
ProviderError
RateLimitError
```

UI messages must be user-friendly.

Do not expose stack traces or internal infrastructure details.

---

# 30. LOADING / EMPTY / ERROR UX

Every data-driven screen must have a deliberate:

```text
Loading
Success
Empty
Error
Retry
```

Avoid blank screens.

Prefer skeleton/loading placeholders for content-heavy screens.

---

# 31. OFFLINE / NETWORK RESILIENCE

Handle:

```text
No connection
Slow connection
Timeout
Temporary server error
Partial failure
```

Do not automatically retry dangerous financial operations without idempotency.

---

# 32. TESTING STRATEGY

## Unit Tests

Test:

- Domain rules.
- Use cases.
- Validators.
- Mappers.
- Calculations.

## Widget Tests

Test:

- Design system components.
- Critical forms.
- Important states.

## Integration Tests

Test:

```text
Login
Registration
Product creation
Checkout
Payment
Order processing
Theme publish
Subscription
```

---

# 33. TEST NAMING

Test names should describe behavior.

Good:

```text
should reject checkout when stock is insufficient
```

Avoid:

```text
test1
works
testOrder
```

---

# 34. MOCKING RULES

External providers should be mockable.

Examples:

```text
MockPaymentGateway
MockShippingProvider
MockWhatsAppProvider
MockStorageProvider
MockProductRepository
```

Tests must not depend on production provider credentials.

---

# 35. LOGGING RULES

Use structured logging.

Levels:

```text
DEBUG
INFO
WARN
ERROR
```

Never log:

```text
Password
OTP
Access token
Refresh token
API secrets
Payment secrets
```

Redact sensitive identifiers.

---

# 36. ANALYTICS RULES

Analytics must not become a source of sensitive data leakage.

Do not send:

- Passwords.
- OTPs.
- Access tokens.
- Full customer addresses.
- Payment secrets.

Track only data required for product analytics.

---

# 37. ACCESSIBILITY RULES

UI should provide:

- Minimum 44px touch targets.
- Sufficient contrast.
- Visible focus states.
- Semantic labels.
- Accessible icon buttons.
- Keyboard-friendly forms.
- Text that scales appropriately.

Do not rely only on color to communicate state.

---

# 38. LOCALIZATION

User-facing text should not be scattered as unexplained literals throughout complex logic.

Initial language:

```text
Indonesian
```

Prepare architecture for future localization.

---

# 39. NAMING CONVENTIONS

Use clear names.

Dart:

```text
PascalCase → classes/widgets
camelCase → variables/functions
snake_case → file names where Flutter convention applies
```

Examples:

```text
ProductCard
ProductRepository
getProduct()
product_detail_page.dart
```

Avoid abbreviations unless universally understood.

---

# 40. FILE SIZE RULE

Do not let files become unnecessarily large.

If a file contains multiple unrelated responsibilities, split it by responsibility.

Do not split purely for arbitrary line-count targets.

---

# 41. COMMENT RULES

Prefer self-explanatory code.

Comments should explain:

- Why something exists.
- Important constraints.
- Security decisions.
- Non-obvious business rules.

Do not comment obvious code.

---

# 42. DEPENDENCY RULES

Before adding a package:

1. Verify that Flutter/Dart does not already provide the capability.
2. Check maintenance status.
3. Check license.
4. Check security/reputation.
5. Check bundle/performance impact.
6. Check compatibility.
7. Document the reason.

Avoid dependency bloat.

---

# 43. GIT WORKFLOW

Use small, focused commits.

Example:

```text
feat(auth): add WhatsApp OTP flow
fix(cart): prevent duplicate item quantity update
refactor(theme): extract section registry
test(order): add status transition tests
docs(api): update checkout contract
```

Avoid commits such as:

```text
update
fix
changes
final
```

---

# 44. BRANCHING

Recommended:

```text
main
develop
feature/*
fix/*
refactor/*
```

Production releases must come from a controlled release process.

---

# 45. PULL REQUEST RULES

Every meaningful PR should explain:

```text
What changed?
Why?
Affected modules?
Security impact?
Database migration?
API changes?
Testing?
Screenshots for UI changes?
```

---

# 46. CODE REVIEW CHECKLIST

Review:

- Correctness.
- Architecture.
- Security.
- Tenant isolation.
- Performance.
- Error handling.
- Testing.
- UX.
- Maintainability.
- Documentation.

Do not approve solely because the feature visually works.

---

# 47. REFACTORING RULES

Refactor when:

- Complexity is demonstrably increasing.
- Duplication causes maintenance problems.
- Performance requires it.
- Security requires it.
- Architecture boundary is being violated.

Do not perform large refactors merely because a cleaner architecture is theoretically possible.

---

# 48. NO FEATURE REGRESSION

When implementing a new feature:

- Do not silently remove existing functionality.
- Do not change unrelated routes.
- Do not replace working components without reason.
- Run affected tests.
- Verify critical existing flows.

---

# 49. BACKWARD COMPATIBILITY

Changes to:

```text
Database
API
Theme schema
Local persistence
Navigation
```

must consider existing users and existing data.

Breaking changes require migration plans.

---

# 50. API CHANGE RULE

If API changes:

```text
API_SPEC
+
Repository
+
DTO
+
Domain mapping
+
Tests
```

must be reviewed together.

Do not silently change field meaning.

---

# 51. DATABASE CHANGE RULE

If database changes:

```text
Migration
+
Schema documentation
+
RLS
+
Repository
+
API
+
Tests
```

must be considered together.

---

# 52. FEATURE DEVELOPMENT FLOW

Recommended:

```text
Requirement
 ↓
Review PRD
 ↓
Review Blueprint
 ↓
Architecture impact
 ↓
Database/API impact
 ↓
UI implementation
 ↓
Domain/application implementation
 ↓
Integration
 ↓
Testing
 ↓
Security review
 ↓
Performance check
 ↓
Documentation
```

---

# 53. AI CODING AGENT WORKFLOW

Before changing code, AI agent must:

1. Inspect current project structure.
2. Read relevant documentation.
3. Identify affected feature.
4. Identify dependencies.
5. Check existing reusable components.
6. Check database/API contracts.
7. Plan changes.
8. Implement smallest coherent change.
9. Run tests/analyzer.
10. Review for regressions.
11. Summarize changes.

AI must not blindly rewrite the whole project.

---

# 54. AI AGENT STOP CONDITIONS

AI agent must stop and ask for clarification when:

- Requirement conflicts with security.
- Database migration is destructive.
- Existing business behavior is ambiguous.
- A change requires breaking API compatibility.
- A provider credential is requested in client code.
- Tenant isolation cannot be guaranteed.
- A destructive data operation is required.
- Architecture documents materially conflict.

---

# 55. AI AGENT PROHIBITIONS

Do not:

- Rewrite unrelated files.
- Delete working features.
- Replace the architecture without approval.
- Add random dependencies.
- Disable tests.
- Disable security controls.
- Hardcode production secrets.
- Bypass repository/application layers.
- Put database calls inside widgets.
- Copy-paste duplicate components when reusable components exist.

---

# 56. PERFORMANCE QUALITY GATE

Before feature completion:

- No obvious jank.
- No unnecessary rebuilds.
- Lists are lazy.
- Images are optimized.
- Network calls are asynchronous.
- Loading states exist.
- Error states exist.
- Large datasets are paginated.
- Real-device behavior is acceptable.

---

# 57. SECURITY QUALITY GATE

Before feature completion:

- Authentication requirement defined.
- Authorization enforced.
- Tenant ownership verified.
- Input validation implemented.
- Sensitive data protected.
- Secrets absent from client.
- Rate limiting considered.
- Idempotency implemented when required.
- Security tests added for sensitive flows.

---

# 58. DEFINITION OF DONE

A feature is Done when:

- Requirement is implemented.
- UI matches Lakoo Design System.
- Responsive behavior works.
- Architecture boundaries are respected.
- Business rules are in correct layers.
- API/database contracts are respected.
- Security controls are implemented.
- Loading/empty/error states exist.
- Tests cover critical behavior.
- Analyzer/build passes.
- No known critical regression exists.
- Documentation is updated.

---

# 59. RELEASE CHECKLIST

Before production release:

```text
Code
 ↓
Tests
 ↓
Static Analysis
 ↓
Security Review
 ↓
Database Migration Review
 ↓
API Compatibility Review
 ↓
Performance Check
 ↓
Staging
 ↓
Smoke Test
 ↓
Backup Verification
 ↓
Production
 ↓
Monitoring
```

---

# 60. FINAL DEVELOPMENT PHILOSOPHY

Lakoo should be developed as:

```text
Modular
+
Simple
+
Secure
+
Fast
+
Testable
+
Maintainable
+
Provider-Agnostic
```

The objective is not to create the most complicated architecture.

The objective is:

> **Build a system that remains easy to understand and cheap to change as Lakoo grows.**

# 61. DYNAMIC MERCHANT CREATION RULES

Forbidden:
```dart
const tenantId = "...";
const storeId = "...";
const planId = "...";
const themeId = "...";
const domainId = "...";
```
Also forbidden: merchant-specific email/ID branches. Required services: `MerchantOnboardingService`, `TenantService`, `MembershipService`, `StoreService`, `DomainService`, `SubscriptionService`, `ThemeService`. Flutter calls the onboarding use case/API and does not create authoritative ownership relationships. Test new merchant, existing merchant, idempotency, failure recovery, owner membership, subdomain provisioning, plan/theme assignment, and cross-tenant isolation.
