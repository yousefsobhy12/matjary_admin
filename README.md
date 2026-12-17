# Matjary Admin Dashboard

A Flutter Web admin dashboard for [Matjary](https://github.com/yousefsobhy12/matjary),
the Arabic/English/Spanish e-commerce app. The dashboard and the customer app
share one Supabase backend, so together they form a single store package:
customer app + store management.

## Status

S1 (setup + admin auth) and S2 (overview) are in place:

- Admin sign-in with a route guard: signed-out visitors get the login
  screen, regular customer accounts get a clear not-authorized screen and
  never see the shell, and only an account flagged `is_admin` enters.
- Sidebar shell (Overview / Orders / Products / Offers / Shipping /
  Customers), Arabic/English with RTL, light/dark themes in the Matjary
  indigo identity, persisted language/theme preferences.
- Overview page with live numbers from the shared backend: sales today
  and this month (cancelled orders excluded), orders today, orders
  awaiting confirmation, a 14-day sales chart, order counts by status,
  the latest orders with customer names, and low-stock products
  (5 or fewer in stock). Read-only; no admin write policies yet.
- The admin-role migration (below) applied to the shared backend and
  verified live.

Orders, products, offers, shipping and customers are still
placeholders and land in the following sessions.

## Stack

Flutter Web, Clean Architecture + Cubit (`flutter_bloc`), `get_it`,
`go_router`, `fpdart` (`Either` failures), `supabase_flutter`,
`shared_preferences`. Same stack as the Matjary customer app.

## Running locally

The dashboard receives the Supabase project URL and publishable key at
run time via `--dart-define` -- never hard-coded, and never the
service-role/secret key. Without both defines it opens on a setup
screen instead of crashing.

```powershell
flutter pub get
```

```powershell
flutter run -d chrome --dart-define=SUPABASE_URL=https://<project-ref>.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=<publishable-key>
```

## Security model

The browser only ever holds the publishable (anon) key, so authorization
is enforced in Postgres, not by hiding UI:

- `profiles.is_admin` marks the separate admin account. It is set once,
  manually, in the Supabase SQL editor -- no app screen and no RPC can
  set it.
- Profile writes are column-level grants (`full_name`, `phone`,
  `avatar_url`, plus `id` on insert). Without this, the old table-level
  grant would let any signed-up customer PATCH their own profile with
  `is_admin = true`, because RLS restricts rows, not columns.
- `public.is_admin()` is a `security definer` helper used by additive
  admin read policies on `profiles`, `addresses`, `orders`,
  `order_items` and `payments`. Customer own-row policies are untouched;
  admin write policies arrive with the session that needs them.

Backend changes for the dashboard live in `supabase/migrations/` in this
repo; the backend itself is shared with Matjary. The S1 verification
script (`supabase/tests/verify_admin_s1.sql`) runs in a rolled-back
transaction: a customer trying to self-promote via update and via upsert
must fail, another customer's data must stay invisible, normal profile
editing must keep working, and an admin must read across customers while
still being unable to write `is_admin` from a client.

## First admin bootstrap

1. Create the separate admin account by signing up in the Matjary app
   with the admin email (email OTP confirmation).
2. In the Supabase SQL editor, flag it once:

```sql
update public.profiles
   set is_admin = true
 where id = (select id from auth.users where email = '<admin-email>');
```

3. Sign in to the dashboard with that account.
