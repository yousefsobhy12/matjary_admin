-- Matjary Admin S4 verification -- run AFTER migration
-- 20261217220001_admin_products.sql.
-- One transaction ending in ROLLBACK: nothing persists, no real
-- product/image/user data is touched. Expect every row 'pass'.
--
-- The audit: a regular customer tries to insert/update/delete
-- catalog rows, read an inactive product, call the delete RPC and
-- write storage objects; the admin does all of it legitimately,
-- is refused deleting a product that has orders, cannot delete a
-- product directly (RPC only), cannot write rating, and cannot
-- touch storage objects outside products/; anon cannot execute
-- the RPC or see inactive products. Auth is simulated like
-- verify_admin_s3.sql (throwaway auth.users rows +
-- request.jwt.claims), i.e. Postgres role/claims simulation, not
-- HTTP. Storage checks exercise the storage.objects RLS policies
-- directly; the HTTP storage API itself is covered by the visual
-- test.

begin;

create temp table verify_admin_s4_results (
  check_name text not null,
  result text not null,
  details text not null default ''
) on commit drop;

grant select, insert on table verify_admin_s4_results
  to anon, authenticated;

-- Supabase blocks direct storage.objects deletes outside the
-- Storage API (storage.protect_delete). This session flag lifts
-- only that guard inside this rolled-back transaction so the RLS
-- policies themselves can be exercised; it grants no access.
select set_config('storage.allow_delete_query', 'true', true);

-- ---------------------------------------------------------------------------
-- Structure (as postgres)
-- ---------------------------------------------------------------------------

insert into verify_admin_s4_results values
  ('delete_rpc_execute_authenticated_only',
   case when has_function_privilege(
              'authenticated',
              'public.admin_delete_product(uuid)', 'execute')
         and not has_function_privilege(
              'anon', 'public.admin_delete_product(uuid)', 'execute')
        then 'pass' else 'fail' end,
   'admin_delete_product execute: authenticated yes, anon no'),
  ('no_direct_product_delete_grant',
   case when not has_table_privilege(
              'authenticated', 'public.products', 'delete')
        then 'pass' else 'fail' end,
   'authenticated has no DELETE grant on products (RPC only)'),
  ('no_rating_write_grant',
   case when not has_column_privilege(
              'authenticated', 'public.products', 'rating', 'update')
         and not has_column_privilege(
              'authenticated', 'public.products', 'rating_count',
              'insert')
        then 'pass' else 'fail' end,
   'rating/rating_count are not client-writable');

insert into verify_admin_s4_results (check_name, result, details)
select 'admin_catalog_policies_present',
       case when count(*) = 12 then 'pass' else 'fail' end,
       count(*) || '/12 admin catalog policies present'
  from pg_policies
 where schemaname = 'public'
   and policyname like '%\_admin\_%'
   and tablename in (
     'products', 'product_variants', 'product_images', 'categories');

insert into verify_admin_s4_results (check_name, result, details)
select 'admin_storage_policies_present',
       case when count(*) = 4 then 'pass' else 'fail' end,
       count(*) || '/4 admin storage policies present'
  from pg_policies
 where schemaname = 'storage'
   and tablename = 'objects'
   and policyname like 'product_images_admin_%';

-- ---------------------------------------------------------------------------
-- Fixture (as postgres): customer A, admin C; a category; an active
-- product with variant+image and an order referencing it; an
-- inactive product; storage object rows under products/ and brand/.
-- ---------------------------------------------------------------------------

do $$
declare
  v_a_id uuid := gen_random_uuid();
  v_c_id uuid := gen_random_uuid();
  v_category_id uuid;
  v_ordered_id uuid;
  v_inactive_id uuid;
  v_variant_id uuid;
  v_image_id uuid;
  v_order_id uuid;
