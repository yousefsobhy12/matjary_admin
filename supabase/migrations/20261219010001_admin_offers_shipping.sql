-- Matjary Admin S5: admin promo-code and shipping-rate management
-- on the shared backend.
--
-- Until now promo_codes was invisible to every client role (RLS on,
-- no policies, no anon/authenticated grants): customers only ever
-- meet a code through the security-definer validate_promo_code /
-- place_order RPCs, which is exactly the right shape and stays.
-- shipping_rates was public-read for active rows only, with no
-- write path at all. The dashboard needs to manage both, so this
-- migration opens exactly the admin paths:
--
-- Model:
--   * promo_codes: SELECT grant + column-level INSERT/UPDATE grants
--     for authenticated, gated by admin-only RLS policies
--     (is_admin()). used_count stays server-owned -- place_order
--     increments it and cancel/abandon decrement it -- and
--     created_at/updated_at are out of client reach too
--     (updated_at already has a set_updated_at trigger). No DELETE
--     grant/policy: hard delete goes through one security-definer
--     RPC, admin_delete_promo_code, which refuses
--     ('matjary:promo_has_orders') when any order references the
--     code or used_count > 0 -- such a code can only be
--     deactivated, so order history keeps its link. (The FK is
--     ON DELETE SET NULL, so deleting would not break orders, it
--     would silently unlink them; refusing is the honest shape,
--     same as admin_delete_product in S4.)
--   * shipping_rates: column-level UPDATE grant (fee,
--     min_delivery_days, max_delivery_days, is_active) for
--     authenticated, gated by an admin-only update policy, plus an
--     additive admin SELECT policy so the admin also sees
--     deactivated governorates. The public-read policy is
--     untouched: customers still read active rates only, and
--     place_order still snapshots the fee onto each order, so a
--     rate change only affects new orders. No INSERT/DELETE: the
--     27 governorates are fixed, and names/codes are not editable
--     from the dashboard.

-- 1. Promo codes: grants. used_count/created_at/updated_at stay
--    server-owned; id is default-generated and readable through
--    the SELECT grant (insert ... returning works).
grant select on public.promo_codes to authenticated;

grant insert (
    code, discount_type, discount_value, min_order_amount,
    max_discount_amount, starts_at, expires_at, usage_limit,
    is_active
  ),
  update (
    code, discount_type, discount_value, min_order_amount,
    max_discount_amount, starts_at, expires_at, usage_limit,
    is_active
  )
  on public.promo_codes to authenticated;

-- 2. Promo codes: admin-only policies. A regular customer holding
--    the same grants still cannot read or write a single row:
--    every policy requires is_admin(), so codes stay invisible to
--    customers exactly as before.
drop policy if exists promo_codes_admin_read on public.promo_codes;
create policy promo_codes_admin_read
  on public.promo_codes
  for select
  to authenticated
  using (public.is_admin());

drop policy if exists promo_codes_admin_insert on public.promo_codes;
create policy promo_codes_admin_insert
  on public.promo_codes
  for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists promo_codes_admin_update on public.promo_codes;
create policy promo_codes_admin_update
  on public.promo_codes
  for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- 3. Promo code hard delete, RPC only (same shape as
--    admin_delete_product). Refuses codes that were ever used:
--    an order referencing the code, or used_count > 0 (covers a
--    code whose orders were later unlinked some other way).
create or replace function public.admin_delete_promo_code(
  p_promo_code_id uuid
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_used_count int;
begin
  if not public.is_admin() then
    raise exception 'matjary:not_admin' using errcode = 'P0001';
  end if;

  select used_count into v_used_count
    from public.promo_codes
   where id = p_promo_code_id
     for update;

  if not found then
    raise exception 'matjary:promo_not_found' using errcode = 'P0001';
  end if;

  if v_used_count > 0
     or exists (
       select 1 from public.orders
        where promo_code_id = p_promo_code_id
     ) then
    raise exception 'matjary:promo_has_orders' using errcode = 'P0001';
  end if;

  delete from public.promo_codes where id = p_promo_code_id;
end;
$$;

revoke all on function public.admin_delete_promo_code(uuid)
  from public, anon;
grant execute on function public.admin_delete_promo_code(uuid)
  to authenticated;

-- 4. Shipping rates: admin sees inactive governorates too, and
--    can update fee/delivery window/active. Names and codes stay
--    fixed; no insert/delete path exists.
drop policy if exists shipping_rates_admin_read
  on public.shipping_rates;
create policy shipping_rates_admin_read
  on public.shipping_rates
  for select
  to authenticated
  using (public.is_admin());

grant update (fee, min_delivery_days, max_delivery_days, is_active)
  on public.shipping_rates to authenticated;

drop policy if exists shipping_rates_admin_update
  on public.shipping_rates;
create policy shipping_rates_admin_update
  on public.shipping_rates
  for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());
