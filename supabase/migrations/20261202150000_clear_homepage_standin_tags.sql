-- The homepage no longer features products by the New, Deal, and
-- Bestseller tags. 20261202141500 put those tags on the current rows that
-- replaced the hidden catalog. Take them back off, so those stand-ins are
-- not marked as the old featured set. A tag set on any other row stays.

update public.products
   set tag = null,
       updated_at = now()
 where id in (2693, 722, 742, 1818, 807, 816, 1288, 1568, 1364, 894, 1298, 1644, 1770, 2695)
   and tag is not null;
