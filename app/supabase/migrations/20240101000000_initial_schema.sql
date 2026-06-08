-- Splitly Initial Schema Migration
-- All monetary values stored as integer paise (₹1 = 100 paise)
-- Tables are created first; RLS policies added after all tables exist
-- to avoid forward-reference errors.

create extension if not exists "uuid-ossp";

-- ─── ENUMS ────────────────────────────────────────────────────────────────────
create type group_type as enum ('flat', 'trip', 'household', 'custom');
create type group_status as enum ('active', 'archived');
create type member_role as enum ('admin', 'member');
create type member_status as enum ('active', 'left', 'removed');
create type split_method as enum ('equal', 'exact', 'percentage', 'shares');
create type expense_status as enum ('active', 'deleted');
create type settlement_method as enum ('upi', 'cash', 'bank_transfer', 'other');
create type settlement_status as enum ('initiated', 'confirmed', 'disputed', 'cancelled');

-- ═══════════════════════════════════════════════════════════════════════════════
-- STEP 1: CREATE ALL TABLES (no policies yet)
-- ═══════════════════════════════════════════════════════════════════════════════

-- ─── USERS ────────────────────────────────────────────────────────────────────
create table public.users (
  id              uuid primary key references auth.users(id) on delete cascade,
  phone           text not null unique,
  display_name    text not null,
  avatar_url      text,
  default_vpa_id  uuid,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

-- ─── USER UPI VPAs ────────────────────────────────────────────────────────────
create table public.user_upi_vpas (
  id         uuid primary key default uuid_generate_v4(),
  user_id    uuid not null references public.users(id) on delete cascade,
  vpa        text not null,
  label      text,
  is_default boolean not null default false,
  verified   boolean not null default false,
  deleted_at timestamptz,
  created_at timestamptz not null default now()
);

-- ─── GROUPS ───────────────────────────────────────────────────────────────────
create table public.groups (
  id                uuid primary key default uuid_generate_v4(),
  name              text not null,
  description       text,
  type              group_type not null default 'custom',
  status            group_status not null default 'active',
  cover_color       text not null default '#6C63FF',
  invite_token      text unique,
  invite_expires_at timestamptz,
  created_by        uuid not null references public.users(id),
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

-- ─── GROUP MEMBERS ────────────────────────────────────────────────────────────
create table public.group_members (
  id        uuid primary key default uuid_generate_v4(),
  group_id  uuid not null references public.groups(id) on delete cascade,
  user_id   uuid not null references public.users(id) on delete cascade,
  role      member_role not null default 'member',
  status    member_status not null default 'active',
  joined_at timestamptz not null default now(),
  unique (group_id, user_id)
);

-- ─── EXPENSES ─────────────────────────────────────────────────────────────────
create table public.expenses (
  id           uuid primary key default uuid_generate_v4(),
  group_id     uuid not null references public.groups(id) on delete cascade,
  title        text not null,
  amount       integer not null check (amount > 0),
  paid_by_id   uuid not null references public.users(id),
  split_method split_method not null default 'equal',
  category     text not null default 'other',
  notes        text,
  expense_date date not null default current_date,
  status       expense_status not null default 'active',
  created_by   uuid not null references public.users(id),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

-- ─── EXPENSE SPLITS ───────────────────────────────────────────────────────────
create table public.expense_splits (
  id         uuid primary key default uuid_generate_v4(),
  expense_id uuid not null references public.expenses(id) on delete cascade,
  user_id    uuid not null references public.users(id) on delete cascade,
  amount     integer not null check (amount >= 0),
  percentage numeric(5,2),
  shares     integer,
  is_settled boolean not null default false,
  settled_at timestamptz,
  unique (expense_id, user_id)
);

-- ─── SETTLEMENTS ──────────────────────────────────────────────────────────────
create table public.settlements (
  id              uuid primary key default uuid_generate_v4(),
  group_id        uuid not null references public.groups(id) on delete cascade,
  payer_id        uuid not null references public.users(id),
  payee_id        uuid not null references public.users(id),
  amount          integer not null check (amount > 0),
  method          settlement_method not null default 'upi',
  status          settlement_status not null default 'initiated',
  proof_url       text,
  auto_confirm_at timestamptz,
  confirmed_at    timestamptz,
  created_at      timestamptz not null default now()
);

-- ─── ACTIVITY LOGS ────────────────────────────────────────────────────────────
create table public.activity_logs (
  id          uuid primary key default uuid_generate_v4(),
  group_id    uuid not null references public.groups(id) on delete cascade,
  actor_id    uuid references public.users(id) on delete set null,
  action      text not null,
  entity_id   uuid,
  entity_type text,
  metadata    jsonb,
  created_at  timestamptz not null default now()
);

-- ─── NOTIFICATIONS ────────────────────────────────────────────────────────────
create table public.notifications (
  id         uuid primary key default uuid_generate_v4(),
  user_id    uuid not null references public.users(id) on delete cascade,
  type       text not null,
  title      text not null,
  body       text not null,
  deep_link  text,
  entity_id  uuid,
  is_read    boolean not null default false,
  created_at timestamptz not null default now()
);

-- ─── PUSH TOKENS ──────────────────────────────────────────────────────────────
create table public.push_tokens (
  id         uuid primary key default uuid_generate_v4(),
  user_id    uuid not null references public.users(id) on delete cascade,
  token      text not null,
  platform   text not null check (platform in ('android', 'ios', 'web')),
  updated_at timestamptz not null default now(),
  unique (user_id, token)
);

-- ═══════════════════════════════════════════════════════════════════════════════
-- STEP 2: ENABLE RLS ON ALL TABLES
-- ═══════════════════════════════════════════════════════════════════════════════

alter table public.users           enable row level security;
alter table public.user_upi_vpas   enable row level security;
alter table public.groups          enable row level security;
alter table public.group_members   enable row level security;
alter table public.expenses        enable row level security;
alter table public.expense_splits  enable row level security;
alter table public.settlements     enable row level security;
alter table public.activity_logs   enable row level security;
alter table public.notifications   enable row level security;
alter table public.push_tokens     enable row level security;

-- ═══════════════════════════════════════════════════════════════════════════════
-- STEP 3: RLS POLICIES (all tables exist now — no forward references)
-- ═══════════════════════════════════════════════════════════════════════════════

-- users
create policy "users_select_own"
  on public.users for select using (auth.uid() = id);
create policy "users_update_own"
  on public.users for update using (auth.uid() = id);

-- user_upi_vpas
create policy "vpas_all_own"
  on public.user_upi_vpas for all using (auth.uid() = user_id);

-- groups: visible to active members
create policy "groups_member_select"
  on public.groups for select
  using (
    exists (
      select 1 from public.group_members
      where group_id = groups.id
        and user_id = auth.uid()
        and status = 'active'
    )
  );

-- group_members: visible within same group
create policy "members_select_group"
  on public.group_members for select
  using (
    exists (
      select 1 from public.group_members gm2
      where gm2.group_id = group_members.group_id
        and gm2.user_id = auth.uid()
        and gm2.status = 'active'
    )
  );

-- expenses: visible to active group members
create policy "expenses_member_select"
  on public.expenses for select
  using (
    exists (
      select 1 from public.group_members
      where group_id = expenses.group_id
        and user_id = auth.uid()
        and status = 'active'
    )
  );

-- expense_splits: visible to active group members
create policy "splits_member_select"
  on public.expense_splits for select
  using (
    exists (
      select 1 from public.expenses e
      join public.group_members gm on gm.group_id = e.group_id
      where e.id = expense_splits.expense_id
        and gm.user_id = auth.uid()
        and gm.status = 'active'
    )
  );

-- settlements: visible to payer, payee, or any active group member
create policy "settlements_member_select"
  on public.settlements for select
  using (
    payer_id = auth.uid()
    or payee_id = auth.uid()
    or exists (
      select 1 from public.group_members
      where group_id = settlements.group_id
        and user_id = auth.uid()
        and status = 'active'
    )
  );

-- activity_logs: visible to active group members
create policy "activity_member_select"
  on public.activity_logs for select
  using (
    exists (
      select 1 from public.group_members
      where group_id = activity_logs.group_id
        and user_id = auth.uid()
        and status = 'active'
    )
  );

-- notifications: own only
create policy "notifications_own"
  on public.notifications for all using (auth.uid() = user_id);

-- push_tokens: own only
create policy "push_tokens_own"
  on public.push_tokens for all using (auth.uid() = user_id);

-- ═══════════════════════════════════════════════════════════════════════════════
-- STEP 4: AUTH TRIGGER (auto-create user row on sign-up)
-- ═══════════════════════════════════════════════════════════════════════════════

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer as $$
begin
  insert into public.users (id, phone, display_name)
  values (
    new.id,
    coalesce(new.phone, new.raw_user_meta_data->>'phone', ''),
    coalesce(new.raw_user_meta_data->>'display_name', 'User')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ═══════════════════════════════════════════════════════════════════════════════
-- STEP 5: INDEXES
-- ═══════════════════════════════════════════════════════════════════════════════

create index idx_group_members_user  on public.group_members(user_id, status);
create index idx_group_members_group on public.group_members(group_id, status);
create index idx_expenses_group      on public.expenses(group_id, status, expense_date desc);
create index idx_splits_expense      on public.expense_splits(expense_id);
create index idx_splits_user         on public.expense_splits(user_id, is_settled);
create index idx_settlements_group   on public.settlements(group_id, status);
create index idx_activity_group      on public.activity_logs(group_id, created_at desc);
create index idx_notifications_user  on public.notifications(user_id, is_read, created_at desc);
