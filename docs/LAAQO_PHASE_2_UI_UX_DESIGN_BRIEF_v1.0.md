# LAAQO — PHASE 2 UI/UX DESIGN BRIEF
## Merchant Onboarding + Tenant / Store Foundation

**Version:** 1.0  
**Status:** Design Specification  
**Related Phase:** Phase 2 — Tenant / Merchant / Store / Theme Foundation  
**Platform:** Flutter  
**Design Approach:** Mobile-first, responsive desktop, native-like, fast, smooth

---

# 1. OBJECTIVE

Phase 2 UI/UX berfokus pada pengalaman merchant dari pertama kali membuat akun sampai berhasil memiliki toko Laaqo.

Tujuan:
- Merchant dapat membuat toko tanpa bantuan admin.
- Onboarding sederhana dan tidak terlalu panjang.
- Store name dan subdomain dapat dipilih secara dinamis.
- Merchant dapat memilih initial theme.
- Feedback provisioning jelas.
- Merchant dapat membuka toko atau dashboard setelah selesai.
- UI mobile-first dan responsive.
- Tidak ada merchant, tenant, store, theme, atau domain yang di-hardcode.

# 2. CORE ONBOARDING FLOW

```text
Welcome
 ↓
Login / Register
 ↓
Authentication
 ↓
Check User
 ↓
Create Store
 ↓
Choose Store URL
 ↓
Choose Starting Theme
 ↓
Create / Provision Store
 ↓
Store Ready
 ↓
Open Store / Dashboard
```

Existing merchant:

```text
Login
 ↓
Authentication
 ↓
Tenant / Store Resolution
 ↓
Merchant Dashboard
```

# 3. UX PRINCIPLES

## Mobile First

Target utama:

```text
390 × 844
```

Responsive:

```text
768 × 1024
1440 × 900
```

Desktop bukan sekadar memperbesar mobile.

## Progressive Onboarding

MVP onboarding hanya meminta:
1. Store Name
2. Store Category
3. Store Subdomain
4. Initial Theme

Informasi lain dilengkapi kemudian melalui Store Settings.

## Clear Progress

Mobile:

```text
● ○ ○ ○
```

atau `Step 1 of 4`.

Desktop dapat menggunakan vertical stepper.

## Immediate Feedback

Subdomain:

```text
User typing
 ↓
Debounce
 ↓
Availability Check
 ↓
Available / Taken / Invalid
```

## Error Recovery

Gunakan error yang dapat dipulihkan:

```text
We couldn't create your store.

[ Try Again ]
```

atau:

```text
This store URL is already taken.

[ Choose Another URL ]
```

# 4. AUTHENTICATION SCREENS

## Welcome

```text
┌─────────────────────────────┐
│          LAAQO              │
│                             │
│     Start selling online    │
│       with Laaqo            │
│                             │
│      [ Get Started ]        │
│                             │
│      Already have an        │
│      account? Sign in       │
└─────────────────────────────┘
```

## Login

Fields:
- Email
- Password

Actions:
- Sign In
- Continue with Google
- Continue with WhatsApp
- Forgot Password
- Create Account

States:
- Default
- Loading
- Invalid Credentials
- Network Error
- Success

## Register

Fields:
- Name
- Email
- Password
- Confirm Password

Actions:
- Create Account
- Continue with Google
- Continue with WhatsApp
- Sign In

## WhatsApp Login

```text
WhatsApp number
+62 ─────────────────

[ Continue ]
```

OTP:

```text
Enter verification code

[ _ ][ _ ][ _ ][ _ ][ _ ][ _ ]

Didn't receive the code?
Resend
```

Do not expose provider implementation details.

## Authentication Error

```text
Unable to sign you in.

Please check your connection
and try again.

[ Try Again ]
```

# 5. CREATE STORE

Mobile:

```text
←

Create your store

Start building your online store.

Store name

┌─────────────────────────────┐
│ e.g. Budi Fashion           │
└─────────────────────────────┘

Store category

┌─────────────────────────────┐
│ Fashion                  ▼  │
└─────────────────────────────┘

[ Continue ]

● ○ ○ ○
```

Required:
- Store name
- Store category

## Store Name

Rules:
- Required.
- Clear validation.
- Preserve input when navigating back.
- Show character limit if applicable.

Example:

`Store name is required.`

## Store Category

Example controlled list:

```text
Fashion
Beauty
Food & Beverage
Electronics
Home & Living
Services
Other
```

Final categories must follow the official product/domain specification.

# 6. CHOOSE STORE URL

```text
←

Choose your store URL

Your customers will use this
address to visit your store.

┌─────────────────────────────┐
│ budifashion                 │
└─────────────────────────────┘

budifashion.laaqo.com

✓ Available

[ Continue ]

● ● ○ ○
```

Platform domain must be configurable.

Recommended conceptual representation:

```text
{slug}.{PLATFORM_STORE_DOMAIN}
```

Do not hardcode production domain in business logic.

## Subdomain States

Checking:

