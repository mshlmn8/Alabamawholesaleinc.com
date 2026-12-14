// Catalog card: photo, name, brand/SKU, the price or pricing lock, and the
// add/stepper/choose control. The price is the signed-in buyer's, from
// priceOf(productId, variant) (App, src/lib/prices.jsx); products carry none
// (AW-003). A product whose variants are priced differently shows "From $x"
// (AW-030). The detail line names the brand and, when the product has a
// sell unit, what quantity 1 means (AW-031).
//
// From Cursor's PR #13: a product without a photo shows "Photo coming soon"
// (AW-029); a photo other rows share is not badged, and its alt calls it
// representative (AW-136); the placeholder brand "Assorted" isn't printed
// (AW-286); the
// buttons say "Select options" or "Add to order" (the basket is an order for
// everyone, AW-024), and an add shows "Added" for a moment and is announced
// (AW-057).
//
// An approved buyer's price is the card's figure, larger than the name
// (AW-107). The price row sits at the foot of the card, so the rows line
// up across a grid row. Prices that didn't load are "Your price didn’t load."
// in body type, like the lock text, never a word in price type (NEW-054); the
// site notice offers Try again.
//
// The card is an <article> named by its title (AW-170). The title is a real
// link to the product page, stretched over the whole card (.card-link::after
// in index.css), so the photo opens the product too, and a cmd- or
// middle-click or "Open in new tab" works; the price and the controls sit
// above it. The link's name is the product name.
//
// The add and choose controls are .button.ghost.sm. Their names start with
// the visible label and add the product for screen readers, "Add to order,
// Kite cigarette tobacco", so a list of buttons says which is which (AW-143,
// AW-170, WCAG 2.5.3). A comma rather than a colon: browsers put a space
// before visually hidden text, so a colon would read "Add to order : Kite…". Cursor's "Select options" label (AW-057) is kept for
// products with a choice. Once the product is in the cart the control is the
// shared QuantityInput (AW-013): typed or stepped, with − removing the line
// from 1.
//
// The detail line wraps between its values, never inside a SKU (AW-304,
// TextParts); a SKU longer than the card ends in an ellipsis, whole in the
// text and in its title.
//
// Feedback (AW-042, AW-072): an add shows the toast ("Added … to your
// order", with "View order"), which is also what is read out, once
// (src/lib/toast.js). Focus moves to the stepper that replaces the button
// (its + after a tap, so a phone's keyboard doesn't open), and back to the
// add button when − at 1 removes the product, which is announced.
//
// Nothing is printed over the photo (AW-055): the tag (BESTSELLER, NEW, DEAL,
// PREMIUM) is a chip in the kicker line beside the product line, and the
// department isn't repeated on the card. Only the badge on a shared photo
// (its sell unit or size word, AW-136) stays on the photo. The photo is lazy
// unless the page says `eager`; the first card of a department page is also
// `priority` (AW-323).
//
// Without pricing the card says why as plain text, one line, with no
// tab stop of its own (AW-224); the page shows one PricingNotice with Sign
// in and Apply above the grid instead of a sign-in link on every card.
// Callers may still pass onLoginClick. The words are PRICE_LOCK's `short`
// (NEW-050), from `account` (useAuth's, through App's cardProps) and
// `profile`:
//   nobody signed in        "Sign in for pricing": a guest has no account
//                           to approve
//   waiting for approval    "Pricing after approval"
//   on hold                 "Account on hold" (AW-101)
//   signed in, profile still loading or not loaded: an empty line of the
//                           same height, rather than a guess (NEW-002)

import { useEffect, useId, useRef, useState } from 'react';
import {
  isVariantAvailable, lineKey, optionCountLabel, parseLineKey, requiresVariantChoice, variantList,
} from '../lib/lines.js';
import { addedWithTax } from '../lib/priceTax.js';
import { accountShipTo, cityExciseCents, cityExciseLabel, sharedCityExciseCents } from '../lib/cityVaporTax.js';
import { PRICE_FAILED_SENTENCE, presentMoney, presentRange, priceDidNotLoad, priceLabel } from '../lib/pricing.js';
import { taxKind } from '../lib/stateExcise.js';
import { PRICE_LOCK, accountStatus } from '../lib/accountStatus.js';
import { SIZES } from '../lib/images.js';
import { Link } from '../lib/router.js';
import { announce } from '../lib/announce.js';
import { showToast } from '../lib/toast.js';
import { BASKET } from '../data/terms.js';
import { ProductPhoto } from './ProductPhoto.jsx';
import { ProductTag } from './ProductTag.jsx';
import { QuantityInput } from './QuantityInput.jsx';
import { TextParts, joinParts } from './TextParts.jsx';

