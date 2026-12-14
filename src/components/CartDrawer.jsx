// Slide-in cart: the lines in the cart, the estimated total (approved
// accounts; lines still waiting for a variant, and lines the trade desk
// prices, are left out of it, and a note under it says so, AW-103, NEW-063)
// and the way to checkout. Above the lines: products from an older cart that
// still need a variant (AW-354) and lines that can no longer be ordered
// (AW-083). A suspended account sees that ordering is paused, with the trade
// desk's phone and email, instead of the checkout button (AW-201). Everyone
// else goes to checkout, which asks a guest to sign in and tells an account
// under review it can order once approved (AW-014, AW-024).
// An empty cart shows the shared EmptyState with a way to the catalog, and
// no total or summary (AW-299).
//
// Removing a line (AW-042) is read out, and focus moves to the next line's
// quantity (else the line before), or to the drawer's heading when it was
// the last one, never to <body>. Closing hands focus back to the control
// that opened the drawer (ModalLayer); when that control has gone (the card
// stepper of a product just removed here), the page's heading takes it.
//
// Above the total, the cart's summary (CartSummary, AW-238): lines and units,
// and an approved buyer's progress to the order minimum and free delivery.
// On a short screen (a phone in landscape) and in the compact layout (a
// phone upright) it follows the lines instead, so the fixed foot takes no
// more height from the list than before (AW-152). On a very short window (a
// laptop at 400% zoom) the whole drawer scrolls, head, lines and foot
// together, and focus moved by Remove or the focus trap scrolls into view
// within it (index.css, NEW-085). After the lines, a note says where the
// cart is kept (AW-334): on this device, or with the account while it is
// saved there (cartSynced, src/lib/cartSync.js).

import { useEffect, useRef } from 'react';
import { BASKET, cartDeviceNote } from '../data/terms.js';
import { announce } from '../lib/announce.js';
import { LINE_CONTROL, focusLineSoon, keepFocusNear, neighbourKey } from '../lib/focus.js';
import { accountShipTo, cityExciseTotalLabel } from '../lib/cityVaporTax.js';
import { totalLabel } from '../lib/pricing.js';
import { LOCAL_EXCISE_NOTE, showsExciseNote } from '../lib/stateExcise.js';
import { variantExcludedText } from '../lib/cart.js';
import { Link, focusPageHeading } from '../lib/router.js';
import { MOBILE_QUERY, useMediaQuery } from '../lib/useMediaQuery.js';
import { PRICE_LOCK } from '../lib/accountStatus.js';
import { CallOrEmail } from './ContactLinks.jsx';
import { ModalLayer } from './ModalLayer.jsx';
import { CartLine } from './CartLine.jsx';
import { CartSummary } from './CartSummary.jsx';
import { EmptyState } from './EmptyState.jsx';
import { Icon } from './Icon.jsx';
import { SavedLinesNotice, UnavailableNotice } from './CartNotices.jsx';

// A screen too short to give the summary room in the fixed foot.
export const SHORT_DRAWER_QUERY = '(max-height: 31.25em)';

