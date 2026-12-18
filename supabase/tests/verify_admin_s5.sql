-- Matjary Admin S5 verification -- run AFTER migration
-- 20261219010001_admin_offers_shipping.sql.
-- One transaction ending in ROLLBACK: nothing persists, no real
-- promo code or shipping rate is touched (fixtures are throwaway
-- rows). Expect every row 'pass'.
--
-- The audit: a regular customer cannot read/insert/update promo
-- codes, cannot update shipping rates, cannot see inactive
-- governorates and cannot call the delete RPC -- but a code the
-- admin created validates for them through validate_promo_code,
-- and they read the admin's new shipping fee. The admin manages
-- codes and rates legitimately, is refused deleting a used code,
-- cannot delete a code directly (RPC only), cannot write
-- used_count, and cannot insert/delete/rename shipping rates.
-- Anon reads active shipping only and cannot touch promo codes.
-- Auth is simulated like verify_admin_s4.sql (throwaway
-- auth.users rows + request.jwt.claims), i.e. Postgres
-- role/claims simulation, not HTTP.

begin;

create temp table verify_admin_s5_results (
  check_name text not null,
  result text not null,
  details text not null default ''
) on commit drop;

grant select, insert on table verify_admin_s5_results
  to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Structure (as postgres)
-- ---------------------------------------------------------------------------

insert into verify_admin_s5_results values
  ('delete_rpc_execute_authenticated_only',
   case when has_function_privilege(
              'authenticated',
              'public.admin_delete_promo_code(uuid)', 'execute')
         and not has_function_privilege(
              'anon', 'public.admin_delete_promo_code(uuid)',
              'execute')
        then 'pass' else 'fail' end,
   'admin_delete_promo_code execute: authenticated yes, anon no'),
  ('no_direct_promo_delete_grant',
   case when not has_table_privilege(
              'authenticated', 'public.promo_codes', 'delete')
        then 'pass' else 'fail' end,
   'authenticated has no DELETE grant on promo_codes (RPC only)'),
  ('no_used_count_write_grant',
   case when not has_column_privilege(
              'authenticated', 'public.promo_codes', 'used_count',
              'update')
         and not has_column_privilege(
              'authenticated', 'public.promo_codes', 'used_count',
              'insert')
        then 'pass' else 'fail' end,
   'used_count is not client-writable'),
  ('shipping_write_scope_limited',
   case when not has_table_privilege(
              'authenticated', 'public.shipping_rates', 'insert')
         and not has_table_privilege(
              'authenticated', 'public.shipping_rates', 'delete')
         and not has_column_privilege(
              'authenticated', 'public.shipping_rates', 'name_ar',
              'update')
         and has_column_privilege(
              'authenticated', 'public.shipping_rates', 'fee',
              'update')
        then 'pass' else 'fail' end,
   'shipping: fee updatable, no insert/delete/rename grants');

insert into verify_admin_s5_results (check_name, result, details)
select 'admin_offers_shipping_policies_present',
       case when count(*) = 5 then 'pass' else 'fail' end,
       count(*) || '/5 admin offers/shipping policies present'
  from pg_policies
 where schemaname = 'public'
   and policyname like '%\_admin\_%'
   and tablename in ('promo_codes', 'shipping_rates');

insert into verify_admin_s5_results (check_name, result, details)
select 'public_shipping_read_untouched',
       case when count(*) = 1 then 'pass' else 'fail' end,
       count(*) || '/1 public shipping read policy present'
  from pg_policies
 where schemaname = 'public'
   and tablename = 'shipping_rates'
   and policyname = 'shipping_rates_public_read';

-- ---------------------------------------------------------------------------
-- Fixture (as postgres): customer A, admin C; a used promo code
-- referenced by an order, an unused promo code; throwaway shipping
-- rates (one active, two inactive) so real rates are never touched.
-- ---------------------------------------------------------------------------

do $$
declare
  v_a_id uuid := gen_random_uuid();
  v_c_id uuid := gen_random_uuid();
  v_used_id uuid;
  v_unused_id uuid;
