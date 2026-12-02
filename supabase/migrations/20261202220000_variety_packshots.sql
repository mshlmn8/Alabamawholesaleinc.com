-- Flavor and model photos for the grouped varieties. A picture is added
-- only while that variety still shows the shared pack photo, so running
-- this again changes nothing. The parent product photo stays.
--
-- Reverse: set the variety back to the shared file.
--   854 Wine, Wine $1.19, Wine 99¢, Regular, Regular $1.19, Regular nice price,
--      Mild, Original, the Casino, Sweet and Jazz varieties -> b_m_25ct.webp
--   702 Apple, Cream, Mild, Wine, Regular, Sweet, the Original and Jazz
--      varieties -> b_m_5pk.jpg
--   681 Berry, Wine -> blk_cigarillos.avif
--   712 Blue, Diamond, Grape, Green Sweet, Sweet, Mango Lemonade,
--      Grape 3/$1.79, Diamond 6-pack -> the file they had before
--   1760 AWS-501 and Scoop-650, and 1110 MS-750 and AWS-100 -> remove those keys

update public.products
   set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'Mild', 'p854-bm-mild.jpg',
         'Wine', 'p854-bm-wine.jpg',
         'Wine, $1.19', 'p854-bm-wine.jpg',
         'Wine, 99¢', 'p854-bm-wine.jpg',
         'Wine, wood tip', 'p854-bm-wine-wood.jpg',
         'Regular', 'p854-bm-mild.jpg',
         'Regular, $1.19', 'p854-bm-mild.jpg',
         'Regular nice price', 'p854-bm-mild.jpg',
         'Original', 'p854-bm-original.jpg',
         'Casino, plastic tip', 'p854-bm-casino.jpg',
         'Casino plastic tip', 'p854-bm-casino.jpg',
         'Casino, nice price', 'p854-bm-casino.jpg',
         'Sweet, plastic tip', 'p854-bm-sweet.jpg',
         'Sweet, plastic tip, $1.19', 'p854-bm-sweet.jpg',
         'Sweet, nice price', 'p854-bm-sweet.jpg',
         'Sweet plastic', 'p854-bm-sweet.jpg',
         'Jazz, plastic tip, $1.19', 'p854-bm-jazz.jpg',
         'Jazz plastic', 'p854-bm-jazz.jpg',
         'Jazz, wood tip', 'p854-bm-jazz-wood.jpg'
       ),
       updated_at = now()
 where id = 854
   and coalesce(variant_images ->> 'Wine', '') is distinct from 'p854-bm-wine.jpg';

update public.products
   set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'Apple', 'p702-bm-apple-pack.jpg',
         'Cream', 'p702-bm-cream-pack.jpg',
         'Mild', 'p854-bm-mild.jpg',
         'Wine', 'p854-bm-wine.jpg',
         'Regular', 'p854-bm-mild.jpg',
         'Sweet', 'p854-bm-sweet.jpg',
         'Original, wood tip', 'p702-bm-wood.jpg',
         'Wine, wood tip', 'p854-bm-wine-wood.jpg',
         'Original, filter tip', 'p702-bm-filter.jpg',
         'Jazz plastic', 'p702-bm-jazz-5pk.jpg'
       ),
       updated_at = now()
 where id = 702
   and coalesce(variant_images ->> 'Apple', '') is distinct from 'p702-bm-apple-pack.jpg';

update public.products
   set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'Berry', 'p681-blk-berry.jpg',
         'Wine', 'p681-blk-wine.jpg'
       ),
       updated_at = now()
 where id = 681
   and coalesce(variant_images ->> 'Berry', '') is distinct from 'p681-blk-berry.jpg';

update public.products
   set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'Blue', 'p712-mini-blue.jpg',
         'Diamond', 'p712-mini-diamond.jpg',
         'Grape', 'p712-mini-grape.jpg',
         'Green Sweet', 'p712-mini-green.jpg',
         'Sweet', 'p712-mini-sweet.jpg',
         'Mango Lemonade', 'p712-mini-mango.jpg',
         'Grape, 3/$1.79', 'p712-mini-grape.jpg',
         'Diamond 6-pack', 'p712-mini-diamond.jpg'
       ),
       updated_at = now()
 where id = 712
   and coalesce(variant_images ->> 'Blue', '') is distinct from 'p712-mini-blue.jpg';

update public.products
   set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'AWS-501', 'p1760-aws-501.jpg',
         'Scoop-650', 'p1760-scoop-650.jpg'
       ),
       updated_at = now()
 where id = 1760
   and coalesce(variant_images ->> 'AWS-501', '') is distinct from 'p1760-aws-501.jpg';

update public.products
   set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'MS-750', 'p1110-ms-750.jpg',
         'AWS-100', 'p1110-aws-100.jpg'
       ),
       updated_at = now()
 where id = 1110
   and coalesce(variant_images ->> 'MS-750', '') is distinct from 'p1110-ms-750.jpg';

-- Products that had no photo. A row changes only while img is still null.
-- Reverse: set img back to null on 2013, 737, 1494, 2007, 1366, 2158, and 1352.
update public.products p
   set img = v.new_img,
       updated_at = now()
  from (values
    (2013, 'p2013-butterfinger.jpg'),
    (737, 'p737-mike-ike.jpg'),
    (1494, 'p1494-trident-tropical.jpg'),
    (2007, 'p2007-pop-rocks-dip.jpg'),
    (1366, 'p1366-sour-punch-bites.jpg'),
    (2158, 'p2158-atomic-fireball.jpg'),
    (1352, 'p1352-brachs-mints.jpg')
  ) as v(id, new_img)
 where p.id = v.id
   and p.img is null;
