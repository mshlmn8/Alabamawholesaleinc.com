// The page the owner's approval email opens. The address carries a one-time
// token. Loading it does not approve the account: that happens when Approve
// is pressed, so a mail program that opens links on its own cannot.
//
// The token stays in the address bar and is never printed on the page.

import { useEffect, useState } from 'react';
import { approvalOutcome } from '../../lib/accountApproval.js';
import { supabase } from '../../lib/supabase.js';
import { PageHead } from './SupportShell.jsx';

function tokenFromAddress() {
  try {
    return new URLSearchParams(window.location.search).get('token') || '';
  } catch {
    return '';
  }
}

export function ApproveAccountPage() {
  const [token] = useState(tokenFromAddress);
  const [email, setEmail] = useState('');
  const [phase, setPhase] = useState(token ? 'checking' : 'missing');
  const [busy, setBusy] = useState(false);
  const [outcome, setOutcome] = useState(null);

  useEffect(() => {
    if (!token || !supabase) return undefined;
    let cancelled = false;
    supabase.rpc('account_approval_email', { raw_token: token }).then(({ data, error }) => {
      if (cancelled) return;
      if (error || !data) setPhase('invalid');
      else {
        setEmail(data);
        setPhase('ready');
      }
    }, () => { if (!cancelled) setPhase('invalid'); });
    return () => { cancelled = true; };
  }, [token]);

  const approve = async () => {
    if (busy || !supabase) return;
    setBusy(true);
    try {
      const { data, error } = await supabase.rpc('approve_account_with_token', { raw_token: token });
      setOutcome(approvalOutcome(error ? 'invalid' : data));
      setPhase('done');
    } catch {
      setOutcome(approvalOutcome('invalid'));
      setPhase('done');
    } finally {
      setBusy(false);
    }
  };

  const title = phase === 'done' ? outcome.title : 'Approve an account';
  let detail = 'Open the approval link from the email.';
  if (!supabase && token) detail = 'Account approval isn’t available right now.';
  else if (phase === 'checking') detail = 'Checking this link…';
  else if (phase === 'invalid') detail = approvalOutcome('invalid').detail;
  else if (phase === 'ready') detail = `Approve the account for ${email}?`;
  else if (phase === 'done') detail = outcome.detail;

  return (
    <section className="support-page">
      <PageHead crumb="Approve an account" eyebrow="NEW ACCOUNTS" title={title}>
        <p>{detail}</p>
      </PageHead>
      {phase === 'ready' && (
        <div className="dialog-actions">
          <button className="button" type="button" onClick={approve} disabled={busy}>
            <span>{busy ? 'Approving…' : 'Approve'}</span>
          </button>
        </div>
      )}
    </section>
  );
}
