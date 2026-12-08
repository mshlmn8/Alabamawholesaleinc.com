-- Shelves, spellings and register lines (December 2026, owner's answers).
--
-- Express Gear is the spelling for every cable and charger that said
-- Xpress Gear. Sumthin'sweet is the spelling for both lump candies, and
-- both sit in Candies, Sweets & Gummies.
--
-- Code-only counter lines (Discount, P4, P5, P10 through P18, MP10), the
-- second Pringles 6.38 oz (item 13309), the dearer 9Lives (item 2357) and
-- Beard vape juice are hidden. The row stays, so an old order still has
-- its name. A row staff already renamed is left alone.
--
-- Shelves move only while the row is still on the old shelf. Prices, SKUs,
-- item numbers and photos are not touched. Royal thermal stays in Apparel.
-- RAW Bud Wraps 2 cones per tube stays in Wraps & Leafs. The five lines
-- under legal review are not reworded; Zoma Zenergy tablets move to
-- OTC & Health, and Trojan Magnum Raw moves to Adult Wellness, with the
-- words they already have.
--
-- Running this again changes nothing.
--
-- Reverse, while these are still the values this file wrote: put Xpress
-- Gear back in the name, brand and description of ids 777, 839, 1255, 1451,
-- 1540, 1597, 1598, 1787 and 2375; put Smthin'sweet back on id 1060 and
-- Sumtin'sweet, Merchandise, Counter Goods back on id 1114; set active
-- true on the hidden ids; and set each shelf row back to the old cat and
-- sub in the values list below.

create or replace function public.file_catalog_corrections()
returns void
language plpgsql
as $fn$
begin
  update public.products set
    name = replace(name, 'Xpress Gear', 'Express Gear'),
    brand = 'Express Gear',
    description = replace(description, 'Xpress Gear', 'Express Gear')
  where id in (777, 839, 1255, 1451, 1540, 1597, 1598, 1787, 2375)
    and brand = 'Xpress Gear'
    and name like 'Xpress Gear%';

  update public.products set
    name = 'Sumthin''sweet cherry lumps 2 lb',
    brand = 'Sumthin''sweet',
    description = replace(description, 'Smthin''sweet', 'Sumthin''sweet')
  where id = 1060
    and name = 'Smthin''sweet cherry lumps 2 lb'
    and brand = 'Smthin''sweet';

  update public.products set
    name = 'Sumthin''sweet mint lumps 2 lb',
    brand = 'Sumthin''sweet',
    cat = 'CANDIES',
    sub = 'Sweets & Gummies',
    description = replace(description, 'Sumtin''sweet', 'Sumthin''sweet')
  where id = 1114
    and name = 'Sumtin''sweet mint lumps 2 lb'
    and brand = 'Sumtin''sweet'
    and cat = 'MERCHANDISE'
    and sub = 'Counter Goods';

  update public.products p set active = false
  from (values
    (2630, 'Discount'),
    (728, 'P10'),
    (763, 'P11'),
    (994, 'P12'),
    (853, 'P13'),
    (934, 'P14'),
    (1013, 'P15'),
    (1906, 'P16'),
    (2432, 'P17'),
    (2433, 'P18'),
    (2037, 'MP10'),
    (2031, 'P4'),
    (1725, 'P5'),
    (1221, 'Pringles 6.38 oz'),
    (1052, '9Lives cat food assorted 5.5 oz'),
    (2697, 'Beard vape juice style cheesecake strawberries 30 ml')
  ) as v(id, old_name)
  where p.id = v.id and p.name = v.old_name and p.active;

  update public.products p set cat = v.new_cat, sub = v.new_sub
  from (values
    (2460, 'MERCHANDISE', 'Apparel', 'MERCHANDISE', 'Counter Goods'),
    (2509, 'MERCHANDISE', 'Apparel', 'MERCHANDISE', 'Counter Goods'),
    (927, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (1015, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (1021, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (1307, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (1501, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (1772, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (1870, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (1968, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (1979, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (1989, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (2303, 'DRINKS & BAGS', 'Juices & Teas', 'NOVELTIES', 'Smoke Accessories'),
    (1241, 'GROCERY', 'Personal Care', 'NOVELTIES', 'Smoke Accessories'),
    (1028, 'TOBACCO', 'Papers & Cones', 'MOTOR OIL', 'Auto Accessories'),
    (1425, 'TOBACCO', 'Tubes & Filters', 'MOTOR OIL', 'Auto Accessories'),
    (1031, 'MERCHANDISE', 'Counter Goods', 'MOTOR OIL', 'Auto Accessories'),
    (2110, 'MERCHANDISE', 'Counter Goods', 'MOTOR OIL', 'Auto Accessories'),
    (717, 'TOBACCO', 'Tubes & Filters', 'GROCERY', 'Personal Care'),
    (1159, 'TOBACCO', 'Tubes & Filters', 'GROCERY', 'Personal Care'),
    (1707, 'TOBACCO', 'Tubes & Filters', 'CANDIES', 'Sweets & Gummies'),
    (1736, 'TOBACCO', 'Tubes & Filters', 'CANDIES', 'Gum & Mints'),
    (1731, 'TOBACCO', 'Tubes & Filters', 'TOBACCO', 'Cigars & Cigarillos'),
    (1942, 'TOBACCO', 'Tubes & Filters', 'TOBACCO', 'Cigars & Cigarillos'),
    (2492, 'TOBACCO', 'Tubes & Filters', 'TOBACCO', 'Cigars & Cigarillos'),
    (2311, 'TOBACCO', 'Tubes & Filters', 'NOVELTIES', 'Smoke Accessories'),
    (2418, 'TOBACCO', 'Tubes & Filters', 'NOVELTIES', 'Smoke Accessories'),
    (1175, 'TOBACCO', 'Papers & Cones', 'MERCHANDISE', 'Adult Wellness'),
    (1711, 'CANDIES', 'Sweets & Gummies', 'TOBACCO', 'Papers & Cones'),
    (672, 'DRINKS & BAGS', 'Juices & Teas', 'CANDIES', 'Sweets & Gummies'),
    (1494, 'DRINKS & BAGS', 'Juices & Teas', 'CANDIES', 'Gum & Mints'),
    (1743, 'DRINKS & BAGS', 'Juices & Teas', 'CANDIES', 'Sweets & Gummies'),
    (1581, 'DRINKS & BAGS', 'Juices & Teas', 'GROCERY', 'Other Grocery'),
    (785, 'DRINKS & BAGS', 'Sodas', 'FOOD STUFF', 'Cooking Basics'),
    (1185, 'DRINKS & BAGS', 'Sodas', 'FOOD STUFF', 'Cooking Basics'),
    (882, 'CANDIES', 'Gum & Mints', 'DRINKS & BAGS', 'Juices & Teas'),
    (1386, 'CANDIES', 'Chocolate Bars', 'DRINKS & BAGS', 'Juices & Teas'),
    (1421, 'FOOD STUFF', 'Cookies', 'CANDIES', 'Chocolate Bars'),
    (1871, 'FOOD STUFF', 'Chips & Crackers', 'FOOD STUFF', 'Cookies'),
    (2238, 'FOOD STUFF', 'Chips & Crackers', 'FOOD STUFF', 'Cookies'),
    (1914, 'FOOD STUFF', 'Cookies', 'FOOD STUFF', 'Chips & Crackers'),
    (2464, 'FOOD STUFF', 'Cooking Basics', 'FOOD STUFF', 'Cookies'),
    (2618, 'FOOD STUFF', 'Cooking Basics', 'FOOD STUFF', 'Cookies'),
    (1215, 'MERCHANDISE', 'Apparel', 'GROCERY', 'Bags & Storage'),
    (2317, 'MERCHANDISE', 'Counter Goods', 'MERCHANDISE', 'Apparel'),
    (2445, 'MERCHANDISE', 'Counter Goods', 'GROCERY', 'Cleaning'),
    (2246, 'MERCHANDISE', 'Counter Goods', 'GROCERY', 'Cleaning'),
    (2615, 'MERCHANDISE', 'Counter Goods', 'GROCERY', 'Paper & Plastic'),
    (1593, 'MERCHANDISE', 'Counter Goods', 'GROCERY', 'Other Grocery'),
    (2217, 'MERCHANDISE', 'Counter Goods', 'GROCERY', 'Other Grocery'),
    (1470, 'MERCHANDISE', 'Counter Goods', 'FOOD STUFF', 'Quick Meals'),
    (2045, 'MERCHANDISE', 'Counter Goods', 'FOOD STUFF', 'Quick Meals'),
    (2174, 'MERCHANDISE', 'Counter Goods', 'FOOD STUFF', 'Quick Meals'),
    (2392, 'MERCHANDISE', 'Counter Goods', 'FOOD STUFF', 'Quick Meals'),
    (1091, 'MERCHANDISE', 'Counter Goods', 'FOOD STUFF', 'Cooking Basics'),
    (1106, 'MERCHANDISE', 'Counter Goods', 'DRINKS & BAGS', 'Juices & Teas'),
    (2096, 'MERCHANDISE', 'Counter Goods', 'DRINKS & BAGS', 'Juices & Teas'),
    (1251, 'MERCHANDISE', 'Counter Goods', 'NOVELTIES', 'Smoke Accessories'),
    (2100, 'MERCHANDISE', 'Counter Goods', 'MERCHANDISE', 'Lighters & Torches'),
    (800, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (894, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1019, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1053, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1282, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1291, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1295, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1590, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1591, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1647, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1688, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1703, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1820, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1876, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1877, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1963, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1970, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (1988, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2081, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2108, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2116, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2134, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2143, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2145, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2146, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2180, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2191, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2270, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2290, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2304, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2314, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2315, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2328, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2336, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2354, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2383, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2395, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2499, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2521, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2586, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2602, 'TOBACCO', 'Wraps & Leafs', 'TOBACCO', 'Papers & Cones'),
    (2067, 'MERCHANDISE', 'Counter Goods', 'FOOD STUFF', 'Cookies'),
    (1109, 'MERCHANDISE', 'Counter Goods', 'FOOD STUFF', 'Quick Meals'),
    (861, 'MERCHANDISE', 'Counter Goods', 'DRINKS & BAGS', 'Juices & Teas'),
    (2484, 'MERCHANDISE', 'Counter Goods', 'GROCERY', 'Personal Care'),
    (2448, 'MERCHANDISE', 'Counter Goods', 'MERCHANDISE', 'Apparel'),
    (2132, 'MERCHANDISE', 'Counter Goods', 'NOVELTIES', 'Hookah & Shisha'),
    (2677, 'MERCHANDISE', 'Counter Goods', 'NOVELTIES', 'Disposable Vapes'),
    (2193, 'DRINKS & BAGS', 'Energy Drinks', 'MERCHANDISE', 'OTC & Health'),
    (2593, 'DRINKS & BAGS', 'Energy Drinks', 'MERCHANDISE', 'OTC & Health'),
    (2617, 'DRINKS & BAGS', 'Energy Drinks', 'MERCHANDISE', 'OTC & Health')
  ) as v(id, old_cat, old_sub, new_cat, new_sub)
  where p.id = v.id and p.cat = v.old_cat and p.sub = v.old_sub;
end
$fn$;

revoke all on function public.file_catalog_corrections() from public, anon, authenticated;

select public.file_catalog_corrections();
