-- Matjary Admin S1: admin role on the shared Matjary backend.
--
-- The dashboard runs in the browser with the publishable (anon) key,
-- exactly like the customer app, so admin access is enforced here in
-- the database -- never by hiding UI, and never with a service-role
-- key in any client.
--
-- Model:
--   * `profiles.is_admin` marks the (separate) admin account. It is
--     set once, manually, in the Supabase SQL editor. No app screen
--     and no RPC can set it.
--   * CRITICAL: adding the column alone would be a privilege-
--     escalation hole. `profiles` had a table-level INSERT/UPDATE
--     grant for `authenticated`, and RLS policies restrict rows, not
--     columns -- any signed-up customer could PATCH their own profile
--     with `is_admin = true`. So this same migration replaces the
--     table-level write grants with column-level grants covering only
--     the columns the customer app writes (full_name / phone /
--     avatar_url, plus id on insert). `is_admin` becomes writable
--     only by service_role / the SQL editor.
--   * `public.is_admin()` is security definer so admin policies on
--     other tables can call it without recursing through the
--     `profiles` RLS policies.
--   * Admin read policies are additive: existing own-row customer
--     policies are untouched. Admin write policies arrive with the
--     session that needs them (orders, products, ...), not upfront.

-- 1. The flag itself. Existing customers default to non-admin.
alter table public.profiles
  add column if not exists is_admin boolean not null default false;

-- 2. Column-level write grants (the escalation fix, same migration).
revoke insert, update on table public.profiles from authenticated;
grant insert (id, full_name, phone, avatar_url)
  on table public.profiles to authenticated;
grant update (full_name, phone, avatar_url)
  on table public.profiles to authenticated;
-- SELECT stays table-level: the own-row policy already limits a
-- customer to their own row, and reading your own is_admin is how
-- the dashboard guard works.

-- 3. Admin check for policies. Authenticated-only EXECUTE; anon and
-- PUBLIC get nothing (same pattern as the S16 hardening pass).
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    (select p.is_admin from public.profiles p where p.id = auth.uid()),
    false
  );
$$;

revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- 4. Additive admin read policies for the tables S1/S2 need.
drop policy if exists profiles_admin_read on public.profiles;
create policy profiles_admin_read
  on public.profiles
  for select
  to authenticated
  using (public.is_admin());

drop policy if exists addresses_admin_read on public.addresses;
create policy addresses_admin_read
  on public.addresses
  for select
  to authenticated
  using (public.is_admin());

drop policy if exists orders_admin_read on public.orders;
create policy orders_admin_read
  on public.orders
  for select
  to authenticated
  using (public.is_admin());

drop policy if exists order_items_admin_read on public.order_items;
create policy order_items_admin_read
  on public.order_items
  for select
  to authenticated
  using (public.is_admin());

drop policy if exists payments_admin_read on public.payments;
create policy payments_admin_read
  on public.payments
  for select
  to authenticated
  using (public.is_admin());
