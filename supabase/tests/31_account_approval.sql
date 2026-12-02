-- 20261202190000_email_account_approval.sql: a new account is pending, a
-- one-time link approves it, and the token is not readable by the browser.
insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-4000-8000-0000000031a1', 'new-account@example.com', '{}'),
  ('00000000-0000-4000-8000-0000000031b1', 'other-customer@example.com', '{}'),
  ('00000000-0000-4000-8000-0000000031c1', 'held-account@example.com', '{}');

do $$ begin
  assert (select status from public.profiles where id = '00000000-0000-4000-8000-0000000031a1') = 'pending',
    'a new account starts pending';
  assert (select count(*) from public.account_approval_tokens where profile_id = '00000000-0000-4000-8000-0000000031a1') = 1,
    'a new account gets one approval token';
end $$;

-- The known link, beside the random one the trigger stored.
insert into public.account_approval_tokens (profile_id, token_hash)
values ('00000000-0000-4000-8000-0000000031a1', md5('known-approval-token-0123456789abcdef'));

select test_anon();
do $$ begin
  assert public.account_approval_email('short') is null, 'a short token names nobody';
  assert public.account_approval_email('known-approval-token-0123456789abcdef') = 'new-account@example.com',
    'a live link names that account';
  begin
    perform 1 from public.account_approval_tokens;
    assert false, 'guests cannot read approval tokens';
  exception when insufficient_privilege then
    null;
  end;
  begin
    perform public.account_approval_notify('new-account@example.com', 'known-approval-token-0123456789abcdef');
    assert false, 'guests cannot send the approval email';
  exception when insufficient_privilege then
    null;
  end;
end $$;
select test_reset();

-- A signed-in customer, not an admin, can press Approve. The token decides.
select test_login('00000000-0000-4000-8000-0000000031b1');
do $$ begin
  assert public.approve_account_with_token('known-approval-token-0123456789abcdef') = 'approved',
    'the link approves the account';
  assert public.approve_account_with_token('known-approval-token-0123456789abcdef') = 'invalid',
    'the link works once';
  assert public.account_approval_email('known-approval-token-0123456789abcdef') is null,
    'a used link names nobody';
end $$;
select test_reset();

do $$ begin
  assert (select status from public.profiles where id = '00000000-0000-4000-8000-0000000031a1') = 'approved',
    'the account is approved';
  assert (select approved_at is not null and approved_by is null from public.profiles where id = '00000000-0000-4000-8000-0000000031a1'),
    'an email approval is stamped, and not attributed to whoever was signed in';
  assert exists (
    select 1 from public.profile_status_log
    where profile_id = '00000000-0000-4000-8000-0000000031a1'
      and old_status = 'pending' and new_status = 'approved' and changed_by is null
  ), 'the approval is in the account history';
end $$;

-- An old link does not approve, and a suspended account stays suspended.
insert into public.account_approval_tokens (profile_id, token_hash, created_at)
values (
  '00000000-0000-4000-8000-0000000031c1',
  md5('expired-approval-token-0123456789abcdef'),
  now() - interval '15 days'
);
insert into public.account_approval_tokens (profile_id, token_hash)
values ('00000000-0000-4000-8000-0000000031b1', md5('closed-approval-token-0123456789abcdef'));
update public.profiles set status = 'suspended' where id = '00000000-0000-4000-8000-0000000031b1';

select test_anon();
do $$ begin
  assert public.approve_account_with_token('expired-approval-token-0123456789abcdef') = 'expired',
    'a link older than 14 days does not approve';
  assert public.approve_account_with_token('closed-approval-token-0123456789abcdef') = 'closed',
    'a link does not unsuspend an account';
  assert public.account_approval_email('expired-approval-token-0123456789abcdef') is null, 'an expired link names nobody';
  assert public.account_approval_email('closed-approval-token-0123456789abcdef') is null, 'a closed account''s link names nobody';
end $$;
select test_reset();

do $$ begin
  assert (select status from public.profiles where id = '00000000-0000-4000-8000-0000000031c1') = 'pending',
    'an expired link leaves the account pending';
  assert (select status from public.profiles where id = '00000000-0000-4000-8000-0000000031b1') = 'suspended',
    'a closed link leaves the account suspended';
end $$;
