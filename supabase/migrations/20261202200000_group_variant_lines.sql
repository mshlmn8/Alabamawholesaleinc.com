-- Fold office rows that are the same product into one parent, with each
-- old row as a variety and its own price when that price differs.
--
--   #854 Black & Mild 25 count     every active 25-count Black & Mild
--   #702 Black & Mild 5-pack       every active 10/5 and 5-pack
--   #681 Swisher Sweets BLK        the two BLKs at $14.99 (Berry, Wine).
--                                  Cherry at $14.59 and the 30-count grape
--                                  at $27.86 stay their own products.
--   #712 Swisher Sweets Mini       every active Swisher Sweets mini
--   #1760 AWS scales               brand AWS
--   #1110 Digital scales           brand Digital
--   #1148 Scales                   brand Scale
--
-- #1099 is brand AWS1200BLK, not AWS, so it stays its own product.
-- A child row is set inactive. Its id still resolves on the site through
-- src/data/mergedLines.js. Order history is not rewritten.
--
-- A variety whose price matches the parent keeps the parent price. A
-- different price is a product_variant_prices row. Wine (12761) stays
-- $21.65, the price already saved on #643, not #643's $21.49.
-- variant_images keeps each row's photo, so choosing that variety shows it.
--
-- Running this again changes nothing: a label already on the parent is
-- not added twice, a price row is updated only when the amount differs,
-- and a child already inactive is left inactive.
--
-- Reverse, if these rows are still the values this migration wrote:
--
-- update public.products set name = 'Black & Mild 10/5 pack', variants = '["Apple (1373)","Cream (1567)","Mild (665)","Wine (667)"]'::jsonb, variant_images = '{}'::jsonb, updated_at = now() where id = 702;
-- update public.products set variants = '["Mild (669)","Wine (671)"]'::jsonb, variant_images = '{}'::jsonb, updated_at = now() where id = 854;
-- update public.products set name = 'CGR SS BLK Berry 1/1.49 15CT', variants = '[]'::jsonb, variant_axis = null, variant_images = '{}'::jsonb, updated_at = now() where id = 681;
-- update public.products set name = 'Swisher Sweets Mini 15 count 3 for 2', variants = '["Blue (5419)","Diamond (6027)","Grape (5846)","Green Sweet (4532)","Sticky (5184)","Sweet (2851)"]'::jsonb, variant_images = '{}'::jsonb, updated_at = now() where id = 712;
-- update public.products set name = 'AWS Digital Scale BCM-150 X0.01', variants = '[]'::jsonb, variant_axis = null, variant_images = '{}'::jsonb, updated_at = now() where id = 1760;
-- update public.products set name = 'Digital Scale FW-Compact-850X0.1G', variants = '[]'::jsonb, variant_axis = null, variant_images = '{}'::jsonb, updated_at = now() where id = 1110;
-- update public.products set name = 'Scale AWS-250 X 0.1G', variants = '[]'::jsonb, variant_axis = null, variant_images = '{}'::jsonb, updated_at = now() where id = 1148;
-- delete from public.product_variant_prices where product_id in (854, 702, 712, 1760, 1110, 1148);
-- update public.products set active = true, updated_at = now() where id in (623, 626, 638, 643, 653, 662, 682, 688, 694, 732, 760, 766, 975, 1042, 1100, 1104, 1119, 1260, 1261, 1401, 1477, 1575, 1653, 1762, 1766, 1856, 1878, 1883, 2052, 2166, 2298, 2380, 2530, 2574);

update public.products set name = 'Black & Mild 5-pack', updated_at = now()
 where id = 702 and name = 'Black & Mild 10/5 pack';

update public.products set name = 'Swisher Sweets BLK cigarillos', updated_at = now()
 where id = 681 and name = 'CGR SS BLK Berry 1/1.49 15CT';

update public.products set name = 'Swisher Sweets Mini cigarillos', updated_at = now()
 where id = 712 and name = 'Swisher Sweets Mini 15 count 3 for 2';

update public.products set name = 'AWS scales', updated_at = now()
 where id = 1760 and name = 'AWS Digital Scale BCM-150 X0.01';

update public.products set name = 'Digital scales', updated_at = now()
 where id = 1110 and name = 'Digital Scale FW-Compact-850X0.1G';

update public.products set name = 'Scales', updated_at = now()
 where id = 1148 and name = 'Scale AWS-250 X 0.1G';

update public.products
   set variant_axis = 'Variety', updated_at = now()
 where id in (681, 1760, 1110, 1148)
   and coalesce(variant_axis, '') = '';

do $group$
declare
  r record;
  parent_price numeric;
