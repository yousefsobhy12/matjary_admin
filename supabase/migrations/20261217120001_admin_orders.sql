-- Matjary Admin S3: admin order management on the shared backend.
--
-- The dashboard's first write path. The browser only ever holds the
-- publishable (anon) key, so the write is a single security-definer
-- RPC -- never a table UPDATE policy (a policy could restrict rows,
-- but not which transitions are legal, and could not restore stock
-- or sync delivery tracking atomically).
--
-- Model:
--   * `admin_update_order_status(order, new_status)` is the only way
--     an admin moves an order. It checks `is_admin()`, locks the
--     order row, and accepts only the legal transitions
--     pending -> confirmed -> preparing -> shipped -> delivered,
--     plus cancel from pending/confirmed/preparing. Delivered and
--     cancelled are terminal.
--   * Confirming an unpaid online order is refused
--     ('matjary:order_not_paid'): only the Paymob webhook confirms a
--     paid order. Cash on delivery confirms freely.
--   * Admin cancel mirrors `cancel_order` exactly: variant + product
--     stock restored, promo usage decremented, pending payments and
--     delivery tracking cancelled. (No refund is issued for a paid
--     order -- Paymob is untouched; refunds stay a manual store
--     action.)
--   * Every step syncs `delivery_tracking`, so the customer app's
--     realtime timeline/map moves with the dashboard: courier
--     defaults and the deterministic start pin match what the old
--     demo simulation used.
--   * `simulate_courier_step` is restricted in the same migration:
--     it no longer moves the order's status at all. The customer
--     app's demo button only nudges the courier pin towards the
--     address while the order is shipped (the admin shipped it);
--     before that it raises 'matjary:simulation_not_available'.
--     The jsonb response shape is unchanged for the released app.
--   * Admins get a read policy on `delivery_tracking` (S1 covered
--     the other order tables).

-- 1. Admin read on delivery tracking (additive, like S1).
drop policy if exists delivery_tracking_admin_read
  on public.delivery_tracking;
create policy delivery_tracking_admin_read
  on public.delivery_tracking
  for select
  to authenticated
  using (public.is_admin());

-- 2. The admin order-status RPC. Returns the new status.
create or replace function public.admin_update_order_status(
  p_order_id uuid,
  p_new_status public.order_status
)
returns public.order_status
language plpgsql
security definer
set search_path = public
as $$
declare
  v_order public.orders%rowtype;
  v_dest_lat numeric := 30.0444;
  v_dest_lng numeric := 31.2357;
