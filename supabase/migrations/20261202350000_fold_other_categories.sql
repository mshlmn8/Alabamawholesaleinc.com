-- The other departments the owner checked, plus king-size bars of the same
-- kind, the Red Bull sizes, and the juice sizes.
--
--   Merged onto one product, with a different price kept on that size:
--     Bika colorful, Blow Pop 48 and 100, Lady Speed Stick, Coco Nara
--     counts, Red Bull, Minute Maid, Tropicana, and each candy bar with
--     its king size.
--   Removed, not hidden:
--     Trolli at $1.69 (the $1.59 row stays), the second Vinut 24 count,
--     Ajax dish liquid at $1.59 (the $1.49 row stays), Adalya 250 g at
--     $8.99 after its flavors join the $10.99 tin, the single glass pen
--     (the 36-count display stays), and the carded single-edge blades
--     (the display stays).
--   Left alone: Mike & Ike, Amos Peelerz, Pod Salt, Black Ice Blow Pops,
--     Coco Nara 33 mm, Ajax bleach, and the other Bika toys.
--
-- Running this again changes nothing. The bundled seed has none of these
-- office rows.
--
-- Reverse, while these are still the values this migration wrote: restore
-- the names, variant lists, and active flags from the catalog export taken
-- before it, and put back any deleted row from that export.

create or replace function public.group_other_category_products()
returns void
language plpgsql
as $fn$
declare
  r record;
  v record;
  parent_price numeric;
  child_price numeric;
  child_variants jsonb;
  child_img text;
  label text;
  king_price numeric;
  peanut_img text;
