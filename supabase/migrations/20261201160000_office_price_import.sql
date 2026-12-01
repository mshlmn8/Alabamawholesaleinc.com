-- Weekly prices from the office system (WSDISTSQL).
--
-- The warehouse's item number is the stable key. A file of
-- item_number, product_name, price and note updates the list price of an
-- item number already on the site and leaves every other column alone.
-- An item number the site does not have yet is added. The storefront shows
-- when prices were last loaded (site_settings.prices_updated_at).
--
-- admin_import_office_items(p_rows) takes 1 to 1000 objects:
--   item_number, price, and, for a new item, name, brand, cat, sub,
--   sell_unit, description, variant_axis, variants, active.
-- The sku of a new item is the item number. A number listed twice, a price
-- outside 0 to 99,999.99, or a new item missing its name, brand, department
-- or line refuses the whole batch. Approved admins only.
--
-- Release order: after 20261014121000 (site_settings) and 20261010120000
-- (products_id_seq and the SKU index). The storefront shows no date until
-- this file has run.

alter table public.products add column if not exists item_number text;

create unique index if not exists products_item_number_key
  on public.products (item_number) where item_number is not null;

alter table public.site_settings add column if not exists prices_updated_at timestamptz;

select setval('public.products_id_seq', greatest((select max(id) from public.products), 1));

create or replace function public.admin_import_office_items(p_rows jsonb)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_row jsonb;
  v_number text;
  v_price numeric;
  v_twice text;
  v_updated integer := 0;
  v_created integer := 0;
  v_id integer;
  v_name text;
  v_brand text;
  v_cat text;
  v_sub text;
  v_variants jsonb;
  v_when timestamptz := now();
begin
  if not public.is_admin() then
    raise exception 'Only admins can import office prices' using errcode = '42501', hint = 'admin_only';
  end if;
  if p_rows is null or jsonb_typeof(p_rows) <> 'array' or jsonb_array_length(p_rows) < 1 or jsonb_array_length(p_rows) > 1000 then
    raise exception 'Send from 1 to 1000 rows' using errcode = '22023', hint = 'invalid_input';
  end if;

  select btrim(r.value ->> 'item_number') into v_twice
  from jsonb_array_elements(p_rows) as r(value)
  group by 1 having count(*) > 1
  order by 1 limit 1;
  if v_twice is not null then
    raise exception 'Item number % is listed more than once; nothing was imported', v_twice
      using errcode = '22023', hint = 'duplicate_item', detail = v_twice;
  end if;

  for v_row in select value from jsonb_array_elements(p_rows) loop
    v_number := btrim(v_row ->> 'item_number');
    if v_number !~ '^\d{2,5}$' then
      raise exception 'Item number % is not a warehouse item number', coalesce(v_number, '')
        using errcode = '22023', hint = 'invalid_input', detail = v_number;
    end if;
    begin
      v_price := (v_row ->> 'price')::numeric;
    exception when others then
      raise exception 'Item % has no price', v_number using errcode = '22023', hint = 'invalid_input', detail = v_number;
    end;
    if v_price is null or v_price < 0 or v_price > 99999.99 then
      raise exception 'Item % has a price outside 0 to 99999.99', v_number
        using errcode = '22023', hint = 'invalid_input', detail = v_number;
    end if;

    select id into v_id from public.products where item_number = v_number;
    if v_id is not null then
      update public.products set price = v_price, updated_at = v_when where id = v_id;
      v_updated := v_updated + 1;
      continue;
    end if;

    v_name := btrim(v_row ->> 'name');
    v_brand := btrim(v_row ->> 'brand');
    v_cat := btrim(v_row ->> 'cat');
    v_sub := btrim(v_row ->> 'sub');
    if v_name is null or v_name = '' or v_brand is null or v_brand = '' or v_cat is null or v_cat = '' or v_sub is null or v_sub = '' then
      raise exception 'Item % needs a name, brand, department and line to be added', v_number
        using errcode = '22023', hint = 'invalid_input', detail = v_number;
    end if;
    if exists (select 1 from public.products where upper(btrim(sku)) = v_number) then
      raise exception 'Item number % is already used as a SKU', v_number
        using errcode = '22023', hint = 'duplicate_sku', detail = v_number;
    end if;
    v_variants := case
      when v_row ? 'variants' and jsonb_typeof(v_row -> 'variants') = 'array' then v_row -> 'variants'
      else '[]'::jsonb
    end;
    insert into public.products (
      id, sku, item_number, name, brand, cat, sub, sell_unit, description, price, active, variant_axis, variants
    ) values (
      nextval('public.products_id_seq'), v_number, v_number, v_name, v_brand, v_cat, v_sub,
      btrim(coalesce(v_row ->> 'sell_unit', '')),
      btrim(coalesce(v_row ->> 'description', '')),
      v_price,
      coalesce((v_row ->> 'active')::boolean, false),
      nullif(btrim(v_row ->> 'variant_axis'), ''),
      v_variants
    );
    v_created := v_created + 1;
  end loop;

  update public.site_settings set prices_updated_at = v_when where id = true;
  return jsonb_build_object('updated', v_updated, 'created', v_created, 'prices_updated_at', v_when);
end;
$$;

revoke all on function public.admin_import_office_items(jsonb) from public, anon;
grant execute on function public.admin_import_office_items(jsonb) to authenticated, service_role;