```text
budifashion

Checking availability...
```

Available:

```text
✓ Available

budifashion.laaqo.com
```

Taken:

```text
✕ This URL is already taken.

[ Choose Another URL ]
```

Invalid:

```text
✕ This URL isn't available.

Use letters, numbers, and hyphens.
```

Network error:

```text
Couldn't check availability.

[ Try Again ]
```

## UX Rules

- Debounce availability checks.
- Do not block typing.
- Show loading state.
- Preserve entered value.
- Disable Continue while unresolved.
- Continue only when backend confirms availability.
- Never trust client-only availability checks.

# 7. CHOOSE STARTING THEME

```text
←

Choose your store style

You can customize it later.

┌──────────────┐  ┌──────────────┐
│   Preview    │  │   Preview    │
│              │  │              │
│   Minimal    │  │   Fashion    │
└──────────────┘  └──────────────┘

┌──────────────┐  ┌──────────────┐
│   Preview    │  │   Preview    │
│              │  │              │
│     Bold     │  │    Modern    │
└──────────────┘  └──────────────┘

[ Continue ]

● ● ● ○
```

Themes must originate from Theme System / `theme_presets`.

Do not hardcode merchant-specific themes.

Selected state:

```text
┌──────────────────┐
│     Preview      │
│                  │
│      Minimal     │
│                  │
│        ✓         │
└──────────────────┘
```

Full visual customization belongs to Phase 3.

# 8. CREATING STORE

```text
Creating your store

Setting up your store
✓

Creating storefront
✓

Setting up theme
◌

Preparing your store
```

Do not create fake progress. Reflect real provisioning states where available.

## Backend Provisioning Flow

```text
Create Tenant
 ↓
Create Owner Membership
 ↓
Create Store
 ↓
Create Store Settings
 ↓
Create Subscription
 ↓
Create Theme
 ↓
Create Initial Theme Version
 ↓
Create Store Defaults
 ↓
Create Domain
 ↓
Complete Onboarding
```

Provisioning must be idempotent. Retry must not create duplicate tenants, memberships, stores, subscriptions, themes, or domains.

# 9. PROVISIONING ERROR

```text
We couldn't finish setting up
your store.

Your account is safe.

[ Try Again ]
```

Optional:

`[ Back to Store Setup ]`

Do not expose database errors, stack traces, or provider details.

# 10. STORE READY

```text
┌─────────────────────────────┐
│                             │
│             ✓               │
│                             │
│      Your store is ready!   │
│                             │
│      Budi Fashion           │
│                             │
│   budifashion.laaqo.com     │
│                             │
│    [ Open My Store ]        │
│                             │
│    [ Go to Dashboard ]      │
│                             │
└─────────────────────────────┘
```

Primary CTA: `Open My Store`

Secondary CTA: `Go to Dashboard`

# 11. FIRST DASHBOARD ENTRY

```text
Welcome to Laaqo 👋

Budi Fashion

Your store is ready.

[ Customize Store ]
```

Setup checklist:

```text
Store Setup

✓ Store created
○ Add your first product
○ Configure payment
○ Configure shipping
○ Complete store profile
```

Do not overload first dashboard view.

# 12. MERCHANT MOBILE SHELL

```text
┌─────────────────────────────┐
│                             │
│        Dashboard            │
│                             │
│        CONTENT              │
│                             │
├─────────────────────────────┤
│ Home Orders Products More   │
└─────────────────────────────┘
```

Primary destinations:

```text
Dashboard
Orders
Products
More
```

`More` contains future modules:

```text
Inventory
Customers
CRM
Marketing
WhatsApp
Theme
Analytics
Billing
Store Settings
```

Do not put all modules in bottom navigation.

# 13. STORE SWITCHER FOUNDATION

MVP:

```text
1 Tenant = 1 Store
```

Prepare UI for future multi-store support without implementing multi-store functionality.

Header:

```text
Budi Fashion ▼
```

Future:

```text
Budi Fashion
├── Budi Fashion
├── Budi Kids
└── Budi Official
```

# 14. DESKTOP ONBOARDING

```text
┌────────────────────────────────────────────────────┐
│ LAAQO                                              │
├──────────────────────┬─────────────────────────────┤
│ STEP INDICATOR       │ FORM                        │
│                      │                             │
│ ✓ Account            │ Create your store           │
│ ● Store              │                             │
│ ○ URL                │ Store name                  │
│ ○ Theme              │ ┌─────────────────────────┐ │
│                      │ │                         │ │
│                      │ └─────────────────────────┘ │
│                      │                             │
│                      │ [ Continue ]                │
└──────────────────────┴─────────────────────────────┘
```

Mobile uses compact progress indicators; desktop can use a left-side stepper.

# 15. RESPONSIVE RULES

## Mobile
- Single column.
- Bottom navigation.
- Bottom sheets for contextual selections.
- Large touch targets.
- Compact header.
- Full-screen onboarding steps.

## Tablet
- Wider form container.
- Larger theme preview grid.
- Comfortable touch targets.