begin
  insert into auth.users (id, email)
  values (v_a_id, 'admin-s5-verify-a@example.com'),
         (v_c_id, 'admin-s5-verify-admin@example.com');

  update public.profiles set is_admin = true where id = v_c_id;

  insert into public.promo_codes (
    code, discount_type, discount_value, min_order_amount,
    used_count
  ) values ('ADMIN-S5-USED', 'percent', 10, 0, 2)
  returning id into v_used_id;

  insert into public.promo_codes (
    code, discount_type, discount_value, min_order_amount
  ) values ('ADMIN-S5-UNUSED', 'fixed', 50, 0)
  returning id into v_unused_id;

  insert into public.orders (
    user_id, status, payment_method, subtotal, discount_amount,
    shipping_fee, total, promo_code_id, promo_code,
    shipping_address
  ) values (
    v_a_id, 'delivered', 'cash_on_delivery', 500, 50, 50, 500,
    v_used_id, 'ADMIN-S5-USED',
    jsonb_build_object('recipient_name', 'Customer A')
  );

  insert into public.shipping_rates (
    governorate_code, name_ar, name_en, fee,
    min_delivery_days, max_delivery_days, is_active
  ) values
    ('admin-s5-verify', 'تجربة', 'Verify', 60, 1, 3, true),
    ('admin-s5-verify-off', 'موقوفة', 'Off', 70, 2, 4, false),
    ('admin-s5-verify-off2', 'موقوفة ٢', 'Off Two', 80, 2, 5, false);

  perform set_config('matjary.admin_s5_a_id', v_a_id::text, true);
  perform set_config('matjary.admin_s5_c_id', v_c_id::text, true);
  perform set_config('matjary.admin_s5_used_id',
                     v_used_id::text, true);
  perform set_config('matjary.admin_s5_unused_id',
                     v_unused_id::text, true);
end;
$$;

-- ---------------------------------------------------------------------------
-- Customer A: promo codes invisible/unwritable, shipping read-only.
-- ---------------------------------------------------------------------------

set local role authenticated;

select set_config(
         'request.jwt.claims',
         jsonb_build_object(
           'sub', current_setting('matjary.admin_s5_a_id'),
           'role', 'authenticated'
         )::text, true),
       set_config('request.jwt.claim.sub',
                  current_setting('matjary.admin_s5_a_id'), true),
       set_config('request.jwt.claim.role', 'authenticated', true);

do $$
declare
  v_used_id uuid := current_setting('matjary.admin_s5_used_id')::uuid;
  v_count int;
  v_rows int;
  v_fee numeric;
begin
  select count(*) into v_count
    from public.promo_codes where code like 'ADMIN-S5-%';
  insert into verify_admin_s5_results values (
    'customer_cannot_read_promo_codes',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' promo codes visible to customer');

  begin
    insert into public.promo_codes (
      code, discount_type, discount_value)
    values ('ADMIN-S5-CUSTOMER', 'percent', 90);
    insert into verify_admin_s5_results values (
      'customer_cannot_insert_promo_code', 'fail',
      'customer promo INSERT unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s5_results values (
      'customer_cannot_insert_promo_code', 'pass',
      'customer promo INSERT rejected: ' || sqlerrm);
  end;

  update public.promo_codes set discount_value = 99
   where id = v_used_id;
  get diagnostics v_rows = row_count;
  insert into verify_admin_s5_results values (
    'customer_cannot_update_promo_code',
    case when v_rows = 0 then 'pass' else 'fail' end,
    v_rows || ' promo rows updated by customer');

  update public.shipping_rates set fee = 1
   where governorate_code = 'admin-s5-verify';
  get diagnostics v_rows = row_count;
  insert into verify_admin_s5_results values (
    'customer_cannot_update_shipping_rate',
    case when v_rows = 0 then 'pass' else 'fail' end,
    v_rows || ' shipping rows updated by customer');

  select fee into v_fee
    from public.shipping_rates
   where governorate_code = 'admin-s5-verify';
  insert into verify_admin_s5_results values (
    'customer_reads_active_shipping_rate',
    case when v_fee = 60 then 'pass' else 'fail' end,
    'customer read fee ' || coalesce(v_fee::text, 'none'));

  select count(*) into v_count
    from public.shipping_rates
   where governorate_code = 'admin-s5-verify-off';
  insert into verify_admin_s5_results values (
    'customer_cannot_see_inactive_shipping_rate',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' inactive rates visible to customer');

  begin
    perform public.admin_delete_promo_code(v_used_id);
    insert into verify_admin_s5_results values (
      'customer_cannot_call_delete_rpc', 'fail',
      'customer delete RPC unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s5_results values (
      'customer_cannot_call_delete_rpc',
      case when sqlerrm like '%matjary:not_admin%'
           then 'pass' else 'fail' end,
      'customer delete RPC rejected: ' || sqlerrm);
  end;
end;
$$;

-- ---------------------------------------------------------------------------
-- Admin C: full offers/shipping write path, delete guards.
-- ---------------------------------------------------------------------------

select set_config(
         'request.jwt.claims',
         jsonb_build_object(
           'sub', current_setting('matjary.admin_s5_c_id'),
           'role', 'authenticated'
         )::text, true),
       set_config('request.jwt.claim.sub',
                  current_setting('matjary.admin_s5_c_id'), true);

