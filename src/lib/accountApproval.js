// What /approve-account says after the owner presses Approve. The codes are
// approve_account_with_token's (supabase/migrations/20261202190000_email_account_approval.sql).
// Anything else, including a failed request, is a link that did not approve.

export function approvalOutcome(code) {
  if (code === 'approved') {
    return { title: 'Account approved', detail: 'This account can sign in and see prices.' };
  }
  if (code === 'already') {
    return { title: 'Already approved', detail: 'This account was already approved.' };
  }
  if (code === 'expired') {
    return { title: 'This link has expired', detail: 'It works for 14 days. Approve the account from Admin, or ask them to open it again.' };
  }
  if (code === 'closed') {
    return { title: 'This account can’t be approved from this link', detail: 'It isn’t waiting for approval. Check it in Admin.' };
  }
  return { title: 'This link isn’t valid', detail: 'It may have already been used.' };
}
