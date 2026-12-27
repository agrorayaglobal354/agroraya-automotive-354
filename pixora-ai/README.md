# PIXORA AI — All-in-One Creative Platform

PIXORA AI is being developed as a mobile-first platform for image editing and generation, product photography, graphic design, video, audio, professional workspaces, asset management and subscriptions.

## Repository safety
- All PIXORA AI work is contained in `pixora-ai/`.
- The existing automotive website at the repository root must remain untouched.

## Preview
Expected GitHub Pages URL after deployment:
https://agrorayaglobal354.github.io/agroraya-automotive-354/pixora-ai/

## Product modules
- Overview dashboard and usage overview
- Photo Editor / Image Editor
- AI Image Studio
- Product Studio
- Design Studio
- Video Studio
- Voice & Music Studio
- Professional workspaces for multiple disciplines
- My Creations, My Assets, Brand Kit, Wallet, Membership and Settings

AI generation, cloud persistence, checkout and multimedia processing require backend/provider configuration. The current frontend is a product shell; do not represent pending integrations as live services.

## Commercial membership policy (product decision; not yet active billing)
- **Free:** one application only (Photo Editor); 5 AI photo generations per month for the first 3 months. The earlier 10-day free-trial concept is cancelled.
- **Creator:** one application only (Photo Editor); expanded access is intended, but its exact monthly quotas and price are not finalized. Creator cannot purchase quota top-ups.
- The Free photo-generation allowance is a separate entitlement from editing credits and download quota; do not merge or substitute these counters.
- Only the user's prepaid deposit/wallet balance may be deducted for paid usage; do not enable automatic debit or charge a saved payment method without a new explicit purchase.
- **Pro:** two included applications selected from the application marketplace; 80 AI editing credits and 60 downloads per monthly subscription period.
- Pro may add applications for **Rp50,000 per application per month**. Added applications do not increase editing credits or download quota.
- Only Pro accounts may purchase editing, download or combo top-ups.
- Pro top-up does not change the base monthly quota or application entitlements.
- Monthly package quota and purchased top-up quota are both non-rollover: unused balances expire at the end of the current subscription period and do not accumulate into the next period. Top-up purchased mid-period also expires at that period's end.
- Failed processing caused by a confirmed platform/provider error must restore the reserved quota. Re-downloading the same previously generated file should not consume another download, subject to anti-abuse controls.

### Pro top-up catalogue (draft commercial prices; tax-inclusive planning)
| Product | Editing credits | Downloads | Price |
|---|---:|---:|---:|
| Editing S | 10 | 0 | Rp49,000 |
| Editing M | 25 | 0 | Rp119,000 |
| Editing L | 50 | 0 | Rp239,000 |
| Editing XL | 100 | 0 | Rp469,000 |
| Download S | 0 | 10 | Rp15,000 |
| Download M | 0 | 25 | Rp25,000 |
| Download L | 0 | 50 | Rp45,000 |
| Download XL | 0 | 100 | Rp79,000 |
| Combo S | 10 | 10 | Rp55,000 |
| Combo M | 25 | 25 | Rp129,000 |
| Combo L | 50 | 50 | Rp259,000 |
| Combo XL | 100 | 100 | Rp519,000 |

Prices are planning recommendations, not active checkout offers. Earlier draft prices of Creator Rp79,000/100 photos and Pro Rp199,000/400 photos are historical drafts and are superseded for planning by the current Pro quota of 80 editing credits and 60 downloads; they must not be reused in the UI or checkout. Tax treatment, app-store fees, payment-gateway rates and provider costs must be confirmed for the actual legal entity, storefront and transaction route before launch. The 20% infrastructure reserve is an internal allocation from top-up revenue, not a tax or payment-provider charge. Server capacity is scaled according to measured usage.

See `docs/commercial-quota-policy.md` and `supabase/migrations/20261227_quota_expiry_policy.sql`.

## Architecture
- Frontend: mobile-first web/PWA under `pixora-ai/`.
- Identity/database/storage: Supabase Auth, Postgres and private Storage.
- Server-side AI orchestration: Supabase Edge Functions or a separately hosted API service.
- AI providers: provider adapters selected by cost, quality, licensing and regional availability. No provider API key belongs in the browser.
- Billing: payment provider adapters and verified server webhooks. Subscription and quota state must be server-authoritative.
- Mobile distribution: one PIXORA AI parent application with modular child applications/workspaces where store policies permit; do not assume each module needs a separate store listing.

## Backend setup
1. Create the Supabase project (Singapore region if available).
2. Apply `supabase/schema.sql`, then apply migrations in chronological order.
3. Configure authentication and redirect URLs.
4. Create private Storage buckets and enforce RLS and signed URLs.
5. Deploy Edge Functions for generation, atomic quota reservation, top-up purchases, quota expiry and verified payment webhooks.
6. Store provider keys as server-side secrets only.
7. Test RLS, quota reservation under concurrency, expiry, refunds, duplicate webhooks, upload limits and account deletion.

## Current implementation status
The frontend navigation and module screens are a UI/product shell. Browser-based image adjustments are available locally. AI generation, authentication, cloud storage, wallet, subscription checkout, top-up checkout, quota enforcement, payment webhooks and multimedia processing are not active until backend services and providers are configured. SQL migrations define the data foundation only; they do not by themselves activate a secure payment or quota workflow.

## Production requirements
- Atomic server-side quota reservation and credit ledger operations.
- Top-up purchase eligibility check: active Pro subscription only.
- Top-up and monthly quota expiry at the subscription-period boundary; no rollover.
- Idempotent payment webhook processing and signature verification.
- Strict upload validation, rate limits, abuse prevention and provider safety checks.
- Signed private asset URLs and retention/deletion controls.
- Terms, privacy notice, refunds/cancellation policy, licensing review and support contact.
- Cost monitoring per model, job type, resolution, retry and storage duration.
- Accessibility, localization, mobile QA and security testing.

## Multi-workspace product direction
PIXORA AI serves multiple professions and skills with separate workspaces under one account.

### Account-level services (shared)
- One identity and sign-in across the platform.
- One subscription and entitlement profile.
- One wallet and transaction ledger.
- Shared notification preferences and account security.

### Workspace-level services (isolated by discipline)
- Separate projects, project settings, assets, generations and brand kits.
- Discipline-specific tool panels, file formats, templates and AI assistants.
- Future workspace archive/export and collaboration.

The workspace catalog is extensible. Subscription and quota entitlements remain account-level and are not multiplied by the number of activated applications.
