-- Matjary Admin S4: admin catalog management on the shared backend.
--
-- Until now the catalog was read-only for every client role: public
-- SELECT policies expose only active products/variants/images and
-- active categories, anon/authenticated hold SELECT grants only, and
-- the product-images bucket has no storage policies at all (public
-- read comes from the bucket flag). The dashboard needs to write the
-- catalog, so this migration opens exactly the admin write path:
--
-- Model:
--   * Additive admin SELECT policies (is_admin()) on products,
--     product_variants, product_images and categories, so the admin
--     also sees inactive rows. Public policies are untouched; the
--     customer app sees exactly what it saw before.
--   * Column-level INSERT/UPDATE grants for authenticated on
--     products/product_variants/product_images, gated by admin-only
--     RLS policies. Column grants (like profiles in S1) keep
--     rating/rating_count/created_at out of client reach even for
--     the admin; the generated search columns cannot be written at
--     all. updated_at already has set_updated_at triggers.
--   * No DELETE grant/policy on products. Hard delete goes through
--     one security-definer RPC, admin_delete_product, which refuses
--     ('matjary:product_has_orders') when any order_items row
--     references the product -- such a product can only be
--     deactivated, so order history, carts and wishlists are never
--     silently torn. For an unreferenced product it deletes the row
--     (variants/images/cart/wishlist cascade) and returns the image
--     storage paths so the client removes the files.
--   * Variants and image rows delete through admin-only policies
--     (order_items snapshots survive via ON DELETE SET NULL).
--   * Storage: admin-only insert/update/delete (plus a scoped admin
--     select, which the storage API needs to list/remove objects) on
--     the product-images bucket, restricted to the products/ prefix
--     so the store logo under brand/ can never be touched from the
--     dashboard. No public select policy is added; public read stays
--     the bucket flag, as S16 left it.

-- 1. Admin read policies (additive, like S1/S3).
drop policy if exists products_admin_read on public.products;
create policy products_admin_read
  on public.products
  for select
  to authenticated
  using (public.is_admin());

drop policy if exists product_variants_admin_read
  on public.product_variants;
create policy product_variants_admin_read
  on public.product_variants
  for select
  to authenticated
  using (public.is_admin());

drop policy if exists product_images_admin_read
  on public.product_images;
create policy product_images_admin_read
  on public.product_images
  for select
  to authenticated
  using (public.is_admin());

drop policy if exists categories_admin_read on public.categories;
create policy categories_admin_read
  on public.categories
  for select
  to authenticated
  using (public.is_admin());

-- 2. Column-level write grants. rating/rating_count/created_at stay
--    server-owned; id is default-generated and readable through the
--    existing SELECT grant (insert ... returning works).
grant insert (
    category_id, slug, name_ar, name_en, description_ar,
    description_en, price, compare_at_price, stock, is_featured,
    is_active
  ),
  update (
    category_id, slug, name_ar, name_en, description_ar,
    description_en, price, compare_at_price, stock, is_featured,
    is_active
  )
  on public.products to authenticated;

grant insert (
    product_id, sku, size, color_ar, color_en, price_delta, stock,
    is_active
  ),
  update (
    product_id, sku, size, color_ar, color_en, price_delta, stock,
    is_active
  ),
  delete
  on public.product_variants to authenticated;

grant insert (product_id, storage_path, sort_order),
  update (product_id, storage_path, sort_order),
  delete
  on public.product_images to authenticated;

-- The generated name_*_search columns call normalize_search_text,
-- whose EXECUTE was revoked from client roles in S16 when the
-- catalog was read-only. Writing a product name evaluates the
-- generated column as the caller, so authenticated needs EXECUTE
-- on this pure text-normalization helper (no data access).
grant execute on function public.normalize_search_text(text)
  to authenticated;

-- 3. Admin-only write policies. A regular customer holding the same
--    grants still cannot write a single row: every policy requires
--    is_admin().
drop policy if exists products_admin_insert on public.products;
create policy products_admin_insert
  on public.products
  for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists products_admin_update on public.products;
create policy products_admin_update
  on public.products
  for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists product_variants_admin_insert
  on public.product_variants;
create policy product_variants_admin_insert
  on public.product_variants
  for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists product_variants_admin_update
  on public.product_variants;
create policy product_variants_admin_update
  on public.product_variants
  for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists product_variants_admin_delete
  on public.product_variants;
create policy product_variants_admin_delete
  on public.product_variants
  for delete
  to authenticated
  using (public.is_admin());

drop policy if exists product_images_admin_insert
  on public.product_images;
create policy product_images_admin_insert
  on public.product_images
  for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists product_images_admin_update
  on public.product_images;
create policy product_images_admin_update
  on public.product_images
  for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists product_images_admin_delete
  on public.product_images;
create policy product_images_admin_delete
  on public.product_images
  for delete
  to authenticated
  using (public.is_admin());

-- 4. Product hard delete: RPC only, refused when orders reference
--    the product. Returns the image storage paths for file cleanup.
create or replace function public.admin_delete_product(
  p_product_id uuid
)
returns text[]
language plpgsql
security definer
set search_path = public
as $$
declare
  v_paths text[];
begin
  if not public.is_admin() then
    raise exception 'matjary:not_admin' using errcode = 'P0001';
  end if;

  -- Lock the product row so a concurrent place_order either lands
  -- first (and the check below sees it) or waits for the delete.
  perform 1
    from public.products
   where id = p_product_id
   for update;
  if not found then
    raise exception 'matjary:product_not_found' using errcode = 'P0001';
  end if;

  if exists (
    select 1
      from public.order_items
     where product_id = p_product_id
  ) then
    raise exception 'matjary:product_has_orders'
      using errcode = 'P0001';
  end if;

  select coalesce(array_agg(storage_path order by sort_order), '{}')
    into v_paths
    from public.product_images
   where product_id = p_product_id;

  -- Variants, image rows, cart and wishlist entries cascade.
  delete from public.products where id = p_product_id;

  return v_paths;
end;
$$;

revoke all on function public.admin_delete_product(uuid)
  from public, anon;
grant execute on function public.admin_delete_product(uuid)
  to authenticated;

-- 5. Storage: admin-only object access under products/ in the
--    product-images bucket. The scoped select lets the storage API
--    list/remove the admin's own product files; it is not a public
--    read policy (the bucket flag already serves public URLs).
drop policy if exists product_images_admin_select on storage.objects;
create policy product_images_admin_select
  on storage.objects
  for select
  to authenticated
  using (
    bucket_id = 'product-images'
    and name like 'products/%'
    and public.is_admin()
  );

drop policy if exists product_images_admin_insert on storage.objects;
create policy product_images_admin_insert
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'product-images'
    and name like 'products/%'
    and name not like '%..%'
    and public.is_admin()
  );

drop policy if exists product_images_admin_update on storage.objects;
create policy product_images_admin_update
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'product-images'
    and name like 'products/%'
    and public.is_admin()
  )
  with check (
    bucket_id = 'product-images'
    and name like 'products/%'
    and name not like '%..%'
    and public.is_admin()
  );

drop policy if exists product_images_admin_delete on storage.objects;
create policy product_images_admin_delete
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'product-images'
    and name like 'products/%'
    and public.is_admin()
  );
