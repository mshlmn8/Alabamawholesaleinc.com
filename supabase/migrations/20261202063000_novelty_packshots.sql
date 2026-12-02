-- Official packshots for novelty rows that had no photo (2026-12-02).
--
-- products.variant_images maps a variant label to a filename in
-- src/assets/products. The storefront shows that file when the flavor is
-- chosen (photoForVariant in src/lib/catalogRows.js). The main photo stays
-- in img, and it is the first flavor when the row has flavors.
--
-- Who may do what: everyone reads variant_images, like every products column
-- but price. Only approved admins change products (products_admin_write).
--
-- A row changes only while img is still null, so a photo an admin has set
-- is kept, and running the update again changes nothing.
--
-- Release order: the column can land before the frontend. The frontend asks
-- for variant_images with featured_rank (CATALOG_RANKED_COLUMNS) and, on a
-- database without the column, reads the catalog without that tier.

alter table public.products
  add column if not exists variant_images jsonb not null default '{}'::jsonb;

grant select (variant_images) on public.products to anon, authenticated;

update public.products p
   set img = v.new_img,
       variant_images = v.images,
       updated_at = now()
  from (values
    (828, 'p828-pod-salt-hit-40k.jpg', jsonb_build_object(
      'Cuban Creme (13623)', 'p828-pod-salt-hit-40k.jpg',
      'Strawberry Milkshake (13619)', 'p828-strawberry-milkshake.jpg',
      'White Gummy Bear (13638)', 'p828-white-gummy-bear.jpg')),
    (933, 'p933-onyx-cloud-x.jpg', jsonb_build_object(
      'Spearmint (13646)', 'p933-onyx-cloud-x.jpg',
      'White Gummy Bear (13647)', 'p933-white-gummy-bear.jpg')),
    (975, 'p975-aws-600.jpg', '{}'::jsonb),
    (1089, 'p1089-pod-salt-air-40k.jpg', jsonb_build_object(
      'Strawberry Watermelon Kiwi (13661)', 'p1089-pod-salt-air-40k.jpg',
      'White Gummy Bear (13668)', 'p1089-white-gummy-bear.jpg')),
    (1104, 'p1104-blade-100.jpg', '{}'::jsonb),
    (1110, 'p1110-fw-compact-850.jpg', '{}'::jsonb),
    (1119, 'p1119-axis-100.png', '{}'::jsonb),
    (1148, 'p1148-aws-250.jpg', '{}'::jsonb),
    (1205, 'p1205-al-fakher-1kg.jpg', jsonb_build_object(
      'Blueberry with Mint (12151)', 'p1205-al-fakher-1kg.jpg',
      'Dream Scape (12148)', 'p1205-dream-scape.jpg',
      'Harvest Moon (12909)', 'p1205-harvest-moon.jpg',
      'Magic Love (12153)', 'p1205-magic-love.jpg',
      'Peach (13700)', 'p1205-peach.jpg')),
    (1260, 'p1260-aws-220.jpg', '{}'::jsonb),
    (1437, 'p1437-snoop-dogg-shisha.jpg', jsonb_build_object(
      'Doggs Delight (12016)', 'p1437-snoop-dogg-shisha.jpg',
      'Midnight Blues (12014)', 'p1437-midnight-blues.jpg',
      'Tha Gz Mix (12017)', 'p1437-tha-gz-mix.jpg')),
    (1498, 'p1498-fumari-charcoal-64.png', '{}'::jsonb),
    (1760, 'p1760-bcm-150.jpg', '{}'::jsonb),
    (1766, 'p1766-scoop-300.jpg', '{}'::jsonb),
    (1883, 'p1883-micro-250.jpg', '{}'::jsonb),
    (1982, 'p1982-golden-desert-tornado.jpg', '{}'::jsonb),
    (2166, 'p2166-bolt-250.jpg', '{}'::jsonb),
    (2208, 'p2208-hemisphere-burner.jpg', '{}'::jsonb),
    (2313, 'p2313-ooze-booster.jpg', '{}'::jsonb),
    (2380, 'p2380-note-250.png', '{}'::jsonb),
    (2530, 'p2530-es-600.jpg', '{}'::jsonb),
    (2558, 'p2558-seahorse-pro-plus.webp', '{}'::jsonb),
    (2651, 'p2651-pod-salt-hit-swk.jpg', '{}'::jsonb),
    (2652, 'p2652-pod-salt-air-mango.jpg', '{}'::jsonb)
  ) as v(id, new_img, images)
 where p.id = v.id
   and p.img is null;

-- ---------------------------------------------------------------------------
-- Reverse (not run). Clears these photos only where the row still names the
-- file this migration wrote, then drops the column.
--
-- update public.products p
--    set img = null, variant_images = '{}'::jsonb
--   from (values
--     (828, 'p828-pod-salt-hit-40k.jpg'),
--     (933, 'p933-onyx-cloud-x.jpg'),
--     (975, 'p975-aws-600.jpg'),
--     (1089, 'p1089-pod-salt-air-40k.jpg'),
--     (1104, 'p1104-blade-100.jpg'),
--     (1110, 'p1110-fw-compact-850.jpg'),
--     (1119, 'p1119-axis-100.png'),
--     (1148, 'p1148-aws-250.jpg'),
--     (1205, 'p1205-al-fakher-1kg.jpg'),
--     (1260, 'p1260-aws-220.jpg'),
--     (1437, 'p1437-snoop-dogg-shisha.jpg'),
--     (1498, 'p1498-fumari-charcoal-64.png'),
--     (1760, 'p1760-bcm-150.jpg'),
--     (1766, 'p1766-scoop-300.jpg'),
--     (1883, 'p1883-micro-250.jpg'),
--     (1982, 'p1982-golden-desert-tornado.jpg'),
--     (2166, 'p2166-bolt-250.jpg'),
--     (2208, 'p2208-hemisphere-burner.jpg'),
--     (2313, 'p2313-ooze-booster.jpg'),
--     (2380, 'p2380-note-250.png'),
--     (2530, 'p2530-es-600.jpg'),
--     (2558, 'p2558-seahorse-pro-plus.webp'),
--     (2651, 'p2651-pod-salt-hit-swk.jpg'),
--     (2652, 'p2652-pod-salt-air-mango.jpg')
--   ) as v(id, new_img)
--  where p.id = v.id and p.img = v.new_img;
-- revoke select (variant_images) on public.products from anon, authenticated;
-- alter table public.products drop column if exists variant_images;
