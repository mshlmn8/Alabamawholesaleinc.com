-- Hubba Bubba 10 oz drinks. A picture is added only while that row still
-- has none, and a flavor photo only while that flavor does not already
-- point at it.
--
-- Reverse: set img back to null on 882, 1667, 1720, and 2203, and remove
-- the Blue Rasperry, Original, and Strawberry Watermelon keys on 882.

update public.products
   set img = case when img is null or btrim(img) = '' then 'p882-hubba-blue.jpg' else img end,
       variant_images = coalesce(variant_images, '{}'::jsonb) || jsonb_build_object(
         'Blue Rasperry', 'p882-hubba-blue.jpg',
         'Original', 'p882-hubba-original.jpg',
         'Strawberry Watermelon', 'p882-hubba-strawberry.jpg'
       ),
       updated_at = now()
 where id = 882
   and coalesce(variant_images ->> 'Blue Rasperry', '') is distinct from 'p882-hubba-blue.jpg';

update public.products p
   set img = v.new_img,
       updated_at = now()
  from (values
    (1667, 'p882-hubba-strawberry.jpg'),
    (1720, 'p882-hubba-original.jpg'),
    (2203, 'p2203-hubba-tropical.jpg')
  ) as v(id, new_img)
 where p.id = v.id
   and (p.img is null or btrim(p.img) = '');
