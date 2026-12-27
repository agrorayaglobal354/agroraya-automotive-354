-- PIXORA AI: initial production-oriented data model.
-- Apply in a new Supabase project. Review and test in staging before production.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  locale text not null default 'en',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.plans (
  id text primary key,
  name text not null,
  monthly_price_idr integer not null default 0 check (monthly_price_idr >= 0),
  monthly_generations integer not null check (monthly_generations >= 0),
  free_duration_days integer,
  model_tier text not null default 'basic' check (model_tier in ('basic','creator','premium')),
  features jsonb not null default '{}'::jsonb,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
insert into public.plans(id,name,monthly_price_idr,monthly_generations,free_duration_days,model_tier,features) values
 ('free','Free',0,5,90,'basic','{"browser_editor":true,"history_preview":true,"downloads_per_month":2,"ai_video":false,"ai_audio":false}'::jsonb),
 ('creator','Creator',0,100,null,'creator','{"product_studio":true,"design_studio":true,"brand_kit":true,"cloud_history":true}'::jsonb),
 ('pro','Pro',0,400,null,'premium','{"premium_models":true,"upscaling":true,"batch_workflows":true,"priority_processing":true}'::jsonb)
on conflict(id) do update set name=excluded.name,monthly_generations=excluded.monthly_generations,free_duration_days=excluded.free_duration_days,model_tier=excluded.model_tier,features=excluded.features;

create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_id text not null references public.plans(id),
  payment_provider text,
  provider_customer_id text,
  provider_subscription_id text unique,
  status text not null default 'inactive' check (status in ('trialing','active','past_due','cancelled','expired','inactive')),
  started_at timestamptz,
  period_starts_at timestamptz,
  period_ends_at timestamptz,
  free_ends_at timestamptz,
  cancel_at_period_end boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists subscriptions_user_status_idx on public.subscriptions(user_id,status);

create table if not exists public.usage_periods (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_id text not null references public.plans(id),
  period_starts_at timestamptz not null,
  period_ends_at timestamptz not null,
  generations_used integer not null default 0 check (generations_used >= 0),
  downloads_used integer not null default 0 check (downloads_used >= 0),
  created_at timestamptz not null default now(),
  unique(user_id,period_starts_at)
);

create table if not exists public.wallet_accounts (
  user_id uuid primary key references auth.users(id) on delete cascade,
  balance_credits bigint not null default 0 check (balance_credits >= 0),
  updated_at timestamptz not null default now()
);
create table if not exists public.wallet_ledger (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  delta_credits bigint not null check (delta_credits <> 0),
  event_type text not null check (event_type in ('topup','spend','refund','adjustment','expiry')),
  description text not null,
  provider_event_id text unique,
  job_id uuid,
  created_at timestamptz not null default now()
);
create index if not exists wallet_ledger_user_created_idx on public.wallet_ledger(user_id,created_at desc);

create table if not exists public.generations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  tool text not null,
  provider text,
  model text,
  prompt text,
  status text not null default 'queued' check (status in ('queued','processing','succeeded','failed','cancelled')),
  quota_reserved boolean not null default false,
  credits_reserved bigint not null default 0 check (credits_reserved >= 0),
  input_asset_id uuid,
  output_asset_id uuid,
  error_code text,
  cost_microusd bigint,
  created_at timestamptz not null default now(),
  completed_at timestamptz
);
create index if not exists generations_user_created_idx on public.generations(user_id,created_at desc);

create table if not exists public.assets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  generation_id uuid references public.generations(id) on delete set null,
  bucket_id text not null,
  object_path text not null,
  media_type text not null,
  file_size_bytes bigint check (file_size_bytes is null or file_size_bytes >= 0),
  width integer,
  height integer,
  visibility text not null default 'private' check (visibility in ('private','shared')),
  created_at timestamptz not null default now(),
  unique(bucket_id,object_path)
);
alter table public.generations add constraint generations_input_asset_fk foreign key(input_asset_id) references public.assets(id) on delete set null;
alter table public.generations add constraint generations_output_asset_fk foreign key(output_asset_id) references public.assets(id) on delete set null;

