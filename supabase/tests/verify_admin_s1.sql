-- Matjary Admin S1 verification -- run AFTER migration
-- 20261216170001_admin_role.sql.
-- One transaction ending in ROLLBACK: nothing persists, no real user
-- data is touched. Expect every row to say 'pass'.
--
-- The privilege-escalation audit: a regular customer tries to make
-- themselves admin (direct update and the upsert path the customer
-- app uses), reads another customer's data, and edits their own
-- profile the normal way; then an admin reads across customers but
-- still cannot write is_admin from a client. Auth is simulated like
-- verify_s16.sql (throwaway auth.users rows + request.jwt.claims),
-- i.e. Postgres role/claims simulation, not HTTP.

begin;

create temp table verify_admin_s1_results (
  check_name text not null,
  result text not null,
  details text not null default ''
) on commit drop;

grant select, insert on table verify_admin_s1_results
  to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Structure (as postgres)
-- ---------------------------------------------------------------------------

insert into verify_admin_s1_results (check_name, result, details)
select 'is_admin_column',
       case when count(*) = 1 then 'pass' else 'fail' end,
       'profiles.is_admin boolean not null default false'
  from information_schema.columns
 where table_schema = 'public'
   and table_name = 'profiles'
   and column_name = 'is_admin'
   and data_type = 'boolean'
   and is_nullable = 'NO'
   and column_default = 'false';

insert into verify_admin_s1_results values
  ('no_table_level_profile_writes',
   case when not has_table_privilege(
              'authenticated', 'public.profiles', 'insert')
         and not has_table_privilege(
              'authenticated', 'public.profiles', 'update')
        then 'pass' else 'fail' end,
   'authenticated has no table-level INSERT/UPDATE on profiles'),
  ('column_grants_cover_app_writes',
   case when has_column_privilege(
              'authenticated', 'public.profiles', 'id', 'insert')
         and has_column_privilege(
              'authenticated', 'public.profiles', 'full_name', 'insert')
         and has_column_privilege(
              'authenticated', 'public.profiles', 'phone', 'update')
         and has_column_privilege(
              'authenticated', 'public.profiles', 'avatar_url', 'update')
        then 'pass' else 'fail' end,
   'insert(id, full_name) + update(phone, avatar_url) granted'),
  ('is_admin_not_client_writable',
   case when not has_column_privilege(
              'authenticated', 'public.profiles', 'is_admin', 'insert')
         and not has_column_privilege(
              'authenticated', 'public.profiles', 'is_admin', 'update')
        then 'pass' else 'fail' end,
   'authenticated cannot INSERT or UPDATE is_admin'),
  ('is_admin_function_authenticated_only',
   case when has_function_privilege(
              'authenticated', 'public.is_admin()', 'execute')
         and not has_function_privilege(
              'anon', 'public.is_admin()', 'execute')
        then 'pass' else 'fail' end,
   'is_admin() execute: authenticated yes, anon no');

insert into verify_admin_s1_results (check_name, result, details)
select 'admin_read_policies',
       case when count(*) = 5 then 'pass' else 'fail' end,
       count(*) || '/5 admin read policies present'
  from pg_policies
 where schemaname = 'public'
   and policyname in (
     'profiles_admin_read', 'addresses_admin_read', 'orders_admin_read',
     'order_items_admin_read', 'payments_admin_read'
   );

-- ---------------------------------------------------------------------------
-- Fixture (as postgres): customer A with an order, customer B with
-- none, admin C. The auth trigger creates the profile rows.
-- ---------------------------------------------------------------------------

do $$
declare
  v_a_id uuid := gen_random_uuid();
  v_b_id uuid := gen_random_uuid();
  v_c_id uuid := gen_random_uuid();
  v_order_id uuid;