begin
  insert into auth.users (id, email)
  values (v_a_id, 'admin-s4-verify-a@example.com'),
         (v_c_id, 'admin-s4-verify-admin@example.com');

  update public.profiles set is_admin = true where id = v_c_id;

  insert into public.categories (slug, name_ar, name_en, is_active)
  values ('admin-s4-verify-cat', 'تجربة', 'Verify', false)
  returning id into v_category_id;

  insert into public.products (
    category_id, slug, name_ar, name_en,
    description_ar, description_en, price, stock
  ) values (
    v_category_id, 'admin-s4-verify-ordered', 'منتج', 'Ordered',
    'وصف', 'Description', 100, 10
  ) returning id into v_ordered_id;

  insert into public.products (
    category_id, slug, name_ar, name_en,
    description_ar, description_en, price, stock, is_active
  ) values (
    v_category_id, 'admin-s4-verify-inactive', 'موقوف', 'Inactive',
    'وصف', 'Description', 50, 3, false
  ) returning id into v_inactive_id;

  insert into public.product_variants (product_id, sku, size, stock)
  values (v_ordered_id, 'ADMIN-S4-VERIFY-1', 'M', 5)
  returning id into v_variant_id;

  insert into public.product_images (product_id, storage_path, sort_order)
  values (v_ordered_id, 'products/admin-s4-verify-ordered/1.webp', 0)
  returning id into v_image_id;

  insert into public.orders (
    user_id, status, payment_method, subtotal, discount_amount,
    shipping_fee, total, shipping_address
  ) values (
    v_a_id, 'delivered', 'cash_on_delivery', 100, 0, 50, 150,
    jsonb_build_object('recipient_name', 'Customer A')
  ) returning id into v_order_id;
  insert into public.order_items (
    order_id, product_id, variant_id, product_name_ar,
    product_name_en, unit_price, quantity, line_total
  ) values (v_order_id, v_ordered_id, v_variant_id, 'منتج',
            'Ordered', 100, 1, 100);

  insert into storage.objects (bucket_id, name)
  values ('product-images', 'products/admin-s4-verify-ordered/1.webp'),
         ('product-images', 'brand/admin-s4-verify-logo.png');

  perform set_config('matjary.admin_s4_a_id', v_a_id::text, true);
  perform set_config('matjary.admin_s4_c_id', v_c_id::text, true);
  perform set_config('matjary.admin_s4_category_id',
                     v_category_id::text, true);
  perform set_config('matjary.admin_s4_ordered_id',
                     v_ordered_id::text, true);
  perform set_config('matjary.admin_s4_inactive_id',
                     v_inactive_id::text, true);
  perform set_config('matjary.admin_s4_variant_id',
                     v_variant_id::text, true);
  perform set_config('matjary.admin_s4_image_id',
                     v_image_id::text, true);
end;
$$;

-- ---------------------------------------------------------------------------
-- Customer A: catalog writes and inactive reads all refused.
-- ---------------------------------------------------------------------------

set local role authenticated;

select set_config(
         'request.jwt.claims',
         jsonb_build_object(
           'sub', current_setting('matjary.admin_s4_a_id'),
           'role', 'authenticated'
         )::text, true),
       set_config('request.jwt.claim.sub',
                  current_setting('matjary.admin_s4_a_id'), true),
       set_config('request.jwt.claim.role', 'authenticated', true);

do $$
declare
  v_category_id uuid :=
    current_setting('matjary.admin_s4_category_id')::uuid;
  v_ordered_id uuid :=
    current_setting('matjary.admin_s4_ordered_id')::uuid;
  v_inactive_id uuid :=
    current_setting('matjary.admin_s4_inactive_id')::uuid;
  v_variant_id uuid :=
    current_setting('matjary.admin_s4_variant_id')::uuid;
  v_image_id uuid :=
    current_setting('matjary.admin_s4_image_id')::uuid;
  v_count int;
  v_rows int;
