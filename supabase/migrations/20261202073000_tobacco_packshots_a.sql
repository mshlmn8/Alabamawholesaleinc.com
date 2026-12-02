-- Tobacco packshots, first half (2026-12-02). Data only. A row changes only while img is still null.
update public.products p
   set img = v.new_img,
       variant_images = case when v.images = '{}'::jsonb then p.variant_images else v.images end,
       updated_at = now()
  from (values
    (640, 'p640-game-30-count-2-1-29.png', jsonb_build_object('Black Cherry (10019)', 'p640-game-30-count-2-1-29.png', 'Black Sweet (9966)', 'p640-black-sweet.png', 'Blue (9918)', 'p640-blue.png', 'Diamond (9859)', 'p640-diamond.png', 'Grape (10018)', 'p640-grape.png', 'Green (9861)', 'p640-green.png', 'Honey (9919)', 'p640-honey.png', 'Mango (10510)', 'p640-mango.png', 'Pacific Nectar (13564)', 'p640-pacific-nectar.png', 'Pineapple (9980)', 'p640-pineapple.png', 'Red (9971)', 'p640-red.png', 'Silver (9860)', 'p640-silver.png', 'White Grape (10080)', 'p640-white-grape.png')),
    (648, 'p648-cp-4kings-wraps-diamond-30pk-2ct.jpg', '{}'::jsonb),
    (700, 'p700-wild-hemp-wraps-natural-4-99-20ct.jpg', '{}'::jsonb),
    (711, 'p711-4-kings-wraps-30-pack-4-count.jpg', jsonb_build_object('Blueberry (7331)', 'p711-4-kings-wraps-30-pack-4-count.jpg', 'Green Sweet (10213)', 'p711-green-sweet.jpg', 'Sweet Delicious (7327)', 'p711-sweet-delicious.jpg', 'Watermelon (7328)', 'p711-watermelon.jpg')),
    (745, 'p745-cp-loose-leaf-cookies-cinnamon-milk.jpg', '{}'::jsonb),
    (756, 'p756-cgr-ss-leaf-wrap-oringinal-9-2-99-10.jpg', '{}'::jsonb),
    (804, 'p804-swisher-sweets-leaf-wrap-10-count-3.jpg', jsonb_build_object('Blue Raspberry (13230)', 'p804-swisher-sweets-leaf-wrap-10-count-3.jpg', 'Dark (13231)', 'p804-dark.jpg', 'Irish Cream (13682)', 'p804-irish-cream.jpg', 'Russian Cream (12848)', 'p804-russian-cream.jpg', 'Smooth (13229)', 'p804-smooth.jpg')),
    (824, 'p824-4k-15-count-4-1-39.jpg', jsonb_build_object('Black Sweet (13030)', 'p824-4k-15-count-4-1-39.jpg', 'Diamond (13726)', 'p824-diamond.jpg', 'Green Sweet (13604)', 'p824-green-sweet.jpg', 'Mango (13232)', 'p824-mango.jpg', 'Napa Grape (13305)', 'p824-napa-grape.jpg', 'Sweet Delicious (13029)', 'p824-sweet-delicious.jpg')),
    (855, 'p855-grabba-leaf-brwon-small-25ct.png', '{}'::jsonb),
    (892, 'p892-loose-leaf-dream-20-count.jpg', jsonb_build_object('Banana (11888)', 'p892-loose-leaf-dream-20-count.jpg', 'Strawberry (11832)', 'p892-strawberry.jpg')),
    (894, 'p894-cp-job-1-5-24ct.jpg', '{}'::jsonb),
    (896, 'p896-cp-loose-leaf-splits-wrap-diamond-2p.jpg', '{}'::jsonb),
    (900, 'p900-swisher-sweets-leaf-wrap-3-pack-10-c.jpg', jsonb_build_object('Irish Cream (8570)', 'p900-swisher-sweets-leaf-wrap-3-pack-10-c.jpg')),
    (915, 'p915-grabba-leaf-whole-leaf-box-10ct.png', '{}'::jsonb),
    (920, 'p920-camo-natural-wrap-15-count-5-1-85.jpg', jsonb_build_object('Blueberry (12042)', 'p920-camo-natural-wrap-15-count-5-1-85.jpg', 'Honey (12045)', 'p920-honey.jpg', 'Natural (12027)', 'p920-natural.jpg', 'Russian Cream (12041)', 'p920-russian-cream.jpg', 'Strawberry (12039)', 'p920-strawberry.jpg', 'Watermelon (12043)', 'p920-watermelon.jpg')),
    (942, 'p942-4k-wrap-30-count.jpg', jsonb_build_object('Diamond (11181)', 'p942-4k-wrap-30-count.jpg')),
    (991, 'p991-gt-flat-wrap-25-count-0-99.jpg', jsonb_build_object('Blueberry (11796)', 'p991-gt-flat-wrap-25-count-0-99.jpg', 'Fruit Punch (11795)', 'p991-fruit-punch.jpg', 'Natrual (11794)', 'p991-natrual.jpg', 'Strawberry Kiwi (12231)', 'p991-strawberry-kiwi.jpg', 'Watermelon (2112)', 'p991-watermelon.jpg')),
    (998, 'p998-camo-hemp-wrap-25-count.jpg', jsonb_build_object('Banana Custard (13722)', 'p998-camo-hemp-wrap-25-count.jpg', 'Bluberry (11433)', 'p998-bluberry.jpg', 'Cookies and Cream (13724)', 'p998-cookies-and-cream.jpg', 'Green Apple (11762)', 'p998-green-apple.jpg', 'Guava (11423)', 'p998-guava.jpg', 'Mint Chocolate Chip (12165)', 'p998-mint-chocolate-chip.jpg', 'Russain Cream (10987)', 'p998-russain-cream.jpg', 'Strawberry (11421)', 'p998-strawberry.jpg', 'Vanilla (13725)', 'p998-vanilla.jpg', 'Watermelon (11112)', 'p998-watermelon.jpg', 'White Grape (13723)', 'p998-white-grape.jpg')),
    (1087, 'p1087-4-kings-wraps-30-count.jpg', jsonb_build_object('Blacksweet (10202)', 'p1087-4-kings-wraps-30-count.jpg', 'White Grape (11077)', 'p1087-white-grape.jpg')),
    (1187, 'p1187-cp-raw-classic-king-size-slim-50ct.png', '{}'::jsonb),
    (1195, 'p1195-cgr-4k-watermelon-3-1-19-15-4pk.jpg', '{}'::jsonb),
    (1264, 'p1264-cgr-ss-leaf-russian-cream-3-2-79-10c.jpg', '{}'::jsonb),
    (1282, 'p1282-cp-job-1-25-24ct.jpg', '{}'::jsonb),
    (1376, 'p1376-cp-raw-wide-tips-180-per-bag.jpg', '{}'::jsonb),
    (1579, 'p1579-cp-raw-tips-200ct-bag.png', '{}'::jsonb),
    (1591, 'p1591-cp-raw-classic-ks-slim-papper-32-pk.png', '{}'::jsonb),
    (1642, 'p1642-cgr-game-white-peach-2-129-30ct.png', '{}'::jsonb),
    (1679, 'p1679-cp-raw-pre-rolled-tips-tin-100tip-6c.jpg', '{}'::jsonb),
    (1688, 'p1688-cp-blazy-susan-pink-cone-king-size-3.webp', '{}'::jsonb),
    (1703, 'p1703-blazy-susan-cones-1-1-4-6-pack-21-co.webp', jsonb_build_object('Purple (11848)', 'p1703-blazy-susan-cones-1-1-4-6-pack-21-co.webp')),
    (1762, 'p1762-swisher-sweets-mini-15-count-3-1-79.jpg', jsonb_build_object('Mango Lemonade (10411)', 'p1762-swisher-sweets-mini-15-count-3-1-79.jpg'))
  ) as v(id, new_img, images)
 where p.id = v.id and p.img is null;

update public.products set variant_images = variant_images || jsonb_build_object('Diamond (12077)', 'p642-diamond.jpg', 'Green Sweet (10487)', 'p642-green-sweet.jpg', 'Mango (12248)', 'p642-mango.jpg', 'Watermelon (12493)', 'p642-watermelon.jpg', 'White Grape (12233)', 'p642-white-grape.jpg'), updated_at = now() where id = 642 and img is null;

update public.products set variant_images = variant_images || jsonb_build_object('Napa Grape (13567)', 'p1023-napa-grape.jpg', 'Watermelon (13570)', 'p1023-watermelon.jpg'), updated_at = now() where id = 1023 and img is null;

update public.products set variant_images = variant_images || jsonb_build_object('Gold (10549)', 'p1349-gold.jpg'), updated_at = now() where id = 1349 and img is null;

update public.products set variant_images = variant_images || jsonb_build_object('Russian Cream (10341)', 'p1645-russian-cream.jpg'), updated_at = now() where id = 1645 and img is null;
