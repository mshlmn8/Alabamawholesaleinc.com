-- Other-category folds (20261202350000). These office rows are not in the
-- seed, so this file inserts them, groups them twice, and removes them.
-- Mike & Ike is not here. Pod Salt, Black Ice, the 33 mm charcoal, Ajax
-- bleach, and the other Bika toy stay separate.

insert into public.products (id, name, brand, cat, sub, sku, variants, variant_axis, variant_images, active, price, img) values
  (1885, 'CN Bika Candy Colorful FUN Assorted 12CT', 'Bika', 'CANDIES', 'Sweets & Gummies', 'AW-P35-1885', '[]'::jsonb, null, '{}'::jsonb, true, 13.99, null),
  (2178, 'CN Bika Candy TOY Colorful Assorted 12CT', 'Bika', 'CANDIES', 'Sweets & Gummies', 'AW-P35-2178', '[]'::jsonb, null, '{}'::jsonb, true, 13.99, null),
  (2390, 'CN Bika Candy TOY Four Wheel CAR 12CT', 'Bika', 'CANDIES', 'Sweets & Gummies', 'AW-P35-2390', '[]'::jsonb, null, '{}'::jsonb, true, 17.99, null),
  (1814, 'Blow Pop 48 count', 'Blow', 'CANDIES', 'Sweets & Gummies', 'AW-P35-1814', '["BLK Cherry","Cherry","Kiwiberry","Sr Apple"]'::jsonb, 'Flavor', '{"Cherry":"p1814-cherry.jpg","Sr Apple":"p1814-sour-apple.jpg"}'::jsonb, true, 8.49, null),
  (1341, 'CN Blow POP Asso.100CT', 'Blow', 'CANDIES', 'Sweets & Gummies', 'AW-P35-1341', '[]'::jsonb, null, '{}'::jsonb, true, 16.99, 'p1341-blow-pop-assorted.jpg'),
  (2079, 'CN Black ICE Blow POP 48CT', 'ICE', 'CANDIES', 'Sweets & Gummies', 'AW-P35-2079', '[]'::jsonb, null, '{}'::jsonb, true, 8.49, null),
  (668, 'CN Bags Trolli', 'Bags', 'CANDIES', 'Sweets & Gummies', 'AW-P35-668', '[]'::jsonb, null, '{}'::jsonb, true, 1.59, null),
  (651, 'CN Trolli 5OZ Bags Assorted', 'Trolli', 'CANDIES', 'Sweets & Gummies', 'AW-P35-651', '[]'::jsonb, null, '{}'::jsonb, true, 1.69, null),
  (738, 'Vinut Drink 24CT', 'Vinut', 'DRINKS & BAGS', 'Juices & Teas', 'AW-P35-738', '[]'::jsonb, null, '{}'::jsonb, true, 29.99, null),
  (1861, 'Vinut Drink 24CT', 'Vinut', 'DRINKS & BAGS', 'Juices & Teas', 'AW-P35-1861', '[]'::jsonb, null, '{}'::jsonb, true, 29.99, null),
  (663, 'Ajax Dish Washing Assorted 14OZ', 'Ajax', 'GROCERY', 'Cleaning', 'AW-P35-663', '[]'::jsonb, null, '{}'::jsonb, true, 1.49, null),
  (1256, 'Ajax Dish Washing Liquied Assorted 14FL OZ', 'Ajax', 'GROCERY', 'Cleaning', 'AW-P35-1256', '[]'::jsonb, null, '{}'::jsonb, true, 1.59, null),
  (1697, 'Ajax Bleach 21OZ', 'Ajax', 'GROCERY', 'Cleaning', 'AW-P35-1697', '[]'::jsonb, null, '{}'::jsonb, true, 1.59, null),
  (1073, 'Doed Lady Speed Stick 2.3OZ', 'Doed', 'GROCERY', 'Personal Care', 'AW-P35-1073', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null),
  (1026, 'Lady Speed Stick 2.3OZ', 'Lady', 'GROCERY', 'Personal Care', 'AW-P35-1026', '[]'::jsonb, null, '{}'::jsonb, true, 2.29, null),
  (1154, 'Top Adalya Hookah Tobacco 250 g', 'TOP', 'NOVELTIES', 'Hookah & Shisha', 'AW-P35-1154', '["English Lord","Love 66"]'::jsonb, 'Flavor', '{}'::jsonb, true, 10.99, null),
  (1169, 'Adalya Hookah Tobacco 250 g', 'TOB', 'NOVELTIES', 'Hookah & Shisha', 'AW-P35-1169', '["Blue Min","Lady Killer"]'::jsonb, 'Flavor', '{}'::jsonb, true, 8.99, null),
  (2082, 'Adalya Hookah Tobacco 50 g 10-pack', 'TOB', 'NOVELTIES', 'Hookah & Shisha', 'AW-P35-2082', '[]'::jsonb, null, '{}'::jsonb, true, 15.99, null),
  (646, 'Hookah Charcoal Coco Nara 20CT', 'Coco Nara', 'NOVELTIES', 'Hookah & Shisha', 'AW-P35-646', '[]'::jsonb, null, '{}'::jsonb, true, 2.75, null),
  (698, 'Hookah Charcoal Coco Nara 60CT', 'Coco Nara', 'NOVELTIES', 'Hookah & Shisha', 'AW-P35-698', '[]'::jsonb, null, '{}'::jsonb, true, 5.49, null),
  (1163, 'Hookah Charcoal Coco Nara 120CT', 'Coco Nara', 'NOVELTIES', 'Hookah & Shisha', 'AW-P35-1163', '[]'::jsonb, null, '{}'::jsonb, true, 8.99, null),
  (1375, 'Coco Nara Charcoal 1KG', 'Coco Nara', 'NOVELTIES', 'Hookah & Shisha', 'AW-P35-1375', '[]'::jsonb, null, '{}'::jsonb, true, 7.99, null),
  (1571, 'Coco Nara Quick Light Small 33MM', 'Coco Nara', 'NOVELTIES', 'Hookah & Shisha', 'AW-P35-1571', '[]'::jsonb, null, '{}'::jsonb, true, 10.99, null),
  (771, 'Red Bull 8.4 oz 24 count', 'Bull', 'DRINKS & BAGS', 'Energy Drinks', 'AW-P35-771', '["Assorted Flavors","Original"]'::jsonb, 'Flavor', '{}'::jsonb, true, 42.99, null),
  (816, 'RED Bull 12oz 24ct', 'Bull', 'DRINKS & BAGS', 'Energy Drinks', 'AW-P35-816', '[]'::jsonb, null, '{}'::jsonb, true, 56.99, 'p143-red-bull-12oz.jpg'),
  (1258, 'RED Bull 16OZ 12CT', 'Bull', 'DRINKS & BAGS', 'Energy Drinks', 'AW-P35-1258', '[]'::jsonb, null, '{}'::jsonb, true, 42.99, null),
  (1070, 'RED Bull 20OZ 12CT', 'Bull', 'DRINKS & BAGS', 'Energy Drinks', 'AW-P35-1070', '[]'::jsonb, null, '{}'::jsonb, true, 52.99, null),
  (953, '12 OZ Minute Maid 24CT', 'Minute', 'DRINKS & BAGS', 'Juices & Teas', 'AW-P35-953', '[]'::jsonb, null, '{}'::jsonb, true, 35.99, null),
  (770, '20 OZ Minute Maid', 'Minute', 'DRINKS & BAGS', 'Juices & Teas', 'AW-P35-770', '[]'::jsonb, null, '{}'::jsonb, true, 33.99, null),
  (683, 'Tropicana Juice 15.2OZ 12CT', 'Tropicana', 'DRINKS & BAGS', 'Juices & Teas', 'AW-P35-683', '[]'::jsonb, null, '{}'::jsonb, true, 18.99, null),
  (734, 'Tropicana Juice 32OZ 12CT', 'Tropicana', 'DRINKS & BAGS', 'Juices & Teas', 'AW-P35-734', '[]'::jsonb, null, '{}'::jsonb, true, 34.99, null),
  (2195, 'CN 3MUSKETEERS REG 36CT', '3M', 'CANDIES', 'Sweets & Gummies', 'AW-P35-2195', '[]'::jsonb, null, '{}'::jsonb, true, 39.99, null),
  (2233, 'CN 3MUSKETEERS King 24CT', '3M', 'CANDIES', 'Sweets & Gummies', 'AW-P35-2233', '[]'::jsonb, null, '{}'::jsonb, true, 48.99, null),
  (1521, 'CN KIT KAT 36CT', 'KIT', 'CANDIES', 'Sweets & Gummies', 'AW-P35-1521', '[]'::jsonb, null, '{}'::jsonb, true, 39.99, null),
  (1538, 'CN KIT KAT King Size 24CT', 'KIT', 'CANDIES', 'Sweets & Gummies', 'AW-P35-1538', '[]'::jsonb, null, '{}'::jsonb, true, 49.99, null),
  (2478, 'CN KIT KAT White 24CT', 'KIT', 'CANDIES', 'Sweets & Gummies', 'AW-P35-2478', '[]'::jsonb, null, '{}'::jsonb, true, 33.99, null),
  (1134, 'CN Snicker REG 48CT', 'Snicker', 'CANDIES', 'Chocolate Bars', 'AW-P35-1134', '[]'::jsonb, null, '{}'::jsonb, true, 59.99, null),
  (1125, 'CN Snicker KS 24CT', 'Snicker', 'CANDIES', 'Chocolate Bars', 'AW-P35-1125', '[]'::jsonb, null, '{}'::jsonb, true, 48.99, null),
  (1905, 'CN Snicker Almond 24CT', 'Snicker', 'CANDIES', 'Chocolate Bars', 'AW-P35-1905', '[]'::jsonb, null, '{}'::jsonb, true, 29.99, null),
  (1675, 'CN Snicker Almond King 24CT', 'Snicker', 'CANDIES', 'Chocolate Bars', 'AW-P35-1675', '[]'::jsonb, null, '{}'::jsonb, true, 48.99, null),
  (1364, 'Hershey 36 count', 'Hershey', 'CANDIES', 'Chocolate Bars', 'AW-P35-1364', '["Almond","Milk"]'::jsonb, 'Flavor', '{}'::jsonb, true, 49.99, null),
  (1319, 'Hershey''s Bar King Size 18 count', 'Hershey', 'CANDIES', 'Chocolate Bars', 'AW-P35-1319', '["Almond","Cookies & Cream","Milk"]'::jsonb, 'Flavor', '{}'::jsonb, true, 44.99, null),
  (1568, 'Skittles 36 count', 'Skittles', 'CANDIES', 'Sweets & Gummies', 'AW-P35-1568', '["Original","Wildberry"]'::jsonb, 'Flavor', '{}'::jsonb, true, 44.99, null),
  (1931, 'Skittles King Size 24 count', 'Skittles', 'CANDIES', 'Sweets & Gummies', 'AW-P35-1931', '["Original","Sour","Sour Wild Berry","Wildberry"]'::jsonb, 'Flavor', '{}'::jsonb, true, 47.99, null),
  (2239, 'CN Skittles Sours 24CT', 'Skittles', 'CANDIES', 'Sweets & Gummies', 'AW-P35-2239', '[]'::jsonb, null, '{}'::jsonb, true, 29.99, null),
  (2251, 'CN M&M Milk Choclate 36 CT', 'M&M', 'CANDIES', 'Sweets & Gummies', 'AW-P35-2251', '[]'::jsonb, null, '{}'::jsonb, true, 43.99, null),
  (1362, 'CN M&M Peanut 48CT', 'M&M', 'CANDIES', 'Sweets & Gummies', 'AW-P35-1362', '[]'::jsonb, null, '{}'::jsonb, true, 59.99, null),
  (1486, 'M&M''s King Size 24 count', 'M&M', 'CANDIES', 'Sweets & Gummies', 'AW-P35-1486', '["Milk Chocolate","Peanut"]'::jsonb, 'Flavor', '{"Peanut":"p1486-mms-peanut.jpg"}'::jsonb, true, 48.99, null),
  (2471, 'CN M&M Peanut Butter KS 24CT', 'M&M', 'CANDIES', 'Sweets & Gummies', 'AW-P35-2471', '[]'::jsonb, null, '{}'::jsonb, true, 38.99, null),
  (1089, 'Pod Salt Air 40K 5 count', 'Pod', 'NOVELTIES', 'Vape Pods', 'AW-P35-1089', '[]'::jsonb, null, '{}'::jsonb, true, 47.50, null),
  (828, 'Pod Salt Hit 40k 18 ml 5 count', 'Pod', 'NOVELTIES', 'Vape Pods', 'AW-P35-828', '[]'::jsonb, null, '{}'::jsonb, true, 57.50, null),
  (933, 'Pod Salt Oonyx Cloudx Disposable 20 ml 5 count', 'Pod', 'NOVELTIES', 'Vape Pods', 'AW-P35-933', '[]'::jsonb, null, '{}'::jsonb, true, 52.50, null),
  (992, 'Glass PEN Asso.Green 36CT', 'Glass', 'NOVELTIES', 'Smoke Accessories', 'AW-P35-992', '[]'::jsonb, null, '{}'::jsonb, true, 4.99, null),
  (1449, 'Glass PEN', 'Glass', 'NOVELTIES', 'Smoke Accessories', 'AW-P35-1449', '[]'::jsonb, null, '{}'::jsonb, true, 4.99, null),
  (2472, 'Single Edge Blade Display 24CT', 'Edge', 'GROCERY', 'Hardware', 'AW-P35-2472', '[]'::jsonb, null, '{}'::jsonb, true, 6.49, null),
  (2087, 'Single Edge Blade Carded 24CT', 'Edge', 'GROCERY', 'Hardware', 'AW-P35-2087', '[]'::jsonb, null, '{}'::jsonb, true, 6.49, null);

