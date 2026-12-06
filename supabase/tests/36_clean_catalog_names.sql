-- Clean product names and brands (20261205120000). These office rows are not in
-- the seed, so this file inserts a few as the office list had them, runs the
-- cleanup twice, and removes them. A row staff renamed is left alone, and a
-- description staff rewrote is kept under the new name.

insert into public.products (id, name, brand, cat, sub, sku, variants, variant_axis, variant_images, active, price, img, description) values
  (624, 'Bluntpower AIR Fresheners Assorted', 'Bluntpower', 'MERCHANDISE', 'Air Fresheners & Incense', 'AW-P36-624', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Bluntpower AIR Fresheners Assorted.'),
  (656, 'Bags Black 1/6 HD', 'Bags', 'GROCERY', 'Bags & Storage', 'AW-P36-656', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Bags Black 1/6 HD.'),
  (632, 'EZ Roll', 'Roll', 'TOBACCO', 'Wraps & Leafs', 'AW-P36-632', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Roll wraps for rolling, packed for the counter.'),
  (1760, 'AWS scales', 'AWS', 'NOVELTIES', 'Smoke Accessories', 'AW-P36-1760', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'AWS Digital Scale BCM-150 X0.01, a small digital scale for the counter.'),
  (857, 'CN TOP Pops Assorted 48CT', 'TOP', 'CANDIES', 'Sweets & Gummies', 'AW-P36-857', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'TOP fine gummed rolling papers, a thin paper sold in the jar and the box.'),
  (622, 'Faygo CAN 12OZ 24CT', 'Faygo', 'DRINKS & BAGS', 'Sodas', 'AW-P36-622', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Faygo soda in cans, the Detroit soda-pop line, including Redpop and Rock & Rye.'),
  (625, 'A name staff typed', 'Seneca', 'TOBACCO', 'Cigarettes', 'AW-P36-625', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Seneca cigarettes in 100s and king-size shorts, a value pack for the licensed counter.'),
  (627, 'Kleenex Toilet Paper Single', 'Kleenex', 'GROCERY', 'Paper & Plastic', 'AW-P36-627', '[]'::jsonb, null, '{}'::jsonb, true, 1.99, null, 'Staff wrote this.');

select public.clean_catalog_names();
select public.clean_catalog_names();

do $$ begin
  assert (select name from public.products where id = 624) = 'Blunt Power air fresheners assorted', 'product 624 has its clean name';
  assert (select brand from public.products where id = 624) = 'Blunt Power', 'product 624 has its brand';
  assert (select description from public.products where id = 624) = 'Blunt Power air fresheners assorted.', 'the description of 624 is changed once, at its opening only';
  assert (select name from public.products where id = 656) = 'Bags black 1/6 HD', 'product 656 has its clean name';
  assert (select brand from public.products where id = 656) = 'Assorted', 'product 656 has its brand';
  assert (select description from public.products where id = 656) = 'Bags black 1/6 HD.', 'the description of 656 is changed once, at its opening only';
  assert (select name from public.products where id = 632) = 'EZ Roll', 'product 632 has its clean name';
  assert (select brand from public.products where id = 632) = 'EZ Roll', 'product 632 has its brand';
  assert (select description from public.products where id = 632) = 'EZ Roll wraps for rolling, packed for the counter.', 'the description of 632 is changed once, at its opening only';
  assert (select name from public.products where id = 1760) = 'AWS scales', 'product 1760 has its clean name';
  assert (select brand from public.products where id = 1760) = 'AWS', 'product 1760 has its brand';
  assert (select description from public.products where id = 1760) = 'AWS scales, a small digital scale for the counter.', 'the description of 1760 is changed once, at its opening only';
  assert (select name from public.products where id = 857) = 'Top Pops assorted 48 count', 'product 857 has its clean name';
  assert (select brand from public.products where id = 857) = 'Top Pops', 'product 857 has its brand';
  assert (select description from public.products where id = 857) = 'Top Pops assorted 48 count.', 'the description of 857 is changed once, at its opening only';
  assert (select name from public.products where id = 622) = 'Faygo cans 12 oz, 24 count', 'product 622 has its clean name';
  assert (select brand from public.products where id = 622) = 'Faygo', 'product 622 has its brand';
  assert (select description from public.products where id = 622) = 'Faygo soda in cans, the Detroit soda-pop line, including Redpop and Rock & Rye.', 'the description of 622 is changed once, at its opening only';
  assert (select name from public.products where id = 625) = 'A name staff typed', 'a name staff edited is kept';
  assert (select brand from public.products where id = 625) = 'Seneca', 'and so is its brand';
  assert (select description from public.products where id = 625) = 'Seneca cigarettes in 100s and king-size shorts, a value pack for the licensed counter.', 'and its description';
  assert (select name from public.products where id = 627) = 'Kleenex toilet paper single', 'a row with a rewritten description still gets its clean name';
  assert (select description from public.products where id = 627) = 'Staff wrote this.', 'and keeps the description staff wrote';
  assert not has_function_privilege('anon', 'public.clean_catalog_names()', 'execute'), 'visitors cannot run the cleanup';
end $$;

delete from public.products where id in (624, 656, 632, 1760, 857, 622, 625, 627);
