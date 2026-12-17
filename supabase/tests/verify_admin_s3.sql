-- Matjary Admin S3 verification -- run AFTER migration
-- 20261217120001_admin_orders.sql.
-- One transaction ending in ROLLBACK: nothing persists, no real user
-- data is touched. Expect every row to say 'pass'.
--
-- The audit: a regular customer tries to move their own order
-- through the admin RPC, a direct table UPDATE, and the demo
-- simulation; the admin walks a COD order through every legal step
-- (tracking synced each time), is refused illegal transitions and
-- confirming an unpaid online order, and cancels an order with
-- stock/promo restored; the simulation only nudges the courier pin
-- while shipped; anon cannot execute either RPC. Auth is simulated
-- like verify_admin_s1.sql (throwaway auth.users rows +
-- request.jwt.claims), i.e. Postgres role/claims simulation, not
-- HTTP.

begin;

create temp table verify_admin_s3_results (
  check_name text not null,
  result text not null,
  details text not null default ''
) on commit drop;

grant select, insert on table verify_admin_s3_results
  to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Structure (as postgres)
-- ---------------------------------------------------------------------------

insert into verify_admin_s3_results values
  ('admin_rpc_execute_authenticated_only',
   case when has_function_privilege(
              'authenticated',
              'public.admin_update_order_status(uuid, public.order_status)',
              'execute')
         and not has_function_privilege(
              'anon',
              'public.admin_update_order_status(uuid, public.order_status)',
              'execute')
        then 'pass' else 'fail' end,
   'admin_update_order_status execute: authenticated yes, anon no'),
  ('simulate_execute_authenticated_only',
   case when has_function_privilege(
              'authenticated',
              'public.simulate_courier_step(uuid)', 'execute')
         and not has_function_privilege(
              'anon',
              'public.simulate_courier_step(uuid)', 'execute')
        then 'pass' else 'fail' end,
   'simulate_courier_step execute: authenticated yes, anon no'),
  ('no_direct_order_update_grant',
   case when not has_table_privilege(
              'authenticated', 'public.orders', 'update')
        then 'pass' else 'fail' end,
   'authenticated has no UPDATE grant on orders (RPC only)');

insert into verify_admin_s3_results (check_name, result, details)
select 'tracking_admin_read_policy',
       case when count(*) = 1 then 'pass' else 'fail' end,
       count(*) || '/1 delivery_tracking admin read policy present'
  from pg_policies
 where schemaname = 'public'
   and policyname = 'delivery_tracking_admin_read';

-- ---------------------------------------------------------------------------
-- Fixture (as postgres): customer A, customer B, admin C; one
-- product + variant + promo; orders covering COD flow, unpaid card,
-- paid card, admin cancel, and a shipped order for the simulation.
-- ---------------------------------------------------------------------------

do $$
declare
  v_a_id uuid := gen_random_uuid();
  v_b_id uuid := gen_random_uuid();
  v_c_id uuid := gen_random_uuid();
  v_category_id uuid;
  v_product_id uuid;
  v_variant_id uuid;
  v_promo_id uuid;
  v_cod_order_id uuid;
  v_card_order_id uuid;
  v_paid_order_id uuid;
  v_cancel_order_id uuid;
  v_shipped_order_id uuid;
  v_address jsonb := jsonb_build_object(
    'recipient_name', 'Customer A', 'phone', '01012345678',
    'latitude', 30.06, 'longitude', 31.25);
