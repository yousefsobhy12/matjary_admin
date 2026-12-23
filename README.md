# Matjary Admin Dashboard

A Flutter Web admin dashboard for [Matjary](https://github.com/yousefsobhy12/matjary),
the Arabic/English/Spanish e-commerce app. The dashboard and the customer app
share one Supabase backend, so together they form a single store package:
customer app + store management.

**Live demo:** https://yousefsobhy12.github.io/matjary_admin/ -- tap
«تصفح كزائر» / "Browse as guest" on the sign-in screen to explore the
whole dashboard with sample data, no account needed. The guest demo
runs entirely in memory: it makes zero backend calls, every change
(order status, product edits, promo codes, shipping fees) is local
only, and exiting or reloading resets the sample data. Real store
data still requires the admin account, protected by Postgres RLS.

## Screenshots

Rendered from the real screens with sample data only -- no real
customer names, phones or orders. Regenerate them with the harness
in `test/screenshots/generate_screenshots_test.dart`.

| Overview (Arabic, light) | Orders (Arabic, light) |
| --- | --- |
| ![Overview](docs/screenshots/01-overview-ar-light.png) | ![Orders](docs/screenshots/02-orders-ar-light.png) |
| Products (Arabic, light) | Offers (Arabic, light) |
| ![Products](docs/screenshots/03-products-ar-light.png) | ![Offers](docs/screenshots/04-offers-ar-light.png) |
| Customers (Arabic, light) | Overview (English, dark) |
| ![Customers](docs/screenshots/05-customers-ar-light.png) | ![Overview dark](docs/screenshots/06-overview-en-dark.png) |

## Status

Complete: all six planned sessions are in place -- S1 (setup +
admin auth), S2 (overview), S3 (orders), S4 (products),
S5 (offers + shipping) and S6 (customers + release). The Arabic UI
is Modern Standard Arabic (فصحى) throughout. A short write-up of
the build is in [docs/case-study.md](docs/case-study.md).

- Admin sign-in with a route guard: signed-out visitors get the login
  screen, regular customer accounts get a clear not-authorized screen and
  never see the shell, and only an account flagged `is_admin` enters.
  A guest demo mode («تصفح كزائر») opens the same shell on a shared
  in-memory sample dataset -- consistent customers, orders, products,
  promo codes and shipping rates across every section, with local
  mutations (order flow with the same transition rules, product and
  variant CRUD, promo and shipping edits) and a persistent
  sample-data banner. Demo repositories wrap the real ones and never
  delegate while active, so no Supabase call can happen; image
  upload is the one disabled action, explained in the UI.
- Sidebar shell (Overview / Orders / Products / Offers / Shipping /
  Customers), Arabic/English with RTL, persisted language/theme
  preferences. Liquid-glass design system: light mode is a soft
  indigo/amber aurora with frosted-glass sidebar, stat cards and
  dialogs; dark mode is a navy neon-bento variant with indigo/cyan/
  amber glows and neon status pills. Data tables stay near-solid for
  readability, and backdrop blur is reserved for floating surfaces.
  Typography is bundled (no runtime font fetching): IBM Plex Sans
  Arabic for Arabic, Bricolage Grotesque for English, both subsetted
  OFL assets under `assets/fonts/`.
- Overview page with live numbers from the shared backend: sales today
  and this month (cancelled orders excluded), orders today, orders
  awaiting confirmation, a 14-day sales chart, order counts by status,
  the latest orders with customer names, and low-stock products
  (5 or fewer in stock).
- Orders page: the latest 200 orders with status filter chips and
  search by customer name or order number (client-side), and an order
  details page (items with images, address snapshot, payment, totals,
  delivery tracking). Status actions -- confirm, prepare, ship,
  deliver, cancel -- move the order through the admin RPC below, so
  the customer's tracking in the Matjary app moves with the dashboard.
- Products page: the catalog (active and inactive) lazy-loaded one
  server-side page at a time with infinite scroll, search that
  mirrors the customer app exactly (Arabic letter variants match,
  starting at two typed characters) and category/status filters,
  and a product editor -- Arabic/English names and descriptions,
  price and compare-at (pre-discount) price, stock, category,
  featured/active switches, variants (size/color, price
  difference, stock) and images picked right on the add page and
  uploaded on save, on the same product-images bucket the customer
  app reads. Changes appear in the Matjary app immediately.
- Offers page: promo codes with search and active/inactive
  filters, add/edit (percent or fixed discount, minimum order,
  maximum discount, start/expiry, usage limit), activate/deactivate
  and delete. Status badges show what a customer would get right
  now (active, inactive, not started, expired, usage limit
  reached), and used_count is read-only -- the server moves it
  with orders and cancellations.
- Shipping page: the 27 governorates cheapest first, search by
  Arabic/English name, and per-governorate editing of the fee,
  delivery window and active flag. New fees apply to new orders
  only; deactivating a governorate stops customers ordering to it.
- Customers page (read-only): registered customers newest first
  with search by name or phone (same Arabic normalization and
  400ms debounce as products), order count and total spend per
  customer -- cancelled orders count as orders but are excluded
  from spend -- plus store totals. A customer details page shows
  their profile, saved addresses (default first) and orders, each
  linking to the order details page. Admin accounts are not
  listed as customers. There is no email column: `profiles` does
  not store one and the auth email is not client-readable, so the
  page shows name, phone and registration date instead of
  inventing a source.
- The admin-role, admin-orders, admin-products and
  admin-offers/shipping migrations (below) applied to the shared
  backend and verified live. Customers needed no migration: the
  S1 admin read policies already cover profiles, addresses and
  orders.

## Stack

Flutter Web, Clean Architecture + Cubit (`flutter_bloc`), `get_it`,
`go_router`, `fpdart` (`Either` failures), `supabase_flutter`,
`shared_preferences`, `file_picker` (product image upload).
Same stack as the Matjary customer app.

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
  `order_items`, `payments` and `delivery_tracking`. Customer own-row
  policies are untouched.
- Order writes go through one RPC, `admin_update_order_status`
  (security definer): it refuses non-admins, accepts only the legal
  transitions (pending -> confirmed -> preparing -> shipped ->
  delivered, cancel before shipping), refuses to confirm an unpaid
  online order (only the payment webhook confirms those), restores
  stock/promo on cancel exactly like the customer's `cancel_order`,
  and syncs `delivery_tracking` at every step. There is no UPDATE
  grant on `orders` for any client role. Cancelling a paid order
  does not issue a refund; that stays a manual store action.
- The customer app's demo courier simulation
  (`simulate_courier_step`) no longer moves an order's status: it
  only nudges the courier pin while the order is shipped, so a
  customer cannot confirm or deliver their own order.
- Catalog writes are admin-only RLS policies with column-level
  grants (rating fields stay server-owned even for the admin), and
  the admin read policies expose inactive products/variants/images
  and categories that customers never see. There is no DELETE grant
  on `products`: hard delete goes through `admin_delete_product`
  (security definer), which refuses when any order references the
  product -- such a product can only be deactivated, so order
  history is never torn -- and otherwise deletes the row and
  returns the image paths for file cleanup. Storage policies allow
  the admin to write objects only under `products/` in the
  product-images bucket, so the store logo under `brand/` cannot be
  touched from the dashboard; public image read stays the bucket
  flag, with no public select policy.
- Promo codes stay invisible to customers: they only meet a code
  through the `validate_promo_code` / `place_order` RPCs. The
  dashboard reads/writes them through admin-only RLS policies with
  column-level grants that keep `used_count` server-owned, and
  there is no DELETE grant: `admin_delete_promo_code` (security
  definer) refuses codes used in orders, which can only be
  deactivated. Shipping rates keep their public active-only read;
  the admin additionally sees inactive governorates and can update
  fee/delivery window/active through a column-limited grant. The
  27 governorates cannot be inserted, deleted or renamed from any
  client.

Backend changes for the dashboard live in `supabase/migrations/` in this
repo; the backend itself is shared with Matjary. The verification
scripts (`supabase/tests/verify_admin_s1.sql`,
`supabase/tests/verify_admin_s3.sql`,
`supabase/tests/verify_admin_s4.sql`,
`supabase/tests/verify_admin_s5.sql`) run in rolled-back transactions:
a customer trying to self-promote or to move their own order (admin
RPC, direct UPDATE, simulation) must fail, illegal transitions and
confirming an unpaid online order must fail, admin cancel must restore
stock and promo, a customer must not write the catalog or storage,
deleting a product with orders must fail, a customer must not read or
write promo codes or shipping rates while an admin-created code still
validates for them, deleting a used promo code must fail, and anon
must not execute the admin RPCs.

## Known limits

Honest edges of a demo store package, stated plainly:

- Payments run in Paymob **test mode** (card confirmed end to end;
  the wallet integration is blocked on Paymob's side and parked).
  No real money moves.
- Cancelling a paid order from the dashboard does **not** issue a
  Paymob refund; refunding stays a manual store action.
- A promo code that was used in orders cannot be deleted, only
  deactivated -- order history stays linked to it. The same rule
  protects products with orders.
- Courier tracking is a demo simulation: the dashboard's status
  changes sync the tracking row, and `simulate_courier_step` only
  nudges the courier pin while an order is shipped. It **must be
  removed before any real production use**, and the courier
  name/number are demo defaults.
- Lists are demo-scale capped: latest 200 orders, 500 customers
  with their latest 1,000 orders folded into the totals, 200
  orders on a customer details page. Products lazy-load
  server-side without a cap. There is no realtime refresh; pages
  reload on visit and via the refresh button.
- One admin role only -- no multi-level permissions, accounting
  reports or Excel export (deliberately out of the MVP).
- The backend is Supabase's free tier, shared with the customer
  app.

## Deployment

The dashboard is a static Flutter Web build, so any static host
works. The planned zero-cost route is GitHub Pages from this
public repo: a GitHub Actions workflow
(`.github/workflows/deploy-pages.yml`) analyzes, tests and builds
with `--base-href /matjary_admin/`, reading the public Supabase
URL and publishable key from repository Actions variables
(`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` -- public client
configuration, protected by RLS; never the service-role key).
Hash-based routing means no SPA fallback rules are needed, and
the login guard plus Postgres RLS are what protect the data --
anyone can open the page, only the admin account reaches real
data, and guests get the in-memory demo described above.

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