do $$
declare
  v_used_id uuid := current_setting('matjary.admin_s5_used_id')::uuid;
  v_unused_id uuid :=
    current_setting('matjary.admin_s5_unused_id')::uuid;
  v_new_id uuid;
  v_count int;
  v_rows int;
  v_value numeric;
  v_active boolean;
begin
  select count(*) into v_count
    from public.promo_codes where code like 'ADMIN-S5-%';
  insert into verify_admin_s5_results values (
    'admin_reads_promo_codes',
    case when v_count = 2 then 'pass' else 'fail' end,
    v_count || ' fixture promo codes visible to admin');

  insert into public.promo_codes (
    code, discount_type, discount_value, min_order_amount,
    max_discount_amount, usage_limit
  ) values ('ADMIN-S5-NEW', 'percent', 20, 200, 80, 5)
  returning id into v_new_id;
  insert into verify_admin_s5_results values (
    'admin_inserts_promo_code_returning_id',
    case when v_new_id is not null then 'pass' else 'fail' end,
    'admin inserted promo ' || coalesce(v_new_id::text, 'none'));

  update public.promo_codes set discount_value = 25
   where id = v_new_id
   returning discount_value into v_value;
  insert into verify_admin_s5_results values (
    'admin_updates_promo_code',
    case when v_value = 25 then 'pass' else 'fail' end,
    'admin updated discount to ' || coalesce(v_value::text, 'none'));

  update public.promo_codes set is_active = false where id = v_new_id;
  update public.promo_codes set is_active = true
   where id = v_new_id
   returning is_active into v_active;
  insert into verify_admin_s5_results values (
    'admin_toggles_promo_code_active',
    case when v_active then 'pass' else 'fail' end,
    'admin deactivated and reactivated the code');

  begin
    update public.promo_codes set used_count = 0 where id = v_new_id;
    insert into verify_admin_s5_results values (
      'admin_cannot_write_used_count', 'fail',
      'admin used_count UPDATE unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s5_results values (
      'admin_cannot_write_used_count', 'pass',
      'admin used_count UPDATE rejected: permission denied');
  end;

  begin
    delete from public.promo_codes where id = v_new_id;
    insert into verify_admin_s5_results values (
      'admin_cannot_delete_promo_directly', 'fail',
      'direct promo DELETE unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s5_results values (
      'admin_cannot_delete_promo_directly', 'pass',
      'direct promo DELETE rejected: permission denied');
  end;

  begin
    perform public.admin_delete_promo_code(v_used_id);
    insert into verify_admin_s5_results values (
      'admin_cannot_delete_used_promo_code', 'fail',
      'deleting a used promo unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s5_results values (
      'admin_cannot_delete_used_promo_code',
      case when sqlerrm like '%matjary:promo_has_orders%'
           then 'pass' else 'fail' end,
      'used promo delete rejected: ' || sqlerrm);
  end;

  select count(*) into v_count
    from public.promo_codes where id = v_used_id;
  insert into verify_admin_s5_results values (
    'used_promo_survives_refused_delete',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' used promos remain after refused delete');

  begin
    perform public.admin_delete_promo_code(gen_random_uuid());
    insert into verify_admin_s5_results values (
      'admin_delete_missing_promo_refused', 'fail',
      'deleting a missing promo unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s5_results values (
      'admin_delete_missing_promo_refused',
      case when sqlerrm like '%matjary:promo_not_found%'
           then 'pass' else 'fail' end,
      'missing promo delete rejected: ' || sqlerrm);
  end;

  perform public.admin_delete_promo_code(v_unused_id);
  select count(*) into v_count
    from public.promo_codes where id = v_unused_id;
  insert into verify_admin_s5_results values (
    'admin_deletes_unused_promo_code',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' unused promos remain after RPC delete');

  select count(*) into v_count
    from public.shipping_rates
   where governorate_code = 'admin-s5-verify-off';
  insert into verify_admin_s5_results values (
    'admin_sees_inactive_shipping_rate',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' inactive rates visible to admin');

  update public.shipping_rates
     set fee = 75, min_delivery_days = 2, max_delivery_days = 4
   where governorate_code = 'admin-s5-verify'
   returning fee into v_value;
  insert into verify_admin_s5_results values (
    'admin_updates_shipping_rate',
    case when v_value = 75 then 'pass' else 'fail' end,
    'admin updated fee to ' || coalesce(v_value::text, 'none'));

  update public.shipping_rates set is_active = true
   where governorate_code = 'admin-s5-verify-off'
   returning is_active into v_active;
  insert into verify_admin_s5_results values (
    'admin_reactivates_shipping_rate',
    case when v_active then 'pass' else 'fail' end,
    'admin reactivated an inactive governorate');

  begin
    update public.shipping_rates set name_ar = 'x'
     where governorate_code = 'admin-s5-verify';
    insert into verify_admin_s5_results values (
      'admin_cannot_rename_shipping_rate', 'fail',
      'admin name_ar UPDATE unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s5_results values (
      'admin_cannot_rename_shipping_rate', 'pass',
      'admin name_ar UPDATE rejected: permission denied');
  end;

  begin
    insert into public.shipping_rates (
      governorate_code, name_ar, name_en, fee,
      min_delivery_days, max_delivery_days)
    values ('admin-s5-new', 'x', 'x', 10, 1, 2);
    insert into verify_admin_s5_results values (
      'admin_cannot_insert_shipping_rate', 'fail',
      'admin shipping INSERT unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s5_results values (
      'admin_cannot_insert_shipping_rate', 'pass',
      'admin shipping INSERT rejected: permission denied');
  end;

  begin
    delete from public.shipping_rates
     where governorate_code = 'admin-s5-verify';
    insert into verify_admin_s5_results values (
      'admin_cannot_delete_shipping_rate', 'fail',
      'admin shipping DELETE unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s5_results values (
      'admin_cannot_delete_shipping_rate', 'pass',
      'admin shipping DELETE rejected: permission denied');
  end;