begin
  if not public.is_admin() then
    raise exception 'matjary:not_admin' using errcode = 'P0001';
  end if;

  -- Locked like cancel_order: concurrent admin actions serialize,
  -- and the second one re-reads the new status before deciding.
  select *
    into v_order
    from public.orders
   where id = p_order_id
   for update;
  if not found then
    raise exception 'matjary:order_not_found' using errcode = 'P0001';
  end if;

  if not (
       (v_order.status = 'pending'
          and p_new_status in ('confirmed', 'cancelled'))
    or (v_order.status = 'confirmed'
          and p_new_status in ('preparing', 'cancelled'))
    or (v_order.status = 'preparing'
          and p_new_status in ('shipped', 'cancelled'))
    or (v_order.status = 'shipped'
          and p_new_status = 'delivered')
  ) then
    raise exception 'matjary:invalid_order_transition'
      using errcode = 'P0001';
  end if;

  -- An unpaid online order must not be confirmed by hand: only the
  -- payment webhook confirms it. COD is accepted by the store.
  if p_new_status = 'confirmed'
     and v_order.payment_method <> 'cash_on_delivery'
     and not exists (
       select 1
         from public.payments
        where order_id = p_order_id
          and status = 'paid'
     ) then
    raise exception 'matjary:order_not_paid' using errcode = 'P0001';
  end if;

  -- Delivery pin from the address snapshot, with the same Cairo
  -- fallback the demo simulation used for pin-less orders.
  v_dest_lat := coalesce(
    nullif(v_order.shipping_address ->> 'latitude', '')::numeric,
    v_dest_lat
  );
  v_dest_lng := coalesce(
    nullif(v_order.shipping_address ->> 'longitude', '')::numeric,
    v_dest_lng
  );

  if p_new_status = 'cancelled' then
    -- Mirror cancel_order: restore stock (variant + product), give
    -- the promo use back, cancel pending payments and tracking.
    update public.product_variants v
       set stock = v.stock + agg.quantity
      from (
             select oi.variant_id, sum(oi.quantity) as quantity
               from public.order_items oi
              where oi.order_id = p_order_id
                and oi.variant_id is not null
              group by oi.variant_id
           ) agg
     where agg.variant_id = v.id;

    update public.products p
       set stock = p.stock + agg.quantity
      from (
             select oi.product_id, sum(oi.quantity) as quantity
               from public.order_items oi
              where oi.order_id = p_order_id
                and oi.product_id is not null
              group by oi.product_id
           ) agg
     where agg.product_id = p.id;

    if v_order.promo_code_id is not null then
      update public.promo_codes
         set used_count = greatest(used_count - 1, 0)
       where id = v_order.promo_code_id;
    end if;

    update public.payments
       set status = 'cancelled'
     where order_id = p_order_id
       and status = 'pending';

    update public.delivery_tracking
       set status = 'cancelled',
           updated_at = now()
     where order_id = p_order_id;

    update public.orders
       set status = 'cancelled',
           cancelled_at = now(),
           updated_at = now()
     where id = p_order_id;

    return 'cancelled';
  end if;

  update public.orders
     set status = p_new_status,
         updated_at = now()
   where id = p_order_id;

  -- Keep the customer's tracking row in step with the order.
  if p_new_status = 'confirmed' then
    insert into public.delivery_tracking (order_id, status)
    values (p_order_id, 'pending')
    on conflict (order_id) do update
       set status = 'pending',
           updated_at = now();
  elsif p_new_status = 'preparing' then
    insert into public.delivery_tracking (
      order_id, status, courier_name, courier_phone,
      latitude, longitude, estimated_delivery_at
    ) values (
      p_order_id, 'preparing', 'أحمد سامي', '01000000000',
      v_dest_lat + 0.028, v_dest_lng - 0.024,
      now() + interval '45 minutes'
    )
    on conflict (order_id) do update
       set status = 'preparing',
           courier_name = coalesce(
             public.delivery_tracking.courier_name, 'أحمد سامي'),
           courier_phone = coalesce(
             public.delivery_tracking.courier_phone, '01000000000'),
           latitude = coalesce(
             public.delivery_tracking.latitude, v_dest_lat + 0.028),
           longitude = coalesce(
             public.delivery_tracking.longitude, v_dest_lng - 0.024),
           estimated_delivery_at = now() + interval '45 minutes',
           updated_at = now();
  elsif p_new_status = 'shipped' then
    insert into public.delivery_tracking (
      order_id, status, courier_name, courier_phone,
      latitude, longitude, estimated_delivery_at
    ) values (
      p_order_id, 'on_the_way', 'أحمد سامي', '01000000000',
      v_dest_lat + 0.028, v_dest_lng - 0.024,
      now() + interval '30 minutes'
    )
    on conflict (order_id) do update
       set status = 'on_the_way',
           courier_name = coalesce(
             public.delivery_tracking.courier_name, 'أحمد سامي'),
           courier_phone = coalesce(
             public.delivery_tracking.courier_phone, '01000000000'),
           latitude = coalesce(
             public.delivery_tracking.latitude, v_dest_lat + 0.028),
           longitude = coalesce(
             public.delivery_tracking.longitude, v_dest_lng - 0.024),
           estimated_delivery_at = now() + interval '30 minutes',
           updated_at = now();
  elsif p_new_status = 'delivered' then
    insert into public.delivery_tracking (
      order_id, status, latitude, longitude, estimated_delivery_at
    ) values (
      p_order_id, 'delivered', v_dest_lat, v_dest_lng, now()
    )
    on conflict (order_id) do update
       set status = 'delivered',
           latitude = v_dest_lat,
           longitude = v_dest_lng,
           estimated_delivery_at = now(),
           updated_at = now();
  end if;

  return p_new_status;