export function CartDrawer({
  open, onClose, items, total, setLine, chooseVariant, removeLine, removeLines, legacy = [], onDismissLegacy,
  profile, isApprovedBuyer, pricesStatus = 'ready', onLoginClick, isSuspended = false, cartSynced = false,
}) {
  const listRef = useRef(null);
  const wasOpen = useRef(open);
  // The summary goes after the lines where the list needs the room (AW-152).
  const shortScreen = useMediaQuery(SHORT_DRAWER_QUERY);
  const compact = useMediaQuery(MOBILE_QUERY);
  const short = shortScreen || compact;
  useEffect(() => {
    const closed = wasOpen.current && !open;
    wasOpen.current = open;
    if (closed && (!document.activeElement || document.activeElement === document.body)) focusPageHeading();
  }, [open]);
  if (!open) return null;
  // Remove on a line. The button goes with its line, so focus moves first (to the
  // heading) when no line is left, or after the redraw to a neighbour.
  const remove = (it, event) => {
    const next = neighbourKey(items.map(x => x.lineKey), it.lineKey);
    const dialog = event.currentTarget.closest('[role="dialog"]');
    if (!next) keepFocusNear(dialog);
    removeLine(it.lineKey);
    announce(`Removed ${it.name}.`);
    if (next) focusLineSoon(listRef.current, next, { selector: LINE_CONTROL, fallback: () => keepFocusNear(dialog) });
  };
  const unavailable = items.filter(it => it.unavailable);
  const basket = BASKET;
  const excluded = isApprovedBuyer ? variantExcludedText(items, pricesStatus) : '';
  // Guests are told prices are for approved accounts, with a way to
  // sign in; signed-in buyers who are not approved yet are told pricing is
  // waiting on approval instead, and suspended ones that the account is on
  // hold.
  const pendingBuyer = Boolean(profile) && !isApprovedBuyer;
  let note = 'Prices show for approved accounts';
  if (isSuspended) note = 'Account on hold';
  // The card's and checkout's words for it (accountStatus.js PRICE_LOCK).
  else if (pendingBuyer) note = PRICE_LOCK.pending.short;
  const shipTo = isApprovedBuyer ? accountShipTo(profile) : null;
  const cityTotal = cityExciseTotalLabel(items, shipTo);
  const summary = items.length > 0 && (
    <CartSummary items={items} total={total} isApprovedBuyer={isApprovedBuyer} isSuspended={isSuspended} pricesStatus={pricesStatus} />
  );
  return (
    <ModalLayer onClose={onClose}>
      <div className="overlay overlay-soft" aria-hidden="true" onClick={onClose} />
      <div className="drawer" role="dialog" aria-modal="true" aria-labelledby="cart-title">
        <div className="drawer-head">
          <h2 id="cart-title">{basket.title}</h2>
          <button className="icon-btn" type="button" onClick={onClose} aria-label="Close"><Icon name="close" /></button>
        </div>
        <div className="drawer-body">
          <SavedLinesNotice items={legacy} onDismiss={onDismissLegacy} onChoose={onClose} />
          <UnavailableNotice items={unavailable} onRemoveAll={removeLines} noun={basket.noun} />
          {items.length === 0 && (
            <EmptyState level={3} title={basket.empty} actions={<Link className="button" to="/catalog" onClick={onClose}>Browse the catalog</Link>}>
              Browse the catalog and add items to build an order.
            </EmptyState>
          )}
          {items.length > 0 && (
            <ul className="drawer-lines" aria-label={basket.items} ref={listRef}>
              {items.map(it => (
                <CartLine key={it.lineKey} item={it} layout="drawer" showPrice={isApprovedBuyer} pricesStatus={pricesStatus} shipTo={shipTo}
                          onSetQty={(n) => setLine(it.lineKey, n)} onChooseVariant={chooseVariant}
                          onRemove={(event) => remove(it, event)} onChoose={onClose} />
              ))}
            </ul>
          )}
          {short && summary}
          <p className="fine cart-device-note">{cartDeviceNote(Boolean(profile), cartSynced)}</p>
        </div>
        <div className="drawer-foot">
          {!short && summary}
          {items.length > 0 && <div className="drawer-total">
            <span>Estimated total</span>
            {isApprovedBuyer
              ? <span>{totalLabel(items, total, pricesStatus)}</span>
              : <span className="drawer-total-note">{note}</span>}
          </div>}
          {cityTotal && <div className="drawer-total city-excise-total"><span>City excise</span><span>{cityTotal}</span></div>}
          {excluded && <p className="total-note">{excluded}</p>}
          {isApprovedBuyer && showsExciseNote(items) && <p className="excise-note">{LOCAL_EXCISE_NOTE}</p>}
          {items.length > 0 && isSuspended && (
            <p className="notice drawer-paused">Ordering is paused on this account. <CallOrEmail after=" and a trade rep will help you sort it out." /></p>
          )}
          {items.length > 0 && !isSuspended && (
            <>
              <Link className="button wide" to="/checkout" onClick={onClose}>{basket.cta}</Link>
              {!isApprovedBuyer && !pendingBuyer && <button className="drawer-signin text-link" type="button" onClick={onLoginClick}>Sign in for pricing and ordering</button>}
            </>
          )}
        </div>
      </div>
    </ModalLayer>
  );
}
