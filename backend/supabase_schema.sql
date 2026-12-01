-- Tide & Fold Laundry Shop — Supabase Postgres Schema & Row Level Security
-- Run in Supabase SQL Editor, then launch Flutter with:
-- flutter run --dart-define=BACKEND_MODE=supabase --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('customer', 'driver', 'staff', 'owner')) default 'customer',
  full_name text not null,
  email text not null unique,
  phone text,
  member_tier text default 'Tide+ Member',
  vehicle_info text,
  license_plate text,
  driver_license_id text,
  approval_status text default 'approved' check (approval_status in ('pending', 'reupload', 'approved', 'rejected')),
  created_at timestamptz default now()
);

create table if not exists public.saved_addresses (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  label text not null,
  street text not null,
  unit_notes text,
  delivery_pin text,
  lat double precision,
  lng double precision,
  is_default boolean default false,
  created_at timestamptz default now()
);

create table if not exists public.service_rates (
  id text primary key,
  name text not null,
  unit text not null,
  price_php numeric(10,2) not null,
  updated_at timestamptz default now()
);

insert into public.service_rates (id, name, unit, price_php) values
  ('wash_fold', 'Wash & Fold', 'per kg', 45.00),
  ('express_3h', 'Express 3-Hour', 'per kg', 75.00),
  ('dry_clean', 'Delicates & Dry Clean', 'per piece', 160.00),
  ('bedding', 'Comforter & Bedding', 'per piece', 220.00)
on conflict (id) do nothing;

create table if not exists public.orders (
  id text primary key,
  customer_id uuid references public.profiles(id),
  driver_id uuid references public.profiles(id),
  service_name text not null,
  weight_kg numeric(6,2) not null default 8.0,
  total_php numeric(10,2) not null,
  payment_method text not null check (payment_method in ('gcash', 'maya', 'bank', 'cod')),
  payment_ref text,
  stage text not null default 'pickup_scheduled',
  pickup_window text,
  address_label text,
  care_notes jsonb default '{}'::jsonb,
  rating int,
  driver_tip_php numeric(10,2) default 0,
  created_at timestamptz default now()
);

create table if not exists public.machines (
  id text primary key,
  hub_id text not null default 'downtown-hub',
  machine_type text not null check (machine_type in ('Washer', 'Dryer')),
  capacity_kg int not null,
  status text not null default 'available',
  minutes_remaining int default 0,
  assigned_order_id text references public.orders(id),
  updated_at timestamptz default now()
);

create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  thread_key text not null,
  sender_role text not null,
  sender_name text not null,
  body text not null,
  created_at timestamptz default now()
);

create table if not exists public.sync_snapshots (
  hub_id text primary key,
  payload jsonb not null,
  updated_at timestamptz default now()
);

-- Enable Row Level Security
alter table public.profiles enable row level security;
alter table public.saved_addresses enable row level security;
alter table public.orders enable row level security;
alter table public.service_rates enable row level security;
alter table public.machines enable row level security;
alter table public.chat_messages enable row level security;

-- Basic policies
create policy "Service rates readable by all"
  on public.service_rates for select using (true);

create policy "Owners manage service rates"
  on public.service_rates for all using (
    exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'owner')
  );

create policy "Users view own profile"
  on public.profiles for select using (auth.uid() = id);

create policy "Users manage own addresses"
  on public.saved_addresses for all using (auth.uid() = user_id);
