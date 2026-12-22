-- DONWAY APPS: jalankan seluruh SQL ini di Supabase SQL Editor.
-- Catatan: aplikasi memakai email/password, bukan Anonymous Auth.
-- Di Supabase Dashboard: Authentication > Providers > Email > Confirm email = OFF.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  phone text not null,
  address text,
  created_at timestamptz not null default now()
);
create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  created_at timestamptz not null default now()
);
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  category text,
  description text,
  price numeric(14,2) not null default 0 check (price >= 0),
  image_url text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.product_images (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  image_url text not null,
  sort_order integer not null default 0
);
create table if not exists public.banners (
  id uuid primary key default gen_random_uuid(),
  title text,
  description text,
  image_url text,
  sort_order integer not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.updates (
  id uuid primary key default gen_random_uuid(),
  content text not null,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  content text not null,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.promos (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  image_url text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id),
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  price numeric(14,2) not null,
  status text not null default 'pending',
  customer_name text not null,
  customer_phone text not null,
  customer_address text,
  created_at timestamptz not null default now()
);
create table if not exists public.admin_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

-- Pastikan kolom pesanan yang dipakai frontend tersedia (aman dijalankan berulang).
alter table public.orders add column if not exists quantity integer not null default 1;
alter table public.orders add column if not exists total_price numeric(14,2);

-- Helper function: cek admin tanpa recursive RLS.
create or replace function public.is_donway_admin()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists(select 1 from public.admin_roles where user_id = auth.uid());
$$;
grant execute on function public.is_donway_admin() to authenticated, anon;

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.product_images enable row level security;
alter table public.banners enable row level security;
alter table public.updates enable row level security;
alter table public.announcements enable row level security;
alter table public.promos enable row level security;
alter table public.orders enable row level security;
alter table public.admin_roles enable row level security;

-- profiles: pengguna hanya mengelola profil sendiri; admin dapat melihat semua.
create policy "profile select own or admin" on public.profiles for select to authenticated
using (id = auth.uid() or public.is_donway_admin());
create policy "profile insert own" on public.profiles for insert to authenticated
with check (id = auth.uid());
create policy "profile update own or admin" on public.profiles for update to authenticated
using (id = auth.uid() or public.is_donway_admin())
with check (id = auth.uid() or public.is_donway_admin());

-- Data katalog dapat dibaca publik; hanya admin yang mengubah.
create policy "categories public read" on public.categories for select using (true);
create policy "categories admin all" on public.categories for all to authenticated
using (public.is_donway_admin()) with check (public.is_donway_admin());
create policy "products public active read" on public.products for select using (active = true or public.is_donway_admin());
create policy "products admin all" on public.products for all to authenticated
using (public.is_donway_admin()) with check (public.is_donway_admin());
create policy "product images public read" on public.product_images for select using (true);
create policy "product images admin all" on public.product_images for all to authenticated
using (public.is_donway_admin()) with check (public.is_donway_admin());
create policy "banners public active read" on public.banners for select using (active = true or public.is_donway_admin());
create policy "banners admin all" on public.banners for all to authenticated
using (public.is_donway_admin()) with check (public.is_donway_admin());
create policy "updates public active read" on public.updates for select using (active = true or public.is_donway_admin());
create policy "updates admin all" on public.updates for all to authenticated
using (public.is_donway_admin()) with check (public.is_donway_admin());
create policy "announcements public active read" on public.announcements for select using (active = true or public.is_donway_admin());
create policy "announcements admin all" on public.announcements for all to authenticated
using (public.is_donway_admin()) with check (public.is_donway_admin());
create policy "promos public active read" on public.promos for select using (active = true or public.is_donway_admin());
create policy "promos admin all" on public.promos for all to authenticated
using (public.is_donway_admin()) with check (public.is_donway_admin());

-- Orders: pelanggan hanya dapat membuat dan membaca pesanan miliknya.
create policy "orders read own or admin" on public.orders for select to authenticated
using (user_id = auth.uid() or public.is_donway_admin());
create policy "orders insert own" on public.orders for insert to authenticated
with check (user_id = auth.uid());
create policy "orders admin update" on public.orders for update to authenticated
using (public.is_donway_admin()) with check (public.is_donway_admin());
create policy "admin roles self read" on public.admin_roles for select to authenticated
using (user_id = auth.uid() or public.is_donway_admin());

-- Seed kategori awal.
insert into public.categories(name) values ('Web'),('Template'),('Tools'),('E-book')
on conflict(name) do nothing;

-- Realtime untuk perubahan pesanan (abaikan jika sudah ada di publication).
do $$
begin
  alter publication supabase_realtime add table public.orders;
exception when duplicate_object then null;
when undefined_object then null;
end $$;

-- Setelah akun admin dibuat di Authentication > Users, jalankan:
-- insert into public.admin_roles(user_id)
-- select id from auth.users where email = 'EMAIL_ADMIN_KAMU'
-- on conflict(user_id) do nothing;
