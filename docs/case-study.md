# Case study: Matjary Admin Dashboard

## The problem

[Matjary](https://github.com/yousefsobhy12/matjary) is a complete
e-commerce app, but a store app alone is half a product: somebody
has to confirm orders, move them to shipping, edit the catalog,
run promo codes and set delivery fees. Without a dashboard, all
of that meant opening the Supabase table editor -- fine for a
developer, useless for a store owner, and a hard sell to a client
who wants a store package.

## The approach

A Flutter Web dashboard on the **same Supabase backend** as the
customer app, built in six sessions over four days: admin auth,
overview, orders, products, offers + shipping, customers +
release. Same stack as the app (Clean Architecture + Cubit,
`go_router`, `fpdart` Either failures), Arabic/English with RTL,
light/dark, zero budget on the existing free tier.

The interesting work was not the screens; it was the permissions.
A browser build can only hold the publishable key, so every rule
had to live in Postgres:

- **The `is_admin` trap.** Adding an admin flag to `profiles`
  looks trivial, but profile writes were table-level grants and
  the own-row policy restricts rows, not columns -- any signed-up
  customer could have PATCHed their own profile with
  `is_admin = true`. The fix shipped with the column itself:
  column-level write grants (`full_name`, `phone`, `avatar_url`
  only), a `security definer` `is_admin()` helper, additive admin
  read policies that leave customer policies untouched, and the
  first admin appointed once by hand in the SQL editor.
- **Writes through RPCs, not tables.** Order status changes go
  through one `security definer` RPC that checks admin, locks the
  row, accepts only legal transitions, refuses to confirm an
  unpaid online order (the payment webhook owns that), restores
  stock and promo usage on cancel exactly like the customer's own
  cancel, and syncs delivery tracking -- so the customer's app
  tracking moves when the dashboard does. There is no UPDATE
  grant on `orders` for any client role.
- **Server-owned fields stay server-owned.** Product ratings and
  promo `used_count` are outside the column grants even for the
  admin. Hard deletes go through RPCs that refuse when order
  history references the row; such products and codes can only be
  deactivated.
- **Verification as attack simulation.** Each backend session
  shipped a `verify_admin_s*.sql` script that runs in a rolled-back
  transaction and tries the abuses a customer would: self-promote,
  move their own order, write the catalog or storage, read promo
  codes, delete a used code. All must fail while the admin paths
  succeed (23/23, 24/24, 36/36 and 36/36 checks across sessions).

## Details that mattered

- Product search in the dashboard normalizes Arabic exactly like
  the customer app (letter variants, Arabic-Indic digits), because
  the same generated search columns back both.
- The customers section is read-only and honest about its data:
  `profiles` has no email column and the auth email is not
  client-readable, so the page shows name, phone, registration
  date, order count and total spend (cancelled orders excluded
  from spend) instead of inventing an email source. Admin
  accounts are excluded from the list.
- Error messages keep their server detail (truncated) instead of a
  bare "something went wrong" -- after one image-upload failure
  took two diagnosis rounds because the detail was hidden. The
  root cause there was `Random.secure().nextInt(1 << 32)` throwing
  on web, where `1 << 32` is 0 under JavaScript shift semantics:
  a reminder that web targets need web-safe code, not just passing
  VM tests.
- The Arabic UI is Modern Standard Arabic throughout, converted
  in one pass after review -- the dashboard is a business tool,
  not a chat.

## Result

One backend, two clients: customers shop in the app, the owner
runs the store from the browser, and every dashboard action is
visible in the app immediately (catalog, prices, promo codes,
shipping fees, order tracking). The package is what a freelance
client actually buys: not an app demo, but a store.

Known limits are stated in the README rather than hidden: Paymob
test mode, no automatic refund on cancelling a paid order, demo
courier simulation that must be removed before production, and
demo-scale list caps.