begin
  update public.products set name = 'Bika Candy', variant_axis = 'Variety',
         variants = '["Colorful Fun"]'::jsonb,
         description = 'Bika colorful candy, fun assortment and toy assortment.',
         updated_at = now()
   where id = 1885 and name = 'CN Bika Candy Colorful FUN Assorted 12CT';

  update public.products set name = 'Blow Pop', variant_axis = 'Variety',
         description = 'Blow Pops in the 48 count and the 100 count.',
         variants = '["48 count, BLK Cherry","48 count, Cherry","48 count, Kiwiberry","48 count, Sr Apple"]'::jsonb,
         variant_images = case
           when variant_images ? 'Cherry' then jsonb_strip_nulls(jsonb_build_object(
             '48 count, BLK Cherry', variant_images -> 'BLK Cherry',
             '48 count, Cherry', variant_images -> 'Cherry',
             '48 count, Kiwiberry', variant_images -> 'Kiwiberry',
             '48 count, Sr Apple', variant_images -> 'Sr Apple'
           ))
           else variant_images
         end,
         updated_at = now()
   where id = 1814 and name = 'Blow Pop 48 count';

  update public.products set name = 'Lady Speed Stick', variant_axis = 'Size',
         variants = '["2.3 oz"]'::jsonb,
         description = 'Lady Speed Stick in two sizes.',
         updated_at = now()
   where id = 1073 and name = 'Doed Lady Speed Stick 2.3OZ';

  update public.products set name = 'Coco Nara Charcoal', variant_axis = 'Size',
         variants = '["20 count"]'::jsonb,
         description = 'Coco Nara hookah charcoal in 20 count, 60 count, 120 count, and 1 kg.',
         updated_at = now()
   where id = 646 and name = 'Hookah Charcoal Coco Nara 20CT';

  update public.products set name = 'Red Bull', variant_axis = 'Size',
         variants = '["8.4 oz, Original","8.4 oz, Assorted"]'::jsonb,
         description = 'Red Bull in 8.4 oz, 12 oz, 16 oz, and 20 oz.',
         updated_at = now()
   where id = 771 and name = 'Red Bull 8.4 oz 24 count';

  update public.products set name = 'Minute Maid', variant_axis = 'Size',
         variants = '["12 oz"]'::jsonb,
         description = 'Minute Maid in 12 oz and 20 oz.',
         updated_at = now()
   where id = 953 and name = '12 OZ Minute Maid 24CT';

  update public.products set name = 'Tropicana', variant_axis = 'Size',
         variants = '["15.2 oz"]'::jsonb,
         description = 'Tropicana juice in 15.2 oz and 32 oz.',
         updated_at = now()
   where id = 683 and name = 'Tropicana Juice 15.2OZ 12CT';

  update public.products set name = '3 Musketeers', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 2195 and name = 'CN 3MUSKETEERS REG 36CT';
  update public.products set name = 'Almond Joy', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 2128 and name = 'CN Almond JOY 24CT';
  update public.products set name = 'Butterfinger', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 2013 and name = 'CN Butterfinger Regular 18CT';
  update public.products set name = 'Kit Kat', variant_axis = 'Variety', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1521 and name = 'CN KIT KAT 36CT';
  update public.products set name = 'Payday', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1619 and name = 'CN Payday 24CT';
  update public.products set name = 'Snickers', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1134 and name = 'CN Snicker REG 48CT';
  update public.products set name = 'Snickers Almond', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1905 and name = 'CN Snicker Almond 24CT';
  update public.products set name = 'Twix', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1562 and name = 'CN Twix Caramel 36CT';
  update public.products set name = 'Whatchamacallit', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1810 and name = 'CN Whatchamacallit 36CT';
  update public.products set name = 'Reese''s Big Cup', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1823 and name = 'CN Reeses BIG CUP 16CT';
  update public.products set name = 'Reese''s White Cups', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 2234 and name = 'CN Reeses White CUP 24CT';
  update public.products set name = 'Reese''s Sticks', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1570 and name = 'CN Reese Sticks 20CT';
  update public.products set name = 'Reese''s Fast Break', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1737 and name = 'CN Reese Fast Break 18CT';
  update public.products set name = 'Reese''s Nutrageous', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 2235 and name = 'CN Reeses Nutrageous 18CT';
  update public.products set name = 'Reese''s Cups', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1288 and name = 'CN Reeses CUP 36CT';
  update public.products set name = 'Reese''s Oreo', variant_axis = 'Size', variants = '["Regular"]'::jsonb, updated_at = now()
   where id = 1790 and name = 'CN Reeses Oreo 12CT';

  update public.products set name = 'Hershey''s', variant_axis = 'Variety',
         variants = '["36 count, Almond","36 count, Milk"]'::jsonb,
         updated_at = now()
   where id = 1364 and name = 'Hershey 36 count';

  update public.products set name = 'Skittles', variant_axis = 'Variety',
         variants = '["36 count, Original","36 count, Wildberry"]'::jsonb,
         updated_at = now()
   where id = 1568 and name = 'Skittles 36 count';

  update public.products set name = 'M&M Milk Chocolate', variant_axis = 'Size',
         variants = '["36 count"]'::jsonb, updated_at = now()
   where id = 2251 and name = 'CN M&M Milk Choclate 36 CT';
  update public.products set name = 'M&M Peanut', variant_axis = 'Size',
         variants = '["48 count"]'::jsonb, updated_at = now()
   where id = 1362 and name = 'CN M&M Peanut 48CT';

  update public.products set name = 'Adalya Hookah Tobacco 250 g', variant_axis = 'Flavor',
         description = 'Adalya hookah tobacco, 250 g.',
         updated_at = now()
   where id = 1154 and name = 'Top Adalya Hookah Tobacco 250 g';

  update public.products set name = 'Trolli', updated_at = now()
   where id = 668 and name = 'CN Bags Trolli';
  update public.products set name = 'Ajax Dish Liquid', updated_at = now()
   where id = 663 and name = 'Ajax Dish Washing Assorted 14OZ';
  update public.products set name = 'Vinut Drink', updated_at = now()
   where id = 738 and name = 'Vinut Drink 24CT';
  update public.products set name = 'Glass Pen',
         description = 'Glass pens, the 36-count assortment display.',
         updated_at = now()
   where id = 992 and name = 'Glass PEN Asso.Green 36CT';

  drop table if exists pg_temp.other_fold;
  create temp table other_fold (
    parent_id int not null,
    child_id int not null,
    child_name text not null,
    source_label text,
    new_label text,
    keep_price boolean not null default true
  ) on commit drop;

  insert into other_fold (parent_id, child_id, child_name, source_label, new_label, keep_price) values
    (1885, 2178, '%bika%toy%colorful%', null, 'Colorful Toy', true),
    (1814, 1341, '%blow pop%100%', null, '100 count', true),
    (1073, 1026, '%lady speed stick%', null, 'Larger', true),
    (646, 698, '%coco nara%60%', null, '60 count', true),
    (646, 1163, '%coco nara%120%', null, '120 count', true),
    (646, 1375, '%coco nara%1kg%', null, '1 kg', true),
    (771, 816, '%bull%12%', null, '12 oz', true),
    (771, 1258, '%bull%16%', null, '16 oz', true),
    (771, 1070, '%bull%20%', null, '20 oz', true),
    (953, 770, '%minute maid%', null, '20 oz', true),
    (683, 734, '%tropicana%', null, '32 oz', true),
    (2195, 2233, '%3musketeers%king%', null, 'King Size', true),
    (2128, 2051, '%almond joy%king%', null, 'King Size', true),
    (2013, 1945, '%butter%f%inger%king%', null, 'King Size', true),
    (1521, 1538, '%kit kat%king%', null, 'King Size', true),
    (1521, 2478, '%kit kat%white%', null, 'White', true),
    (1619, 1926, '%payday%king%', null, 'King Size', true),
    (1134, 1125, '%snicker ks%', null, 'King Size', true),
    (1905, 1675, '%snicker almond%king%', null, 'King Size', true),
    (1562, 1563, '%twix%king%', null, 'King Size', true),
    (1810, 2486, '%whatcha%king%', null, 'King Size', true),
    (1823, 1611, '%reese%big cup%ks%', null, 'King Size', true),
    (2234, 1422, '%reese%white%king%', null, 'King Size', true),
    (1570, 1910, '%reese%sticks%king%', null, 'King Size', true),
    (1737, 1741, '%reese%fast break%king%', null, 'King Size', true),
    (2235, 2481, '%reese%nutrageous%ks%', null, 'King Size', true),
    (1288, 1145, '%reese%cups%king%', null, 'King Size', true),
    (1790, 1886, '%oreo%king%', null, 'King Size', true),
    (1364, 1319, '%hershey%king%', 'Almond', 'King Size, Almond', true),
    (1364, 1319, '%hershey%king%', 'Milk', 'King Size, Milk', true),
    (1364, 1319, '%hershey%king%', 'Cookies & Cream', 'King Size, Cookies & Cream', true),
    (1568, 1931, '%skittles%king%', 'Original', 'King Size, Original', true),
    (1568, 1931, '%skittles%king%', 'Sour', 'King Size, Sour', true),
    (1568, 1931, '%skittles%king%', 'Sour Wild Berry', 'King Size, Sour Wild Berry', true),
    (1568, 1931, '%skittles%king%', 'Wildberry', 'King Size, Wildberry', true),
    (1568, 2239, '%skittles%sours%', null, 'Sours, 24 count', true),
    (1154, 1169, '%adalya%', '*', null, false);

  for r in select * from other_fold loop
    if not exists (select 1 from public.products where id = r.parent_id) then
      continue;
    end if;
    select price, variants, img into child_price, child_variants, child_img
      from public.products
     where id = r.child_id and name ilike r.child_name;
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
    if r.keep_price and child_price is not null and child_price is distinct from parent_price then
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
    if child_img is not null and btrim(child_img) <> '' then
      update public.products
         set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(label, child_img)
       where id = r.parent_id
         and (variant_images ->> label) is null;
    end if;
  end loop;

  -- The shared M&M king-size row holds milk and peanut. Each kind gets that size.
  select price, coalesce(variant_images ->> 'Peanut', img)
    into king_price, peanut_img
    from public.products
   where id = 1486 and name ilike '%m&m%king%';
  if found then
    if exists (select 1 from public.products where id = 2251) then
      if not exists (
        select 1 from public.products p, jsonb_array_elements_text(coalesce(p.variants, '[]'::jsonb)) e(value)
         where p.id = 2251 and lower(e.value) = 'king size'
      ) then
        update public.products
           set variants = coalesce(variants, '[]'::jsonb) || to_jsonb('King Size'::text),
               updated_at = now()
         where id = 2251;
      end if;
      select price into parent_price from public.products where id = 2251;
      if king_price is not null and king_price is distinct from parent_price then
        insert into public.product_variant_prices (product_id, variant, price)
        select 2251, 'King Size', king_price
         where not exists (
           select 1 from public.product_variant_prices
            where product_id = 2251 and lower(variant) = 'king size'
         );
      end if;
    end if;
    if exists (select 1 from public.products where id = 1362) then
      if not exists (
        select 1 from public.products p, jsonb_array_elements_text(coalesce(p.variants, '[]'::jsonb)) e(value)
         where p.id = 1362 and lower(e.value) = 'king size'
      ) then
        update public.products
           set variants = coalesce(variants, '[]'::jsonb) || to_jsonb('King Size'::text),
               updated_at = now()
         where id = 1362;
      end if;
      select price into parent_price from public.products where id = 1362;
      if king_price is not null and king_price is distinct from parent_price then
        insert into public.product_variant_prices (product_id, variant, price)
        select 1362, 'King Size', king_price
         where not exists (
           select 1 from public.product_variant_prices
            where product_id = 1362 and lower(variant) = 'king size'
         );
      end if;
      if peanut_img is not null then
        update public.products
           set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object('King Size', peanut_img)
         where id = 1362 and (variant_images ->> 'King Size') is null;
      end if;
    end if;
  end if;

  update public.products
     set active = false, updated_at = now()
   where active
     and (
       (id = 2178 and name ilike '%bika%toy%colorful%')
       or (id = 1341 and name ilike '%blow pop%100%')
       or (id = 1026 and name ilike '%lady speed stick%')
       or (id = 698 and name ilike '%coco nara%60%')
       or (id = 1163 and name ilike '%coco nara%120%')
       or (id = 1375 and name ilike '%coco nara%1kg%')
       or (id = 816 and name ilike '%bull%12%')
       or (id = 1258 and name ilike '%bull%16%')
       or (id = 1070 and name ilike '%bull%20%')
       or (id = 770 and name ilike '%minute maid%')
       or (id = 734 and name ilike '%tropicana%')
       or (id = 2233 and name ilike '%3musketeers%king%')
       or (id = 2051 and name ilike '%almond joy%king%')
       or (id = 1945 and name ilike '%butter%f%inger%king%')
       or (id = 1538 and name ilike '%kit kat%king%')
       or (id = 2478 and name ilike '%kit kat%white%')
       or (id = 1926 and name ilike '%payday%king%')
       or (id = 1125 and name ilike '%snicker ks%')
       or (id = 1675 and name ilike '%snicker almond%king%')
       or (id = 1563 and name ilike '%twix%king%')
       or (id = 2486 and name ilike '%whatcha%king%')
       or (id = 1611 and name ilike '%reese%big cup%ks%')
       or (id = 1422 and name ilike '%reese%white%king%')
       or (id = 1910 and name ilike '%reese%sticks%king%')
       or (id = 1741 and name ilike '%reese%fast break%king%')
       or (id = 2481 and name ilike '%reese%nutrageous%ks%')
       or (id = 1145 and name ilike '%reese%cups%king%')
       or (id = 1886 and name ilike '%oreo%king%')
       or (id = 1319 and name ilike '%hershey%king%')
       or (id = 1931 and name ilike '%skittles%king%')
       or (id = 2239 and name ilike '%skittles%sours%')
       or (id = 1486 and name ilike '%m&m%king%')
     );

  delete from public.products where id = 651 and name ilike '%trolli%' and price = 1.69;
  delete from public.products where id = 1861 and name = 'Vinut Drink 24CT';
  delete from public.products where id = 1256 and name ilike '%ajax dish%';
  delete from public.products where id = 1169 and name ilike '%adalya%';
  delete from public.products where id = 1449 and name = 'Glass PEN';
  delete from public.products where id = 2087 and name ilike '%blade carded%';
end
$fn$;

revoke all on function public.group_other_category_products() from public, anon, authenticated;

select public.group_other_category_products();
