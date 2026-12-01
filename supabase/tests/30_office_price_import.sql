-- Weekly office prices (20261201160000_office_price_import.sql): an item
-- number already on a product changes only its price; a new number adds a
-- product; the site records when prices were loaded. Guests cannot call it.
-- Product 93001 is this file's. It is removed at the end.

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-4000-8000-0000000a30a1', 'p30-admin@example.com', '{"name": "P30 Admin"}'),
  ('00000000-0000-4000-8000-0000000a30b1', 'p30-buyer@example.com', '{"name": "P30 Buyer"}');
update public.profiles set status = 'approved', role = 'admin' where id = '00000000-0000-4000-8000-0000000a30a1';
update public.profiles set status = 'approved' where id = '00000000-0000-4000-8000-0000000a30b1';

select test_login('00000000-0000-4000-8000-0000000a30b1');
do $$ begin
  begin
    perform public.admin_import_office_items('[{"item_number":"93001","price":2}]'::jsonb);
    raise exception 'a customer imported';
  exception when insufficient_privilege then null;
  end;
end $$;

select test_login('00000000-0000-4000-8000-0000000a30a1');
do $$
declare
  result jsonb;
begin
  result := public.admin_import_office_items('[
    {"item_number":"93001","price":1.00,"name":"P30 existing","brand":"P30","cat":"TOBACCO","sub":"Cigars & Cigarillos","active":true}
  ]'::jsonb);
  assert (result ->> 'created')::int = 1, 'the first file adds the item';
  result := public.admin_import_office_items('[
    {"item_number":"93001","price":4.50,"name":"Should stay"},
    {"item_number":"93002","price":9.25,"name":"P30 new item","brand":"P30","cat":"CANDIES","sub":"Sweets & Gummies","sell_unit":"24-count","description":"P30 new item.","active":true}
  ]'::jsonb);
  assert (result ->> 'updated')::int = 1, 'the existing item is a price update';
  assert (result ->> 'created')::int = 1, 'the new item number is added';
end $$;

select test_reset();
do $$ begin
  assert (select name from public.products where item_number = '93001') = 'P30 existing', 'a price update leaves the name';
  assert (select price from public.products where item_number = '93001') = 4.50, 'and sets the office price';
  assert (select sku = '93002' and sell_unit = '24-count' and active from public.products where item_number = '93002'), 'the new item keeps its number as the SKU';
  assert (select prices_updated_at is not null from public.site_settings where id = true), 'the site records when prices were loaded';
end $$;
delete from public.products where item_number in ('93001', '93002');
delete from auth.users where email like 'p30-%@example.com';