begin
  insert into auth.users (id, email)
  values (v_a_id, 'admin-s3-verify-a@example.com'),
         (v_b_id, 'admin-s3-verify-b@example.com'),
         (v_c_id, 'admin-s3-verify-admin@example.com');

  update public.profiles set is_admin = true where id = v_c_id;

  insert into public.categories (slug, name_ar, name_en)
  values ('admin-s3-verify-cat', 'تجربة', 'Verify')
  returning id into v_category_id;

  insert into public.products (
    category_id, slug, name_ar, name_en,
    description_ar, description_en, price, stock
  ) values (
    v_category_id, 'admin-s3-verify-product', 'منتج', 'Product',
    'وصف', 'Description', 100, 10
  ) returning id into v_product_id;

  insert into public.product_variants (product_id, sku, size, stock)
  values (v_product_id, 'ADMIN-S3-VERIFY-1', 'M', 5)
  returning id into v_variant_id;

  insert into public.promo_codes (
    code, discount_type, discount_value, used_count
  ) values ('ADMINS3VERIFY', 'percent', 10, 1)
  returning id into v_promo_id;

  -- COD order the admin walks to delivered.
  insert into public.orders (
    user_id, status, payment_method, subtotal, discount_amount,
    shipping_fee, total, shipping_address
  ) values (v_a_id, 'pending', 'cash_on_delivery', 100, 0, 50, 150,
            v_address)
  returning id into v_cod_order_id;
  insert into public.order_items (
    order_id, product_id, variant_id, product_name_ar,
    product_name_en, unit_price, quantity, line_total
  ) values (v_cod_order_id, v_product_id, v_variant_id, 'منتج',
            'Product', 100, 1, 100);
  insert into public.payments (order_id, provider, method, status, amount)
  values (v_cod_order_id, 'cash_on_delivery', 'cash_on_delivery',
          'pending', 150);

  -- Unpaid online order: admin confirm must be refused.
  insert into public.orders (
    user_id, status, payment_method, subtotal, discount_amount,
    shipping_fee, total, shipping_address
  ) values (v_a_id, 'pending', 'card', 100, 0, 50, 150, v_address)
  returning id into v_card_order_id;
  insert into public.payments (order_id, provider, method, status, amount)
  values (v_card_order_id, 'paymob', 'card', 'pending', 150);

  -- Paid online order still pending: admin confirm is allowed.
  insert into public.orders (
    user_id, status, payment_method, subtotal, discount_amount,
    shipping_fee, total, shipping_address
  ) values (v_a_id, 'pending', 'card', 100, 0, 50, 150, v_address)
  returning id into v_paid_order_id;
  insert into public.payments (order_id, provider, method, status, amount)
  values (v_paid_order_id, 'paymob', 'card', 'paid', 150);

  -- Order the admin cancels: qty 3 of the variant, promo attached,
  -- tracking row present, so every restore is observable.
  insert into public.orders (
    user_id, status, payment_method, subtotal, discount_amount,
    shipping_fee, total, promo_code_id, promo_code, shipping_address
  ) values (v_a_id, 'confirmed', 'cash_on_delivery', 300, 30, 50,
            320, v_promo_id, 'ADMINS3VERIFY', v_address)
  returning id into v_cancel_order_id;
  insert into public.order_items (
    order_id, product_id, variant_id, product_name_ar,
    product_name_en, unit_price, quantity, line_total
  ) values (v_cancel_order_id, v_product_id, v_variant_id, 'منتج',
            'Product', 100, 3, 300);
  insert into public.payments (order_id, provider, method, status, amount)
  values (v_cancel_order_id, 'cash_on_delivery', 'cash_on_delivery',
          'pending', 320);
  insert into public.delivery_tracking (order_id, status)
  values (v_cancel_order_id, 'pending');

  -- Shipped order with the courier pin at the deterministic start.
  insert into public.orders (
    user_id, status, payment_method, subtotal, discount_amount,
    shipping_fee, total, shipping_address
  ) values (v_a_id, 'shipped', 'cash_on_delivery', 100, 0, 50, 150,
            v_address)
  returning id into v_shipped_order_id;
  insert into public.delivery_tracking (
    order_id, status, courier_name, courier_phone,
    latitude, longitude, estimated_delivery_at
  ) values (v_shipped_order_id, 'on_the_way', 'أحمد سامي',
            '01000000000', 30.06 + 0.028, 31.25 - 0.024,
            now() + interval '30 minutes');

  perform set_config('matjary.admin_s3_a_id', v_a_id::text, true);
  perform set_config('matjary.admin_s3_b_id', v_b_id::text, true);
  perform set_config('matjary.admin_s3_c_id', v_c_id::text, true);
  perform set_config('matjary.admin_s3_product_id',
                     v_product_id::text, true);
  perform set_config('matjary.admin_s3_variant_id',
                     v_variant_id::text, true);
  perform set_config('matjary.admin_s3_promo_id',
                     v_promo_id::text, true);
  perform set_config('matjary.admin_s3_cod_order_id',
                     v_cod_order_id::text, true);
  perform set_config('matjary.admin_s3_card_order_id',
                     v_card_order_id::text, true);
  perform set_config('matjary.admin_s3_paid_order_id',
                     v_paid_order_id::text, true);
  perform set_config('matjary.admin_s3_cancel_order_id',
                     v_cancel_order_id::text, true);
  perform set_config('matjary.admin_s3_shipped_order_id',
                     v_shipped_order_id::text, true);
end;
$$;