begin
  begin
    insert into public.products (
      category_id, slug, name_ar, name_en,
      description_ar, description_en, price
    ) values (
      v_category_id, 'admin-s4-customer-insert', 'x', 'x', 'x', 'x', 1);
    insert into verify_admin_s4_results values (
      'customer_cannot_insert_product', 'fail',
      'customer product INSERT unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s4_results values (
      'customer_cannot_insert_product', 'pass',
      'customer product INSERT rejected: ' || sqlerrm);
  end;

  update public.products set price = 1 where id = v_ordered_id;
  get diagnostics v_rows = row_count;
  insert into verify_admin_s4_results values (
    'customer_cannot_update_product',
    case when v_rows = 0 then 'pass' else 'fail' end,
    v_rows || ' product rows updated by customer');

  begin
    insert into public.product_variants (product_id, sku, size)
    values (v_ordered_id, 'ADMIN-S4-CUSTOMER-1', 'L');
    insert into verify_admin_s4_results values (
      'customer_cannot_insert_variant', 'fail',
      'customer variant INSERT unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s4_results values (
      'customer_cannot_insert_variant', 'pass',
      'customer variant INSERT rejected: ' || sqlerrm);
  end;

  update public.product_variants set stock = 0 where id = v_variant_id;
  get diagnostics v_rows = row_count;
  insert into verify_admin_s4_results values (
    'customer_cannot_update_variant',
    case when v_rows = 0 then 'pass' else 'fail' end,
    v_rows || ' variant rows updated by customer');

  delete from public.product_variants where id = v_variant_id;
  get diagnostics v_rows = row_count;
  insert into verify_admin_s4_results values (
    'customer_cannot_delete_variant',
    case when v_rows = 0 then 'pass' else 'fail' end,
    v_rows || ' variant rows deleted by customer');

  begin
    insert into public.product_images (
      product_id, storage_path, sort_order)
    values (v_ordered_id, 'products/admin-s4-customer/1.webp', 9);
    insert into verify_admin_s4_results values (
      'customer_cannot_insert_image_row', 'fail',
      'customer image row INSERT unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s4_results values (
      'customer_cannot_insert_image_row', 'pass',
      'customer image row INSERT rejected: ' || sqlerrm);
  end;

  delete from public.product_images where id = v_image_id;
  get diagnostics v_rows = row_count;
  insert into verify_admin_s4_results values (
    'customer_cannot_delete_image_row',
    case when v_rows = 0 then 'pass' else 'fail' end,
    v_rows || ' image rows deleted by customer');

  select count(*) into v_count
    from public.products where id = v_inactive_id;
  insert into verify_admin_s4_results values (
    'customer_cannot_see_inactive_product',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' inactive products visible to customer');

  select count(*) into v_count
    from public.categories where id = v_category_id;
  insert into verify_admin_s4_results values (
    'customer_cannot_see_inactive_category',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' inactive categories visible to customer');

  begin
    perform public.admin_delete_product(v_ordered_id);
    insert into verify_admin_s4_results values (
      'customer_cannot_call_delete_rpc', 'fail',
      'customer delete RPC unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s4_results values (
      'customer_cannot_call_delete_rpc',
      case when sqlerrm like '%matjary:not_admin%'
           then 'pass' else 'fail' end,
      'customer delete RPC rejected: ' || sqlerrm);
  end;

  begin
    insert into storage.objects (bucket_id, name)
    values ('product-images', 'products/admin-s4-customer/1.webp');
    insert into verify_admin_s4_results values (
      'customer_cannot_upload_storage_object', 'fail',
      'customer storage INSERT unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s4_results values (
      'customer_cannot_upload_storage_object', 'pass',
      'customer storage INSERT rejected: ' || sqlerrm);
  end;

  delete from storage.objects
   where bucket_id = 'product-images'
     and name = 'products/admin-s4-verify-ordered/1.webp';
  get diagnostics v_rows = row_count;
  insert into verify_admin_s4_results values (
    'customer_cannot_delete_storage_object',
    case when v_rows = 0 then 'pass' else 'fail' end,
    v_rows || ' storage objects deleted by customer');
end;
$$;

-- ---------------------------------------------------------------------------
-- Admin C: full catalog write path, delete guards, storage scope.
-- ---------------------------------------------------------------------------

select set_config(
         'request.jwt.claims',
         jsonb_build_object(
           'sub', current_setting('matjary.admin_s4_c_id'),
           'role', 'authenticated'
         )::text, true),
       set_config('request.jwt.claim.sub',
                  current_setting('matjary.admin_s4_c_id'), true);

