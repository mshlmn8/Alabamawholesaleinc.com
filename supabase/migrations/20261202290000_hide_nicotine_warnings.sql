-- Staff can hide the nicotine warning on every product from Admin -> Site
-- settings. It stays on (false) until they turn it on. The storefront treats
-- a database without this column as off, so the warning keeps showing.
--
-- Reverse. Not run; copy into the SQL editor to undo this migration.
--
-- alter table public.site_settings drop column if exists hide_nicotine_warnings;

alter table public.site_settings
  add column if not exists hide_nicotine_warnings boolean not null default false;
