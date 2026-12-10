-- Shelves, spellings and hidden register lines (20261208160000). These rows
-- are not in the seed, so this file inserts them as they are on the live
-- catalog, runs the correction twice, and removes them. A name staff typed
-- is left alone, and a shelf staff already moved is left alone.

insert into public.products (id, name, brand, cat, sub, sku, variants, variant_axis, variant_images, active, price, img, description) values
  (777, 'Xpress Gear iPhone cable 409 & 403, 6 count', 'Xpress Gear', 'MERCHANDISE', 'Electronics', 'AW-FILE-777', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Xpress Gear iPhone cable 409 & 403, 6 count.'),
  (839, 'Staff named this cable', 'Xpress Gear', 'MERCHANDISE', 'Electronics', 'AW-FILE-839', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Staff wrote this.'),
  (1060, 'Smthin''sweet cherry lumps 2 lb', 'Smthin''sweet', 'CANDIES', 'Sweets & Gummies', 'AW-FILE-1060', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Smthin''sweet cherry lumps 2 lb.'),
  (1114, 'Sumtin''sweet mint lumps 2 lb', 'Sumtin''sweet', 'MERCHANDISE', 'Counter Goods', 'AW-FILE-1114', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Sumtin''sweet mint lumps 2 lb for the front counter.'),
  (728, 'P10', 'Assorted', 'MERCHANDISE', 'Counter Goods', 'AW-FILE-728', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'P10 for the front counter.'),
  (1221, 'Pringles 6.38 oz', 'Pringles', 'FOOD STUFF', 'Chips & Crackers', 'AW-FILE-1221', '[]'::jsonb, null, '{}'::jsonb, true, 2.59, null, 'Pringles stacked potato crisps in the can.'),
  (652, 'Pringles 6.38 oz', 'Pringles', 'FOOD STUFF', 'Chips & Crackers', 'AW-FILE-652', '[]'::jsonb, null, '{}'::jsonb, true, 2.59, null, 'Pringles stacked potato crisps in the can.'),
  (1052, '9Lives cat food assorted 5.5 oz', '9Lives', 'GROCERY', 'Other Grocery', 'AW-FILE-1052', '[]'::jsonb, null, '{}'::jsonb, true, 1.59, null, '9Lives cat food assorted 5.5 oz.'),
  (880, '9Lives cat food can assorted 5.5 oz', '9Lives', 'GROCERY', 'Other Grocery', 'AW-FILE-880', '[]'::jsonb, null, '{}'::jsonb, true, 1.09, null, '9Lives cat food can assorted 5.5 oz.'),
  (2697, 'Beard vape juice style cheesecake strawberries 30 ml', 'Beard Vape Co', 'DRINKS & BAGS', 'Juices & Teas', 'AW-FILE-2697', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Beard vape juice style cheesecake strawberries 30 ml.'),
  (927, 'Tsunami dry hemp grinder 50 mm assorted', 'Tsunami', 'DRINKS & BAGS', 'Juices & Teas', 'AW-FILE-927', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Tsunami dry hemp grinder 50 mm assorted.'),
  (2460, 'Register thermal roll 5/16 x2 210, 24 count', 'Assorted', 'MERCHANDISE', 'Apparel', 'AW-FILE-2460', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Register thermal roll 5/16 x2 210, 24 count.'),
  (675, 'Royal thermal 1 count', 'Royal', 'MERCHANDISE', 'Apparel', 'AW-FILE-675', '[]'::jsonb, null, '{}'::jsonb, true, 5.75, null, 'Thermal underwear shirts, long sleeves, sold by size.'),
  (1764, 'RAW Bud Wraps 2 cones per tube king size 12 count', 'RAW', 'TOBACCO', 'Wraps & Leafs', 'AW-FILE-1764', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'RAW Bud Wraps 2 cones per tube king size 12 count.'),
  (2067, 'Uncle Al''s cream assorted 5 oz, 12 count', 'Uncle Al''s', 'MERCHANDISE', 'Counter Goods', 'AW-FILE-2067', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Uncle Al''s cream assorted 5 oz, 12 count.'),
  (2677, 'Ploox X smoke, drink and vape', 'Ploox', 'MERCHANDISE', 'Counter Goods', 'AW-FILE-2677', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Ploox X smoke, drink and vape.');

select public.file_catalog_corrections();
select public.file_catalog_corrections();

do $$ begin
  assert (select name from public.products where id = 777) = 'Express Gear iPhone cable 409 & 403, 6 count', 'product 777 uses Express Gear';
  assert (select brand from public.products where id = 777) = 'Express Gear', 'product 777''s brand is Express Gear';
  assert (select description from public.products where id = 777) = 'Express Gear iPhone cable 409 & 403, 6 count.', 'the description of 777 uses the same spelling';
  assert (select price from public.products where id = 777) = 1.99, 'the price is untouched';
  assert (select name from public.products where id = 839) = 'Staff named this cable', 'a name staff edited is kept';
  assert (select brand from public.products where id = 839) = 'Xpress Gear', 'and so is the brand on that row';
  assert (select name from public.products where id = 1060) = 'Sumthin''sweet cherry lumps 2 lb', 'product 1060 uses Sumthin''sweet';
  assert (select brand from public.products where id = 1060) = 'Sumthin''sweet', 'and its brand';
  assert (select cat || ' / ' || sub from public.products where id = 1114) = 'CANDIES / Sweets & Gummies', 'the mint lumps sit with the other candy';
  assert (select name from public.products where id = 1114) = 'Sumthin''sweet mint lumps 2 lb', 'and use the same spelling';
  assert not (select active from public.products where id = 728), 'P10 is hidden';
  assert not (select active from public.products where id = 1221), 'the second Pringles is hidden';
  assert (select active from public.products where id = 652), 'the first Pringles stays';
  assert not (select active from public.products where id = 1052), 'the dearer 9Lives is hidden';
  assert (select active from public.products where id = 880), 'the cheaper 9Lives stays';
  assert not (select active from public.products where id = 2697), 'Beard vape juice is hidden';
  assert (select cat || ' / ' || sub from public.products where id = 927) = 'NOVELTIES / Smoke Accessories', 'the grinder leaves Juices';
  assert (select cat || ' / ' || sub from public.products where id = 2460) = 'MERCHANDISE / Counter Goods', 'the receipt roll leaves Apparel';
  assert (select cat || ' / ' || sub from public.products where id = 675) = 'MERCHANDISE / Apparel', 'Royal thermal stays in Apparel';
  assert (select cat || ' / ' || sub from public.products where id = 1764) = 'TOBACCO / Wraps & Leafs', 'the bud wraps stay in Wraps';
  assert (select name from public.products where id = 2067) = 'Uncle Al''s cream assorted 5 oz, 12 count', 'the 5 oz stays on the Uncle Al''s name';
  assert (select cat || ' / ' || sub from public.products where id = 2067) = 'FOOD STUFF / Cookies', 'and the row is filed with cookies';
  assert (select name from public.products where id = 2677) = 'Ploox X smoke, drink and vape', 'drink and vape stays part of the Ploox name';
  assert (select cat || ' / ' || sub from public.products where id = 2677) = 'NOVELTIES / Disposable Vapes', 'and the row is filed with the vapes';
  assert (select sku from public.products where id = 777) = 'AW-FILE-777', 'the SKU is untouched';
  assert not has_function_privilege('anon', 'public.file_catalog_corrections()', 'execute'), 'visitors cannot run the correction';
end $$;

delete from public.products where id in (777, 839, 1060, 1114, 728, 1221, 652, 1052, 880, 2697, 927, 2460, 675, 1764, 2067, 2677);
