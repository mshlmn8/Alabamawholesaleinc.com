-- The last checked lines (20261202340000). These office rows are not in
-- the seed, so this file inserts them, groups them twice, and removes
-- them. Zoma, the other Eagle torch, and Gambler 100s stay.

insert into public.products (id, name, brand, cat, sub, sku, variants, variant_axis, active, price) values
  (2193, 'Zoma Zenergy Tablet 10 count 2-pack', 'Zoma', 'TOBACCO', 'Smoke Accessories', 'AW-P34-2193', '["Lemonade","Tropical"]'::jsonb, 'Variety', true, 64.99),
  (2593, 'Zoma Zenergy Tablet 2PK 10CT 200MG Blue Raspberry', 'Zoma', 'TOBACCO', 'Smoke Accessories', 'AW-P34-2593', '[]'::jsonb, null, true, 64.99),
  (2050, 'LGT Eagle Torch GUN PT101I 15CT', 'LGT', 'TOBACCO', 'Smoke Accessories', 'AW-P34-2050', '[]'::jsonb, null, true, 34.99),
  (2359, 'LGT Torch Eagle PT101I', 'LGT', 'TOBACCO', 'Smoke Accessories', 'AW-P34-2359', '[]'::jsonb, null, true, 34.99),
  (1829, 'Eagle Torch Angle Double #PT150ADN', 'Eagle', 'TOBACCO', 'Smoke Accessories', 'AW-P34-1829', '[]'::jsonb, null, true, 25.99),
  (1819, 'Tube Cut', 'Tube', 'TOBACCO', 'Smoke Accessories', 'AW-P34-1819', '["Gold Kings"]'::jsonb, 'Variety', true, 11.99),
  (1225, 'Tube CUT Kings Filter Tubes', 'Tube', 'TOBACCO', 'Smoke Accessories', 'AW-P34-1225', '[]'::jsonb, null, true, 11.99),
  (1557, 'Gambler Tube Cut 100s', 'Gamblr', 'TOBACCO', 'Smoke Accessories', 'AW-P34-1557', '["Gold"]'::jsonb, 'Variety', true, 16.49),
  (632, 'EZ Roll', 'Roll', 'TOBACCO', 'Wraps & Leafs', 'AW-P34-632', '["Blueberry"]'::jsonb, 'Variety', true, 7.75),
  (665, 'EZ Roll 25 count', 'Roll', 'TOBACCO', 'Wraps & Leafs', 'AW-P34-665', '["Jamican Rum","OGK","Purple Haze"]'::jsonb, 'Variety', true, 7.99),
  (2333, 'Stanback 2PK 24CT', 'Stanback', 'MEDICINE', 'Medicine', 'AW-P34-2333', '[]'::jsonb, null, true, 16.99),
  (1351, 'Stanback 6PK 12CT', 'Stanback', 'MEDICINE', 'Medicine', 'AW-P34-1351', '[]'::jsonb, null, true, 16.99),
  (1434, 'BC Powder 2PK 36CT', 'Powder', 'MEDICINE', 'Medicine', 'AW-P34-1434', '[]'::jsonb, null, true, 23.99),
  (2119, 'BC Powder 6PK 24CT', 'Powder', 'MEDICINE', 'Medicine', 'AW-P34-2119', '[]'::jsonb, null, true, 34.99);

select public.group_last_checked_products();
select public.group_last_checked_products();

do $$ begin
  assert (select active and name = 'Zoma Zenergy Tablet 10 count 2-pack' from public.products where id = 2193), 'the zoma 2-pack stays';
  assert (select active and name = 'Zoma Zenergy Tablet 2PK 10CT 200MG Blue Raspberry' from public.products where id = 2593), 'the other zoma row stays separate';
  assert (select name from public.products where id = 2050) = 'Eagle Torch PT101I', 'the pt101i torch has the short name';
  assert not (select active from public.products where id = 2359), 'the second pt101i writing is hidden';
  assert (select active from public.products where id = 1829), 'the other eagle torch stays separate';
  assert (select name from public.products where id = 1819) = 'Tube Cut' and (select variants from public.products where id = 1819) = '["Gold Kings"]'::jsonb, 'tube cut keeps its king flavors';
  assert not (select active from public.products where id = 1225), 'the kings row joins tube cut';
  assert (select active from public.products where id = 1557), 'gambler 100s stay separate';
  assert (select variants from public.products where id = 632) = '["Blueberry","Jamican Rum, 25 count","OGK, 25 count","Purple Haze, 25 count"]'::jsonb, 'the 25 count flavors join ez roll';
  assert (select price from public.product_variant_prices where product_id = 632 and variant = 'OGK, 25 count') = 7.99, 'the 25 count keeps its price';
  assert (select name from public.products where id = 2333) = 'Stanback', 'stanback is the product name';
  assert (select variants from public.products where id = 2333) = '["2-pack","6-pack"]'::jsonb, 'both stanback packs are flavors';
  assert not exists (select 1 from public.product_variant_prices where product_id = 2333), 'both stanback packs cost the same';
  assert (select name from public.products where id = 1434) = 'BC Powder', 'bc powder is the product name';
  assert (select variants from public.products where id = 1434) = '["2-pack","6-pack"]'::jsonb, 'both bc powder packs are flavors';
  assert (select price from public.product_variant_prices where product_id = 1434 and variant = '6-pack') = 34.99, 'the bc powder 6-pack keeps its price';
  assert (select count(*) from public.products where id in (2359, 1225, 665, 1351, 2119) and active) = 0, 'the folded rows are hidden';
end $$;

delete from public.product_variant_prices where product_id in (632, 1434);
delete from public.products where id in (2193, 2593, 2050, 2359, 1829, 1819, 1225, 1557, 632, 665, 2333, 1351, 1434, 2119);