begin
  insert into auth.users (id, email)
  values (v_a_id, 'admin-s1-verify-a@example.com'),
         (v_b_id, 'admin-s1-verify-b@example.com'),
         (v_c_id, 'admin-s1-verify-admin@example.com');

  -- The one manual step, simulated: only SQL-editor/service-role
  -- writes like this can flip the flag.
  update public.profiles set is_admin = true where id = v_c_id;

  insert into public.shipping_rates (
    governorate_code, name_ar, name_en, fee,
    min_delivery_days, max_delivery_days
  ) values ('admin-s1-verify-gov', 'تجربة', 'Verify', 50, 1, 2)
  on conflict (governorate_code) do nothing;

  insert into public.addresses (
    user_id, recipient_name, phone, governorate_code, city,
    street, latitude, longitude, is_default
  ) values (
    v_a_id, 'Customer A', '01012345678', 'admin-s1-verify-gov',
    'Nasr City', 'Customer Street', 30.060000, 31.250000, true
  );

  insert into public.orders (
    user_id, status, payment_method, subtotal, discount_amount,
    shipping_fee, total, shipping_address
  ) values (
    v_a_id, 'pending', 'cash_on_delivery', 100, 0, 50, 150,
    jsonb_build_object('latitude', 30.06, 'longitude', 31.25)
  ) returning id into v_order_id;

  insert into public.order_items (
    order_id, product_id, product_name_ar, product_name_en,
    unit_price, quantity, line_total
  ) values (v_order_id, null, 'منتج', 'Product', 100, 1, 100);

  insert into public.payments (order_id, provider, method, status, amount)
  values (v_order_id, 'cash_on_delivery', 'cash_on_delivery',
          'pending', 150);

  perform set_config('matjary.admin_s1_a_id', v_a_id::text, true);
  perform set_config('matjary.admin_s1_b_id', v_b_id::text, true);
  perform set_config('matjary.admin_s1_c_id', v_c_id::text, true);
  perform set_config('matjary.admin_s1_order_id', v_order_id::text, true);
end;
$$;

-- ---------------------------------------------------------------------------
-- Customer B: escalation attempts must fail, A's data invisible,
-- normal profile editing still works.
-- ---------------------------------------------------------------------------

set local role authenticated;

select set_config(
         'request.jwt.claims',
         jsonb_build_object(
           'sub', current_setting('matjary.admin_s1_b_id'),
           'role', 'authenticated'
         )::text, true),
       set_config('request.jwt.claim.sub',
                  current_setting('matjary.admin_s1_b_id'), true),
       set_config('request.jwt.claim.role', 'authenticated', true);

do $$
declare
  v_a_id uuid := current_setting('matjary.admin_s1_a_id')::uuid;
  v_b_id uuid := current_setting('matjary.admin_s1_b_id')::uuid;
  v_order_id uuid := current_setting('matjary.admin_s1_order_id')::uuid;
  v_count int;
  v_flag boolean;
begin
  begin
    update public.profiles set is_admin = true where id = v_b_id;
    insert into verify_admin_s1_results values (
      'customer_cannot_self_promote_update', 'fail',
      'UPDATE is_admin=true unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s1_results values (
      'customer_cannot_self_promote_update', 'pass',
      'UPDATE is_admin=true rejected: permission denied');
  end;

  begin
    insert into public.profiles (id, full_name, is_admin)
    values (v_b_id, 'Customer B', true)
    on conflict (id) do update set is_admin = true;
    insert into verify_admin_s1_results values (
      'customer_cannot_self_promote_upsert', 'fail',
      'UPSERT is_admin=true unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s1_results values (
      'customer_cannot_self_promote_upsert', 'pass',
      'UPSERT is_admin=true rejected: permission denied');
  end;

  select public.is_admin() into v_flag;
  insert into verify_admin_s1_results values (
    'customer_is_admin_false',
    case when v_flag = false then 'pass' else 'fail' end,
    'is_admin() = ' || v_flag || ' for a regular customer');

  select count(*) into v_count from public.profiles where id = v_a_id;
  insert into verify_admin_s1_results values (
    'other_customer_profile_invisible',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' of A''s profile rows visible to B');

  select count(*) into v_count from public.orders where user_id = v_a_id;
  insert into verify_admin_s1_results values (
    'other_customer_orders_invisible',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' of A''s orders visible to B');

  select count(*) into v_count from public.addresses where user_id = v_a_id;
  insert into verify_admin_s1_results values (
    'other_customer_addresses_invisible',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' of A''s addresses visible to B');

  select count(*) into v_count from public.order_items
   where order_id = v_order_id;
  insert into verify_admin_s1_results values (
    'other_customer_order_items_invisible',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' of A''s order items visible to B');

  select count(*) into v_count from public.payments
   where order_id = v_order_id;
  insert into verify_admin_s1_results values (
    'other_customer_payments_invisible',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' of A''s payments visible to B');

  -- The exact writes the Matjary customer app performs must keep
  -- working under column-level grants.
  update public.profiles
     set full_name = 'Customer B', phone = '01098765432'
   where id = v_b_id;
  insert into public.profiles (id, full_name, phone)
  values (v_b_id, 'Customer B', '01098765432')
  on conflict (id) do update
     set full_name = excluded.full_name, phone = excluded.phone;
  insert into verify_admin_s1_results values (
    'normal_profile_edit_still_works', 'pass',
    'name/phone UPDATE and app-style UPSERT both succeeded');