const NO_PRICES = () => null;

// How long "Added" stays under the control after an add.
export const ADDED_NOTE_MS = 2000;

// The card shows no detail line under the name: no brand, no product code,
// and no "Sold by the …". Colors, flavors and varieties stay on the product
// page, where the buyer chooses one. cardDetailParts is the (empty) list the
// card would show as TextParts; cardDetail the same line as one string.
export function cardDetailParts() {
  return [];
}

export function cardDetail(p, options) {
  return joinParts(cardDetailParts(p, options));
}

// `sizes` is the photo's shown width (images.js SIZES): the rows of cards by
// default; the department grid passes its own (AW-322).
// The card's pricing lock (NEW-050), or '' while a signed-in account's
// profile is loading or didn't load.
export function cardLockText(profile, account = profile ? 'ready' : 'signed-out') {
  if (profile) return accountStatus(profile) === 'suspended' ? PRICE_LOCK.suspended.short : PRICE_LOCK.pending.short;
  return account === 'signed-out' ? PRICE_LOCK.guest.short : '';
}

export function ProductCard({
  p, profile = null, account = profile ? 'ready' : 'signed-out', isApprovedBuyer, priceOf = NO_PRICES, pricesStatus = 'off', cart, addLine, decLine, onLoginClick, eager = false, priority = false,
  sizes = SIZES.card,
}) {
  // Counts the adds since "Added" last went away; each add restarts its timer.
  const [adds, setAdds] = useState(0);
  useEffect(() => {
    if (!adds) return undefined;
    const timer = window.setTimeout(() => setAdds(0), ADDED_NOTE_MS);
    return () => window.clearTimeout(timer);
  }, [adds]);
  const productRoute = { page: 'product', productId: p.id };
  const variants = variantList(p);
  const choiceRequired = requiresVariantChoice(p);
  const onlyVariant = variants.length === 1 ? variants[0] : null;
  // Nothing to add (AW-030, NEW-052): the only variant is marked not
  // available, or every one of a product's variants is. The card says "Not
  // available" on a disabled button, and shows no price for it.
  const soldOut = onlyVariant != null
    ? !isVariantAvailable(p, onlyVariant)
    : choiceRequired && !variants.some((v) => isVariantAvailable(p, v));
  const key = lineKey(p.id, onlyVariant);
  const qty = choiceRequired
    ? Object.entries(cart).reduce((sum, [k, q]) => (parseLineKey(k).productId === Number(p.id) ? sum + Number(q) : sum), 0)
    : (Number(cart[key]) || 0);
  let shown = { unit: null, from: false };
  if (isApprovedBuyer) {
    shown = choiceRequired
      ? presentRange(p, variants.filter(v => isVariantAvailable(p, v)).map(v => [v, priceOf(p.id, v)]))
      : { unit: priceOf(p.id, onlyVariant), from: false, text: presentMoney(priceOf(p.id, onlyVariant), p, onlyVariant) };
  }
  const cityCents = isApprovedBuyer && shown.unit != null && !soldOut
    ? (choiceRequired
      ? sharedCityExciseCents(p, variants.filter(v => isVariantAvailable(p, v)), accountShipTo(profile))
      : cityExciseCents(p, onlyVariant, accountShipTo(profile)))
    : null;
  const cityLabel = cityExciseLabel(cityCents);
  const target = BASKET.noun;
  const lockText = isApprovedBuyer ? '' : cardLockText(profile, account);
  // Where focus goes once the control has changed: 'input' or 'plus' (the
  // stepper), 'add' (the add button), or nothing.
  const pendingFocus = useRef(null);
  const stepperRef = useRef(null);
  const addRef = useRef(null);
  // How the add button was last pressed (a pointer type, or '' for a key).
  const pressedWith = useRef('');
  useEffect(() => {
    const pending = pendingFocus.current;
    if (!pending) return;
    pendingFocus.current = null;
    if (pending === 'add') addRef.current?.focus();
    else if (pending === 'plus') stepperRef.current?.parentElement?.querySelector('button:last-of-type')?.focus();
    else stepperRef.current?.focus();
  }, [qty]);
  const add = () => {
    const tapped = pressedWith.current === 'touch' || pressedWith.current === 'pen';
    pressedWith.current = '';
    pendingFocus.current = tapped ? 'plus' : 'input';
    const added = addLine(p.id, onlyVariant);
    if (!added) {
      pendingFocus.current = null;
      return;
    }
    setAdds(n => n + 1);
    // Seen and heard once; the stepper announces its own steps.
    const addedText = `Added ${p.name} to your ${target}.`;
    showToast({ text: taxKind(p, onlyVariant) === 'amount' ? addedText : addedWithTax(addedText, p), action: { id: 'open-cart', label: BASKET.view } });
  };
  const remove = () => {
    pendingFocus.current = 'add';
    decLine(key, qty);
    announce(`Removed ${p.name} from your ${target}.`);
  };
  // A typed or stepped quantity, as a change from the one in the cart, with
  // the actions every page already passes (AW-013).
  const setQty = (n) => {
    if (n > qty) addLine(p.id, onlyVariant, n - qty);
    else if (n < qty) decLine(key, qty - n);
  };
  const titleId = useId();
  const countLabel = optionCountLabel(p);
  // A guest can't price a choice, so the choose button is the sign-in prompt
  // instead of "Select options". The lock line above it would repeat the
  // same words, so that line stays blank and keeps the row's height.
  const guestPrompt = account === 'signed-out' && choiceRequired && !soldOut;
  return (
    <article className="content-card" aria-labelledby={titleId}>
      <div className="card-block">
        <ProductPhoto product={p} sizes={sizes} priority={priority} loading={eager ? 'eager' : 'lazy'} />
      </div>
      <p className="card-kicker"><span>{p.sub}</span><ProductTag tag={p.tag} /></p>
      <h3 id={titleId}><Link className="card-link" to={productRoute}>{p.name}</Link></h3>
      {countLabel && <p className="card-detail">{countLabel}</p>}
      {cardDetailParts(p).length > 0 && <p className="card-detail"><TextParts parts={cardDetailParts(p)} /></p>}
      <span className="card-meta card-actions">
        {isApprovedBuyer && soldOut ? (
          // The price row keeps its height, so the cards in a row line up.
          <span className="card-price" />
        ) : isApprovedBuyer && priceDidNotLoad(shown.unit, pricesStatus) ? (
          // A sentence in body type, never a word in price type (NEW-054).
          <span className="card-price-failed">{PRICE_FAILED_SENTENCE}</span>
        ) : isApprovedBuyer ? (
          <span className="card-price">
            <b>{shown.unit != null ? (shown.text || presentMoney(shown.unit, p, onlyVariant, { from: shown.from })) : priceLabel(null, pricesStatus)}</b>
            {cityLabel && <span className="city-excise">{cityLabel}</span>}
          </span>
        ) : (
          // Its line stays while the account loads, so the rows of a grid
          // keep their height (NEW-050). A guest's choose button already
          // says the same words, so this line is blank there.
          <span className="lock" aria-hidden={lockText && !guestPrompt ? undefined : 'true'}>{guestPrompt ? '\u00A0' : (lockText || '\u00A0')}</span>
        )}
        {soldOut ? (
          <button className="button ghost sm card-add" type="button" disabled>Not available<span className="sr-only">{`, ${p.name}`}</span></button>
        ) : guestPrompt ? (
          <button className="button ghost sm card-add" type="button" onClick={onLoginClick}>
            <span>{PRICE_LOCK.guest.short}</span><span className="sr-only">{`, ${p.name}`}</span>
          </button>
        ) : choiceRequired ? (
          <Link className="button ghost sm card-add" to={productRoute}><span>{qty > 0 ? `Select options · ${qty}` : 'Select options'}</span><span className="sr-only">{`, ${p.name}`}</span></Link>
        ) : qty > 0 ? (
          <QuantityInput ref={stepperRef} className="card-stepper" value={qty} onChange={setQty} onRemove={remove} removeLabel={`Remove ${p.name}`}
                         label={`Quantity of ${p.name}`} groupLabel={`${p.name} quantity`} itemName={p.name} />
        ) : (
          <button ref={addRef} className="button ghost sm card-add" type="button" onClick={add} onPointerDown={(event) => { pressedWith.current = event.pointerType; }}>
            <span>{BASKET.add}</span><span className="sr-only">{`, ${p.name}`}</span>
          </button>
        )}
        <span className="added-note" aria-hidden="true">{adds ? 'Added' : ''}</span>
      </span>
    </article>
  );
}
