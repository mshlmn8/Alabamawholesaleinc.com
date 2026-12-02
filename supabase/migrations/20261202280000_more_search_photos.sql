-- Close photos for more rows that still had none. A row changes only
-- while its picture is still empty.
--
-- Reverse: set img back to null on the ids in the values list.

update public.products p
   set img = v.new_img,
       updated_at = now()
  from (values
    (2508, 'p2508-ecstasy.jpg'),
    (1399, 'p2508-ecstasy.jpg'),
    (2247, 'p2247-gspot.jpg'),
    (1147, 'p1147-ultrathin.jpg'),
    (2678, 'p2678-juul.jpg'),
    (2699, 'p2699-juul-menthol.jpg'),
    (2656, 'p2699-juul-menthol.jpg'),
    (923, 'p923-bic-mini.jpg'),
    (2498, 'p2498-raw-sw.jpg'),
    (1988, 'p1988-raw-cone.jpg'),
    (983, 'p983-backwoods.jpg'),
    (2060, 'p2060-trident.jpg'),
    (2444, 'p2060-trident.jpg'),
    (2161, 'p2060-trident.jpg'),
    (2245, 'p2060-trident.jpg'),
    (2180, 'p2180-blazy.jpg'),
    (2395, 'p2180-blazy.jpg'),
    (2429, 'p2429-vinut.jpg'),
    (1861, 'p2429-vinut.jpg'),
    (738, 'p2429-vinut.jpg'),
    (787, 'p787-charcoal.jpg'),
    (1237, 'p787-charcoal.jpg'),
    (1767, 'p787-charcoal.jpg'),
    (1775, 'p787-charcoal.jpg'),
    (2065, 'p2065-brush.jpg'),
    (2673, 'p2673-geekbar.jpg'),
    (2584, 'p2584-fabuloso.jpg')
  ) as v(id, new_img)
 where p.id = v.id
   and (p.img is null or btrim(p.img) = '');