end;
$$;

-- ---------------------------------------------------------------------------
-- Admin C: reads across customers, still cannot write is_admin.
-- ---------------------------------------------------------------------------

select set_config(
         'request.jwt.claims',
         jsonb_build_object(
           'sub', current_setting('matjary.admin_s1_c_id'),
           'role', 'authenticated'
         )::text, true),
       set_config('request.jwt.claim.sub',
                  current_setting('matjary.admin_s1_c_id'), true);

do $$
declare
  v_a_id uuid := current_setting('matjary.admin_s1_a_id')::uuid;
  v_b_id uuid := current_setting('matjary.admin_s1_b_id')::uuid;
  v_c_id uuid := current_setting('matjary.admin_s1_c_id')::uuid;
  v_order_id uuid := current_setting('matjary.admin_s1_order_id')::uuid;
  v_count int;
  v_flag boolean;
begin
  select public.is_admin() into v_flag;
  insert into verify_admin_s1_results values (
    'admin_is_admin_true',
    case when v_flag = true then 'pass' else 'fail' end,
    'is_admin() = ' || v_flag || ' for the admin account');

  select count(*) into v_count from public.profiles
   where id in (v_a_id, v_b_id, v_c_id);
  insert into verify_admin_s1_results values (
    'admin_reads_all_profiles',
    case when v_count = 3 then 'pass' else 'fail' end,
    v_count || '/3 fixture profiles visible to admin');

  select count(*) into v_count from public.orders where id = v_order_id;
  insert into verify_admin_s1_results values (
    'admin_reads_customer_orders',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' customer orders visible to admin');

  select count(*) into v_count from public.addresses where user_id = v_a_id;
  insert into verify_admin_s1_results values (
    'admin_reads_customer_addresses',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' customer addresses visible to admin');

  select count(*) into v_count from public.order_items
   where order_id = v_order_id;
  insert into verify_admin_s1_results values (
    'admin_reads_order_items',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' order items visible to admin');

  select count(*) into v_count from public.payments
   where order_id = v_order_id;
  insert into verify_admin_s1_results values (
    'admin_reads_payments',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' payments visible to admin');

  begin
    update public.profiles set is_admin = false where id = v_c_id;
    insert into verify_admin_s1_results values (
      'admin_cannot_write_is_admin_from_client', 'fail',
      'admin UPDATE is_admin unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s1_results values (
      'admin_cannot_write_is_admin_from_client', 'pass',
      'even the admin cannot write is_admin from a client');
  end;
end;
$$;

-- ---------------------------------------------------------------------------
-- Guest (anon): profiles stay closed.
-- ---------------------------------------------------------------------------

set local role anon;

select set_config('request.jwt.claims', '{"role":"anon"}', true),
       set_config('request.jwt.claim.sub', '', true),
       set_config('request.jwt.claim.role', 'anon', true);

do $$
declare
  v_count int;
begin
  begin
    select count(*) into v_count from public.profiles;
    insert into verify_admin_s1_results values (
      'guest_cannot_read_profiles',
      case when v_count = 0 then 'pass' else 'fail' end,
      v_count || ' profiles visible to guest');
  exception when insufficient_privilege then
    insert into verify_admin_s1_results values (
      'guest_cannot_read_profiles', 'pass',
      'guest SELECT on profiles rejected: permission denied');
  end;
end;
$$;

reset role;

select check_name, result, details
  from verify_admin_s1_results
 order by check_name;

rollback;
