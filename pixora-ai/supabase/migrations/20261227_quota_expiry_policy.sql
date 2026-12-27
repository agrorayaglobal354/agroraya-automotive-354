-- PIXORA AI quota policy foundation
-- Apply after supabase/schema.sql. Review in staging before production.
-- This migration defines catalog and ledger structures; trusted server functions
-- must still enforce Pro eligibility, payment verification, atomic usage and expiry.

alter table public.usage_periods
  add column if not exists editing_credits_allowance integer not null default 0 check (editing_credits_allowance >= 0),
  add column if not exists editing_credits_used integer not null default 0 check (editing_credits_used >= 0),
  add column if not exists downloads_allowance integer not null default 0 check (downloads_allowance >= 0);

create table if not exists public.quota_topup_products (
  product_code text primary key,
  category text not null check (category in ('editing','download','combo')),
  editing_credits integer not null default 0 check (editing_credits >= 0),
  download_units integer not null default 0 check (download_units >= 0),
  price_idr integer not null check (price_idr > 0),
  tax_inclusive boolean not null default true,
  active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  check (editing_credits > 0 or download_units > 0)
);

insert into public.quota_topup_products
  (product_code,category,editing_credits,download_units,price_idr,tax_inclusive,sort_order)
values
  ('editing_s','editing',10,0,49000,true,10),
  ('editing_m','editing',25,0,119000,true,20),
  ('editing_l','editing',50,0,239000,true,30),
  ('editing_xl','editing',100,0,469000,true,40),
  ('download_s','download',0,10,15000,true,50),
  ('download_m','download',0,25,25000,true,60),
  ('download_l','download',0,50,45000,true,70),
  ('download_xl','download',0,100,79000,true,80),
  ('combo_s','combo',10,10,55000,true,90),
  ('combo_m','combo',25,25,129000,true,100),
  ('combo_l','combo',50,50,259000,true,110),
  ('combo_xl','combo',100,100,519000,true,120)
on conflict (product_code) do update set
  category=excluded.category,
  editing_credits=excluded.editing_credits,
  download_units=excluded.download_units,
  price_idr=excluded.price_idr,
  tax_inclusive=excluded.tax_inclusive,
  sort_order=excluded.sort_order;

create table if not exists public.quota_topup_orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  product_code text not null references public.quota_topup_products(product_code),
  plan_id text not null default 'pro' check (plan_id='pro'),
  subscription_period_starts_at timestamptz not null,
  subscription_period_ends_at timestamptz not null,
  amount_idr integer not null check (amount_idr > 0),
  payment_provider text,
  provider_order_id text unique,
  status text not null default 'pending'
    check (status in ('pending','paid','expired','refunded','failed')),
  paid_at timestamptz,
  -- Purchased top-up expires at the end of the current Pro subscription period.
  -- It does not roll over, including when bought partway through a period.
  expires_at timestamptz not null,
  created_at timestamptz not null default now(),
  check (subscription_period_ends_at > subscription_period_starts_at),
  check (expires_at = subscription_period_ends_at)
);

create index if not exists quota_topup_orders_user_expiry_idx
  on public.quota_topup_orders(user_id,expires_at,status);

create table if not exists public.quota_topup_ledger (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  order_id uuid references public.quota_topup_orders(id) on delete set null,
  quota_type text not null check (quota_type in ('editing','download')),
  delta integer not null check (delta <> 0),
  event_type text not null check (event_type in ('purchase','consume','refund','expiry','adjustment')),
  expires_at timestamptz,
  idempotency_key text unique,
  description text not null,
  created_at timestamptz not null default now()
);

create index if not exists quota_topup_ledger_user_created_idx
  on public.quota_topup_ledger(user_id,created_at desc);
create index if not exists quota_topup_ledger_user_expiry_idx
  on public.quota_topup_ledger(user_id,expires_at);

alter table public.quota_topup_products enable row level security;
alter table public.quota_topup_orders enable row level security;
alter table public.quota_topup_ledger enable row level security;

drop policy if exists "active quota topup products are public" on public.quota_topup_products;
create policy "active quota topup products are public"
  on public.quota_topup_products for select using (active=true);

drop policy if exists "owner reads own quota topup orders" on public.quota_topup_orders;
create policy "owner reads own quota topup orders"
  on public.quota_topup_orders for select using (auth.uid()=user_id);

drop policy if exists "owner reads own quota topup ledger" on public.quota_topup_ledger;
create policy "owner reads own quota topup ledger"
  on public.quota_topup_ledger for select using (auth.uid()=user_id);

-- No client INSERT/UPDATE/DELETE policies are intentionally provided.
-- Trusted Edge Functions must:
-- 1. Confirm an active Pro subscription and capture its current billing period.
-- 2. Read the active server-side product price; never trust client-supplied amounts.
-- 3. Verify payment webhook signatures and process each provider event idempotently.
-- 4. Grant top-up quota only after confirmed payment, with expires_at equal to
--    subscription_period_ends_at.
-- 5. Consume monthly package quota first, then unexpired paid top-up quota.
-- 6. Expire all unused monthly and top-up quota at the billing-period boundary.
-- 7. Refund quota only for confirmed platform/provider failures, using atomic
--    ledger operations. Prevent duplicate consumption and concurrent overspend.
-- 8. Enforce Pro-only eligibility server-side for every purchase and usage request.
