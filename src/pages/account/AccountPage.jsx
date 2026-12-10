// Account dashboard: profile summary and order history with a Reorder
// action per order.
//
// While the session and profile load it says so instead of showing the
// signed-out view (AW-186); a profile that fails to load gets Try again and
// Sign out (AW-089). App keys this page by account (AW-190). Under the email,
// Change password and Sign out (AW-252); Sign out, like the header's, only
// ends this browser's session, and "Sign out of all devices" ends the
// buyer's sessions everywhere (AW-337).
//
// A pending applicant uploads license documents right here (AW-085): the
// application dialog's 'View account status' and its failed-upload notes
// link to #documents. Approved and suspended accounts keep a link to /apply.
//
// Signed out, it says what an account gives and offers Sign in and
// Apply (AW-086). A link to #documents that arrives before the account
// does is brought into view with its heading focused once the account
// has loaded.
//
// Order history is OrderHistory (AW-104, AW-105): it gives up on a stalled
// request (AW-194), says when the buyer is offline and loads on reconnect
// (AW-344), and a load that failed says so in words, with Try again and the
// trade desk's phone and email (AW-326, AW-084).

import { useEffect, useRef } from 'react';
import { Link, revealAnchor, useLocation } from '../../lib/router.js';
import { tierDiscountText, tierName } from '../../lib/pricing.js';
import { Breadcrumbs, HOME_CRUMB } from '../../components/Breadcrumbs.jsx';
import { AccountLoading, AccountProblem } from '../../components/AccountStatus.jsx';
import { CallOrEmail } from '../../components/ContactLinks.jsx';
import { ApplicationDocuments } from '../../components/DocumentUploads.jsx';
import { accountStatusLabel, roleLabel } from '../../lib/accountLabels.js';
import { isStaffRole } from '../../lib/accountStatus.js';
import { OrderHistory } from './OrderHistory.jsx';

// Order history that didn't load (AW-084, AW-326) lives with the history now.
export { ORDERS_LOAD_ERROR, ORDER_HISTORY_ERRORS, OrdersLoadError } from './OrderHistory.jsx';

// The section a link can open My account at (AW-086): the license documents
// from the application dialog.
const REVEALED_SECTIONS = ['documents'];
// What an account gives, for a visitor who is signed out (AW-086).
export const SIGNED_OUT_TEXT = 'An account shows your order history and your wholesale prices once it is approved.';

