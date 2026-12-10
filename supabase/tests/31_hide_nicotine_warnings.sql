-- Hide nicotine warnings (20261202290000): the flag starts off, a guest can
-- read it and is not allowed to change it, a buyer changes nothing, and
-- approved staff can turn it on. The row is put back to off at the end.

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-4000-8000-0000000031d1', 'p31-admin@example.test', '{"name": "P31 Admin"}'),
  ('00000000-0000-4000-8000-0000000031e1', 'p31-buyer@example.test', '{"name": "P31 Buyer"}');
update public.profiles set status = 'approved', role = 'admin' where id = '00000000-0000-4000-8000-0000000031d1';
update public.profiles set status = 'approved' where id = '00000000-0000-4000-8000-0000000031e1';

create or replace function pg_temp.p31_rows(statement text) returns integer language plpgsql as $$
declare n integer;
begin
  execute statement;
  get diagnostics n = row_count;
  return n;
end $$;

create or replace function pg_temp.p31_state(statement text) returns text language plpgsql as $$
declare c text;
begin
  execute statement;
  return null;
exception when others then
  get stacked diagnostics c = returned_sqlstate;
  return c;
end $$;

select test_anon();
do $$ begin
  assert (select hide_nicotine_warnings from public.site_settings where id) = false, 'the warning shows until staff hide it';
  assert pg_temp.p31_state($s$update public.site_settings set hide_nicotine_warnings = true$s$) = '42501', 'a guest cannot hide it';
end $$;
select test_reset();

select test_login('00000000-0000-4000-8000-0000000031e1');
do $$ begin
  assert pg_temp.p31_rows($s$update public.site_settings set hide_nicotine_warnings = true$s$) = 0, 'a buyer cannot hide it';
end $$;
select test_reset();

select test_login('00000000-0000-4000-8000-0000000031d1');
do $$ begin
  assert pg_temp.p31_rows($s$update public.site_settings set hide_nicotine_warnings = true where id$s$) = 1, 'staff can hide the warning';
  assert (select hide_nicotine_warnings from public.site_settings where id), 'the flag is on';
end $$;
select test_reset();

update public.site_settings set hide_nicotine_warnings = false where id;
