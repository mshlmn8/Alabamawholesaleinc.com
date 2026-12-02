-- Photos found by image search for rows that still had none, and flavor
-- photos for rows that already had a picture. A row changes only while
-- its picture is still empty, and a flavor only while it does not already
-- point at this file.
--
-- Reverse: set img back to null on 717, 1159, 2420, 637, 2237, 1058, 995,
-- 2174, 1470, 847, and 981. Remove Regular on 1617, Brown Sugar Cinnamon
-- on 1248, and Peanut on 1486.

update public.products p
   set img = v.new_img,
       updated_at = now()
  from (values
    (717, 'p717-carmex-tube.jpg'),
    (1159, 'p717-carmex-tube.jpg'),
    (2420, 'p2420-carmex-jar.jpg'),
    (637, 'p637-now-later.jpg'),
    (2237, 'p637-now-later.jpg'),
    (1058, 'p1058-now-later-jar.jpg'),
    (995, 'p995-halls-lemon.jpg'),
    (2174, 'p2174-corn-pops.jpg'),
    (1470, 'p1470-froot-loops.jpg'),
    (847, 'p847-tylenol-pm.jpg'),
    (981, 'p981-tylenol-cold.jpg')
  ) as v(id, new_img)
 where p.id = v.id
   and (p.img is null or btrim(p.img) = '');

update public.products
   set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'Regular', 'p1617-cheezit.jpg'
       ),
       updated_at = now()
 where id = 1617
   and coalesce(variant_images ->> 'Regular', '') is distinct from 'p1617-cheezit.jpg';

update public.products
   set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'Brown Sugar Cinnamon', 'p1248-poptart.jpg'
       ),
       updated_at = now()
 where id = 1248
   and coalesce(variant_images ->> 'Brown Sugar Cinnamon', '') is distinct from 'p1248-poptart.jpg';

update public.products
   set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'Peanut', 'p1486-mms-peanut.jpg'
       ),
       updated_at = now()
 where id = 1486
   and coalesce(variant_images ->> 'Peanut', '') is distinct from 'p1486-mms-peanut.jpg';