-- ---------------------------------------------------------------------------
-- Customer A: cannot move their own order by any route; simulation
-- refuses before shipped, then only moves the pin.
-- ---------------------------------------------------------------------------

set local role authenticated;

select set_config(
         'request.jwt.claims',
         jsonb_build_object(
           'sub', current_setting('matjary.admin_s3_a_id'),
           'role', 'authenticated'
         )::text, true),
       set_config('request.jwt.claim.sub',
                  current_setting('matjary.admin_s3_a_id'), true),
       set_config('request.jwt.claim.role', 'authenticated', true);

do $$
declare
  v_cod_order_id uuid :=
    current_setting('matjary.admin_s3_cod_order_id')::uuid;
  v_shipped_order_id uuid :=
    current_setting('matjary.admin_s3_shipped_order_id')::uuid;
  v_result jsonb;
  v_status public.order_status;
  v_lat numeric;
begin
  begin
    perform public.admin_update_order_status(v_cod_order_id, 'confirmed');
    insert into verify_admin_s3_results values (
      'customer_cannot_call_admin_rpc', 'fail',
      'customer admin RPC call unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s3_results values (
      'customer_cannot_call_admin_rpc',
      case when sqlerrm like '%matjary:not_admin%'
           then 'pass' else 'fail' end,
      'customer admin RPC rejected: ' || sqlerrm);
  end;

  begin
    update public.orders set status = 'confirmed'
     where id = v_cod_order_id;
    insert into verify_admin_s3_results values (
      'customer_cannot_update_order_directly', 'fail',
      'direct UPDATE on orders unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s3_results values (
      'customer_cannot_update_order_directly', 'pass',
      'direct UPDATE on orders rejected: permission denied');
  end;

  begin
    perform public.simulate_courier_step(v_cod_order_id);
    insert into verify_admin_s3_results values (
      'simulate_refused_before_shipped', 'fail',
      'simulation on a pending order unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s3_results values (
      'simulate_refused_before_shipped',
      case when sqlerrm like '%matjary:simulation_not_available%'
           then 'pass' else 'fail' end,
      'simulation before shipped rejected: ' || sqlerrm);
  end;

  select public.simulate_courier_step(v_shipped_order_id)
    into v_result;
  select status into v_status
    from public.orders where id = v_shipped_order_id;
  v_lat := (v_result ->> 'latitude')::numeric;
  insert into verify_admin_s3_results values (
    'simulate_moves_pin_only_while_shipped',
    case when v_status = 'shipped'
          and v_result ->> 'order_status' = 'shipped'
          and v_result ->> 'delivery_status' = 'on_the_way'
          and v_lat < 30.06 + 0.028 and v_lat > 30.06
         then 'pass' else 'fail' end,
    'pin moved towards destination, order stayed shipped: '
      || v_result::text);
end;
$$;

-- Customer B cannot see A's tracking row.
select set_config(
         'request.jwt.claims',
         jsonb_build_object(
           'sub', current_setting('matjary.admin_s3_b_id'),
           'role', 'authenticated'
         )::text, true),
       set_config('request.jwt.claim.sub',
                  current_setting('matjary.admin_s3_b_id'), true);

do $$
declare
  v_shipped_order_id uuid :=
    current_setting('matjary.admin_s3_shipped_order_id')::uuid;
  v_count int;
begin
  select count(*) into v_count
    from public.delivery_tracking
   where order_id = v_shipped_order_id;
  insert into verify_admin_s3_results values (
    'other_customer_tracking_invisible',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' tracking rows of A visible to B');
end;
$$;

-- ---------------------------------------------------------------------------
-- Admin C: legal walk with tracking sync, illegal transitions and
-- unpaid confirm refused, cancel restores everything.
-- ---------------------------------------------------------------------------

select set_config(
         'request.jwt.claims',
         jsonb_build_object(
           'sub', current_setting('matjary.admin_s3_c_id'),
           'role', 'authenticated'
         )::text, true),
       set_config('request.jwt.claim.sub',
                  current_setting('matjary.admin_s3_c_id'), true);

do $$
declare
  v_cod_order_id uuid :=
    current_setting('matjary.admin_s3_cod_order_id')::uuid;
  v_card_order_id uuid :=
    current_setting('matjary.admin_s3_card_order_id')::uuid;
  v_paid_order_id uuid :=
    current_setting('matjary.admin_s3_paid_order_id')::uuid;
  v_cancel_order_id uuid :=
    current_setting('matjary.admin_s3_cancel_order_id')::uuid;
  v_shipped_order_id uuid :=
    current_setting('matjary.admin_s3_shipped_order_id')::uuid;
  v_product_id uuid :=
    current_setting('matjary.admin_s3_product_id')::uuid;
  v_variant_id uuid :=
    current_setting('matjary.admin_s3_variant_id')::uuid;
  v_promo_id uuid :=
    current_setting('matjary.admin_s3_promo_id')::uuid;
  v_status public.order_status;
  v_tracking public.delivery_tracking%rowtype;
  v_count int;
  v_product_stock int;
  v_variant_stock int;
  v_promo_used int;
  v_payment_status public.payment_status;