end;
$$;

-- ---------------------------------------------------------------------------
-- Customer A again: the admin's code validates, the new fee reads.
-- ---------------------------------------------------------------------------

select set_config(
         'request.jwt.claims',
         jsonb_build_object(
           'sub', current_setting('matjary.admin_s5_a_id'),
           'role', 'authenticated'
         )::text, true),
       set_config('request.jwt.claim.sub',
                  current_setting('matjary.admin_s5_a_id'), true);

do $$
declare
  v_fee numeric;
  v_valid boolean;
  v_discount numeric;
begin
  select fee into v_fee
    from public.shipping_rates
   where governorate_code = 'admin-s5-verify';
  insert into verify_admin_s5_results values (
    'customer_reads_admin_updated_fee',
    case when v_fee = 75 then 'pass' else 'fail' end,
    'customer read updated fee '
      || coalesce(v_fee::text, 'none'));

  -- 25% of 1000 = 250, capped by max_discount_amount 80.
  select is_valid, discount_amount into v_valid, v_discount
    from public.validate_promo_code('admin-s5-new', 1000);
  insert into verify_admin_s5_results values (
    'admin_created_code_validates_for_customer',
    case when v_valid and v_discount = 80
         then 'pass' else 'fail' end,
    'validate ADMIN-S5-NEW at 1000: valid='
      || coalesce(v_valid::text, 'none') || ' discount='
      || coalesce(v_discount::text, 'none'));

  -- Below the 200 minimum order amount.
  select is_valid into v_valid
    from public.validate_promo_code('ADMIN-S5-NEW', 100);
  insert into verify_admin_s5_results values (
    'code_below_minimum_rejected',
    case when not v_valid then 'pass' else 'fail' end,
    'validate ADMIN-S5-NEW at 100: valid='
      || coalesce(v_valid::text, 'none'));
end;
$$;

-- ---------------------------------------------------------------------------
-- Guest (anon): active shipping only, no promo access, no RPC.
-- ---------------------------------------------------------------------------

set local role anon;

select set_config('request.jwt.claims', '{"role":"anon"}', true),
       set_config('request.jwt.claim.sub', '', true),
       set_config('request.jwt.claim.role', 'anon', true);

do $$
declare
  v_count int;
begin
  select count(*) into v_count
    from public.shipping_rates
   where governorate_code = 'admin-s5-verify';
  insert into verify_admin_s5_results values (
    'anon_reads_active_shipping_rate',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' active rates visible to anon');

  select count(*) into v_count
    from public.shipping_rates
   where governorate_code = 'admin-s5-verify-off2';
  insert into verify_admin_s5_results values (
    'anon_cannot_see_inactive_shipping_rate',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' inactive rates visible to anon');

  begin
    select count(*) into v_count from public.promo_codes;
    insert into verify_admin_s5_results values (
      'anon_cannot_read_promo_codes', 'fail',
      'anon promo SELECT unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s5_results values (
      'anon_cannot_read_promo_codes', 'pass',
      'anon promo SELECT rejected: permission denied');
  end;

  begin
    perform public.admin_delete_promo_code(gen_random_uuid());
    insert into verify_admin_s5_results values (
      'anon_cannot_call_delete_rpc', 'fail',
      'anon delete RPC unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s5_results values (
      'anon_cannot_call_delete_rpc', 'pass',
      'anon delete RPC rejected: permission denied');
  end;
end;
$$;

reset role;

select check_name, result, details
  from verify_admin_s5_results
 order by check_name;

rollback;
