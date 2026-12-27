# PIXORA AI — All-in-One Creative Platform

PIXORA AI is being developed as a mobile-first, installable web platform for image generation and editing, product photography, graphic design, video, audio, asset management, brand kits, membership and prepaid credits.

## Repository safety
- Application code is contained in `pixora-ai/`.
- The existing automotive website at the repository root is not modified.
- This work is staged on branch `pixora-all-in-one`; it has not been merged into `main`.

## Preview
Expected GitHub Pages URL after Pages deployment and merge:
https://agrorayaglobal354.github.io/agroraya-automotive-354/pixora-ai/

## Product modules
- Overview dashboard and usage overview
- AI Image Studio: text-to-image, image-to-image, prompt enhancement, style and model selection, variations, character and style reference (provider integration pending)
- Image Editor: local browser adjustments; background removal, object removal, generative fill/expand and upscaling planned for secure AI services
- Product Studio: studio photography, lifestyle scenes, catalog image sets, marketplace images and batch workflows
- Design Studio: logo, poster, typography, social media, banner, brochure and automatic resize
- Video Studio: text-to-video, image-to-video, video-to-video, motion and upscale
- Voice & Music Studio: text-to-speech, voiceover, original music, sound effects and audio cleanup
- My Creations, My Assets, Brand Kit, Wallet, Membership and Settings

## Membership rules agreed for the product
- Free: introductory access for 3 months; 5 image generations per month; browser editor; creation preview; 2 downloads per month.
- Creator: 100 image generations per month; Creator-grade models and creator workflows.
- Pro: 400 image generations per month; premium model access and advanced workflows.
- Prepaid wallet: optional top-ups. No automatic wallet top-up or auto-debit.
- Previous draft prices are not active offers and are intentionally not published as confirmed prices.

Monthly generation quotas are product entitlements, not the same as prepaid wallet credits. Each model operation must have a server-side cost policy; video/audio jobs may use separate credit rates.

## Architecture
- Frontend: static, mobile-first PWA under GitHub Pages.
- Identity/database/storage: Supabase Auth, Postgres and private Storage.
- Server-side AI orchestration: Supabase Edge Functions or a separately hosted API service.
- AI providers: provider adapters selected by cost, quality, licensing and regional availability. No provider API key belongs in the browser.
- Billing: payment provider adapters and verified server webhooks. Wallet and subscription state are server-authoritative.
- Future mobile: installable PWA first; native wrappers can be evaluated after product-market validation.

## Backend setup
1. Create the Supabase project (Singapore region if available).
2. Run `supabase/schema.sql` in Supabase SQL Editor.
3. Configure email authentication and redirect URLs.
4. Create private Storage buckets for source and generated assets; enforce RLS and signed URLs.
5. Deploy Edge Functions for generation, quota reservation, wallet operations and verified payment webhooks.
6. Store all provider keys as server-side secrets only.
7. Connect the frontend using the Supabase project URL and anon key (anon key is public by design; service-role and provider secrets are not).
8. Test RLS, quotas, concurrent requests, refunds, duplicate webhooks, upload limits and account deletion.

## Current implementation status
The new frontend navigation and product-module screens are implemented as a UI/product shell. Browser-based image adjustments remain functional. AI generation, authentication, cloud storage, wallet, subscription checkout, model calls, history persistence and multimedia processing are not active until the backend and providers are configured. The interface explicitly labels these as pending rather than simulating a successful AI job.

## Production requirements
- Atomic server-side quota reservation and credit ledger operations.
- Idempotent payment webhook processing and signature verification.
- Strict upload validation, rate limits, abuse prevention and provider safety checks.
- Signed private asset URLs and retention/deletion controls.
- Terms, privacy notice, refunds/cancellation policy, licensing review and support contact.
- Cost monitoring per model, job type, resolution, retry and storage duration.
- Accessibility, localization, mobile QA and security testing.


## Multi-workspace product direction
The product decision is **all professions and skills, with separate workspaces per discipline under one account**.

### Account-level services (shared)
- One identity and sign-in across the platform.
- One subscription and entitlement profile.
- One prepaid wallet and transaction ledger; no automatic wallet debit.
- Shared notification preferences and account security.
- User-level storage allowance and billing controls.

### Workspace-level services (isolated by discipline)
- Workspace catalog and selected active workspace.
- Separate projects, project settings, assets, generations and brand kits.
- Discipline-specific tool panels, file formats, templates and AI assistants.
- Optional workspace members and role-based collaboration.
- Workspace archive/export and future workspace duplication.

### Initial workspace catalog
Architecture & BIM; Civil & Structural; Mechanical Engineering; Electrical & Electronics; Automotive & Mobility; Manufacturing & CNC; 3D & Animation; Programming & IT; Data, AI & Research; Graphic & UI/UX Design; Photography & Media; Fashion & Textile; Business & Marketing; Finance & Accounting; Education & Learning; Writing & Documentation.

The catalog is extensible. Additional professions can be added as workspace templates without creating a new account system.

### Workspace data model
- `workspace_catalog`: public catalogue of supported professional disciplines.
- `workspaces`: user-owned workspace instances, each optionally based on a catalogue template.
- `workspace_projects`: projects scoped to one workspace.
- `assets.workspace_id`, `generations.workspace_id`, and `brand_kits.workspace_id`: workspace scoping.
- `workspace_members`: future collaboration membership.
- Subscription and wallet remain account-level, not duplicated per workspace.

### Important current status
The new Workspaces screen and local active-workspace selector are a front-end preview. It does not yet create persistent cloud workspaces or isolate cloud files. The SQL schema is a foundation and requires a security review before production; storage bucket policies, complete member-role policies, atomic project creation and server-side authorization must be implemented and tested before enabling collaboration or multi-user access.
