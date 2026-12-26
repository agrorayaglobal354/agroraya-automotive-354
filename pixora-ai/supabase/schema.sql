-- PIXORA AI: initial Supabase schema. Review before production.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 display_name text,
 locale text not null default 'en',
 created_at timestamptz not null default now()
);
create table if not exists public.plans (
 id text primary key,
 name text not null,
 monthly_price_idr integer not null default 0,
 monthly_ai_credits integer not null default 0,
 active boolean not null default true
);
insert into public.plans(id,name,monthly_price_idr,monthly_ai_credits) values
 ('free','Free',0,0),('creator','Creator',79000,100),('pro','Pro',199000,400)
on conflict(id) do nothing;
create table if not exists public.subscriptions (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 plan_id text not null references public.plans(id),
 payment_provider text,
 provider_subscription_id text unique,
 status text not null default 'inactive',
 period_ends_at timestamptz,
 created_at timestamptz not null default now()
);
create table if not exists public.credit_ledger (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 delta integer not null,
 reason text not null,
 provider_event_id text unique,
 created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.plans enable row level security;
alter table public.subscriptions enable row level security;
alter table public.credit_ledger enable row level security;
create policy "profile owner reads" on public.profiles for select using (auth.uid()=user_id);
create policy "profile owner updates" on public.profiles for update using (auth.uid()=user_id);
create policy "active plans are public" on public.plans for select using (active=true);
create policy "owner reads subscriptions" on public.subscriptions for select using (auth.uid()=user_id);
create policy "owner reads credits" on public.credit_ledger for select using (auth.uid()=user_id);
-- No client-side INSERT/UPDATE policies for subscriptions or credit ledger.
-- Only trusted server functions with service-role credentials may write billing data.
