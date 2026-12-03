-- Fold lines that are the same product written differently. A variety keeps
-- its own price when that price is not the parent's. Choosing it on the
-- product page shows that price.
--
--   #670 24/7                  100s and king size, including full flavor
--   #681 Swisher Sweets BLK    every Swisher Sweets Black and BLK
--   #742 Backwood 5-pack       the 5-pack and the 8 x 5-pack
--   #983 Backwood 24 single    the 24 count, with "single" after 24
--   #1430 Dutch 2/$1.29        the 2/$1.29 line and the 30 count
--   #628 Swisher Sweets 30 count   the 2/$1.39 and the 2/$1.19
--
-- Seneca filtered cigars, Backwood City Addition, True Wraps and the
-- foil-black Swisher are not these lines. A child is set inactive. Its old
-- address opens the parent through src/data/mergedLines.js.
--
-- The bundled seed has none of these office rows, so this does nothing
-- there. Running it again changes nothing.
--
-- Reverse, while these are still the values this migration wrote:
--
-- update public.products set name = '24/7 100s', variants = '["Gold","Menthol","Menthol Gold","Silver"]'::jsonb, updated_at = now() where id = 670;
-- update public.products set name = 'Swisher Sweets BLK cigarillos', variants = '["Berry","Wine"]'::jsonb, updated_at = now() where id = 681;
-- update public.products set variants = '["Chocolate","Mild","Russian"]'::jsonb, updated_at = now() where id = 742;
-- update public.products set name = 'Backwood 24 count', updated_at = now() where id = 983;
-- update public.products set name = 'Swisher Sweets 30 count 2/$1.39', variants = '["Black Sweet","Blueberry","Coco Pineapple","Cookies and Cream","Cream","Diamond","Grape","Green","Mango Lemonade","Orange Cream","Regular","Silver","Strawberry","Tropical Fusion","Vanilla","Watermelon","White Grape"]'::jsonb, updated_at = now() where id = 628;
-- delete from public.product_variant_prices where product_id in (681, 628);
-- update public.products set active = true, updated_at = now() where id in (719, 819, 850, 661, 621, 1138, 867, 987, 988, 2666, 1349);

create or replace function public.group_similar_products()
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
  -- Rename a flavor in place, once. "Menthol Gold" is its own flavor, not
  -- "Menthol" with a word after it, because the match is the whole label.
  drop table if exists pg_temp.similar_rename;
  create temp table similar_rename (
    product_id int not null,
    old_label text not null,
    new_label text not null
  ) on commit drop;
  insert into similar_rename (product_id, old_label, new_label) values
    (670, 'Gold', '100s Gold'),
    (670, 'Menthol', '100s Menthol'),
    (670, 'Menthol Gold', '100s Menthol Gold'),
    (670, 'Silver', '100s Silver'),
    (681, 'Wine', 'Wine, 15 count'),
    (628, 'Cream', 'Cream, 2/$1.39');

  update public.products p
     set variants = (
           select coalesce(jsonb_agg(
             case
               when m.new_label is not null
                and not coalesce(p.variants, '[]'::jsonb) @> to_jsonb(m.new_label)
               then m.new_label
               else e.value
             end
             order by e.ord
           ), '[]'::jsonb)
             from jsonb_array_elements_text(coalesce(p.variants, '[]'::jsonb)) with ordinality as e(value, ord)
             left join similar_rename m
               on m.product_id = p.id and m.old_label = e.value
         ),
         updated_at = now()
   where p.id in (select distinct product_id from similar_rename)
     and exists (
       select 1
         from similar_rename m
         cross join lateral jsonb_array_elements_text(coalesce(p.variants, '[]'::jsonb)) e(value)
        where m.product_id = p.id
          and m.old_label = e.value
          and not coalesce(p.variants, '[]'::jsonb) @> to_jsonb(m.new_label)
     );

  update public.products
     set name = '24/7',
         description = '24/7 cigarettes in 100s and king size.',
         updated_at = now()
   where id = 670 and name = '24/7 100s';

  update public.products
     set name = 'Swisher Sweets BLK', updated_at = now()
   where id = 681 and name = 'Swisher Sweets BLK cigarillos';

  update public.products
     set name = 'Swisher Sweets 30 count', updated_at = now()
   where id = 628 and name = 'Swisher Sweets 30 count 2/$1.39';

  update public.products
     set name = 'Backwood 24 single', updated_at = now()
   where id = 983 and name = 'Backwood 24 count';

  -- parent, child, source label, new label.
  -- source '*' copies every flavor the child already has, under the same name.
  -- source null means the child row itself is one flavor.
  drop table if exists pg_temp.similar_fold;
  create temp table similar_fold (
    parent_id int not null,
    child_id int not null,
    source_label text,
    new_label text
  ) on commit drop;
  insert into similar_fold (parent_id, child_id, source_label, new_label) values
    (670, 819, 'Gold', 'King Gold'),
    (670, 819, 'Menthol', 'King Menthol'),
    (670, 719, null, '100s Full Flavor'),
    (670, 850, null, 'King Full Flavor'),
    (681, 661, 'Cherry', 'Cherry, 15 count'),
    (681, 661, 'Cream', 'Cream, 15 count'),
    (681, 661, 'Grape', 'Grape, 15 count'),
    (681, 1138, null, 'Cherry, save'),
    (681, 867, null, 'Grape, 30 count'),
    (681, 621, 'Cherry', 'Cherry, 2-pack'),
    (681, 621, 'Cocoa', 'Cocoa, 2-pack'),
    (681, 621, 'Cream', 'Cream, 2-pack'),
    (681, 621, 'Smooth', 'Smooth, 2-pack'),
    (681, 621, 'Wine', 'Wine, 2-pack'),
    (742, 987, '*', null),
    (1430, 988, '*', null),
    (1430, 2666, null, 'Blue Razz Fusion'),
    (628, 1349, 'Cream', 'Cream, 2/$1.19'),
    (628, 1349, 'Gold', 'Gold, 2/$1.19'),
    (628, 1349, 'Wild Rush', 'Wild Rush, 2/$1.19');

  for r in select * from similar_fold loop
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
       (id = 719 and name ilike '24/7%')
       or (id = 819 and name ilike '24/7%')
       or (id = 850 and name ilike '24/7%')
       or (id = 661 and name ilike '%swisher sweets black%')
       or (id = 621 and name ilike '%swisher sweets black%')
       or (id = 1138 and name ilike '%blk%')
       or (id = 867 and name ilike '%blk%')
       or (id = 987 and name ilike '%backwood%')
       or (id = 988 and name ilike '%dutch%')
       or (id = 2666 and name ilike '%dutch%')
       or (id = 1349 and name ilike '%swisher sweets 30 count%')
     );
end
$fn$;

revoke all on function public.group_similar_products() from public, anon, authenticated;

select public.group_similar_products();
