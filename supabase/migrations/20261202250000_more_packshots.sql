-- More photos found by image search. A row changes only while its
-- picture is still empty. The RAW Classic flavor is set only while it
-- does not already point at this file.
--
-- Reverse: set img back to null on 1133, 1391, 944, 1654, 1150, and 1834.
-- Remove Classic on 1654.

update public.products p
   set img = v.new_img,
       updated_at = now()
  from (values
    (1133, 'p1133-trojan-bareskin.jpg'),
    (1391, 'p1391-halls-defense.jpg'),
    (944, 'p944-tylenol-sinus.jpg'),
    (1654, 'p1654-raw-classic.jpg'),
    (1150, 'p1150-visine.jpg'),
    (1834, 'p1834-fabuloso.jpg')
  ) as v(id, new_img)
 where p.id = v.id
   and (p.img is null or btrim(p.img) = '');

update public.products
   set variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'Classic', 'p1654-raw-classic.jpg'
       ),
       updated_at = now()
 where id = 1654
   and coalesce(variant_images ->> 'Classic', '') is distinct from 'p1654-raw-classic.jpg';
