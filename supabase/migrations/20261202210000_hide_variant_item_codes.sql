-- Take the office item code off variety labels ("Berry (11065)" becomes
-- "Berry"). The storefront was printing that code on the chip. Where two
-- varieties would then share a name, the tip or the deal is added instead
-- ("Wine (673)" becomes "Wine, wood tip"), so the chip stays unique.
--
-- Prices, photos and unavailable lists move with the label. A label changes
-- only while it still has the old text, so running this again changes
-- nothing. A code is left in place when dropping it would make two varieties
-- on that product read the same.
--
-- Reverse for the renamed collisions, while the new words are still these:
-- update the label back, in products.variants, variant_images,
-- unavailable_variants and product_variant_prices:
--   Wine, wood tip (on 854) -> Wine (673)
--   Wine, $1.19 -> Wine (12761)
--   Wine, 99¢ -> Wine (9554)
--   Sweet, plastic tip (on 854) -> Sweet (9344)
--   Sweet, plastic tip, $1.19 -> Sweet (10356)
--   Sweet, nice price -> Sweet (11255)
--   Casino, plastic tip (on 854) -> Casino (9411)
--   Casino, nice price -> Casino (11439)
--   Jazz, plastic tip, $1.19 -> Jazz (10311)
--   Jazz, wood tip -> Jazz (1585)
--   Regular, $1.19 (on 854) -> Reg (10432)
--   Wine, wood tip (on 702) -> Wine (664)
--   Original, wood tip -> Original (666)
--   Original, filter tip -> Original (6257)
--   Grape, 3/$1.79 -> Grape (10410)
-- The other codes were the trailing " (digits)" on an otherwise unique name.

do $rename$
declare
  r record;
begin
  create temp table variant_rename (
    product_id int not null,
    old_label text not null,
    new_label text not null
  ) on commit drop;

  insert into variant_rename (product_id, old_label, new_label) values
    (854, 'Wine (673)', 'Wine, wood tip'),
    (854, 'Wine (12761)', 'Wine, $1.19'),
    (854, 'Wine (9554)', 'Wine, 99¢'),
    (854, 'Sweet (9344)', 'Sweet, plastic tip'),
    (854, 'Sweet (10356)', 'Sweet, plastic tip, $1.19'),
    (854, 'Sweet (11255)', 'Sweet, nice price'),
    (854, 'Casino (9411)', 'Casino, plastic tip'),
    (854, 'Casino (11439)', 'Casino, nice price'),
    (854, 'Jazz (10311)', 'Jazz, plastic tip, $1.19'),
    (854, 'Jazz (1585)', 'Jazz, wood tip'),
    (854, 'Reg (10432)', 'Regular, $1.19'),
    (702, 'Wine (664)', 'Wine, wood tip'),
    (702, 'Original (666)', 'Original, wood tip'),
    (702, 'Original (6257)', 'Original, filter tip'),
    (712, 'Grape (10410)', 'Grape, 3/$1.79');

  -- After those, drop a trailing office code when the name left behind is
  -- the only one on that product. The planned renames above count as the
  -- name the sibling will have.
  insert into variant_rename (product_id, old_label, new_label)
  with labels as (
    select p.id,
           v.label,
           coalesce(planned.new_label, v.label) as after_rename
      from public.products p
      cross join lateral jsonb_array_elements_text(p.variants) as v(label)
      left join variant_rename planned
        on planned.product_id = p.id and planned.old_label = v.label
  ), shown as (
    select id, label, after_rename,
           regexp_replace(after_rename, '\s*\(\d+\)\s*$', '') as shown
      from labels
     where after_rename ~ '\s*\(\d+\)\s*$'
       and regexp_replace(after_rename, '\s*\(\d+\)\s*$', '') <> ''
  )
  select s.id, s.label, s.shown
    from shown s
   where (
     select count(*) from shown t where t.id = s.id and t.shown = s.shown
   ) = 1;

  for r in select * from variant_rename loop
    update public.products
       set variants = (
             select coalesce(jsonb_agg(
               case when e.v = r.old_label then r.new_label else e.v end
               order by e.ord
             ), '[]'::jsonb)
             from jsonb_array_elements_text(variants) with ordinality as e(v, ord)
           ),
           variant_images = case
             when variant_images ? r.old_label
             then (variant_images - r.old_label) || jsonb_build_object(r.new_label, variant_images -> r.old_label)
             else variant_images
           end,
           unavailable_variants = case
             when unavailable_variants @> jsonb_build_array(r.old_label) then (
               select jsonb_agg(
                 case when e.v = r.old_label then r.new_label else e.v end
                 order by e.ord
               )
               from jsonb_array_elements_text(unavailable_variants) with ordinality as e(v, ord)
             )
             else unavailable_variants
           end,
           updated_at = now()
     where id = r.product_id
       and variants @> jsonb_build_array(r.old_label);

    update public.product_variant_prices
       set variant = r.new_label
     where product_id = r.product_id
       and variant = r.old_label;
  end loop;
end
$rename$;
