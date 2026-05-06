-- ============================================================
-- BluePay - Supabase schema
-- Run this entire file in the Supabase SQL Editor
-- ============================================================

-- 1. PROFILES (one row per auth user) -------------------------
create table if not exists public.profiles (
  id        uuid references auth.users on delete cascade primary key,
  full_name text not null default '',
  phone     text,
  created_at timestamptz default now() not null
);

-- 2. WALLETS --------------------------------------------------
create table if not exists public.wallets (
  id         uuid default gen_random_uuid() primary key,
  user_id    uuid references public.profiles(id) on delete cascade unique not null,
  balance    numeric(14, 2) default 0.00 not null check (balance >= 0),
  currency   text default 'PKR' not null,
  updated_at timestamptz default now() not null
);

-- 3. TRANSACTIONS --------------------------------------------
create table if not exists public.transactions (
  id          uuid default gen_random_uuid() primary key,
  sender_id   uuid references public.profiles(id) not null,
  receiver_id uuid references public.profiles(id),
  amount      numeric(14, 2) not null check (amount > 0),
  note        text,
  type        text not null check (type in ('send', 'add')),
  status      text not null default 'completed',
  created_at  timestamptz default now() not null
);

-- 4. ROW-LEVEL SECURITY --------------------------------------
alter table public.profiles    enable row level security;
alter table public.wallets     enable row level security;
alter table public.transactions enable row level security;

-- Profiles: any authenticated user can read any profile (needed for name display)
create policy "profiles_select_authenticated"
  on public.profiles for select
  using (auth.role() = 'authenticated');

create policy "profiles_update_own"
  on public.profiles for update
  using (auth.uid() = id);

-- Wallets: own row only
create policy "wallets_select_own"
  on public.wallets for select
  using (auth.uid() = user_id);

-- Transactions: visible if sender or receiver
create policy "transactions_select_own"
  on public.transactions for select
  using (auth.uid() = sender_id or auth.uid() = receiver_id);

-- 5. TRIGGER: auto-create profile + wallet on sign-up --------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, phone)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    new.raw_user_meta_data->>'phone'
  );
  insert into public.wallets (user_id, balance)
  values (new.id, 0.00);
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 6. RPC: transfer_money (atomic P2P transfer) ---------------
create or replace function public.transfer_money(
  p_receiver_email text,
  p_amount         numeric,
  p_note           text default null
)
returns json
language plpgsql
security definer set search_path = public
as $$
declare
  v_sender_id      uuid := auth.uid();
  v_receiver_id    uuid;
  v_sender_balance numeric;
begin
  -- Resolve receiver
  select au.id into v_receiver_id
  from auth.users au
  where lower(au.email) = lower(p_receiver_email);

  if v_receiver_id is null then
    return json_build_object('error', 'Recipient not found');
  end if;

  if v_receiver_id = v_sender_id then
    return json_build_object('error', 'Cannot send money to yourself');
  end if;

  if p_amount <= 0 then
    return json_build_object('error', 'Amount must be greater than zero');
  end if;

  -- Lock sender wallet
  select balance into v_sender_balance
  from public.wallets
  where user_id = v_sender_id
  for update;

  if v_sender_balance < p_amount then
    return json_build_object('error', 'Insufficient balance');
  end if;

  -- Move funds
  update public.wallets
    set balance = balance - p_amount, updated_at = now()
    where user_id = v_sender_id;

  update public.wallets
    set balance = balance + p_amount, updated_at = now()
    where user_id = v_receiver_id;

  -- Record
  insert into public.transactions (sender_id, receiver_id, amount, note, type)
  values (v_sender_id, v_receiver_id, p_amount, p_note, 'send');

  return json_build_object('success', true);
end;
$$;

-- 7. RPC: add_money ------------------------------------------
create or replace function public.add_money(
  p_amount numeric,
  p_source text default 'Bank Account'
)
returns json
language plpgsql
security definer set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
begin
  if p_amount <= 0 then
    return json_build_object('error', 'Amount must be greater than zero');
  end if;

  update public.wallets
    set balance = balance + p_amount, updated_at = now()
    where user_id = v_user_id;

  insert into public.transactions (sender_id, amount, note, type)
  values (v_user_id, p_amount, p_source, 'add');

  return json_build_object('success', true);
end;
$$;

-- 8. RPC: lookup_user_by_email (recipient preview) -----------
create or replace function public.lookup_user_by_email(p_email text)
returns table(id uuid, full_name text)
language plpgsql
security definer set search_path = public
as $$
begin
  return query
  select p.id, p.full_name
  from public.profiles p
  join auth.users u on u.id = p.id
  where lower(u.email) = lower(p_email)
    and p.id != auth.uid();
end;
$$;
