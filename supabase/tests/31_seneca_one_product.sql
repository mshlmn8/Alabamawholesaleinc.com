-- Seneca is one product (20261202300000): 100s, king size and the 10-count
-- cigars fold into #625. Seneca filtered cigars stay their own product.
-- The bundled seed has none of these office rows, so this file inserts
-- them, groups them, and removes them.

insert into public.products (id, name, brand, cat, sub, sku, variants, variant_axis, img, active, description, price) values
  (625, 'Seneca 100s', 'Seneca', 'TOBACCO', 'Cigarettes', 'AW-P31-SENECA-625', '["Blue","FF","Medium","Menthol","Silver"]'::jsonb, 'Variety', 'seneca_120.png', true, 'Seneca cigarettes in 100s and king-size shorts, a value pack for the licensed counter.', 29.29),
  (655, 'Seneca King', 'Seneca', 'TOBACCO', 'Cigarettes', 'AW-P31-SENECA-655', '["Blue","FF","Medium","Menthol"]'::jsonb, 'Variety', 'seneca_120.png', true, 'Seneca cigarettes in 100s and king-size shorts, a value pack for the licensed counter.', 29.29),
  (1321, 'Seneca 10 count', 'Seneca', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-SENECA-1321', '["Light Flav","Menthol"]'::jsonb, 'Variety', null, true, 'Seneca cigarettes in 100s and king-size shorts, a value pack for the licensed counter.', 7.99),
  (1524, 'CGR Seneca Full Flav 10CT', 'Seneca', 'TOBACCO', 'Cigars & Cigarillos', 'AW-P31-SENECA-1524', '[]'::jsonb, null, null, true, 'Seneca cigarettes in 100s and king-size shorts, a value pack for the licensed counter.', 7.99),
  (1731, 'Seneca Filtered Cigars', 'Seneca', 'TOBACCO', 'Tubes & Filters', 'AW-P31-SENECA-1731', '["Grape","Vanilla"]'::jsonb, 'Variety', 'seneca_filter_cigarettes.jpg', true, 'Seneca filtered cigars, a little cigar in a cigarette-style pack with a filter tip.', 7.99);

select public.group_seneca_products();
select public.group_seneca_products();

do $$ begin
  assert (select name from public.products where id = 625) = 'Seneca', 'the parent is Seneca';
  assert (select variants from public.products where id = 625) = '["100s Blue","100s FF","100s Medium","100s Menthol","100s Silver","King Blue","King FF","King Medium","King Menthol","10 count Light Flav","10 count Menthol","10 count Full Flav"]'::jsonb, '100s, king size and the 10-count are varieties';
  assert (select active from public.products where id = 655) = false, 'the king size row is folded in';
  assert (select active from public.products where id = 1321) = false, 'the 10-count row is folded in';
  assert (select active from public.products where id = 1524) = false, 'the full flavor 10-count is folded in';
  assert (select active from public.products where id = 1731) = true, 'Seneca filtered cigars stay their own product';
  assert (select variants from public.products where id = 1731) = '["Grape","Vanilla"]'::jsonb, 'the filter flavors are untouched';
  assert (select count(*) from public.product_variant_prices where product_id = 625 and price = 7.99) = 3, 'the 10-count cigars keep their price';
  assert not exists (select 1 from public.product_variant_prices where product_id = 625 and variant like 'King %'), 'king size uses the parent price';
  assert not exists (select 1 from public.product_variant_prices where product_id = 625 and variant like '100s %'), 'the 100s use the parent price';
end $$;

delete from public.product_variant_prices where product_id = 625;
delete from public.products where id in (625, 655, 1321, 1524, 1731);