end;
$$;

revoke all on function
  public.admin_update_order_status(uuid, public.order_status)
  from public, anon;
grant execute on function
  public.admin_update_order_status(uuid, public.order_status)
  to authenticated;

-- 3. Restrict the demo courier simulation: pin movement only, and
-- only while the admin has the order out for delivery. It never
-- changes orders.status (or the delivery status) any more, so a
-- customer can no longer confirm/prepare/deliver their own order.
-- Same name, argument and jsonb response as before, so the released
-- customer app keeps working unchanged.
create or replace function public.simulate_courier_step(
  p_order_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid := auth.uid();
  v_order public.orders%rowtype;
  v_tracking public.delivery_tracking%rowtype;
  v_dest_lat numeric := 30.0444;
  v_dest_lng numeric := 31.2357;
  v_lat numeric;
  v_lng numeric;
  v_remaining numeric;
begin
  if v_user_id is null then
    raise exception 'matjary:not_authenticated' using errcode = 'P0001';
  end if;

  select *
    into v_order
    from public.orders
   where id = p_order_id
     and user_id = v_user_id
   for update;
  if not found then
    raise exception 'matjary:order_not_found' using errcode = 'P0001';
  end if;

  -- The store (admin dashboard) drives the order lifecycle now.
  -- The demo button only plays the courier's movement, and only
  -- once the order is actually out for delivery.
  if v_order.status <> 'shipped' then
    raise exception 'matjary:simulation_not_available'
      using errcode = 'P0001';
  end if;

  select *
    into v_tracking
    from public.delivery_tracking
   where order_id = p_order_id
   for update;
  if not found then
    insert into public.delivery_tracking (order_id, status)
    values (p_order_id, 'on_the_way')
    returning * into v_tracking;
  end if;

  v_dest_lat := coalesce(
    nullif(v_order.shipping_address ->> 'latitude', '')::numeric,
    v_dest_lat
  );
  v_dest_lng := coalesce(
    nullif(v_order.shipping_address ->> 'longitude', '')::numeric,
    v_dest_lng
  );

  -- Close 45% of the remaining distance per step; snap onto the
  -- destination pin once within roughly 200 metres. The order
  -- stays 'shipped' until the admin marks it delivered.
  v_lat := coalesce(v_tracking.latitude, v_dest_lat + 0.028);
  v_lng := coalesce(v_tracking.longitude, v_dest_lng - 0.024);
  v_remaining := sqrt(
    power(v_dest_lat - v_lat, 2) + power(v_dest_lng - v_lng, 2)
  );

  if v_remaining <= 0.0022 then
    update public.delivery_tracking
       set status = 'on_the_way',
           courier_name = coalesce(courier_name, 'أحمد سامي'),
           courier_phone = coalesce(courier_phone, '01000000000'),
           latitude = v_dest_lat,
           longitude = v_dest_lng,
           estimated_delivery_at = now(),
           updated_at = now()
     where order_id = p_order_id
    returning * into v_tracking;
  else
    update public.delivery_tracking
       set status = 'on_the_way',
           courier_name = coalesce(courier_name, 'أحمد سامي'),
           courier_phone = coalesce(courier_phone, '01000000000'),
           latitude = v_lat + (v_dest_lat - v_lat) * 0.45,
           longitude = v_lng + (v_dest_lng - v_lng) * 0.45,
           estimated_delivery_at = now()
             + make_interval(
                 mins => greatest(3, ceil(v_remaining * 500)::int)
               ),
           updated_at = now()
     where order_id = p_order_id
    returning * into v_tracking;
  end if;

  return jsonb_build_object(
    'order_status', v_order.status,
    'delivery_status', v_tracking.status,
    'latitude', v_tracking.latitude,
    'longitude', v_tracking.longitude,
    'estimated_delivery_at', v_tracking.estimated_delivery_at
  );
end;
$$;

revoke all on function public.simulate_courier_step(uuid)
  from public, anon;
grant execute on function public.simulate_courier_step(uuid)
  to authenticated;
