-- Fold the Seneca lines into one product. Seneca filtered cigars stay
-- their own product (#1731, and the older filtered rows already inactive).
--
--   #625 Seneca            parent. Its 100s flavors are renamed so they
--                          do not collide with the king size of the same
--                          name (Blue stays the 100s, King Blue is the king).
--   #655 Seneca King       King Blue, King FF, King Medium, King Menthol
--   #1321 Seneca 10 count  10 count Light Flav, 10 count Menthol
--   #1524 Full Flav 10CT   10 count Full Flav
--
-- 100s and king size share #625's price. The 10-count cigars keep their
-- own price on product_variant_prices. A child row is set inactive. Its
-- id still opens #625 through src/data/mergedLines.js.
--
-- A database without these office rows (the bundled seed) is left as it
-- is. Running this again changes nothing: a label already on the parent
-- is not added twice, a price row is written only when the amount differs,
-- and a child already inactive stays inactive.
--
-- Reverse, while these are still the values this migration wrote:
--
-- update public.products set name = 'Seneca 100s',
--   description = 'Seneca cigarettes in 100s and king-size shorts, a value pack for the licensed counter.',
--   variants = '["Blue","FF","Medium","Menthol","Silver"]'::jsonb,
--   updated_at = now() where id = 625;
-- delete from public.product_variant_prices where product_id = 625
--   and lower(variant) in ('10 count light flav', '10 count menthol', '10 count full flav');
-- update public.products set active = true, updated_at = now() where id in (655, 1321, 1524);

create or replace function public.group_seneca_products()
returns void
language plpgsql
as $fn$
declare
  r record;
  parent_price numeric;
  child_price numeric;
  child_variants jsonb;
begin
  if not exists (select 1 from public.products where id = 625) then
    return;
  end if;

  update public.products
     set name = 'Seneca',
         description = 'Seneca cigarettes in 100s and king size, and Seneca 10-count cigars.',
         updated_at = now()
   where id = 625
     and name = 'Seneca 100s';

  -- The short names are the 100s. Rename them in place, once, before the
  -- king-size flavors of the same name are added.
  update public.products p
     set variants = (
           select coalesce(jsonb_agg(
             case e.value
               when 'Blue' then '100s Blue'
               when 'FF' then '100s FF'
               when 'Medium' then '100s Medium'
               when 'Menthol' then '100s Menthol'
               when 'Silver' then '100s Silver'
               else e.value
             end
             order by e.ord
           ), '[]'::jsonb)
             from jsonb_array_elements_text(coalesce(p.variants, '[]'::jsonb)) with ordinality as e(value, ord)
         ),
         updated_at = now()
   where p.id = 625
     and coalesce(p.variants, '[]'::jsonb) @> '["Blue"]'::jsonb
     and not coalesce(p.variants, '[]'::jsonb) @> '["100s Blue"]'::jsonb;

  for r in
    select * from (values
      (655, 'Blue'::text, 'King Blue'::text),
      (655, 'FF', 'King FF'),
      (655, 'Medium', 'King Medium'),
      (655, 'Menthol', 'King Menthol'),
      (1321, 'Light Flav', '10 count Light Flav'),
      (1321, 'Menthol', '10 count Menthol'),
      (1524, null, '10 count Full Flav')
    ) as fold(child_id, source_label, label)
  loop
    select price, variants into child_price, child_variants
      from public.products where id = r.child_id;
    if not found then
      continue;
    end if;
    if r.source_label is not null and not coalesce(child_variants, '[]'::jsonb) @> to_jsonb(r.source_label) then
      continue;
    end if;

    if not exists (
      select 1
        from public.products p, jsonb_array_elements_text(coalesce(p.variants, '[]'::jsonb)) v
       where p.id = 625 and lower(v) = lower(r.label)
    ) then
      update public.products
         set variants = coalesce(variants, '[]'::jsonb) || to_jsonb(r.label),
             updated_at = now()
       where id = 625;
    end if;

    select price into parent_price from public.products where id = 625;
    if child_price is not null and child_price is distinct from parent_price then
      update public.product_variant_prices
         set price = child_price
       where product_id = 625
         and lower(variant) = lower(r.label)
         and price is distinct from child_price;
      insert into public.product_variant_prices (product_id, variant, price)
      select 625, r.label, child_price
       where not exists (
         select 1 from public.product_variant_prices
          where product_id = 625 and lower(variant) = lower(r.label)
       );
    end if;
  end loop;

  update public.products
     set active = false, updated_at = now()
   where id in (655, 1321, 1524)
     and active = true
     and (brand ilike '%seneca%' or name ilike '%seneca%');
end
$fn$;

revoke all on function public.group_seneca_products() from public, anon, authenticated;

select public.group_seneca_products();