## Desktop
- Two-column onboarding.
- Stepper.
- Larger theme previews.
- More whitespace.
- Form max-width for readability.

# 16. MOTION

Use subtle:
- Fade
- Slide
- Scale
- Shared transition
- Loading
- Success

Avoid excessive, decorative, or long animations.

# 17. COMPONENTS REQUIRED

Reuse Laaqo Design System.

Additional components:

```text
OnboardingStepper
ProgressDots
StoreNameField
CategorySelector
SubdomainField
AvailabilityIndicator
ThemePresetCard
ThemePreview
ProvisioningProgress
SetupChecklist
StoreReadyCard
StoreSwitcher
```

Components must be reusable and merchant-agnostic.

# 18. STATES

Every important Phase 2 screen must define:

```text
Default
Loading
Success
Error
Disabled
Empty
```

Especially:
- Authentication
- Store Name
- Category
- Subdomain
- Theme Selection
- Provisioning
- Store Ready

# 19. ACCESSIBILITY

- Minimum 44×44px touch target.
- Clear focus state.
- Semantic labels.
- Accessible buttons.
- Sufficient contrast.
- Error messages associated with inputs.
- Do not communicate state using color alone.
- Support text scaling.

# 20. SECURITY UX

Never display:
- Access tokens
- Refresh tokens
- Internal IDs
- Database IDs
- Provider secrets
- Internal error details

Only show business-level errors.

# 21. PERFORMANCE UX

- Non-blocking UI.
- Debounced subdomain checks.
- Appropriate loading/skeleton states.
- Optimized theme preview images.
- Lazy-load theme previews when appropriate.
- Preserve form state.
- Smooth transitions.

# 22. FIGMA DELIVERABLES

Create these screens:

```text
01 Welcome
02 Login
03 Register
04 WhatsApp Login
05 OTP
06 Authentication Error

07 Create Store
08 Store Category
09 Choose Store URL
10 Subdomain Checking
11 Subdomain Available
12 Subdomain Taken
13 Subdomain Error

14 Choose Theme
15 Theme Preview
16 Creating Store
17 Provisioning Error
18 Store Ready

19 Dashboard First Entry
20 Setup Checklist
21 Store Switcher
22 Merchant Bottom Navigation
23 More Menu
```

Important screens must have:

```text
Mobile
Tablet
Desktop
```

Use Figma variants for states where appropriate.

# 23. PROTOTYPE FLOWS

## New Merchant

```text
Welcome
 ↓
Register
 ↓
Create Store
 ↓
Choose URL
 ↓
Choose Theme
 ↓
Creating Store
 ↓
Store Ready
 ↓
Open Store
```

## Existing Merchant

```text
Login
 ↓
Authenticated
 ↓
Dashboard
```

## Invalid Subdomain

```text
Choose URL
 ↓
Checking
 ↓
Taken
 ↓
Change URL
 ↓
Available
```

## Provisioning Failure

```text
Creating Store
 ↓
Error
 ↓
Retry
 ↓
Store Ready
```

# 24. UI/UX ACCEPTANCE CRITERIA

- [ ] Mobile-first design complete.
- [ ] Desktop responsive design complete.
- [ ] Authentication screens complete.
- [ ] Merchant onboarding complete.
- [ ] Store name flow complete.
- [ ] Category selection complete.
- [ ] Subdomain flow complete.
- [ ] Availability states complete.
- [ ] Initial theme selection complete.
- [ ] Provisioning state complete.
- [ ] Provisioning error/retry complete.
- [ ] Store Ready complete.
- [ ] Dashboard first entry complete.
- [ ] Merchant bottom navigation complete.
- [ ] Store switcher foundation complete.
- [ ] Loading states complete.
- [ ] Empty states complete.
- [ ] Error states complete.
- [ ] Accessibility considered.
- [ ] Critical prototype flows complete.

# 25. SCOPE BOUNDARY

Phase 2 does NOT design the complete:

- Product Management
- Inventory
- Cart
- Checkout
- Payment
- Shipping
- CRM
- WhatsApp
- Billing
- Super Admin
- Full Theme Customizer

Those belong to later phases.

Phase 2 establishes the merchant onboarding and application/store foundation experience.

# 26. RELATION TO PHASE 3

Phase 2 ends with:

```text
Merchant
 ↓
Tenant
 ↓
Store
 ↓
Domain
 ↓
Initial Theme
 ↓
Store Ready
```

Phase 3 focuses on:

```text
CUSTOMER STOREFRONT
+
FULL THEME CUSTOMIZER
```

Phase 3 will define the visual identity and customer shopping experience of Laaqo storefronts.

# 27. FINAL DESIGN PRINCIPLE

Laaqo onboarding should feel:

```text
Simple
Fast
Clear
Professional
Modern
Native-like
```

The merchant should be able to go from:

```text
"I want to create a store"
```

to:

```text
"My store is live"
```

without unnecessary complexity.

> The onboarding experience should make Laaqo feel easy before the merchant even sells their first product.
