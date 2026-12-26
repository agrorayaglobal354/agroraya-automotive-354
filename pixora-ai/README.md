# PIXORA AI — GitHub Pages deployment + backend setup

## Current GitHub preview
The public preview is committed at:
`/pixora-ai/index.html`

Repository: https://github.com/agrorayaglobal354/agroraya-automotive-354

If GitHub Pages is enabled for this repository, the project URL is expected to be:
https://agrorayaglobal354.github.io/agroraya-automotive-354/pixora-ai/

The GitHub Pages setting must be checked in Repository → Settings → Pages. Select Deploy from a branch, branch `main`, folder `/ (root)`. The existing automotive website remains at the repository root.

## Important architecture
GitHub Pages serves static files only. It cannot run Node servers, keep API secrets private, execute payment webhooks or securely meter AI usage. Backend services must be hosted separately.

Recommended production components:
- Supabase Auth + Postgres + Storage + Edge Functions
- Gemini or another image model called only from a server-side Edge Function
- Xendit for Indonesia subscription payments, subject to merchant onboarding and recurring-payment activation
- A separate international payment provider after checking merchant eligibility and target-country coverage

## Supabase setup
1. Create a Supabase project.
2. Open SQL Editor and run `supabase/schema.sql`.
3. Configure Auth email confirmation, allowed redirect URLs and password policies.
4. Create private Storage buckets for user images. Use RLS and signed URLs.
5. Deploy Edge Functions for AI editing, checkout creation and verified payment webhooks.
6. Store provider secrets in Supabase Edge Function secrets, never in HTML or public GitHub files.

## Pricing draft — NOT LIVE
- Free: browser-based tools
- Creator: Rp79,000/month, proposed 100 AI credits
- Pro: Rp199,000/month, proposed 400 AI credits

Prices and quotas must be tested against actual model cost, image resolution, retries, payment fees, taxes, storage and support costs before sale.

## Not yet implemented
Authentication UI, production AI proxy, background/object editing models, payment checkout, signed webhooks, automatic renewals/cancellations, credit metering, admin console and private cloud gallery. Pricing buttons intentionally do not claim to accept payment.

## Security / release checklist
- Never commit API keys, service-role keys or payment secrets.
- Verify payment signatures and process webhooks idempotently.
- Never trust checkout success redirects as payment proof.
- Enforce subscription status and credits on the server.
- Add upload size/type limits, rate limits, image retention/deletion, privacy policy, terms, refund/cancellation policy and audit logs.
- Test renewal, failed payment, cancellation, refund, duplicate webhook, insufficient credits and account deletion.
