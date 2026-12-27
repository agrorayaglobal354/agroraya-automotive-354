# PIXORA AI — Commercial and Quota Policy

Status: product policy approved for implementation planning. Prices and tax assumptions remain subject to vendor, payment-route and tax validation before public launch.

## 1. Plan entitlements

| Plan | Included applications | Monthly editing quota | Monthly downloads | Top-up |
|---|---:|---:|---:|---|
| Free | 1: Photo Editor only | Not set in this editing-credit table | Not set | Not available |
| Creator | 1: Photo Editor only | Defined by Creator plan configuration | Defined by Creator plan configuration | Not available |
| Pro | 2 selected applications | 80 credits | 60 downloads | Available |

**Separate Free entitlement:** the previously agreed Free allowance is 5 AI photo generations per month for 3 months. The earlier 10-day free-trial concept was cancelled. This photo-generation allowance is a separate counter from editing credits and downloads. The Free plan's editing-credit and download allowances remain unspecified in this consolidated policy and must not be silently set to 3 credits/2 downloads.

Creator has broader Photo Editor access than Free, but its exact monthly editing/download quotas and price are not finalized. Creator cannot purchase top-ups. Historical draft prices Creator Rp79,000/100 photos and Pro Rp199,000/400 photos are superseded for current planning and must not be reused. The current Pro allowance is 80 editing credits and 60 downloads.

## 2. Payment deduction rule

- The previous 10-day Free Trial concept is cancelled.
- Only prepaid deposit/wallet balance may be deducted for paid usage. Do not implement automatic debit or automatic wallet top-up.
- Do not deduct from a saved card or bank account without an explicit new purchase confirmation.

## 3. Pro application add-ons

- Pro includes two selected child applications.
- Each additional application costs Rp50,000 per application per month.
- Application add-ons do not increase monthly editing credits or download quota.
- Quota is account-level and shared across all active applications, not multiplied per application.
- Application add-on entitlement must expire or renew in alignment with the subscription rules configured at checkout.

## 4. Pro-only top-up catalogue

| Product | Editing credits | Downloads | Tax-inclusive planning price |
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

Only users with an active Pro subscription may purchase top-ups. Free and Creator users cannot purchase editing, download or combo top-ups.

Top-up does not change the Pro base quota (80 editing credits and 60 downloads), does not add applications, and does not extend the subscription.

## 5. Expiry and no-rollover policy

- Monthly package editing and download quotas are valid only within the current subscription billing period.
- Unused monthly quota expires at the end of that billing period and never carries into the next period.
- Purchased top-up editing credits and downloads also expire at the end of the same current Pro billing period.
- A top-up purchased partway through a billing period is valid only until that period ends; it does not receive a separate 30- or 90-day term.
- No unused monthly or top-up quota accumulates, stacks into a later period, or transfers to another account.
- At renewal, a new monthly allowance is granted according to the active plan. Expired balances are not added to the new allowance.
- Show the expiry date/time clearly before checkout and in the account's quota history.

## 6. Consumption order and refunds

- Consume the current monthly package quota first.
- After monthly quota is exhausted, consume unexpired paid top-up quota.
- Editing operations with different resource costs may consume multiple credits according to a published operation-rate table.
- A confirmed platform/provider failure must release or refund the reserved quota through an idempotent server-side ledger operation.
- A successful download of the same generated file should not consume quota again when treated as a repeat download; apply reasonable anti-abuse controls.
- No client-side balance changes are trusted. All quota reservations, consumption, refunds and expiry are server-authoritative and atomic.

## 7. Top-up financial assumptions

Planning assumptions used for initial price modelling (not vendor quotations):
- Standard AI editing operation: Rp1,500 provider/model cost per credit.
- Additional server/processing allocation: Rp200 per credit.
- Storage and bandwidth allocation: Rp100 per credit.
- Retry/failure reserve: Rp100 per credit.
- Total editing cost assumption: Rp1,900 per credit.
- Download distribution/storage assumption: Rp200 per successful download.
- Infrastructure reserve: allocate 20% of top-up revenue (after separating any applicable indirect tax) for future server, GPU worker, storage and bandwidth capacity.
- Server scaling is usage-based, triggered by measured queue, CPU/GPU, storage and bandwidth needs.
- Top-up prices are modelled as tax-inclusive. Actual VAT/PPN, income tax, withholding tax, marketplace commission and payment-gateway charges must be determined for the registered entity and transaction route.
- Corporate income tax is assessed on taxable profit, not treated as a flat percentage of gross sales. Do not hard-code an assumed tax rate as a final tax rule.

## 8. Payment route and platform store caution

- Before launch, validate Google Play and Apple App Store rules for digital goods, in-app purchases, subscriptions, alternative billing and any eligible small-business/fee programmes in Indonesia.
- Confirm whether each top-up is an in-app digital purchase and whether the store's billing system is mandatory for the chosen app distribution model.
- Model separate fee scenarios for website payment gateway, Google Play and Apple.
- Never assume a single 15% store fee applies to every developer, region, app or transaction.
- Display final tax-inclusive price and applicable terms before purchase.

## 9. Required backend enforcement

The SQL migration adds catalog and ledger foundations only. Production activation requires trusted server functions that:
1. Verify an active Pro subscription before accepting a top-up order.
2. Use server-side catalogue prices and reject client-supplied price/quantity tampering.
3. Verify payment webhook signatures and idempotency.
4. Grant purchased balances only after confirmed payment.
5. Set every top-up expiry to the current Pro subscription period end.
6. Reset monthly quota at the subscription-period boundary without rollover.
7. Consume monthly allowance before unexpired top-up balances.
8. Expire unused monthly and top-up balances at the billing-period boundary.
9. Enforce atomic reservations, concurrency protection, refunds and audit logging.
10. Prevent Free/Creator top-up purchase attempts even when calling APIs directly.

The migration does not by itself make checkout or quota enforcement live. It must be applied to the Supabase project, followed by implementation and testing of trusted Edge Functions and payment webhooks.
