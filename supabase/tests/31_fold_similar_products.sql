-- Same product, different writing (20261202310000). These office rows are
-- not in the seed, so this file inserts them, groups them twice, and
-- removes them. A limited Backwood that is not the plain 5-pack stays.

insert into public.products (id, name, brand, cat, sub, sku, variants, variant_axis, active, price) values
  (670, '24/7 100s', 'Assorted', 'TOBACCO', 'Cigarettes', 'AW-P31-670', '["Gold","Menthol","Menthol Gold","Silver"]'::jsonb, 'Variety', true, 28.25),
  (819, '24/7 King', 'Assorted', 'TOBACCO', 'Cigarettes', 'AW-P31-819', '["Gold","Menthol"]'::jsonb, 'Variety', true, 28.25),
  (719, '24/7 Full Flavor 100S 200/10PK', 'Flavor', 'TOBACCO', 'Cigarettes', 'AW-P31-719', '[]'::jsonb, null, true, 28.25),
  (850, '24/7 Full Flavor King 200/10PK', 'Flavor', 'TOBACCO', 'Cigarettes', 'AW-P31-850', '[]'::jsonb, null, true, 28.25),
  (681, 'Swisher Sweets BLK cigarillos', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-681', '["Berry","Wine"]'::jsonb, 'Variety', true, 14.99),
  (661, 'Swisher Sweets Black 15 count 2/$1.49', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-661', '["Cherry","Cream","Grape"]'::jsonb, 'Variety', true, 14.99),
  (621, 'Swisher Sweets Black 2-pack 15 count 2/$1.69', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-621', '["Cherry","Cocoa","Cream","Smooth","Wine"]'::jsonb, 'Variety', true, 18.29),
  (1138, 'CGR SS BLK Cherry Save ON 2 15CT', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-1138', '[]'::jsonb, null, true, 14.59),
  (867, 'CGR SS BLK Grape 2/1.49 30CT', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-867', '[]'::jsonb, null, true, 27.86),
  (742, 'Backwood 5-pack', 'Backwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-742', '["Chocolate","Mild","Russian"]'::jsonb, 'Variety', true, 36.99),
  (987, 'Backwood 8 x 5-pack', 'Backwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-987', '["Banana","Honey"]'::jsonb, 'Variety', true, 36.99),
  (1713, 'Backwood City Addition Limited 5-pack 8 count', 'Backwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-1713', '["Det","Philly"]'::jsonb, 'Variety', true, 37.49),
  (983, 'Backwood 24 count', 'Backwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-983', '["Black Russian","Russia Sing"]'::jsonb, 'Variety', true, 20.99),
  (1430, 'Dutch 2/$1.29', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-1430', '["Berry Fusion"]'::jsonb, 'Variety', true, 25.56),
  (988, 'Dutch 30 count 2/$1.29', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-988', '["Honey","Silver"]'::jsonb, 'Variety', true, 25.56),
  (2666, 'CGR Dutch Master Blue Razz Fusion 2/1.29 30CT', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-2666', '[]'::jsonb, null, true, 25.56),
  (628, 'Swisher Sweets 30 count 2/$1.39', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-628', '["Cream","Grape"]'::jsonb, 'Variety', true, 26.49),
  (1349, 'Swisher Sweets 30 count 2/$1.19', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-1349', '["Cream","Gold","Wild Rush"]'::jsonb, 'Variety', true, 23.26);

select public.group_similar_products();
select public.group_similar_products();

do $$ begin
  assert (select name from public.products where id = 670) = '24/7', '24/7 is one product';
  assert (select variants from public.products where id = 670) = '["100s Gold","100s Menthol","100s Menthol Gold","100s Silver","King Gold","King Menthol","100s Full Flavor","King Full Flavor"]'::jsonb, '24/7 keeps 100s and king size apart';
  assert (select name from public.products where id = 681) = 'Swisher Sweets BLK', 'the BLK name is the short one';
  assert (select variants from public.products where id = 681) = '["Berry","Wine, 15 count","Cherry, 15 count","Cream, 15 count","Grape, 15 count","Cherry, save","Grape, 30 count","Cherry, 2-pack","Cocoa, 2-pack","Cream, 2-pack","Smooth, 2-pack","Wine, 2-pack"]'::jsonb, 'every BLK flavor is on one product';
  assert (select price from public.product_variant_prices where product_id = 681 and variant = 'Cherry, save') = 14.59, 'the save cherry keeps its price';
  assert (select price from public.product_variant_prices where product_id = 681 and variant = 'Grape, 30 count') = 27.86, 'the 30 count grape keeps its price';
  assert (select price from public.product_variant_prices where product_id = 681 and variant = 'Wine, 2-pack') = 18.29, 'the 2-pack keeps its price';
  assert not exists (select 1 from public.product_variant_prices where product_id = 681 and variant = 'Berry'), 'a flavor at the parent price has no extra price';
  assert (select variants from public.products where id = 742) = '["Chocolate","Mild","Russian","Banana","Honey"]'::jsonb, 'the 8 x 5-pack flavors join the 5-pack';
  assert (select active from public.products where id = 1713), 'the city edition stays its own product';
  assert (select name from public.products where id = 983) = 'Backwood 24 single', 'single comes after 24';
  assert (select active from public.products where id = 983), 'the 24 single stays on sale';
  assert (select variants from public.products where id = 1430) = '["Berry Fusion","Honey","Silver","Blue Razz Fusion"]'::jsonb, 'the Dutch 30 count joins the 2/$1.29';
  assert (select name from public.products where id = 628) = 'Swisher Sweets 30 count', 'the 30 count name drops the price';
  assert (select variants from public.products where id = 628) = '["Cream, 2/$1.39","Grape","Cream, 2/$1.19","Gold, 2/$1.19","Wild Rush, 2/$1.19"]'::jsonb, 'both 30 count prices are flavors';
  assert (select price from public.product_variant_prices where product_id = 628 and variant = 'Gold, 2/$1.19') = 23.26, 'the 2/$1.19 price is kept';
  assert (select count(*) from public.products where id in (719, 819, 850, 661, 621, 1138, 867, 987, 988, 2666, 1349) and active) = 0, 'the folded rows are hidden';
end $$;

delete from public.product_variant_prices where product_id in (681, 628);
delete from public.products where id in (670, 819, 719, 850, 681, 661, 621, 1138, 867, 742, 987, 1713, 983, 1430, 988, 2666, 628, 1349);
