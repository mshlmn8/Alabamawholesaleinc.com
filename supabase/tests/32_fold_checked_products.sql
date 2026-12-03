-- The lines the owner checked (20261202320000). These office rows are not
-- in the seed, so this file inserts them, groups them twice, and removes
-- them. The True Wraps 2-pack, the 4 Kings 4/$1.29 line, and Game Mini stay.

insert into public.products (id, name, brand, cat, sub, sku, variants, variant_axis, active, price) values
  (742, 'Backwood 5-pack', 'Backwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-742', '["Chocolate"]'::jsonb, 'Variety', true, 36.99),
  (2068, 'CGR Backwood Dark Stout', 'Backwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2068', '[]'::jsonb, null, true, 36.99),
  (1713, 'Backwood City Addition Limited 5-pack 8 count', 'Backwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1713', '["Det","Philly"]'::jsonb, 'Variety', true, 37.49),
  (1128, 'True Wraps Backwood 16 count 5-pack', 'Backwoods', 'TOBACCO', 'Wraps & Leafs', 'AW-P32-1128', '["Aromatic"]'::jsonb, 'Variety', true, 77.99),
  (1238, 'CP True Wraps BY Backwoods Original 16-5PK', 'Backwoods', 'TOBACCO', 'Wraps & Leafs', 'AW-P32-1238', '[]'::jsonb, null, true, 77.99),
  (1358, 'True Wraps By Backwoods 2-pack 12 count', 'Backwoods', 'TOBACCO', 'Wraps & Leafs', 'AW-P32-1358', '["Original"]'::jsonb, 'Variety', true, 25.99),
  (2616, 'CGR SS Foil Black 99C 30CT', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2616', '[]'::jsonb, null, true, 18.82),
  (804, 'Swisher Sweets Leaf Wrap 10 count 3/$2.99', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-804', '["Russian Cream"]'::jsonb, 'Variety', true, 21.49),
  (756, 'CGR SS Leaf Wrap Oringinal 9/2.99 10CT', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-756', '[]'::jsonb, null, true, 21.49),
  (900, 'Swisher Sweets Leaf Wrap 3-pack 10 count $2.79', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-900', '["Peach"]'::jsonb, 'Variety', true, 18.99),
  (1264, 'CGR SS Leaf Russian Cream 3/2.79 10CT', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1264', '[]'::jsonb, null, true, 18.99),
  (2623, 'CGR SS Leaf Cognac 3PK 10CT', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2623', '[]'::jsonb, null, true, 19.65),
  (1862, 'CGR SS Leaf Dark Stout 3/2.49 15CT', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1862', '[]'::jsonb, null, true, 16.75),
  (2352, 'CGR SS Leaf Green TIN 4PK 5CT', 'Swisher Sweets', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2352', '[]'::jsonb, null, true, 14.19),
  (1087, '4 Kings Wraps 30 count', '4K''s', 'TOBACCO', 'Wraps & Leafs', 'AW-P32-1087', '["Blacksweet"]'::jsonb, 'Variety', true, 19.99),
  (711, '4 Kings Wraps 30-pack 4 count', '4K''s', 'TOBACCO', 'Wraps & Leafs', 'AW-P32-711', '["Blueberry"]'::jsonb, 'Variety', true, 19.99),
  (835, '4 Kings Wraps 30-pack 4/$0.99', '4K''s', 'TOBACCO', 'Wraps & Leafs', 'AW-P32-835', '["Peach"]'::jsonb, 'Variety', true, 19.99),
  (942, '4K Wrap 30 count', '4K''s', 'TOBACCO', 'Wraps & Leafs', 'AW-P32-942', '["Diamond"]'::jsonb, 'Variety', true, 19.99),
  (970, 'CP 4K Waps Fruit Punch 30CT', '4K''s', 'TOBACCO', 'Wraps & Leafs', 'AW-P32-970', '[]'::jsonb, null, true, 19.99),
  (648, 'CP 4KINGS Wraps Diamond 30PK 2CT', '4K''s', 'TOBACCO', 'Wraps & Leafs', 'AW-P32-648', '[]'::jsonb, null, true, 19.99),
  (1023, '4 Kings Wraps 30-pack 4/$1.29', '4K''s', 'TOBACCO', 'Wraps & Leafs', 'AW-P32-1023', '["Fruit Punch"]'::jsonb, 'Variety', true, 20.99),
  (642, '4K 15 count 4/$1.29', '4K''s', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-642', '["Diamond","Mango"]'::jsonb, 'Variety', true, 10.96),
  (824, '4K 15 count 4/$1.39', '4K''s', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-824', '["Diamond","Black Sweet"]'::jsonb, 'Variety', true, 11.49),
  (2351, 'CGR 4K Black Peach 4/1.19 15CT', '4K''s', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2351', '[]'::jsonb, null, true, 10.29),
  (1195, 'CGR 4K Watermelon 3/1.19 15-4PK', '4K''s', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1195', '[]'::jsonb, null, true, 10.29),
  (1157, 'Optimo 30 count 2/$1.29', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1157', '["Blue","Diamond"]'::jsonb, 'Variety', true, 24.99),
  (2605, 'Optimo 2/99', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2605', '["Diamond","Sweet"]'::jsonb, 'Variety', true, 18.96),
  (640, 'Game 30 count 2/$1.29', 'Game', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-640', '["Blue"]'::jsonb, 'Variety', true, 24.99),
  (1642, 'CGR Game White Peach 2/.129 30CT', 'Game', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1642', '[]'::jsonb, null, true, 24.99),
  (689, 'Game Mini 15 count 3/$1.29', 'Game', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-689', '["Sweet"]'::jsonb, 'Variety', true, 12.99),
  (1655, 'Game Leaf 3-pack $2.19', 'Game', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1655', '["Cognac"]'::jsonb, 'Variety', true, 14.19),
  (2135, 'CGR Game Leaf Natural 3PACK 2.19$', 'Game', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2135', '[]'::jsonb, null, true, 14.19),
  (918, 'Garcia Vega 2/$1.49', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-918', '["Brown"]'::jsonb, 'Variety', true, 13.96),
  (710, 'CGR Garcia Vega Green 2/1.49 15CT', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-710', '[]'::jsonb, null, true, 13.96),
  (1002, 'Hemparillo 15 count 4/$0.99', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1002', '["Naked"]'::jsonb, 'Variety', true, 8.99),
  (1831, 'CGR Hemparillo Berries 15CT', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1831', '[]'::jsonb, null, true, 8.99),
  (1768, 'Dogg Woods By Snoop Dogg 2-15ct', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1768', '["Honey"]'::jsonb, 'Variety', true, 18.99),
  (2416, 'CGR Dogg Woods BY Snoop Dark Leaf 2-15CT', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2416', '[]'::jsonb, null, true, 18.99),
  (1938, 'Cheyenne', 'CGR', 'TOBACCO', 'Cigarettes', 'AW-P32-1938', '["Peach"]'::jsonb, 'Variety', true, 13.59),
  (1517, 'Cheyenne 100/10 count', 'CGR', 'TOBACCO', 'Cigarettes', 'AW-P32-1517', '["Cherry","Ff"]'::jsonb, 'Variety', true, 13.89),
  (2271, 'Supreme 15 count 5/$1.49', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2271', '["Blue"]'::jsonb, 'Variety', true, 10.99),
  (2606, 'CGR Supreme Natural 5/.99 15CT', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2606', '[]'::jsonb, null, true, 10.99),
  (1346, 'CGR Supreme 5/1.49 Green HAZE15CT', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1346', '[]'::jsonb, null, true, 11.49),
  (2526, 'CGR Supreme Palma V 5/.99 15CT', 'CGR', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-2526', '[]'::jsonb, null, true, 8.49),
  (949, 'Slapwood 10 x 5-pack', 'Slapwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-949', '["Natural"]'::jsonb, 'Variety', true, 39.99),
  (893, 'Slapwoods 10 x 5-pack', 'Slapwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-893', '["Russian Cream"]'::jsonb, 'Variety', true, 39.99),
  (629, 'Slapwood Singles 20 count', 'Slapwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-629', '["Dubai Chocolate","Natural"]'::jsonb, 'Variety', true, 12.99),
  (1245, 'Slapwoods Singles $1.39 20 count', 'Slapwoods', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-1245', '["Dubai Chocolate","Dark Edition"]'::jsonb, 'Variety', true, 15.99),
  (695, 'Little Havana Leaf 20 count 2/$1.99', 'Little', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-695', '["Yellow"]'::jsonb, 'Variety', true, 23.99),
  (895, 'Little Havana Leaf 8 20 count 2/$1.99', 'Little', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P32-895', '["Mile","Miles"]'::jsonb, 'Variety', true, 23.99);

select public.group_checked_products();
select public.group_checked_products();

do $$ begin
  assert (select variants from public.products where id = 742) = '["Chocolate","Dark Stout","Det","Philly"]'::jsonb, 'dark stout and the city edition join the 5-pack';
  assert (select price from public.product_variant_prices where product_id = 742 and variant = 'Philly') = 37.49, 'the city edition keeps its price';
  assert not exists (select 1 from public.product_variant_prices where product_id = 742 and variant = 'Dark Stout'), 'dark stout is the 5-pack price';
  assert (select name from public.products where id = 1128) = 'True Wraps 5-pack', 'the true wraps 5-pack has the short name';
  assert (select variants from public.products where id = 1128) = '["Aromatic","Original"]'::jsonb, 'the two 5-pack writings are one product';
  assert (select active from public.products where id = 1358), 'the true wraps 2-pack stays separate';
  assert not exists (select 1 from public.products where id = 2616), 'the foil 99 cent row is removed';
  assert (select name from public.products where id = 804) = 'Swisher Sweets Leaf Wrap', 'the leaf wrap name drops the deal';
  assert (select variants from public.products where id = 804) = '["Russian Cream","Original","Cognac","Dark Stout","Green tin"]'::jsonb, 'the separate leaf wraps join the leaf wrap';
  assert (select variants from public.products where id = 900) = '["Peach","Russian Cream"]'::jsonb, 'the $2.79 russian cream joins that leaf wrap';
  assert (select price from public.product_variant_prices where product_id = 804 and variant = 'Cognac') = 19.65, 'cognac keeps its price';
  assert (select price from public.product_variant_prices where product_id = 804 and variant = 'Green tin') = 14.19, 'the green tin keeps its price';
  assert (select name from public.products where id = 1087) = '4 Kings Wraps', '4 kings wraps uses the short name';
  assert (select variants from public.products where id = 1087) = '["Blacksweet","Blueberry","Peach","Diamond","Fruit Punch"]'::jsonb, 'the $19.99 4 kings wraps are one product';
  assert (select active and name = '4 Kings Wraps 30-pack 4/$1.29' from public.products where id = 1023), 'the 4/$1.29 wraps stay separate';
  assert (select name from public.products where id = 642) = '4K 15 count', '4k 15 count drops the deal from its name';
  assert (select variants from public.products where id = 642) = '["Diamond, 4/$1.29","Mango, 4/$1.29","Diamond, 4/$1.39","Black Sweet","Black Peach","Watermelon, 3/$1.19"]'::jsonb, '4k 15 count keeps each deal';
  assert (select price from public.product_variant_prices where product_id = 642 and variant = 'Diamond, 4/$1.39') = 11.49, 'the $1.39 diamond keeps its price';
  assert (select price from public.product_variant_prices where product_id = 642 and variant = 'Black Peach') = 10.29, 'black peach keeps its price';
  assert (select name from public.products where id = 1157) = 'Optimo', 'optimo is one product';
  assert (select variants from public.products where id = 1157) = '["Blue","Diamond, 30 count","Diamond, 2/99¢","Sweet, 2/99¢"]'::jsonb, 'optimo keeps the two prices apart';
  assert (select price from public.product_variant_prices where product_id = 1157 and variant = 'Sweet, 2/99¢') = 18.96, 'the 2/99 cent sweet keeps its price';
  assert (select name from public.products where id = 640) = 'Game 30 count', 'game 30 count is one product';
  assert (select variants from public.products where id = 640) = '["Blue","White Peach"]'::jsonb, 'white peach joins the 30 count';
  assert (select active from public.products where id = 689), 'game mini stays separate';
  assert (select name from public.products where id = 1655) = 'Game Leaf', 'game leaf is its own product';
  assert (select variants from public.products where id = 1655) = '["Cognac","Natural"]'::jsonb, 'natural joins game leaf';
  assert (select name from public.products where id = 918) = 'Garcia Vega' and (select variants from public.products where id = 918) = '["Brown","Green"]'::jsonb, 'garcia vega green joins garcia vega';
  assert (select name from public.products where id = 1002) = 'Hemparillo' and (select variants from public.products where id = 1002) = '["Naked","Berries"]'::jsonb, 'berries joins hemparillo';
  assert (select name from public.products where id = 1768) = 'Dogg Woods' and (select variants from public.products where id = 1768) = '["Honey","Dark Leaf"]'::jsonb, 'the dogg woods spellings are one product';
  assert (select variants from public.products where id = 1938) = '["Peach","100s Cherry","100s Full Flavor"]'::jsonb, 'cheyenne 100s join cheyenne';
  assert (select price from public.product_variant_prices where product_id = 1938 and variant = '100s Cherry') = 13.89, 'the 100s keep their price';
  assert (select name from public.products where id = 2271) = 'Supreme', 'supreme is one product';
  assert (select variants from public.products where id = 2271) = '["Blue","Natural","Green Haze","Palma"]'::jsonb, 'the supreme 15 counts join supreme';
  assert (select price from public.product_variant_prices where product_id = 2271 and variant = 'Palma') = 8.49, 'palma keeps its price';
  assert (select price from public.product_variant_prices where product_id = 2271 and variant = 'Green Haze') = 11.49, 'green haze keeps its price';
  assert (select name from public.products where id = 949) = 'Slapwoods 5-pack', 'the slapwoods 5-packs are one product';
  assert (select variants from public.products where id = 949) = '["Natural","Russian Cream"]'::jsonb, 'both 5-pack spellings are on it';
  assert (select name from public.products where id = 629) = 'Slapwoods singles', 'the singles are their own product';
  assert (select variants from public.products where id = 629) = '["Dubai Chocolate, 20 count","Natural","Dark Edition, $1.39","Dubai Chocolate, $1.39"]'::jsonb, 'the singles keep both prices';
  assert (select price from public.product_variant_prices where product_id = 629 and variant = 'Dark Edition, $1.39') = 15.99, 'the $1.39 single keeps its price';
  assert (select name from public.products where id = 695) = 'Little Havana Leaf', 'little havana leaf is one product';
  assert (select variants from public.products where id = 695) = '["Yellow","Mile","Miles"]'::jsonb, 'both little havana counts are on it';
  assert (select count(*) from public.products where id in (2068, 1713, 1238, 756, 1264, 2623, 1862, 2352, 711, 835, 942, 970, 648, 824, 2351, 1195, 2605, 1642, 2135, 710, 1831, 2416, 1517, 2606, 1346, 2526, 893, 1245, 895) and active) = 0, 'the folded rows are hidden';
end $$;

delete from public.product_variant_prices where product_id in (742, 804, 642, 1157, 1938, 2271, 629);
delete from public.products where id in (742, 2068, 1713, 1128, 1238, 1358, 804, 756, 900, 1264, 2623, 1862, 2352, 1087, 711, 835, 942, 970, 648, 1023, 642, 824, 2351, 1195, 1157, 2605, 640, 1642, 689, 1655, 2135, 918, 710, 1002, 1831, 1768, 2416, 1938, 1517, 2271, 2606, 1346, 2526, 949, 893, 629, 1245, 695, 895);