begin
  create temp table group_variant (
    parent_id int not null,
    child_id int not null,
    label text not null,
    price numeric(10,2) not null,
    img text
  ) on commit drop;

  insert into group_variant (parent_id, child_id, label, price, img) values
    -- Black & Mild 25 count. The parent's own Mild and Wine stay as they are.
    (854, 643, 'Reg (10432)', 21.49, 'b_m_25ct.webp'),
    (854, 643, 'Wine (12761)', 21.65, 'b_m_25ct.webp'),
    (854, 638, 'Casino (9411)', 20.75, 'b_m_25ct.webp'),
    (854, 638, 'Sweet (9344)', 20.75, 'b_m_25ct.webp'),
    (854, 760, 'Jazz (10311)', 20.99, 'b_m_25ct.webp'),
    (854, 760, 'Sweet (10356)', 20.99, 'b_m_25ct.webp'),
    (854, 688, 'Jazz (1585)', 25.99, 'b_m_25ct.webp'),
    (854, 688, 'Original (672)', 25.99, 'b_m_25ct.webp'),
    (854, 688, 'Wine (673)', 25.99, 'b_m_25ct.webp'),
    (854, 1261, 'Casino (11439)', 22.59, 'b_m_25ct.webp'),
    (854, 1261, 'Sweet (11255)', 22.59, 'b_m_25ct.webp'),
    (854, 2574, 'Casino plastic tip (9996)', 20.70, 'b_m_25ct.webp'),
    (854, 682, 'Jazz plastic (10270)', 23.49, 'b_m_25ct.webp'),
    (854, 626, 'Regular (675)', 23.49, 'b_m_25ct.webp'),
    (854, 694, 'Regular nice price (12030)', 20.98, 'b_m_25ct.webp'),
    (854, 732, 'Sweet plastic (13407)', 20.99, 'b_m_25ct.webp'),
    (854, 1042, 'Wine (9554)', 18.98, 'b_m_25ct.webp'),
    -- Black & Mild 5-pack.
    (702, 623, 'Regular (668)', 46.97, 'b_m_5pk.jpg'),
    (702, 653, 'Original (666)', 51.97, 'b_m_5pk.jpg'),
    (702, 653, 'Wine (664)', 51.97, 'b_m_5pk.jpg'),
    (702, 766, 'Original (6257)', 20.59, 'b_m_5pk.jpg'),
    (702, 766, 'Sweet (9367)', 20.59, 'b_m_5pk.jpg'),
    (702, 1856, 'Jazz plastic (10786)', 38.65, 'b_m_5pk.jpg'),
    -- BLK cigarillos at $14.99. Berry is the parent row itself.
    (681, 681, 'Berry (11065)', 14.99, 'blk_cigarillos.avif'),
    (681, 662, 'Wine (11066)', 14.99, 'blk_cigarillos.avif'),
    -- Swisher Sweets minis. The 3-for-2 flavors are already on #712.
    (712, 1762, 'Mango Lemonade (10411)', 10.24, 'p1762-swisher-sweets-mini-15-count-3-1-79.jpg'),
    (712, 1762, 'Passion Fruit (10412)', 10.24, 'p1762-swisher-sweets-mini-15-count-3-1-79.jpg'),
    (712, 2298, 'Grape (10410)', 13.99, 'p2298-mini-grape.webp'),
    (712, 1575, 'Diamond 6-pack (6074)', 51.99, null),
    (712, 1477, 'Buy one get one (1589)', 51.99, null),
    -- AWS scales. BCM-150 is the parent row itself.
    (1760, 1104, 'Blade-100 (2490)', 6.99, 'p1104-blade-100.jpg'),
    (1760, 1760, 'BCM-150 (10141)', 7.49, 'p1760-bcm-150.jpg'),
    (1760, 1260, 'AWS-220 (11192)', 7.49, 'p1260-aws-220.jpg'),
    (1760, 1401, 'AWS-501 (10591)', 7.99, null),
    (1760, 1766, 'Scoop-300 (11197)', 8.99, 'p1766-scoop-300.jpg'),
    (1760, 1653, 'Scoop-650 (11198)', 10.99, null),
    -- Digital scales.
    (1110, 2052, 'AWS-100 (4391)', 8.49, null),
    (1110, 1110, 'FW-Compact-850 (11384)', 3.99, 'p1110-fw-compact-850.jpg'),
    (1110, 1100, 'MS-750 (12318)', 4.99, null),
    (1110, 1883, 'Micro-250 (12319)', 5.99, 'p1883-micro-250.jpg'),
    (1110, 2530, 'ES-600 (6984)', 5.99, 'p2530-es-600.jpg'),
    (1110, 2166, 'Bolt-250 (12320)', 6.29, 'p2166-bolt-250.jpg'),
    (1110, 2380, 'Note-250 (12322)', 6.49, 'p2380-note-250.png'),
    (1110, 1119, 'Axis-100 (12317)', 7.99, 'p1119-axis-100.png'),
    -- Brand Scale.
    (1148, 1148, 'AWS-250 (7623)', 5.99, 'p1148-aws-250.jpg'),
    (1148, 975, 'AWS-600 (1400)', 6.99, 'p975-aws-600.jpg'),
    (1148, 1878, 'DT-A201 (11946)', 6.99, null);

  for r in select * from group_variant loop
    -- The bundled seed has none of these office rows. Skip a parent that
    -- is not in this database; the live catalog has them.
    if not exists (select 1 from public.products where id = r.parent_id) then
      continue;
    end if;

    if not exists (
      select 1
        from public.products p, jsonb_array_elements_text(coalesce(p.variants, '[]'::jsonb)) v
       where p.id = r.parent_id and lower(v) = lower(r.label)
    ) then
      update public.products
         set variants = coalesce(variants, '[]'::jsonb) || to_jsonb(r.label),
             updated_at = now()
       where id = r.parent_id;
    end if;

    if r.img is not null and btrim(r.img) <> '' then
      update public.products
         set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(r.label, r.img),
             updated_at = now()
       where id = r.parent_id
         and coalesce(variant_images ->> r.label, '') is distinct from r.img;
    end if;

    select price into parent_price from public.products where id = r.parent_id;
    if r.price is distinct from parent_price then
      update public.product_variant_prices
         set price = r.price
       where product_id = r.parent_id
         and lower(variant) = lower(r.label)
         and price is distinct from r.price;
      insert into public.product_variant_prices (product_id, variant, price)
      select r.parent_id, r.label, r.price
       where not exists (
         select 1 from public.product_variant_prices
          where product_id = r.parent_id and lower(variant) = lower(r.label)
       );
    end if;
  end loop;

  update public.products
     set active = false, updated_at = now()
   where id in (select distinct child_id from group_variant where child_id <> parent_id)
     and active = true;
end
$group$;