do $$
declare
  v_category_id uuid :=
    current_setting('matjary.admin_s4_category_id')::uuid;
  v_ordered_id uuid :=
    current_setting('matjary.admin_s4_ordered_id')::uuid;
  v_inactive_id uuid :=
    current_setting('matjary.admin_s4_inactive_id')::uuid;
  v_new_id uuid;
  v_variant_id uuid;
  v_image_id uuid;
  v_paths text[];
  v_count int;
  v_rows int;
  v_price numeric;
begin
  select count(*) into v_count
    from public.products where id = v_inactive_id;
  insert into verify_admin_s4_results values (
    'admin_sees_inactive_product',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' inactive products visible to admin');

  select count(*) into v_count
    from public.categories where id = v_category_id;
  insert into verify_admin_s4_results values (
    'admin_sees_inactive_category',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' inactive categories visible to admin');

  insert into public.products (
    category_id, slug, name_ar, name_en,
    description_ar, description_en, price, compare_at_price, stock
  ) values (
    v_category_id, 'admin-s4-verify-new', 'جديد', 'New',
    'وصف', 'Description', 80, 100, 7
  ) returning id into v_new_id;
  insert into verify_admin_s4_results values (
    'admin_inserts_product_returning_id',
    case when v_new_id is not null then 'pass' else 'fail' end,
    'admin inserted product ' || coalesce(v_new_id::text, 'none'));

  update public.products set price = 90, stock = 6
   where id = v_new_id
   returning price into v_price;
  insert into verify_admin_s4_results values (
    'admin_updates_product',
    case when v_price = 90 then 'pass' else 'fail' end,
    'admin updated price to ' || coalesce(v_price::text, 'none'));

  begin
    update public.products set rating = 5 where id = v_new_id;
    insert into verify_admin_s4_results values (
      'admin_cannot_write_rating', 'fail',
      'admin rating UPDATE unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s4_results values (
      'admin_cannot_write_rating', 'pass',
      'admin rating UPDATE rejected: permission denied');
  end;

  insert into public.product_variants (
    product_id, sku, size, price_delta, stock)
  values (v_new_id, 'ADMIN-S4-VERIFY-NEW-M', 'M', 10, 4)
  returning id into v_variant_id;
  update public.product_variants set stock = 3 where id = v_variant_id;
  get diagnostics v_rows = row_count;
  insert into verify_admin_s4_results values (
    'admin_writes_variant',
    case when v_variant_id is not null and v_rows = 1
         then 'pass' else 'fail' end,
    'admin inserted and updated a variant');

  insert into public.product_images (product_id, storage_path, sort_order)
  values (v_new_id, 'products/admin-s4-verify-new/1.webp', 0)
  returning id into v_image_id;
  update public.product_images set sort_order = 1 where id = v_image_id;
  get diagnostics v_rows = row_count;
  insert into verify_admin_s4_results values (
    'admin_writes_image_row',
    case when v_image_id is not null and v_rows = 1
         then 'pass' else 'fail' end,
    'admin inserted and reordered an image row');

  begin
    delete from public.products where id = v_new_id;
    insert into verify_admin_s4_results values (
      'admin_cannot_delete_product_directly', 'fail',
      'direct product DELETE unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s4_results values (
      'admin_cannot_delete_product_directly', 'pass',
      'direct product DELETE rejected: permission denied');
  end;

  begin
    perform public.admin_delete_product(v_ordered_id);
    insert into verify_admin_s4_results values (
      'admin_cannot_delete_product_with_orders', 'fail',
      'deleting an ordered product unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s4_results values (
      'admin_cannot_delete_product_with_orders',
      case when sqlerrm like '%matjary:product_has_orders%'
           then 'pass' else 'fail' end,
      'ordered product delete rejected: ' || sqlerrm);
  end;

  select count(*) into v_count
    from public.products where id = v_ordered_id;
  insert into verify_admin_s4_results values (
    'ordered_product_survives_refused_delete',
    case when v_count = 1 then 'pass' else 'fail' end,
    v_count || ' ordered products remain after refused delete');

  begin
    perform public.admin_delete_product(gen_random_uuid());
    insert into verify_admin_s4_results values (
      'admin_delete_missing_product_refused', 'fail',
      'deleting a missing product unexpectedly succeeded');
  exception when others then
    insert into verify_admin_s4_results values (
      'admin_delete_missing_product_refused',
      case when sqlerrm like '%matjary:product_not_found%'
           then 'pass' else 'fail' end,
      'missing product delete rejected: ' || sqlerrm);
  end;

  select public.admin_delete_product(v_new_id) into v_paths;
  select count(*) into v_count
    from public.products where id = v_new_id;
  insert into verify_admin_s4_results values (
    'admin_deletes_unreferenced_product',
    case when v_count = 0
          and v_paths = array['products/admin-s4-verify-new/1.webp']
         then 'pass' else 'fail' end,
    'product deleted, returned paths: '
      || coalesce(array_to_string(v_paths, ','), 'none'));

  select count(*) into v_count
    from public.product_variants where product_id = v_new_id;
  insert into verify_admin_s4_results values (
    'product_delete_cascades_variants',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' variants remain after product delete');

  -- Storage scope: products/ yes, brand/ no.
  insert into storage.objects (bucket_id, name)
  values ('product-images', 'products/admin-s4-admin-upload/1.webp');
  insert into verify_admin_s4_results values (
    'admin_uploads_storage_object', 'pass',
    'admin inserted a storage object under products/');

  begin
    insert into storage.objects (bucket_id, name)
    values ('product-images', 'brand/admin-s4-admin-logo.png');
    insert into verify_admin_s4_results values (
      'admin_cannot_upload_outside_products_prefix', 'fail',
      'admin brand/ storage INSERT unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s4_results values (
      'admin_cannot_upload_outside_products_prefix', 'pass',
      'admin brand/ storage INSERT rejected: ' || sqlerrm);
  end;

  delete from storage.objects
   where bucket_id = 'product-images'
     and name = 'products/admin-s4-admin-upload/1.webp';
  get diagnostics v_rows = row_count;
  insert into verify_admin_s4_results values (
    'admin_deletes_storage_object',
    case when v_rows = 1 then 'pass' else 'fail' end,
    v_rows || ' storage objects deleted by admin');

  delete from storage.objects
   where bucket_id = 'product-images'
     and name = 'brand/admin-s4-verify-logo.png';
  get diagnostics v_rows = row_count;
  insert into verify_admin_s4_results values (
    'admin_cannot_delete_outside_products_prefix',
    case when v_rows = 0 then 'pass' else 'fail' end,
    v_rows || ' brand/ storage objects deleted by admin');
