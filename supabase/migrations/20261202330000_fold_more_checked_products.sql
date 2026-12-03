-- More lines the owner checked. A flavor keeps its own price when that
-- price is not the parent's.
--
--   #796  Loose Leaf 2-pack, including Natural Gold. The 8 x 5-pack and
--         the Diamond splits stay their own products.
--   #907  Metro Leaf 3-pack. The 20-count singles stay #792.
--   #2449 High Hemp wraps
--   #2038 Good Times flat wraps
--   #1183 Djarum
--   #1551 Brain Candy pre-rolls. The disposable stays #1310.
--
-- Running this again changes nothing. The bundled seed has none of these
-- office rows.
--
-- Reverse, while these are still the values this migration wrote: restore
-- the names and variant lists from the catalog export taken before it, and
-- set the folded rows active again.

create or replace function public.group_more_checked_products()
returns void
language plpgsql
as $fn$
declare
  r record;
  v record;
  parent_price numeric;
  child_price numeric;
  child_variants jsonb;
  label text;
begin
  update public.products set name = 'Loose Leaf 2-pack', updated_at = now()
   where id = 796 and name = 'Loose Leaf Wrap 2-pack 20 count $2.99';
  update public.products set name = 'Metro Leaf 3-pack', updated_at = now()
   where id = 907 and name = 'Metro Leaf 15 count 3/$1.79';
  update public.products set name = 'Metro Leaf singles', updated_at = now()
   where id = 792 and name = 'Metro Leaf 20 count 2/$0.99';
  update public.products set name = 'High Hemp Wraps', updated_at = now()
   where id = 2449 and name = 'High Hemp Wraps 25 count';
  update public.products set name = 'Good Times Flat Wrap', updated_at = now()
   where id = 2038 and name = 'GT Flat Wrap 25 count';
  update public.products set name = 'Djarum', updated_at = now()
   where id = 1183 and name = 'Djarum 10/10 count';
  update public.products set name = 'Brain Candy Pre-Rolls', updated_at = now()
   where id = 1551 and name = 'Brain Candy Pink Lotus Pre-Rolls 2-pack 20 count';

  -- parent, child, source label, new label.
  -- source '*' copies every flavor the child already has.
  -- source null means the child row itself is one flavor.
  drop table if exists pg_temp.more_checked_fold;
  create temp table more_checked_fold (
    parent_id int not null,
    child_id int not null,
    source_label text,
    new_label text
  ) on commit drop;
  insert into more_checked_fold (parent_id, child_id, source_label, new_label) values
    (796, 2581, null, 'Natural Gold'),
    (796, 745, null, 'Cookies Cinnamon Milk'),
    (796, 1112, null, 'Cookies Blueberry Banana'),
    (796, 892, '*', null),
    (907, 1333, null, 'Cherry Bomb'),
    (2449, 2491, null, 'Pineapple'),
    (2449, 2598, null, 'Organic'),
    (2449, 2490, null, 'Bananagoo'),
    (2449, 827, null, 'Original'),
    (2038, 991, '*', null),
    (2038, 2524, null, 'Chocolate'),
    (1183, 1416, null, 'Special'),
    (1183, 1627, null, 'Ultra Menthol'),
    (1551, 1800, null, 'Blueberry Haze');

  for r in select * from more_checked_fold loop
    if not exists (select 1 from public.products where id = r.parent_id) then
      continue;
    end if;
    select price, variants into child_price, child_variants
      from public.products where id = r.child_id;
    if not found then
      continue;
    end if;
    select price into parent_price from public.products where id = r.parent_id;

    if r.source_label = '*' then
      for v in select e.value as label from jsonb_array_elements_text(coalesce(child_variants, '[]'::jsonb)) e(value) loop
        label := v.label;
        if label is null or btrim(label) = '' then
          continue;
        end if;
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
      continue;
    end if;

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
       (id = 2581 and name ilike '%loose leaf%')
       or (id = 745 and name ilike '%loose leaf%')
       or (id = 1112 and name ilike '%loose leaf%')
       or (id = 892 and name ilike '%loose leaf%')
       or (id = 1333 and name ilike '%metro leaf%')
       or (id = 2491 and name ilike '%high hemp%')
       or (id = 2598 and name ilike '%high hemp%')
       or (id = 2490 and name ilike '%high hemp%')
       or (id = 827 and name ilike '%high hemp%')
       or (id = 991 and name ilike '%flat wrap%')
       or (id = 2524 and name ilike '%flat wrap%')
       or (id = 1416 and name ilike '%djarum%')
       or (id = 1627 and name ilike '%djarum%')
       or (id = 1800 and name ilike '%brain candy%')
     );
end
$fn$;

revoke all on function public.group_more_checked_products() from public, anon, authenticated;

select public.group_more_checked_products();
