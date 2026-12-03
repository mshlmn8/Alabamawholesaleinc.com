-- More checked lines (20261202330000). These office rows are not in the
-- seed, so this file inserts them, groups them twice, and removes them.
-- The Loose Leaf 8 x 5-pack, the Diamond splits, the Metro singles, and the
-- Brain Candy disposable stay.

insert into public.products (id, name, brand, cat, sub, sku, variants, variant_axis, active, price) values
  (796, 'Loose Leaf Wrap 2-pack 20 count $2.99', 'Loose', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-796', '["Natural","Cookies Blueberry Banana"]'::jsonb, 'Variety', true, 31.49),
  (2581, 'CP Loose Leaf Natural Gold Wrap 20CT 2/1.99', 'Loose', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-2581', '[]'::jsonb, null, true, 22.49),
  (745, 'CP Loose Leaf Cookies Cinnamon Milk 20-2PK', 'Loose', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-745', '[]'::jsonb, null, true, 31.49),
  (1112, 'CP Loose Leaf Cookies Blueberry Banana NON-Priced', 'Loose', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-1112', '[]'::jsonb, null, true, 31.49),
  (892, 'Loose Leaf Dream 20 count', 'Loose', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-892', '["Banana","Strawberry"]'::jsonb, 'Variety', true, 31.49),
  (1763, 'Loose Leaf Wrap 8 x 5-pack', 'Loose', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-1763', '["Grape Dream"]'::jsonb, 'Variety', true, 47.67),
  (896, 'CP Loose Leaf Splits Wrap Diamond 2PK 0.99 20CT', 'Loose', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-896', '[]'::jsonb, null, true, 12.99),
  (907, 'Metro Leaf 15 count 3/$1.79', 'Metro', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-907', '["Blue Razz"]'::jsonb, 'Variety', true, 16.49),
  (1333, 'CP Metro Leaf Cherry Bomb 3/179 15CT', 'Metro', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-1333', '[]'::jsonb, null, true, 16.49),
  (792, 'Metro Leaf 20 count 2/$0.99', 'Metro', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-792', '["Natural"]'::jsonb, 'Variety', true, 12.99),
  (2449, 'High Hemp Wraps 25 count', 'High', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-2449', '["Honey"]'::jsonb, 'Variety', true, 12.99),
  (2491, 'CP High Hemp Wraps Pineapple', 'High', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-2491', '[]'::jsonb, null, true, 13.99),
  (2598, 'CGR High Hemp Organic', 'CGR', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-2598', '[]'::jsonb, null, true, 13.99),
  (2490, 'CP High Hemp Bananagoo', 'High', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-2490', '[]'::jsonb, null, true, 13.99),
  (827, 'CP High Hemp Original Flat Wrap 4 / 99C', 'High', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-827', '[]'::jsonb, null, true, 9.99),
  (2038, 'GT Flat Wrap 25 count', 'Flat', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-2038', '["Grape"]'::jsonb, 'Variety', true, 10.89),
  (991, 'Gt Flat Wrap 25 count $0.99', 'Flat', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-991', '["Blueberry"]'::jsonb, 'Variety', true, 11.89),
  (2524, 'CP GT Flat Wrap Chocolate 0.99 25ct', 'Flat', 'TOBACCO', 'Wraps & Leafs', 'AW-P33-2524', '[]'::jsonb, null, true, 11.99),
  (1183, 'Djarum 10/10 count', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P33-1183', '["Black"]'::jsonb, 'Variety', true, 49.49),
  (1416, 'CGR Djarum Special', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P33-1416', '[]'::jsonb, null, true, 49.49),
  (1627, 'CGR Djarum Ultra MENTHOL10/10C', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P33-1627', '[]'::jsonb, null, true, 49.49),
  (1551, 'Brain Candy Pink Lotus Pre-Rolls 2-pack 20 count', 'Brain', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P33-1551', '["White Mystic"]'::jsonb, 'Variety', true, 99.99),
  (1800, 'Brain Candy Pink Lotus PRE-Rolls 2PK 20CT Blueberry Haze', 'Brain', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P33-1800', '[]'::jsonb, null, true, 99.99),
  (1310, 'Brain Candy Pink Lotus Diposable 4 Gram Watermelon Drip', 'Brain', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P33-1310', '[]'::jsonb, null, true, 13.99);

select public.group_more_checked_products();
select public.group_more_checked_products();

do $$ begin
  assert (select name from public.products where id = 796) = 'Loose Leaf 2-pack', 'the loose leaf 2-pack has the short name';
  assert (select variants from public.products where id = 796) = '["Natural","Cookies Blueberry Banana","Natural Gold","Cookies Cinnamon Milk","Banana","Strawberry"]'::jsonb, 'natural gold joins the 2-pack';
  assert (select price from public.product_variant_prices where product_id = 796 and variant = 'Natural Gold') = 22.49, 'natural gold keeps its price';
  assert not exists (select 1 from public.product_variant_prices where product_id = 796 and variant = 'Cookies Cinnamon Milk'), 'a flavor at the 2-pack price has no extra price';
  assert (select active from public.products where id = 1763), 'the 8 x 5-pack stays separate';
  assert (select active from public.products where id = 896), 'the diamond splits stay separate';
  assert (select name from public.products where id = 907) = 'Metro Leaf 3-pack', 'the metro 3-pack has its own name';
  assert (select variants from public.products where id = 907) = '["Blue Razz","Cherry Bomb"]'::jsonb, 'cherry bomb joins the 3-pack';
  assert (select name from public.products where id = 792) = 'Metro Leaf singles' and (select active from public.products where id = 792), 'the metro singles stay their own product';
  assert (select name from public.products where id = 2449) = 'High Hemp Wraps', 'high hemp wraps are one product';
  assert (select variants from public.products where id = 2449) = '["Honey","Pineapple","Organic","Bananagoo","Original"]'::jsonb, 'the high hemp flavors are together';
  assert (select price from public.product_variant_prices where product_id = 2449 and variant = 'Pineapple') = 13.99, 'pineapple keeps its price';
  assert (select price from public.product_variant_prices where product_id = 2449 and variant = 'Original') = 9.99, 'the 99 cent original keeps its price';
  assert (select name from public.products where id = 2038) = 'Good Times Flat Wrap', 'good times flat wraps are one product';
  assert (select variants from public.products where id = 2038) = '["Grape","Blueberry","Chocolate"]'::jsonb, 'the flat wrap flavors are together';
  assert (select price from public.product_variant_prices where product_id = 2038 and variant = 'Blueberry') = 11.89, 'the 99 cent flat wrap keeps its price';
  assert (select price from public.product_variant_prices where product_id = 2038 and variant = 'Chocolate') = 11.99, 'chocolate keeps its price';
  assert (select name from public.products where id = 1183) = 'Djarum', 'djarum is one product';
  assert (select variants from public.products where id = 1183) = '["Black","Special","Ultra Menthol"]'::jsonb, 'special and ultra menthol join djarum';
  assert (select name from public.products where id = 1551) = 'Brain Candy Pre-Rolls', 'the pre-rolls are one product';
  assert (select variants from public.products where id = 1551) = '["White Mystic","Blueberry Haze"]'::jsonb, 'blueberry haze joins the pre-rolls';
  assert (select active from public.products where id = 1310), 'the disposable stays separate';
  assert (select count(*) from public.products where id in (2581, 745, 1112, 892, 1333, 2491, 2598, 2490, 827, 991, 2524, 1416, 1627, 1800) and active) = 0, 'the folded rows are hidden';
end $$;

delete from public.product_variant_prices where product_id in (796, 2449, 2038);
delete from public.products where id in (796, 2581, 745, 1112, 892, 1763, 896, 907, 1333, 792, 2449, 2491, 2598, 2490, 827, 2038, 991, 2524, 1183, 1416, 1627, 1551, 1800, 1310);