export function AccountPage({
  profile, account = profile ? 'ready' : 'signed-out', onSignIn, onApplyClick, onRetry, retrying = false, onSignOut, onSignOutEverywhere,
  signingOut = false, products = [], addLines, onOpenCart, isBackendConfigured = true, pricesStatus, priceTier = null,
}) {
  // A link to #documents that arrived before the account did (a reload, or
  // sign-in from the application): when the account turns ready, the section
  // comes into view with its heading focused, once.
  // A page that was ready from the start had that from the router, and a
  // saved scroll position (Back, a reload) is left alone.
  const location = useLocation();
  const ready = account === 'ready' && !!profile;
  const wasReady = useRef(ready);
  const { hash } = location;
  const restored = !!location.restore;
  useEffect(() => {
    const was = wasReady.current;
    wasReady.current = ready;
    const id = hash.slice(1);
    if (!ready || was || restored || !REVEALED_SECTIONS.includes(id)) return undefined;
    return revealAnchor(id);
  }, [ready, hash, restored]);

  // The same heading element in every state, so focus on it survives the
  // profile arriving.
  if (account !== 'ready' || !profile) {
    return (
      <section>
        <div className="page-head">
          <Breadcrumbs items={[HOME_CRUMB, { label: 'My account' }]} />
          <p className="eyebrow">ACCOUNT</p>
          <h1>My account</h1>
          {account === 'loading' && <AccountLoading />}
          {account === 'no-profile' && (
            <AccountProblem onRetry={onRetry} retrying={retrying} onSignOut={onSignOut} signingOut={signingOut} />
          )}
          {account === 'signed-out' && <p>{SIGNED_OUT_TEXT}</p>}
          {account === 'signed-out' && (onSignIn || onApplyClick) && (
            <div className="dialog-actions compact-actions">
              {onSignIn && <button className="button" type="button" onClick={onSignIn}>Sign in</button>}
              {onApplyClick && <button className="button ghost" type="button" onClick={onApplyClick}>Apply for an account</button>}
            </div>
          )}
        </div>
      </section>
    );
  }

  const statusTone = profile.status === 'approved' ? 'ok' : 'warn';
  // The tier and what it means, from my_prices() once the prices are in
  // ('Silver · 5% off list', AW-265); until then the tier's name.
  const tierText = pricesStatus === 'ready' && priceTier ? tierDiscountText(priceTier) : tierName(profile.pricing_tier);

  return (
    <section>
      <div className="page-head">
        <Breadcrumbs items={[HOME_CRUMB, { label: 'My account' }]} />
        <p className="eyebrow">ACCOUNT</p>
        <h1>{profile.business || profile.name}</h1>
        <p>{profile.email}</p>
        {/* The password and this browser's sign-out, also on phones, where
            the header's Sign Out is in the menu (AW-252). */}
        <div className="dialog-actions compact-actions account-links">
          <Link className="text-link" to="/reset-password">Change password</Link>
          {/* Says 'Signing out…' while it works, like every other sign-out
              control; on phones the header's is hidden (NEW-068). */}
          {onSignOut && <button className="text-link" type="button" onClick={onSignOut} disabled={signingOut}><span>{signingOut ? 'Signing out…' : 'Sign out'}</span></button>}
        </div>
      </div>

      {/* Labels, not database values (AW-149); the role only for staff. */}
      <div className="account-stats">
        <Stat label="Account status" value={accountStatusLabel(profile.status)} tone={statusTone} />
        <Stat label="Pricing tier" value={tierText} asWritten />
        {isStaffRole(profile.role) && <Stat label="Role" value={roleLabel(profile.role)} />}
      </div>

      {/* A suspended account is told why nothing can be ordered, and who to
          call (AW-101): the sentence the cart and checkout use. */}
      {profile.status === 'suspended' && (
        <p className="notice">Ordering is paused on this account. <CallOrEmail after=" and a trade rep will help you sort it out." /></p>
      )}

      {/* Licence proof stays reachable after approval (AW-254). */}
      {profile.status !== 'pending' && (
        <p className="notice">License and resale documents: <Link className="text-link" to="/apply">view or replace</Link></p>
      )}

      {profile.status === 'pending' && (
        // No approval time is promised (AW-246, owner answer 2026-10).
        <p className="notice">Your account is awaiting approval. A trade rep will verify your retail license and activate pricing.</p>
      )}

      {profile.status === 'pending' && <ApplicationDocuments status="pending" disabled={!isBackendConfigured} id="documents" />}

      {onSignOutEverywhere && (
        <div className="account-signout">
          <button className="button ghost" type="button" onClick={onSignOutEverywhere} disabled={signingOut}>
            <span>{signingOut ? 'Signing out…' : 'Sign out of all devices'}</span>
          </button>
          <p className="result-note">Ends your sessions on every computer and phone, including this one. Sign out, at the top of this page, only signs out this browser.</p>
        </div>
      )}

      {/* Keyed: another account starts from nothing (AW-326). */}
      <OrderHistory key={profile.id} userId={profile.id} products={products} addLines={addLines} onOpenCart={onOpenCart} />
    </section>
  );
}

// asWritten: the value is already in sentence case ('Silver · 5% off list').
function Stat({ label, value, tone, asWritten = false }) {
  return (
    <div className={`stat-card${tone ? ` ${tone}` : ''}`}>
      <span>{label}</span>
      <b className={asWritten ? 'as-written' : undefined}>{value}</b>
    </div>
  );
}
