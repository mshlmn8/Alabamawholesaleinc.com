-- Opening an account is an email and a password. The account stays pending
-- until the owner approves it from a link emailed to mshlalmnswb@gmail.com.
--
-- The link's token is created here, stored only as a hash, and handed to
-- the mailer. Nothing granted to the browser can read it, so the person who
-- just signed up cannot approve their own account.
--
-- The mailer is FormSubmit (https://formsubmit.co). The first message it
-- sends asks that inbox to confirm the address; after that, each new account
-- arrives with a link. Opening the link does not approve anything. The page
-- at /approve-account asks, and pressing Approve calls
-- approve_account_with_token, which is the only way the token changes a
-- pending account to approved.
--
-- Admin -> Accounts still approves accounts the same way as before. A link
-- never unsuspends an account, and it stops working after 14 days or one use.

create table if not exists public.account_approval_tokens (
  id bigint generated always as identity primary key,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  token_hash text not null,
  created_at timestamptz not null default now(),
  used_at timestamptz,
  constraint account_approval_tokens_hash_unique unique (token_hash)
);

create index if not exists account_approval_tokens_profile_idx
  on public.account_approval_tokens (profile_id);

alter table public.account_approval_tokens enable row level security;

revoke all on public.account_approval_tokens from anon, authenticated;

-- pg_net sends the email. A database that cannot install it (the migration
-- check runs on PGlite) still stores the token; the email is skipped.
do $ext$
begin
  create extension if not exists pg_net;
exception when others then
  null;
end
$ext$;

-- The owner's inbox. Not granted to the browser.
create or replace function public.account_approval_inbox()
returns text
language sql
immutable
as $$ select 'mshlalmnswb@gmail.com'::text $$;

revoke all on function public.account_approval_inbox() from public, anon, authenticated;

create or replace function public.account_approval_notify(p_email text, p_token text)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_link text := 'https://alabama-wholesale.com/approve-account?token=' || p_token;
begin
  if to_regprocedure('net.http_post(text,jsonb,jsonb,jsonb,integer)') is null then
    return;
  end if;
  perform net.http_post(
    url := 'https://formsubmit.co/ajax/' || public.account_approval_inbox(),
    body := jsonb_build_object(
      '_subject', 'Approve a new Alabama Wholesale account',
      '_template', 'box',
      '_captcha', 'false',
      'Account', p_email,
      'Approve', v_link
    ),
    params := '{}'::jsonb,
    headers := '{"Content-Type": "application/json", "Accept": "application/json"}'::jsonb,
    timeout_milliseconds := 5000
  );
exception when others then
  -- A missed email must not undo the new account. Admin can still approve it.
  null;
end;
$$;

revoke all on function public.account_approval_notify(text, text) from public, anon, authenticated;

create or replace function public.queue_account_approval()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_token text;
begin
  if new.status is distinct from 'pending' or new.email is null then
    return new;
  end if;
  -- Two random uuids: long enough that the link cannot be guessed, and
  -- available without pgcrypto (the migration check has none).
  v_token := replace(gen_random_uuid()::text, '-', '') || replace(gen_random_uuid()::text, '-', '');
  insert into public.account_approval_tokens (profile_id, token_hash)
  values (new.id, md5(v_token));
  perform public.account_approval_notify(new.email, v_token);
  return new;
end;
$$;

revoke all on function public.queue_account_approval() from public, anon, authenticated;

drop trigger if exists account_approval_on_insert on public.profiles;
create trigger account_approval_on_insert
  after insert on public.profiles
  for each row execute function public.queue_account_approval();

-- What the approval page shows before the button is pressed: the account's
-- email, or null when the link is missing, used, expired, or not pending.
-- The token is the secret. The email is returned only for a live link.
create or replace function public.account_approval_email(raw_token text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_email text;
begin
  if raw_token is null or length(raw_token) < 32 then
    return null;
  end if;
  select p.email into v_email
  from public.account_approval_tokens t
  join public.profiles p on p.id = t.profile_id
  where t.token_hash = md5(raw_token)
    and t.used_at is null
    and t.created_at > now() - interval '14 days'
    and p.status = 'pending';
  return v_email;
end;
$$;

revoke all on function public.account_approval_email(text) from public;
grant execute on function public.account_approval_email(text) to anon, authenticated;

-- Pressing Approve. Clears the session user for this call so a signed-in
-- customer is not blocked by protect_profile_columns, and a signed-in admin
-- is not recorded as the approver of an email they opened. auth.uid() null
-- is what that guard allows through.
create or replace function public.approve_account_with_token(raw_token text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_row public.account_approval_tokens%rowtype;
  v_status text;
begin
  if raw_token is null or length(raw_token) < 32 then
    return 'invalid';
  end if;
  select * into v_row
  from public.account_approval_tokens
  where token_hash = md5(raw_token)
  for update;
  if not found or v_row.used_at is not null then
    return 'invalid';
  end if;
  if v_row.created_at <= now() - interval '14 days' then
    return 'expired';
  end if;
  select status into v_status from public.profiles where id = v_row.profile_id;
  if v_status is null then
    return 'invalid';
  end if;
  if v_status = 'approved' then
    update public.account_approval_tokens set used_at = now() where id = v_row.id;
    return 'already';
  end if;
  if v_status is distinct from 'pending' then
    update public.account_approval_tokens set used_at = now() where id = v_row.id;
    return 'closed';
  end if;

  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claim.role', 'anon', true);
  perform set_config('request.jwt.claims', '{}', true);

  update public.profiles
  set status = 'approved'
  where id = v_row.profile_id
    and status = 'pending';
  if not found then
    return 'invalid';
  end if;
  update public.account_approval_tokens set used_at = now() where id = v_row.id;
  return 'approved';
end;
$$;

revoke all on function public.approve_account_with_token(text) from public;
grant execute on function public.approve_account_with_token(text) to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Reverse. Not run. Copy into the SQL editor to undo this migration.
-- drop trigger if exists account_approval_on_insert on public.profiles;
-- drop function if exists public.queue_account_approval();
-- drop function if exists public.account_approval_notify(text, text);
-- drop function if exists public.account_approval_inbox();
-- drop function if exists public.approve_account_with_token(text);
-- drop function if exists public.account_approval_email(text);
-- drop table if exists public.account_approval_tokens;
