-- Close photos from the same kind of image search as the Trojan Her
-- Pleasure screenshot. A row changes only while it still has no picture.
--
-- Reverse: set img back to null on 1489, 2252, 1526, 751, 1750, 2690,
-- 1349, 2336, and 1153.

update public.products p
   set img = v.new_img,
       updated_at = now()
  from (values
    (1489, 'p1489-her-pleasure.jpg'),
    (2252, 'p2252-enz.jpg'),
    (1526, 'p2252-enz.jpg'),
    (751, 'p751-bic.jpg'),
    (1750, 'p1750-ocb.jpg'),
    (2690, 'p2690-geekbar.jpg'),
    (1349, 'p1349-swisher.jpg'),
    (2336, 'p2336-raw.jpg'),
    (1153, 'p1153-colgate.jpg')
  ) as v(id, new_img)
 where p.id = v.id
   and (p.img is null or btrim(p.img) = '');