begin
  select count(*) into v_count
    from public.delivery_tracking
   where order_id = v_shipped_order_id;
  insert into verify_admin_s3_results values (
    'admin_reads_tracking',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' tracking rows visible to admin');

  begin
    perform public.admin_update_order_status(v_cod_order_id, 'delivered');
    insert into verify_admin_s3_results values (
      'admin_illegal_transition_refused', 'fail',
      'pending -> delivered unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s3_results values (
      'admin_illegal_transition_refused',
      case when sqlerrm like '%matjary:invalid_order_transition%'
           then 'pass' else 'fail' end,
      'pending -> delivered rejected: ' || sqlerrm);
  end;

  begin
    perform public.admin_update_order_status(
      gen_random_uuid(), 'confirmed');
    insert into verify_admin_s3_results values (
      'admin_missing_order_refused', 'fail',
      'missing order unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s3_results values (
      'admin_missing_order_refused',
      case when sqlerrm like '%matjary:order_not_found%'
           then 'pass' else 'fail' end,
      'missing order rejected: ' || sqlerrm);
  end;

  begin
    perform public.admin_update_order_status(v_card_order_id, 'confirmed');
    insert into verify_admin_s3_results values (
      'admin_cannot_confirm_unpaid_online', 'fail',
      'unpaid card confirm unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s3_results values (
      'admin_cannot_confirm_unpaid_online',
      case when sqlerrm like '%matjary:order_not_paid%'
           then 'pass' else 'fail' end,
      'unpaid card confirm rejected: ' || sqlerrm);
  end;

  select public.admin_update_order_status(v_paid_order_id, 'confirmed')
    into v_status;
  insert into verify_admin_s3_results values (
    'admin_confirms_paid_online',
    case when v_status = 'confirmed' then 'pass' else 'fail' end,
    'paid card order confirmed, returned ' || v_status);

  -- Walk the COD order through every legal step.
  select public.admin_update_order_status(v_cod_order_id, 'confirmed')
    into v_status;
  select * into v_tracking
    from public.delivery_tracking where order_id = v_cod_order_id;
  insert into verify_admin_s3_results values (
    'admin_confirms_cod_tracking_pending',
    case when v_status = 'confirmed'
          and v_tracking.status = 'pending'
         then 'pass' else 'fail' end,
    'confirmed, tracking ' || coalesce(v_tracking.status::text, 'none'));

  select public.admin_update_order_status(v_cod_order_id, 'preparing')
    into v_status;
  select * into v_tracking
    from public.delivery_tracking where order_id = v_cod_order_id;
  insert into verify_admin_s3_results values (
    'admin_preparing_assigns_courier',
    case when v_status = 'preparing'
          and v_tracking.status = 'preparing'
          and v_tracking.courier_name is not null
          and v_tracking.latitude is not null
          and v_tracking.estimated_delivery_at is not null
         then 'pass' else 'fail' end,
    'preparing, courier ' || coalesce(v_tracking.courier_name, 'none'));

  select public.admin_update_order_status(v_cod_order_id, 'shipped')
    into v_status;
  select * into v_tracking
    from public.delivery_tracking where order_id = v_cod_order_id;
  insert into verify_admin_s3_results values (
    'admin_shipped_tracking_on_the_way',
    case when v_status = 'shipped'
          and v_tracking.status = 'on_the_way'
         then 'pass' else 'fail' end,
    'shipped, tracking ' || coalesce(v_tracking.status::text, 'none'));

  begin
    perform public.admin_update_order_status(v_cod_order_id, 'cancelled');
    insert into verify_admin_s3_results values (
      'admin_cannot_cancel_shipped', 'fail',
      'shipped -> cancelled unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s3_results values (
      'admin_cannot_cancel_shipped',
      case when sqlerrm like '%matjary:invalid_order_transition%'
           then 'pass' else 'fail' end,
      'shipped -> cancelled rejected: ' || sqlerrm);
  end;

  select public.admin_update_order_status(v_cod_order_id, 'delivered')
    into v_status;
  select * into v_tracking
    from public.delivery_tracking where order_id = v_cod_order_id;
  insert into verify_admin_s3_results values (
    'admin_delivered_tracking_at_destination',
    case when v_status = 'delivered'
          and v_tracking.status = 'delivered'
          and v_tracking.latitude = 30.06
          and v_tracking.longitude = 31.25
         then 'pass' else 'fail' end,
    'delivered, pin at ' || v_tracking.latitude
      || ',' || v_tracking.longitude);

  begin
    perform public.admin_update_order_status(v_cod_order_id, 'cancelled');
    insert into verify_admin_s3_results values (
      'delivered_is_terminal', 'fail',
      'delivered -> cancelled unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s3_results values (
      'delivered_is_terminal',
      case when sqlerrm like '%matjary:invalid_order_transition%'
           then 'pass' else 'fail' end,
      'delivered -> cancelled rejected: ' || sqlerrm);
  end;

  -- Cancel restores stock, promo, payment and tracking. Payment and
  -- tracking are admin-readable; stock/promo are asserted as
  -- postgres below (authenticated has no promo_codes grant at all,
  -- which is itself the right shape).
  select public.admin_update_order_status(v_cancel_order_id, 'cancelled')
    into v_status;
  select status into v_payment_status
    from public.payments where order_id = v_cancel_order_id;
  select * into v_tracking
    from public.delivery_tracking where order_id = v_cancel_order_id;
  insert into verify_admin_s3_results values (
    'admin_cancel_cancels_payment_and_tracking',
    case when v_status = 'cancelled'
          and v_payment_status = 'cancelled'
          and v_tracking.status = 'cancelled'
         then 'pass' else 'fail' end,
    'order ' || v_status || ', payment ' || v_payment_status
      || ', tracking ' || v_tracking.status);
