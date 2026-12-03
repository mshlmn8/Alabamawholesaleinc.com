-- The lines the owner checked. A flavor keeps its own price when that
-- price is not the parent's.
--
--   #742  Backwood 5-pack also takes Dark Stout and the city edition
--   #1128 True Wraps 5-pack. The 2-pack (#1358) stays its own product
--   #2616 Swisher foil Black 99¢ is deleted, not hidden
--   #804 and #900 take the leaf wraps that were still separate
--   #1087 4 Kings Wraps. The 4/$1.29 line (#1023) stays its own product
--   #642  4K 15 count, including the cheaper Black Peach and Watermelon
--   #1157 Optimo
--   #640  Game 30 count. #1655 Game Leaf is a different product
--   #918  Garcia Vega, #1002 Hemparillo, #1768 Dogg Woods, #1938 Cheyenne
--   #2271 Supreme
--   #949  Slapwoods 5-pack and #629 Slapwoods singles stay apart
--   #695  Little Havana Leaf
--
-- Running this again changes nothing. The bundled seed has none of these
-- office rows, so there it only removes a foil row if one is present.
--
-- Reverse, while these are still the values this migration wrote: restore
-- the names and variant lists from the catalog export taken before it, and
-- set the folded rows active again. The foil row is gone; putting it back
-- means inserting it again.