create table if not exists public.brand_kits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  logo_asset_id uuid references public.assets(id) on delete set null,
  colors jsonb not null default '[]'::jsonb,
  fonts jsonb not null default '{}'::jsonb,
  brand_voice text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.workspaces (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now()
);
create table if not exists public.workspace_members (
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','admin','member')),
  created_at timestamptz not null default now(),
  primary key(workspace_id,user_id)
);
create table if not exists public.payment_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null,
  provider_event_id text not null,
  event_type text not null,
  processed_at timestamptz,
  payload_hash text,
  created_at timestamptz not null default now(),
  unique(provider,provider_event_id)
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public
as $$
begin
  insert into public.profiles(user_id,display_name)
  values(new.id,coalesce(new.raw_user_meta_data->>'name',''))
  on conflict(user_id) do nothing;
  insert into public.wallet_accounts(user_id,balance_credits)
  values(new.id,0) on conflict(user_id) do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created_pixora on auth.users;
create trigger on_auth_user_created_pixora after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.plans enable row level security;
alter table public.subscriptions enable row level security;
alter table public.usage_periods enable row level security;
alter table public.wallet_accounts enable row level security;
alter table public.wallet_ledger enable row level security;
alter table public.generations enable row level security;
alter table public.assets enable row level security;
alter table public.brand_kits enable row level security;
alter table public.workspaces enable row level security;
alter table public.workspace_members enable row level security;
alter table public.payment_events enable row level security;

create policy "profile owner reads" on public.profiles for select using(auth.uid()=user_id);
create policy "profile owner updates" on public.profiles for update using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy "active plans are public" on public.plans for select using(active=true);
create policy "owner reads subscriptions" on public.subscriptions for select using(auth.uid()=user_id);
create policy "owner reads usage" on public.usage_periods for select using(auth.uid()=user_id);
create policy "owner reads wallet" on public.wallet_accounts for select using(auth.uid()=user_id);
create policy "owner reads wallet ledger" on public.wallet_ledger for select using(auth.uid()=user_id);
create policy "owner reads generations" on public.generations for select using(auth.uid()=user_id);
create policy "owner reads assets" on public.assets for select using(auth.uid()=user_id);
create policy "owner manages brand kits" on public.brand_kits for all using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy "owner reads workspaces" on public.workspaces for select using(auth.uid()=owner_id);
create policy "members read workspace membership" on public.workspace_members for select using(auth.uid()=user_id);
-- No client write policies for subscriptions, usage, wallet, generations or payment events.
-- Trusted Edge Functions must enforce ownership, reserve quota atomically, verify
-- provider webhook signatures, use idempotency keys and write financial ledgers.


-- Multi-workspace foundation: one identity, independent professional workspaces.
create table if not exists public.workspace_catalog (
  id text primary key,
  name text not null,
  category text not null,
  description text not null,
  icon text not null default 'workspace',
  sort_order integer not null default 0,
  active boolean not null default true
);
insert into public.workspace_catalog(id,name,category,description,icon,sort_order) values
('architecture-bim','Architecture & BIM','Built Environment','Architectural drafting, building modelling, interior design and BIM.','building',10),
('civil-structural','Civil & Structural','Engineering','Civil drafting, site planning, infrastructure and structural documentation.','landmark',20),
('mechanical','Mechanical Engineering','Engineering','Parametric parts, assemblies, technical drawings and product engineering.','settings',30),
('electrical-electronics','Electrical & Electronics','Engineering','Electrical diagrams, circuit design, PCB and component documentation.','cpu',40),
('automotive-mobility','Automotive & Mobility','Industry','Vehicle concepts, components, mobility and service documentation.','car',50),
('manufacturing-cnc','Manufacturing & CNC','Industry','Production drawings, fabrication, machining and CNC preparation.','factory',60),
('3d-animation','3D & Animation','Media','3D modelling, rendering, animation, VFX and game assets.','box',70),
('programming-it','Programming & IT','Technology','Software projects, code, architecture diagrams and API workflows.','code',80),
('data-ai-research','Data, AI & Research','Technology','Data analysis, visualization, AI and research workflows.','brain',90),
('graphic-uiux','Graphic & UI/UX Design','Creative','Brand identity, interface design, visual communication and prototypes.','palette',100),
('photography-media','Photography & Media','Creative','Photography, product imagery, video and audio production.','camera',110),
('fashion-textile','Fashion & Textile','Creative','Garment concepts, pattern planning, textile design and 3D clothing.','shirt',120),
('business-marketing','Business & Marketing','Business','Campaigns, presentations, business documents and catalogues.','briefcase',130),
('finance-accounting','Finance & Accounting','Business','Budgets, financial models, reports and spreadsheet workflows.','calculator',140),
('education-learning','Education & Learning','Education','Lessons, learning resources, assessments and study projects.','book',150),
('writing-documentation','Writing & Documentation','Professional','Technical writing, proposals, manuals and reports.','file-text',160)
on conflict(id) do update set name=excluded.name,category=excluded.category,description=excluded.description,icon=excluded.icon,sort_order=excluded.sort_order;

