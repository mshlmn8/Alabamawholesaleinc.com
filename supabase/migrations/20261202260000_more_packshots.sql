-- Colgate cavity protection 2.5 oz. Changes the row only while it
-- still has no picture.
--
-- Reverse: set img back to null on 897.

update public.products
   set img = 'p897-colgate.jpg',
       updated_at = now()
 where id = 897
   and (img is null or btrim(img) = '');