create or replace function public.group_checked_products()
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
  drop table if exists pg_temp.checked_rename;
  create temp table checked_rename (
    product_id int not null,
    old_label text not null,
    new_label text not null
  ) on commit drop;
  insert into checked_rename (product_id, old_label, new_label) values
    (642, 'Diamond', 'Diamond, 4/$1.29'),
    (642, 'Green Sweet', 'Green Sweet, 4/$1.29'),
    (642, 'Mango', 'Mango, 4/$1.29'),
    (1157, 'Diamond', 'Diamond, 30 count'),
    (1157, 'Green', 'Green, 30 count'),
    (1157, 'Sweet', 'Sweet, 30 count'),
    (629, 'Dubai Chocolate', 'Dubai Chocolate, 20 count');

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
             left join checked_rename m
               on m.product_id = p.id and m.old_label = e.value
         ),
         updated_at = now()
   where p.id in (select distinct product_id from checked_rename)
     and exists (
       select 1
         from checked_rename m
         cross join lateral jsonb_array_elements_text(coalesce(p.variants, '[]'::jsonb)) e(value)
        where m.product_id = p.id
          and m.old_label = e.value
          and not coalesce(p.variants, '[]'::jsonb) @> to_jsonb(m.new_label)
     );

  update public.products set name = 'True Wraps 5-pack', updated_at = now()
   where id = 1128 and name = 'True Wraps Backwood 16 count 5-pack';
  update public.products set name = 'Swisher Sweets Leaf Wrap', updated_at = now()
   where id = 804 and name = 'Swisher Sweets Leaf Wrap 10 count 3/$2.99';
  update public.products set name = '4 Kings Wraps', updated_at = now()
   where id = 1087 and name = '4 Kings Wraps 30 count';
  update public.products set name = '4K 15 count', updated_at = now()
   where id = 642 and name = '4K 15 count 4/$1.29';
  update public.products set name = 'Optimo', updated_at = now()
   where id = 1157 and name = 'Optimo 30 count 2/$1.29';
  update public.products set name = 'Game 30 count', updated_at = now()
   where id = 640 and name = 'Game 30 count 2/$1.29';
  update public.products set name = 'Game Leaf', updated_at = now()
   where id = 1655 and name = 'Game Leaf 3-pack $2.19';
  update public.products set name = 'Garcia Vega', updated_at = now()
   where id = 918 and name = 'Garcia Vega 2/$1.49';
  update public.products set name = 'Hemparillo', updated_at = now()
   where id = 1002 and name = 'Hemparillo 15 count 4/$0.99';
  update public.products set name = 'Dogg Woods', updated_at = now()
   where id = 1768 and name = 'Dogg Woods By Snoop Dogg 2-15ct';
  update public.products set name = 'Supreme', updated_at = now()
   where id = 2271 and name = 'Supreme 15 count 5/$1.49';
  update public.products set name = 'Slapwoods 5-pack', updated_at = now()
   where id = 949 and name = 'Slapwood 10 x 5-pack';
  update public.products set name = 'Slapwoods singles', updated_at = now()
   where id = 629 and name = 'Slapwood Singles 20 count';
  update public.products set name = 'Little Havana Leaf', updated_at = now()
   where id = 695 and name = 'Little Havana Leaf 20 count 2/$1.99';

  -- parent, child, source label, new label.
  -- source '*' copies every flavor the child already has.
  -- source null means the child row itself is one flavor.
  drop table if exists pg_temp.checked_fold;
  create temp table checked_fold (
    parent_id int not null,
    child_id int not null,
    source_label text,
    new_label text
  ) on commit drop;
  insert into checked_fold (parent_id, child_id, source_label, new_label) values
    (742, 2068, null, 'Dark Stout'),
    (742, 1713, 'Det', 'Det'),
    (742, 1713, 'Philly', 'Philly'),
    (1128, 1238, null, 'Original'),
    (804, 756, null, 'Original'),
    (900, 1264, null, 'Russian Cream'),
    (804, 2623, null, 'Cognac'),
    (804, 1862, null, 'Dark Stout'),
    (804, 2352, null, 'Green tin'),
    (1087, 711, '*', null),
    (1087, 835, '*', null),
    (1087, 942, '*', null),
    (1087, 970, null, 'Fruit Punch'),
    (1087, 648, null, 'Diamond'),
    (642, 824, 'Diamond', 'Diamond, 4/$1.39'),
    (642, 824, 'Green Sweet', 'Green Sweet, 4/$1.39'),
    (642, 824, 'Mango', 'Mango, 4/$1.39'),
    (642, 824, 'Black Sweet', 'Black Sweet'),
    (642, 824, 'Blueberry Pineapple', 'Blueberry Pineapple'),
    (642, 824, 'French Vanilla', 'French Vanilla'),
    (642, 824, 'Kiwi Berry', 'Kiwi Berry'),
    (642, 824, 'Napa Grape', 'Napa Grape'),
    (642, 824, 'Sweet Delicious', 'Sweet Delicious'),
    (642, 2351, null, 'Black Peach'),
    (642, 1195, null, 'Watermelon, 3/$1.19'),
    (1157, 2605, 'Diamond', 'Diamond, 2/99¢'),
    (1157, 2605, 'Green', 'Green, 2/99¢'),
    (1157, 2605, 'Sweet', 'Sweet, 2/99¢'),
    (640, 1642, null, 'White Peach'),
    (1655, 2135, null, 'Natural'),
    (918, 710, null, 'Green'),
    (1002, 1831, null, 'Berries'),
    (1768, 2416, null, 'Dark Leaf'),
    (1938, 1517, 'Cherry', '100s Cherry'),
    (1938, 1517, 'Ff', '100s Full Flavor'),
    (1938, 1517, 'Menthol', '100s Menthol'),
    (1938, 1517, 'Vanilla', '100s Vanilla'),
    (2271, 2606, null, 'Natural'),
    (2271, 1346, null, 'Green Haze'),
    (2271, 2526, null, 'Palma'),
    (949, 893, '*', null),
    (629, 1245, 'Blood Shot', 'Blood Shot, $1.39'),
    (629, 1245, 'Dark Edition', 'Dark Edition, $1.39'),
    (629, 1245, 'Dubai Chocolate', 'Dubai Chocolate, $1.39'),
    (695, 895, '*', null);

  for r in select * from checked_fold loop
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
       (id = 2068 and name ilike '%backwood%')
       or (id = 1713 and name ilike '%backwood%')
       or (id = 1238 and name ilike '%true wrap%')
       or (id = 756 and name ilike '%leaf wrap%')
       or (id = 1264 and name ilike '%leaf%')
       or (id = 2623 and name ilike '%leaf%')
       or (id = 1862 and name ilike '%leaf%')
       or (id = 2352 and name ilike '%leaf%')
       or (id = 711 and name ilike '%4 king%')
       or (id = 835 and name ilike '%4 king%')
       or (id = 942 and name ilike '%4k wrap%')
       or (id = 970 and name ilike '%4k%')
       or (id = 648 and name ilike '%4king%')
       or (id = 824 and name ilike '%4k 15 count%')
       or (id = 2351 and name ilike '%4k%')
       or (id = 1195 and name ilike '%4k%')
       or (id = 2605 and name ilike '%optimo%')
       or (id = 1642 and name ilike '%game%')
       or (id = 2135 and name ilike '%game%')
       or (id = 710 and name ilike '%garcia%')
       or (id = 1831 and name ilike '%hemparillo%')
       or (id = 2416 and name ilike '%dogg%')
       or (id = 1517 and name ilike '%cheyenne%')
       or (id = 2606 and name ilike '%supreme%')
       or (id = 1346 and name ilike '%supreme%')
       or (id = 2526 and name ilike '%supreme%')
       or (id = 893 and name ilike '%slapwood%')
       or (id = 1245 and name ilike '%slapwood%')
       or (id = 895 and name ilike '%havana%')
     );

  -- Remove the foil, including from search. An old order keeps its line;
  -- the product link is cleared rather than left pointing at a hidden row.
  delete from public.products
   where id = 2616 and name ilike '%foil black%';
end
$fn$;

revoke all on function public.group_checked_products() from public, anon, authenticated;

select public.group_checked_products();