end;
$$;

-- ---------------------------------------------------------------------------
-- Guest (anon): no RPC, no inactive products.
-- ---------------------------------------------------------------------------

set local role anon;

select set_config('request.jwt.claims', '{"role":"anon"}', true),
       set_config('request.jwt.claim.sub', '', true),
       set_config('request.jwt.claim.role', 'anon', true);

do $$
declare
  v_ordered_id uuid :=
    current_setting('matjary.admin_s4_ordered_id')::uuid;
  v_inactive_id uuid :=
    current_setting('matjary.admin_s4_inactive_id')::uuid;
  v_count int;
begin
  begin
    perform public.admin_delete_product(v_ordered_id);
    insert into verify_admin_s4_results values (
      'anon_cannot_call_delete_rpc', 'fail',
      'anon delete RPC unexpectedly succeeded');
  exception when insufficient_privilege then
    insert into verify_admin_s4_results values (
      'anon_cannot_call_delete_rpc', 'pass',
      'anon delete RPC rejected: permission denied');
  end;

  select count(*) into v_count
    from public.products where id = v_inactive_id;
  insert into verify_admin_s4_results values (
    'anon_cannot_see_inactive_product',
    case when v_count = 0 then 'pass' else 'fail' end,
    v_count || ' inactive products visible to anon');
end;
$$;

reset role;

select check_name, result, details
  from verify_admin_s4_results
 order by check_name;

rollback;