alter table public.workspaces add column if not exists template_id text references public.workspace_catalog(id);
alter table public.workspaces add column if not exists description text not null default '';
alter table public.workspaces add column if not exists settings jsonb not null default '{}'::jsonb;
alter table public.workspaces add column if not exists updated_at timestamptz not null default now();
alter table public.assets add column if not exists workspace_id uuid references public.workspaces(id) on delete set null;
alter table public.generations add column if not exists workspace_id uuid references public.workspaces(id) on delete set null;
alter table public.brand_kits add column if not exists workspace_id uuid references public.workspaces(id) on delete cascade;

create index if not exists workspaces_owner_updated_idx on public.workspaces(owner_id,updated_at desc);
create index if not exists assets_workspace_created_idx on public.assets(workspace_id,created_at desc);
create index if not exists generations_workspace_created_idx on public.generations(workspace_id,created_at desc);
create index if not exists brand_kits_workspace_created_idx on public.brand_kits(workspace_id,created_at desc);

create table if not exists public.workspace_projects (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  description text not null default '',
  project_type text not null default 'general',
  status text not null default 'active' check(status in ('active','archived','completed')),
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists workspace_projects_workspace_updated_idx on public.workspace_projects(workspace_id,updated_at desc);

alter table public.workspace_catalog enable row level security;
alter table public.workspace_projects enable row level security;
create policy "active workspace catalog is public" on public.workspace_catalog for select using(active=true);
create policy "workspace owner or member reads workspace" on public.workspaces for select using(
  auth.uid()=owner_id or exists(select 1 from public.workspace_members wm where wm.workspace_id=id and wm.user_id=auth.uid())
);
create policy "workspace owner creates workspace" on public.workspaces for insert with check(auth.uid()=owner_id);
create policy "workspace owner updates workspace" on public.workspaces for update using(auth.uid()=owner_id) with check(auth.uid()=owner_id);
create policy "workspace owner deletes workspace" on public.workspaces for delete using(auth.uid()=owner_id);
create policy "workspace owner or member reads projects" on public.workspace_projects for select using(
  exists(select 1 from public.workspaces w where w.id=workspace_id and (w.owner_id=auth.uid() or exists(select 1 from public.workspace_members wm where wm.workspace_id=w.id and wm.user_id=auth.uid())))
);
create policy "workspace owner or admin manages projects" on public.workspace_projects for all using(
  exists(select 1 from public.workspaces w where w.id=workspace_id and w.owner_id=auth.uid())
) with check(
  exists(select 1 from public.workspaces w where w.id=workspace_id and w.owner_id=auth.uid())
);
-- Shared account-level subscription and wallet remain outside workspace scope.
-- Workspace-specific assets, generations and brand kits must be filtered by workspace_id
-- in trusted APIs and by RLS policies added when the corresponding membership roles
-- and storage bucket policies are finalized. Never trust a client-supplied owner_id.
