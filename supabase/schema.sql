-- =====================================================================
-- Full schema for the storefront. Paste into the Supabase SQL Editor of a
-- fresh project to recreate every table, grant, and RLS policy the app uses.
-- =====================================================================

-- Enums -------------------------------------------------------------------
do $$ begin
  create type public.app_role as enum ('admin');
exception when duplicate_object then null; end $$;

do $$ begin
  create type public.order_status as enum ('Pending', 'Contacted', 'Completed');
exception when duplicate_object then null; end $$;

-- Shared updated_at trigger ------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path to 'public'
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- user_roles ---------------------------------------------------------------
create table if not exists public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.app_role not null,
  created_at timestamptz not null default now(),
  unique (user_id, role)
);

grant select on public.user_roles to authenticated;
grant all on public.user_roles to service_role;
alter table public.user_roles enable row level security;

drop policy if exists "Users can view their own role" on public.user_roles;
create policy "Users can view their own role" on public.user_roles
  for select to authenticated using (auth.uid() = user_id);

create or replace function public.has_role(_user_id uuid, _role public.app_role)
returns boolean
language sql
stable
security definer
set search_path to 'public'
as $$
  select _user_id = auth.uid() and exists (
    select 1 from public.user_roles where user_id = _user_id and role = _role
  );
$$;

-- products -----------------------------------------------------------------
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  price numeric not null,
  description text not null default '',
  material text not null default '',
  stock integer not null default 0,
  image_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint products_image_url_check check (image_url is null or length(image_url) <= 4000000)
);

grant select on public.products to anon;
grant select, insert, update, delete on public.products to authenticated;
grant all on public.products to service_role;
alter table public.products enable row level security;

drop policy if exists "Public can view products" on public.products;
create policy "Public can view products" on public.products
  for select to anon, authenticated using (true);
drop policy if exists "Admins can add products" on public.products;
create policy "Admins can add products" on public.products
  for insert to authenticated with check (public.has_role(auth.uid(), 'admin'));
drop policy if exists "Admins can update products" on public.products;
create policy "Admins can update products" on public.products
  for update to authenticated using (public.has_role(auth.uid(), 'admin'))
  with check (public.has_role(auth.uid(), 'admin'));
drop policy if exists "Admins can delete products" on public.products;
create policy "Admins can delete products" on public.products
  for delete to authenticated using (public.has_role(auth.uid(), 'admin'));

drop trigger if exists set_products_updated_at on public.products;
create trigger set_products_updated_at before update on public.products
  for each row execute function public.set_updated_at();

-- orders -------------------------------------------------------------------
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_name text not null,
  customer_phone text not null,
  order_items jsonb not null,
  total_price numeric not null,
  status public.order_status not null default 'Pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

grant insert on public.orders to anon;
grant select, insert, update, delete on public.orders to authenticated;
grant all on public.orders to service_role;
alter table public.orders enable row level security;

drop policy if exists "Guests can place orders" on public.orders;
create policy "Guests can place orders" on public.orders
  for insert to anon with check (status = 'Pending');
drop policy if exists "Admins can add orders" on public.orders;
create policy "Admins can add orders" on public.orders
  for insert to authenticated with check (public.has_role(auth.uid(), 'admin'));
drop policy if exists "Admins can view orders" on public.orders;
create policy "Admins can view orders" on public.orders
  for select to authenticated using (public.has_role(auth.uid(), 'admin'));
drop policy if exists "Admins can update orders" on public.orders;
create policy "Admins can update orders" on public.orders
  for update to authenticated using (public.has_role(auth.uid(), 'admin'))
  with check (public.has_role(auth.uid(), 'admin'));
drop policy if exists "Admins can delete orders" on public.orders;
create policy "Admins can delete orders" on public.orders
  for delete to authenticated using (public.has_role(auth.uid(), 'admin'));

drop trigger if exists set_orders_updated_at on public.orders;
create trigger set_orders_updated_at before update on public.orders
  for each row execute function public.set_updated_at();

-- store_settings -----------------------------------------------------------
create table if not exists public.store_settings (
  id uuid primary key default gen_random_uuid(),
  store_name text not null default 'Atelier Edit',
  logo_url text,
  primary_color text not null default '#19352D',
  secondary_color text not null default '#C9754D',
  whatsapp_number text not null default '',
  announcement_text text not null default 'Complimentary delivery on orders over 2,000 EGP',
  social_links jsonb not null default '{}'::jsonb,
  hero_headline text not null default 'Objects of quiet distinction',
  hero_subtitle text not null default 'Considered pieces for everyday life.',
  promotional_text text not null default 'A considered collection, made for you',
  about_text text not null default 'We bring together distinctive products chosen for quality.',
  contact_text text not null default 'Questions about a product or order? Contact us.',
  hero_image_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint store_settings_logo_url_check check (logo_url is null or length(logo_url) <= 4000000),
  constraint store_settings_hero_image_url_check check (hero_image_url is null or length(hero_image_url) <= 4000000)
);

grant select on public.store_settings to anon;
grant select, insert, update, delete on public.store_settings to authenticated;
grant all on public.store_settings to service_role;
alter table public.store_settings enable row level security;

drop policy if exists "Public can view store settings" on public.store_settings;
create policy "Public can view store settings" on public.store_settings
  for select to anon, authenticated using (true);
drop policy if exists "Admins can add store settings" on public.store_settings;
create policy "Admins can add store settings" on public.store_settings
  for insert to authenticated with check (public.has_role(auth.uid(), 'admin'));
drop policy if exists "Admins can update store settings" on public.store_settings;
create policy "Admins can update store settings" on public.store_settings
  for update to authenticated using (public.has_role(auth.uid(), 'admin'))
  with check (public.has_role(auth.uid(), 'admin'));
drop policy if exists "Admins can delete store settings" on public.store_settings;
create policy "Admins can delete store settings" on public.store_settings
  for delete to authenticated using (public.has_role(auth.uid(), 'admin'));

drop trigger if exists set_store_settings_updated_at on public.store_settings;
create trigger set_store_settings_updated_at before update on public.store_settings
  for each row execute function public.set_updated_at();

insert into public.store_settings (store_name)
select 'Atelier Edit'
where not exists (select 1 from public.store_settings);

-- Realtime -----------------------------------------------------------------
alter table public.products replica identity full;
alter table public.orders replica identity full;
alter table public.store_settings replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.products;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.orders;
exception when duplicate_object then null; end $$;
do $$ begin
  alter publication supabase_realtime add table public.store_settings;
exception when duplicate_object then null; end $$;

-- After creating the seller account in Auth, grant it the admin role:
-- insert into public.user_roles (user_id, role)
-- select id, 'admin' from auth.users where email = 'admin@store.com'
-- on conflict do nothing;
