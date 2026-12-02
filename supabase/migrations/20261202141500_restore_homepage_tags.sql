-- The homepage hero and the New arrivals, Hot sellers, Bestsellers, and
-- New deals rows only show products tagged NEW, DEAL, or BESTSELLER.
-- Those tags were on the catalog that was hidden (ids through 620). The
-- current rows that replaced them had no tag, so the hero was an empty
-- panel and those rows had no products.
--
-- This puts the same tag on the current row that is that product and has
-- a photo. A tag already set is left alone, and running it again changes
-- nothing. Detox, kava, and honey stay untagged: they are not featured
-- unless staff rank them.

update public.products p
   set tag = v.tag,
       updated_at = now()
  from (values
    -- Foger Switch Pro, the new arrival the hero used to open on.
    (2693, 'NEW'),
    -- Monster Energy, the deal.
    (722, 'DEAL'),
    -- The bestsellers: Backwoods, BIC, STP, Red Bull, Reese's, Skittles,
    -- Hershey's, JOB, Takis, Gatorade, Oreo, and Geek Bar.
    (742, 'BESTSELLER'),
    (1818, 'BESTSELLER'),
    (807, 'BESTSELLER'),
    (816, 'BESTSELLER'),
    (1288, 'BESTSELLER'),
    (1568, 'BESTSELLER'),
    (1364, 'BESTSELLER'),
    (894, 'BESTSELLER'),
    (1298, 'BESTSELLER'),
    (1644, 'BESTSELLER'),
    (1770, 'BESTSELLER'),
    (2695, 'BESTSELLER')
  ) as v(id, tag)
 where p.id = v.id
   and p.active
   and p.tag is null;