end;
$$;

reset role;

do $$
declare
  v_cancel_order_id uuid :=
    current_setting('matjary.admin_s3_cancel_order_id')::uuid;
  v_product_id uuid :=
    current_setting('matjary.admin_s3_product_id')::uuid;
  v_variant_id uuid :=
    current_setting('matjary.admin_s3_variant_id')::uuid;
  v_promo_id uuid :=
    current_setting('matjary.admin_s3_promo_id')::uuid;
  v_product_stock int;
  v_variant_stock int;
  v_promo_used int;
  v_cancelled_at timestamptz;
begin
  select stock into v_product_stock
    from public.products where id = v_product_id;
  select stock into v_variant_stock
    from public.product_variants where id = v_variant_id;
  select used_count into v_promo_used
    from public.promo_codes where id = v_promo_id;
  select cancelled_at into v_cancelled_at
    from public.orders where id = v_cancel_order_id;
  insert into verify_admin_s3_results values (
    'admin_cancel_restores_stock_and_promo',
    case when v_product_stock = 13
          and v_variant_stock = 8
          and v_promo_used = 0
          and v_cancelled_at is not null
         then 'pass' else 'fail' end,
    'product stock ' || v_product_stock || ' (10+3), variant '
      || v_variant_stock || ' (5+3), promo used ' || v_promo_used
      || ', cancelled_at set: ' || (v_cancelled_at is not null));
end;
$$;

-- ---------------------------------------------------------------------------
-- Guest (anon): neither RPC executes.
-- ---------------------------------------------------------------------------

set local role anon;

select set_config('request.jwt.claims', '{"role":"anon"}', true),
       set_config('request.jwt.claim.sub', '', true),
       set_config('request.jwt.claim.role', 'anon', true);

do $$
declare
  v_cod_order_id uuid :=
    current_setting('matjary.admin_s3_cod_order_id')::uuid;
begin
  begin
    perform public.admin_update_order_status(v_cod_order_id, 'confirmed');
    insert into verify_admin_s3_results values (
      'anon_cannot_call_admin_rpc', 'fail',
      'anon admin RPC call unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s3_results values (
      'anon_cannot_call_admin_rpc', 'pass',
      'anon admin RPC rejected: permission denied');
  end;

  begin
    perform public.simulate_courier_step(v_cod_order_id);
    insert into verify_admin_s3_results values (
      'anon_cannot_call_simulate', 'fail',
      'anon simulate call unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s3_results values (
      'anon_cannot_call_simulate', 'pass',
      'anon simulate rejected: permission denied');
  end;
end;
$$;

reset role;

select check_name, result, details
  from verify_admin_s3_results
 order by check_name;

rollback;
