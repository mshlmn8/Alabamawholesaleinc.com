-- The last lines the owner checked.
--
--   Zoma stays as it is: the 2-pack and the other $64.99 row stay apart.
--   #2050 Eagle Torch PT101I. The other torch models stay their own products.
--   #1819 Tube Cut, including the kings row. Gambler 100s stay apart.
--   #632  EZ Roll. The 25-count flavors keep their price.
--   #2333 Stanback, the 2-pack and the 6-pack.
--   #1434 BC Powder. The 6-pack keeps its price.
--
-- Running this again changes nothing. The bundled seed has none of these
-- office rows.
--
-- Reverse, while these are still the values this migration wrote: restore
-- the names and variant lists from the catalog export taken before it, and
-- set the folded rows active again.

create or replace function public.group_last_checked_products()
returns void
language plpgsql
as $fn$
declare
  r record;
  parent_price numeric;
  child_price numeric;
  child_variants jsonb;
  label text;
begin
  update public.products set name = 'Eagle Torch PT101I', updated_at = now()
   where id = 2050 and name = 'LGT Eagle Torch GUN PT101I 15CT';
  update public.products set name = 'Stanback', updated_at = now()
   where id = 2333 and name = 'Stanback 2PK 24CT';
  update public.products set name = 'BC Powder', updated_at = now()
   where id = 1434 and name = 'BC Powder 2PK 36CT';

  -- The parent row is the 2-pack, so that pack size goes on the flavor list.
  update public.products p
     set variants = coalesce(p.variants, '[]'::jsonb) || to_jsonb('2-pack'::text),
         updated_at = now()
   where p.id in (2333, 1434)
     and exists (select 1 from public.products where id = p.id)
     and not exists (
       select 1
         from jsonb_array_elements_text(coalesce(p.variants, '[]'::jsonb)) e(value)
        where lower(e.value) = '2-pack'
     );

  drop table if exists pg_temp.last_checked_fold;
  create temp table last_checked_fold (
    parent_id int not null,
    child_id int not null,
    source_label text,
    new_label text
  ) on commit drop;
  insert into last_checked_fold (parent_id, child_id, source_label, new_label) values
    (632, 665, 'Jamican Rum', 'Jamican Rum, 25 count'),
    (632, 665, 'OGK', 'OGK, 25 count'),
    (632, 665, 'Purple Haze', 'Purple Haze, 25 count'),
    (2333, 1351, null, '6-pack'),
    (1434, 2119, null, '6-pack');

  for r in select * from last_checked_fold loop
    if not exists (select 1 from public.products where id = r.parent_id) then
      continue;
    end if;
    select price, variants into child_price, child_variants
      from public.products where id = r.child_id;
    if not found then
      continue;
    end if;
    select price into parent_price from public.products where id = r.parent_id;

    if r.source_label is not null and not coalesce(child_variants, '[]'::jsonb) @> to_jsonb(r.source_label) then
      continue;
    end if;
    label := r.new_label;
    if not exists (
      select 1 from public.products p, jsonb_array_elements_text(coalesce(p.variants, '[]'::jsonb)) existing
       where p.id = r.parent_id and lower(existing) = lower(label)
    ) then
      update public.products
         set variants = coalesce(variants, '[]'::jsonb) || to_jsonb(label),
             updated_at = now()
       where id = r.parent_id;
    end if;
    if child_price is not null and child_price is distinct from parent_price then
      update public.product_variant_prices
         set price = child_price
       where product_id = r.parent_id and lower(variant) = lower(label) and price is distinct from child_price;
      insert into public.product_variant_prices (product_id, variant, price)
      select r.parent_id, label, child_price
       where not exists (
         select 1 from public.product_variant_prices
          where product_id = r.parent_id and lower(variant) = lower(label)
       );
    end if;
  end loop;

  update public.products
     set active = false, updated_at = now()
   where active
     and (
       (id = 2359 and name ilike '%pt101i%')
       or (id = 1225 and name ilike '%tube cut%')
       or (id = 665 and name ilike '%ez roll%')
       or (id = 1351 and name ilike '%stanback%')
       or (id = 2119 and name ilike '%bc powder%')
     );
end
$fn$;

revoke all on function public.group_last_checked_products() from public, anon, authenticated;

select public.group_last_checked_products();