select public.group_other_category_products();
select public.group_other_category_products();

do $$ begin
  assert (select name from public.products where id = 1885) = 'Bika Candy', 'bika has the short name';
  assert (select variants from public.products where id = 1885) = '["Colorful Fun","Colorful Toy"]'::jsonb, 'both colorful bika rows are one product';
  assert not (select active from public.products where id = 2178), 'the second bika writing is hidden';
  assert (select active from public.products where id = 2390), 'the bika toy car stays separate';

  assert (select variants from public.products where id = 1814) = '["48 count, BLK Cherry","48 count, Cherry","48 count, Kiwiberry","48 count, Sr Apple","100 count"]'::jsonb, 'the 100 count joins blow pop';
  assert (select variant_images ->> '48 count, Cherry' from public.products where id = 1814) = 'p1814-cherry.jpg', 'the cherry photo follows the renamed flavor';
  assert (select variant_images ->> '100 count' from public.products where id = 1814) = 'p1341-blow-pop-assorted.jpg', 'the 100 count keeps its photo';
  assert (select price from public.product_variant_prices where product_id = 1814 and variant = '100 count') = 16.99, 'the 100 count keeps its price';
  assert (select active from public.products where id = 2079), 'black ice blow pops stay separate';

  assert (select name from public.products where id = 668) = 'Trolli', 'the $1.59 trolli stays';
  assert not exists (select 1 from public.products where id = 651), 'the $1.69 trolli is removed';
  assert (select name from public.products where id = 738) = 'Vinut Drink', 'one vinut drink stays';
  assert not exists (select 1 from public.products where id = 1861), 'the duplicate vinut drink is removed';
  assert (select name from public.products where id = 663) = 'Ajax Dish Liquid', 'the $1.49 ajax stays';
  assert not exists (select 1 from public.products where id = 1256), 'the $1.59 ajax dish liquid is removed';
  assert (select active and name = 'Ajax Bleach 21OZ' from public.products where id = 1697), 'ajax bleach stays separate';

  assert (select variants from public.products where id = 1073) = '["2.3 oz","Larger"]'::jsonb, 'lady speed stick has both sizes';
  assert (select price from public.product_variant_prices where product_id = 1073 and variant = 'Larger') = 2.29, 'the larger stick keeps its price';

  assert (select name from public.products where id = 1154) = 'Adalya Hookah Tobacco 250 g', 'adalya uses the easy name';
  assert (select price from public.products where id = 1154) = 10.99, 'adalya stays at 10.99';
  assert (select variants from public.products where id = 1154) @> '["Lady Killer","English Lord"]'::jsonb, 'the 8.99 flavors join the 10.99 tin';
  assert not exists (select 1 from public.product_variant_prices where product_id = 1154 and variant = 'Lady Killer'), 'those flavors use the 10.99 price';
  assert not exists (select 1 from public.products where id = 1169), 'the 8.99 adalya row is removed';
  assert (select active from public.products where id = 2082), 'the 50 g adalya pack stays separate';

  assert (select variants from public.products where id = 646) = '["20 count","60 count","120 count","1 kg"]'::jsonb, 'the coco nara counts are one product';
  assert (select price from public.product_variant_prices where product_id = 646 and variant = '1 kg') = 7.99, 'the 1 kg keeps its price';
  assert (select active from public.products where id = 1571), 'the 33 mm quick light stays separate';

  assert (select name from public.products where id = 771) = 'Red Bull', 'red bull is one product';
  assert (select variants from public.products where id = 771) = '["8.4 oz, Original","8.4 oz, Assorted","12 oz","16 oz","20 oz"]'::jsonb, 'the red bull sizes are on one page';
  assert (select price from public.product_variant_prices where product_id = 771 and variant = '12 oz') = 56.99, 'the 12 oz keeps its price';
  assert (select variant_images ->> '12 oz' from public.products where id = 771) = 'p143-red-bull-12oz.jpg', 'the 12 oz keeps its photo';
  assert not exists (select 1 from public.product_variant_prices where product_id = 771 and variant = '16 oz'), 'the 16 oz uses the same price as the 8.4 oz';

  assert (select variants from public.products where id = 953) = '["12 oz","20 oz"]'::jsonb, 'minute maid sizes are one product';
  assert (select price from public.product_variant_prices where product_id = 953 and variant = '20 oz') = 33.99, 'the 20 oz keeps its price';
  assert (select variants from public.products where id = 683) = '["15.2 oz","32 oz"]'::jsonb, 'tropicana sizes are one product';

  assert (select variants from public.products where id = 2195) = '["Regular","King Size"]'::jsonb, '3 musketeers regular and king size are one product';
  assert (select price from public.product_variant_prices where product_id = 2195 and variant = 'King Size') = 48.99, 'the king size keeps its price';
  assert (select variants from public.products where id = 1521) = '["Regular","King Size","White"]'::jsonb, 'kit kat regular, king size, and white are one product';
  assert (select price from public.product_variant_prices where product_id = 1521 and variant = 'White') = 33.99, 'white kit kat keeps its price';
  assert (select name from public.products where id = 1134) = 'Snickers', 'snickers is the product name';
  assert (select variants from public.products where id = 1905) = '["Regular","King Size"]'::jsonb, 'snickers almond is its own product';
  assert (select variants from public.products where id = 1364) @> '["36 count, Milk","King Size, Cookies & Cream"]'::jsonb, 'hershey king size joins the bar';
  assert (select price from public.product_variant_prices where product_id = 1364 and variant = 'King Size, Milk') = 44.99, 'the hershey king size keeps its price';
  assert (select variants from public.products where id = 1568) @> '["36 count, Original","King Size, Sour","Sours, 24 count"]'::jsonb, 'skittles king size joins the bag';

  assert (select variants from public.products where id = 2251) = '["36 count","King Size"]'::jsonb, 'm&m milk chocolate includes king size';
  assert (select price from public.product_variant_prices where product_id = 2251 and variant = 'King Size') = 48.99, 'm&m king size keeps its price';
  assert (select variants from public.products where id = 1362) = '["48 count","King Size"]'::jsonb, 'm&m peanut includes king size';
  assert (select variant_images ->> 'King Size' from public.products where id = 1362) = 'p1486-mms-peanut.jpg', 'the peanut king size keeps its photo';
  assert not (select active from public.products where id = 1486), 'the shared m&m king size row is hidden';
  assert (select active and name = 'CN M&M Peanut Butter KS 24CT' from public.products where id = 2471), 'peanut butter m&ms stay their own kind';

  assert (select count(*) from public.products where id in (1089, 828, 933) and active) = 3, 'the three pod salt kinds stay separate';
  assert (select name from public.products where id = 992) = 'Glass Pen', 'the glass pen display stays';
  assert not exists (select 1 from public.products where id = 1449), 'the single glass pen is removed';
  assert (select active and name = 'Single Edge Blade Display 24CT' from public.products where id = 2472), 'the blade display stays';
  assert not exists (select 1 from public.products where id = 2087), 'the carded blades are removed';
end $$;

delete from public.product_variant_prices where product_id in (1814, 1073, 1154, 646, 771, 953, 683, 2195, 1521, 1134, 1905, 1364, 1568, 2251, 1362);
delete from public.products where id in (
  1885, 2178, 2390, 1814, 1341, 2079, 668, 738, 663, 1697, 1073, 1026, 1154, 2082,
  646, 698, 1163, 1375, 1571, 771, 816, 1258, 1070, 953, 770, 683, 734,
  2195, 2233, 1521, 1538, 2478, 1134, 1125, 1905, 1675, 1364, 1319, 1568, 1931, 2239,
  2251, 1362, 1486, 2471, 1089, 828, 933, 992, 2472
);
