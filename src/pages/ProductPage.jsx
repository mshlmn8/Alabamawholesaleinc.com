// Product detail: photo, description, variant picker, price or pricing lock,
// quantity and add, then more products from the same line. App keys this
// page by product id, so another product starts with a fresh picker.
//
// savedQty is this product's quantity on the list of lines from an older
// cart that still need a variant (AW-354): it fills in the quantity, and
// adding a variant uses it up.
//
// The price is the signed-in buyer's, from priceOf(productId, variant) (App,
// src/lib/prices.jsx); products carry none (AW-003). It follows the chosen
// variant; before one is chosen, variants priced differently show "From $x"
// (AW-030).
//
// Around the price (AW-265), all from my_prices(): the buyer's tier ("Silver
// price"), the list price struck through and the tier's discount when there
// is one ("list $34.05 · you save 5%"; listOf and priceTier from App), and
// the SKU once it names what is added (a chosen or only variant), else
// "Choose a flavor". Under the quantity, quantity × price = the line total,
// worked in cents like the cart's.
//
// Variants (AW-233, AW-128): a product with several gets chips labelled with
// its axis ("Choose a flavor"), and a variant marked not available is a
// disabled chip that says so (AW-030). A product with one variant has no
// chips; its variant shows as text when the name doesn't already say it.
//
// The chips are one required choice (AW-235): a radiogroup named by the
// visible "Choose a flavor" above it, one radio per chip with a roving
// tabindex, and the arrow keys, Home and End move to the next variant that
// can be chosen and choose it. The add button stays enabled (AW-074): adding
// before a choice shows "Select a flavor…" under the chips and puts focus on
// the first variant that can be chosen.
//
// When no variant can be ordered (NEW-052: the only one, or every one, is
// marked not available) there is nothing to price or add: one sentence,
// "This product can’t be ordered right now.", and the trade desk's number
// take the place of the price slot and the quantity row, and the notes about
// adding (each variant separately, flavors, the saved quantity) and the line
// total are left out.
//
// The order of the purchase column (AW-163, AW-150). On a desktop: the
// variant chips and their note, the price slot, the sell unit, then the
// quantity and add row. In the compact layout (MOBILE_QUERY: tablets, phones,
// and phones held sideways) the quantity and add row comes straight after the
// chips, and the price slot after it, so the add button is on the first
// screen of a tablet. The order is the DOM's, not CSS order, so Tab follows
// what is seen. Then, in both, the SKU, the description, the flavor note and
// the fine print.
//
// The SKU follows the chosen variant for every visitor (AW-234), and the info
// column keeps one measure (AW-237, index.css).
//
// Back replaces the catalog trail (AW-230). A visit that already has a
// previous page returns there; a product opened on its own (a shared link,
// a new tab) goes back to its line, or its department, or the catalog.
// The row underneath (AW-231, src/lib/related.js) is the
// same brand first, then the line, filled from the department when the line
// is small; it is headed by the line when every pick is in it, else by the
// department, and its "View all" link goes to the one it names.
//
// The quantity to add is typed or stepped (QuantityInput, AW-013), and
// a bare cart line of this product (AW-011) doesn't count as "Already in"
// any variant.
//
// An add is confirmed by the toast (AW-072, AW-042): the quantity, the
// product and its variant, and "View order", also read out once
// (src/lib/toast.js). Focus stays on the add button.
//
// The photo opens larger (AW-236): the whole frame is a button that opens
// the photo in a dialog, with its credit. The dialog has its own rendition
// (LEFT-5): for a photo wider than the page's largest (1024px), a zoom WebP
// up to 1600px wide that only the dialog asks for, beside the 1024 one, so a
// sharp or large screen gets the detail and the page itself never loads it;
// otherwise the largest rendition, never enlarged past it. Escape, Back and
// the backdrop close it, and focus goes back to the photo. Without a photo,
// or when it failed to load, there is no button (index.css hides it next to
// "Photo coming soon"). Other views of a pack (its back) wait on photos from
// the owner.
//
// Until the live catalog has answered (AW-232), the page is drawn from the
// copy bundled with the site, which still lists a product staff have since
// deactivated. So while the first live load runs (catalogStatus 'loading',
// not settled) the add row is held: "Checking availability…" in its place, at
// its height, and nothing can be added. When the live catalog arrives the row
// comes back, or a product it doesn't have becomes "Product not found"
// (App). If that load fails (status 'error') the bundled copy is all there
// is, and adding works as before, so the page never waits for good.
//
// From Cursor's PR #13: "Photo coming soon" without a photo (AW-029), the
// Wikimedia credit under the photo (AW-033), and no placeholder brand
// "Assorted" (AW-286). A photo other rows share is not badged or captioned;
// its alt calls it representative (AW-136).

import { useRef, useState } from 'react';
import {
  informativeVariant, isVariantAvailable, lineKey, optionCountLabel, requiresVariantChoice, shownVariant, variantAxis, variantList,
} from '../lib/lines.js';
import { addedWithTax } from '../lib/priceTax.js';
import { accountShipTo, cityExciseCents, cityExciseLabel, sharedCityExciseCents } from '../lib/cityVaporTax.js';
import { PRICE_FAILED_SENTENCE, finalUnit, pctText, presentMoney, presentRange, priceDidNotLoad, priceLabel, tierName, variantPriceRange } from '../lib/pricing.js';
import { LOCAL_EXCISE_NOTE, showsExciseNote, taxKind } from '../lib/stateExcise.js';
import { CHECKING_ACCOUNT_TEXT, PRICES_NEED_PROFILE, PRICE_LOCK, accountStatus } from '../lib/accountStatus.js';
import { brandLabel, catLabel, formatMoney, photoAlt } from '../lib/format.js';
import { SIZES, zoomPicture, zoomSizes } from '../lib/images.js';
import { Link, useLocation } from '../lib/router.js';
import { hrefFor } from '../lib/routes.js';
import { useSite } from '../lib/siteSettings.js';
import { APPLY_LABEL, BASKET } from '../data/terms.js';
import { CallOrEmail } from '../components/ContactLinks.jsx';
import { ProductPhoto } from '../components/ProductPhoto.jsx';
import { Picture } from '../components/Picture.jsx';
import { ModalLayer } from '../components/ModalLayer.jsx';
import { photoCredit } from '../data/photoCredits.js';
import { photoForVariant, variantPhotoSlides } from '../lib/catalogRows.js';
import { ProductCard } from '../components/ProductCard.jsx';
import { ProductTag } from '../components/ProductTag.jsx';
import { NicotineWarning } from '../components/NicotineWarning.jsx';
import { showsNicotineWarning } from '../lib/regulated.js';
import { Icon } from '../components/Icon.jsx';
import { QuantityInput } from '../components/QuantityInput.jsx';
import { showToast } from '../lib/toast.js';
import { maxPerLineText } from '../lib/quantity.js';
import { relatedProducts } from '../lib/related.js';
import { MOBILE_QUERY, useMediaQuery } from '../lib/useMediaQuery.js';

const NO_PRICES = () => null;
// What the add row says while the live catalog is checked (AW-232).
export const CHECKING_AVAILABILITY_TEXT = 'Checking availability…';
// What takes the place of the price and the add row when no variant can be
// ordered (NEW-052), before the trade desk's number.
export const CANT_ORDER_TEXT = 'This product can’t be ordered right now.';

// Where Back goes when this page was opened on its own: the product's line,
// else its department, else the whole catalog.
export function productBackHref(product) {
  if (product?.cat && product?.sub) return hrefFor({ page: 'category', category: product.cat, sub: product.sub });
  if (product?.cat) return hrefFor({ page: 'category', category: product.cat });
  return '/catalog';
}

// True when Back can return to an earlier page of this visit. A direct open
// (action 'load') only counts when the previous address was this site, so
// Back never leaves for the search engine that sent the visitor.
export function canStepBack(action, { historyLength = 1, referrer = '', origin = '' } = {}) {
  if (historyLength <= 1) return false;
  if (action && action !== 'load') return true;
  if (!referrer || !origin) return false;
  try { return new URL(referrer).origin === origin; } catch { return false; }
}

function ProductBack({ product }) {
  const location = useLocation();
  const href = productBackHref(product);
  const onClick = (event) => {
    if (event.defaultPrevented || event.button !== 0) return;
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    const step = canStepBack(location?.action, {
      historyLength: window.history.length,
      referrer: document.referrer,
      origin: window.location.origin,
    });
    if (!step) return;
    event.preventDefault();
    window.history.back();
  };
  return (
    <Link className="pd-back" to={href} onClick={onClick}>
      <Icon name="chevron-left" />
      Back
    </Link>
  );
}

// The photo credit, under the photo and in the enlarged view (AW-033): the
// author, the licence linked to its deed, the change the build made
// ("resized"), and the file page. Both links leave the site in a new tab.
function PhotoCreditText({ credit }) {
  return (
    <>
      <span>{`Photo: ${credit.author}, `}</span>
      <a href={credit.licenceUrl} target="_blank" rel="noopener noreferrer"><span>{credit.licence}</span><Icon name="external" /><span className="sr-only"> (opens in a new tab)</span></a>
      <span>, resized.</span>
      {credit.source && <> <a href={credit.source} target="_blank" rel="noopener noreferrer">Wikimedia Commons<Icon name="external" /><span className="sr-only"> (opens in a new tab)</span></a></>}
    </>
  );
}

// The line under the photo, and under the enlarged one: a shared photo's note
// (AW-136), then the credit (AW-033).
function PhotoCaption({ note, credit }) {
  return (
    <>
      {note && <span className="photo-note">{credit ? `${note} ` : note}</span>}
      {credit && <PhotoCreditText credit={credit} />}
    </>
  );
}

export function ProductPage({
  productId, profile, account = profile ? 'ready' : 'signed-out', isApprovedBuyer, priceOf = NO_PRICES, pricesStatus = 'off', listOf = NO_PRICES, priceTier = null,
  cart, addLine, decLine, products, onLoginClick, onApplyClick, savedQty = 0, catalogStatus = 'ready', catalogSettled = true,
}) {
  const site = useSite();
  const [desiredQty, setDesiredQty] = useState(() => savedQty || 1);
  // What is left of the saved quantity after each add becomes the next one.
  const [prefilledFrom, setPrefilledFrom] = useState(savedQty);
  if (prefilledFrom !== savedQty) {
    setPrefilledFrom(savedQty);
    if (savedQty > 0) setDesiredQty(savedQty);
  }
  const [chosenVariant, setChosenVariant] = useState(null);
  const [photoVariant, setPhotoVariant] = useState(null);
  const [variantError, setVariantError] = useState(false);
  const chipsRef = useRef(null);
  const stripRef = useRef(null);
  // A button or a flavor chip scrolls the strip. Those scroll events must
  // not be read as the visitor scrolling, or the two fight.
  const stripFromCode = useRef(false);
  const [zoomOpen, setZoomOpen] = useState(false);
  // The compact layout puts the add row before the price (AW-150).
  const compact = useMediaQuery(MOBILE_QUERY);
  const p = products.find(x => Number(x.id) === Number(productId));
  // App renders NotFound for ids that are not in the catalog.
  if (!p) return null;
  // Shown from the bundled copy while the first live load runs (AW-232).
  const provisional = catalogStatus === 'loading' && !catalogSettled;
  const variants = variantList(p);
  const labelOf = (v) => shownVariant(v, variants);
  const axis = variantAxis(p);
  const available = (v) => isVariantAvailable(p, v);
  const choiceRequired = requiresVariantChoice(p);
  // A choice the catalog has since marked not available no longer counts.
  const chosen = chosenVariant && available(chosenVariant) ? chosenVariant : null;
  const selected = choiceRequired ? chosen : (variants.length === 1 ? variants[0] : null);
  const soleUnavailable = variants.length === 1 && !available(variants[0]);
  const choosable = variants.filter(available);
  // Nothing about this product can be ordered now (NEW-052).
  const noneAvailable = soleUnavailable || (choiceRequired && choosable.length === 0);
  // The chip Tab lands on: the chosen one, else the first that can be chosen.
  const tabStop = selected || choosable[0] || null;
  const soleShown = soleUnavailable ? variants[0] : informativeVariant(p);
  const key = lineKey(p.id, selected);
  // Before a variant is chosen, the key is the bare product id: a bare cart
  // line (a reorder that needs its variant, AW-011) is not "already in" it.
  const qty = choiceRequired && !selected ? 0 : (cart[key] || 0);
  const related = relatedProducts(products, p);
  const sameLine = related.every(x => x.sub === p.sub);
  const brand = brandLabel(p.brand);
  // A chosen flavor with its own packshot replaces the product photo.
  // Distinct packshots are a gallery: the next photo is the next flavor.
  const slides = variantPhotoSlides(p);
  const slideFor = (label) => slides.find((s) => s.variant === label || s.variants.includes(label));
  const viewing = [photoVariant, selected, slides[0]?.variant].find((label) => label && slideFor(label)) || null;
  const slide = slideFor(viewing) || null;
  const shownPhoto = slide?.product || photoForVariant(p, selected);
  const photoIndex = slide ? slides.indexOf(slide) : 0;
  const credit = shownPhoto.picture ? photoCredit(p) : null;
  // The enlarged photo's candidates: the largest rendition and the zoom one (AW-236).
  const zoomed = zoomPicture(shownPhoto.picture, shownPhoto.zoom);
  // An account on hold is told ordering is paused and who to call, not that
  // pricing waits for approval (AW-101).
  const onHold = !isApprovedBuyer && accountStatus(profile) === 'suspended';
  let shown = { unit: null, from: false };
  // The list price beside a single unit price: the chosen (or only)
  // variant's, or the one every available variant shares (AW-265).
  let list = null;
  if (isApprovedBuyer) {
    const pending = choiceRequired && !selected;
    shown = pending
      ? presentRange(p, variants.filter(available).map(v => [v, priceOf(p.id, v)]))
      : { unit: finalUnit(priceOf(p.id, selected), p, selected), from: false, text: presentMoney(priceOf(p.id, selected), p, selected) };
    if (shown.unit != null && !shown.from) {
      const lists = pending ? variantPriceRange(variants.filter(available).map(v => listOf(p.id, v))) : { unit: listOf(p.id, selected), from: false };
      list = lists.from ? null : lists.unit;
    }
  }
  const tier = tierName(priceTier?.tier);
  const discountPct = Number(priceTier?.discountPct) || 0;
  const showSaving = shown.unit != null && !shown.from && list != null && discountPct > 0;
  // "Standard price" is not shown. A named tier ("Silver price") is.
  const tierCaption = shown.unit != null && tier
    ? (/^standard$/i.test(tier) ? '' : `${tier} price`)
    : 'Wholesale unit price';
  // What the price slot says without a price. The account decides first
  // (NEW-002): Sign in and Apply only when nobody is signed in; while the
  // account is checked, a status in the shape of the pending line (the
  // height an approved price takes too, so the add row stays put); and when
  // the profile didn't load, one line, which the site notice's Try again
  // explains. A guest reads the grids' guest sentence (PRICE_LOCK.guest,
  // NEW-050).
  let lockedPrice = null;
  if (!isApprovedBuyer) {
    if (onHold) {
      lockedPrice = <p>{PRICE_LOCK.suspended.line} <CallOrEmail after=" and a trade rep will help you sort it out." /></p>;
    } else if (account === 'loading') {
      lockedPrice = <><p role="status">{CHECKING_ACCOUNT_TEXT}</p><div className="text-link pd-price-hold" aria-hidden="true">View approval status</div></>;
    } else if (account === 'no-profile') {
      lockedPrice = <p>{PRICES_NEED_PROFILE}</p>;
    } else if (profile) {
      lockedPrice = <><p>{PRICE_LOCK.pending.line}</p><Link className="text-link" to="/account">View approval status</Link></>;
    } else {
      lockedPrice = <><p>{PRICE_LOCK.guest.notice}</p><button className="button ghost" type="button" onClick={onLoginClick}>Sign in to see wholesale prices</button><button className="text-link" type="button" onClick={onApplyClick}>{APPLY_LABEL}</button></>;
    }
  } else if (priceDidNotLoad(shown.unit, pricesStatus)) {
    // An approved buyer's prices didn't load (NEW-054): a sentence, not a
    // word in price type; the site notice says why, with Try again.
    lockedPrice = <p>{PRICE_FAILED_SENTENCE}</p>;
  }
  const chipFor = (v) => chipsRef.current?.querySelectorAll('[role="radio"]')[variants.indexOf(v)] || null;
  const slideIndexFor = (label) => slides.findIndex((s) => s.variant === label || s.variants.includes(label));
  // The strip is one photo wide. Scrolling it, with a finger, a trackpad or
  // the scrollbar, lands on the next picture.
  const scrollStripTo = (label) => {
    const strip = stripRef.current;
    const index = slideIndexFor(label);
    const slide = index >= 0 ? strip?.children[index] : null;
    if (!strip || !slide) return;
    const left = slide.offsetLeft;
    if (Math.abs(strip.scrollLeft - left) < 2) return;
    stripFromCode.current = true;
    if (typeof strip.scrollTo === 'function') strip.scrollTo({ left, behavior: 'smooth' });
    else strip.scrollLeft = left;
  };
  const choose = (v) => {
    setChosenVariant(v);
    setPhotoVariant(v);
    setVariantError(false);
    scrollStripTo(v);
  };
  // The next or previous packshot, and that flavor when it can be ordered.
  const stepPhoto = (delta) => {
    if (slides.length < 2) return;
    const next = slides[(photoIndex + delta + slides.length) % slides.length];
    setPhotoVariant(next.variant);
    if (available(next.variant)) choose(next.variant);
    else scrollStripTo(next.variant);
  };
  const onStripScroll = () => {
    const strip = stripRef.current;
    const width = strip?.clientWidth || 0;
    if (!strip || width < 1) return;
    const index = Math.max(0, Math.min(slides.length - 1, Math.round(strip.scrollLeft / width)));
    if (stripFromCode.current) {
      if (Math.abs(strip.scrollLeft / width - index) < 0.04) stripFromCode.current = false;
      return;
    }
    const next = slides[index];
    if (!next || next.variant === viewing) return;
    setPhotoVariant(next.variant);
    if (available(next.variant)) {
      setChosenVariant(next.variant);
      setVariantError(false);
    }
  };
  // Arrows move to the next (or previous) variant that can be chosen, round
  // the ends; Home and End to the first and last. Each move chooses it, as in
  // a group of radio buttons. Space and Enter are the chip's own click.
  const STEPS = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 };
  const onChipKeyDown = (e) => {
    if (!(e.key in STEPS) && e.key !== 'Home' && e.key !== 'End') return;
    if (choosable.length === 0) return;
    e.preventDefault();
    const radios = [...e.currentTarget.querySelectorAll('[role="radio"]')];
    const from = Math.max(0, choosable.indexOf(variants[radios.indexOf(e.target)]));
    let to = from + (STEPS[e.key] || 0);
    if (e.key === 'Home') to = 0;
    if (e.key === 'End') to = choosable.length - 1;
    const next = choosable[(to + choosable.length) % choosable.length];
    choose(next);
    chipFor(next)?.focus();
  };
  const closeZoom = () => setZoomOpen(false);
  const handleAdd = () => {
    if (provisional) return;
    if (choiceRequired && !chosen) {
      setVariantError(true);
      chipFor(choosable[0])?.focus();
      return;
    }
    if (soleUnavailable) return;
    const added = addLine(p.id, selected, desiredQty);
    if (!added) return;
    const target = BASKET.noun;
    const what = `${p.name}${selected ? ` — ${labelOf(selected)}` : ''}`;
    // A line already near the limit takes only what fits (AW-013).
    const count = added.capped ? Math.max(0, added.qty - qty) : desiredQty;
    const text = count > 0
      ? (taxKind(p, selected) === 'amount'
        ? `Added ${count.toLocaleString('en-US')} × ${what} to your ${target}.`
        : addedWithTax(`Added ${count.toLocaleString('en-US')} × ${what} to your ${target}.`, p))
      : `Your ${target} already has ${added.qty.toLocaleString('en-US')} × ${what}.`;
    showToast({ text: added.capped ? `${text} ${maxPerLineText()}` : text, action: { id: 'open-cart', label: BASKET.view } });
    setDesiredQty(1);
  };
  const addRow = (
    <div key="add" className="qty-row" aria-hidden={provisional || undefined}>
      {/* Typed or stepped, 1 to 100,000 (AW-013). */}
      <QuantityInput value={desiredQty} onChange={setDesiredQty} min={1} label={`Quantity of ${p.name} to add`} groupLabel="Quantity to add" />
      <button className="button" type="button" onClick={handleAdd} disabled={provisional}><span>{BASKET.add}</span></button>
    </div>
  );
  // The purchase block's parts, keyed, so a change of layout moves them
  // rather than starting them over (the typed quantity stays).
  const priceSlot = (
    // No price yet (AW-133): a sentence and the one way forward, never a word in price type.
    <div key="price" className={lockedPrice ? 'pd-price is-locked' : 'pd-price'}>
      {lockedPrice || (
        <>
          <b>{shown.unit != null ? shown.text : priceLabel(null, pricesStatus)}</b>
          {tierCaption ? <span>{tierCaption}</span> : null}
          {showSaving && <span className="pd-save">list <s>{formatMoney(finalUnit(list, p, selected))}</s> · you save <strong>{pctText(discountPct)}</strong></span>}
        </>
      )}
    </div>
  );
  const addBlock = noneAvailable ? null : provisional ? (
    // While the live catalog is checked (AW-232) the row is there but
    // unseen, so the line over it has its height, and the page doesn't
    // move when it comes back.
    <div key="add" className="pd-add-hold">
      <p className="pd-checking" role="status">{CHECKING_AVAILABILITY_TEXT}</p>
      {addRow}
    </div>
  ) : addRow;
  const inCartNote = qty > 0
    ? <p key="in-cart" className="in-cart-note"><span>{`Already in ${BASKET.noun}: `}</span><strong>{qty}</strong><span>{selected ? ` · ${labelOf(selected)}` : ''}</span></p>
    : null;
  // Nothing to price or add (NEW-052): in the price slot's frame, a sentence
  // in body type and the trade desk, first in either layout.
  const priceOrNone = noneAvailable
    ? <div key="price" className="pd-price is-locked pd-cant-order"><p>{CANT_ORDER_TEXT} <CallOrEmail after=" to ask about it." /></p></div>
    : priceSlot;
  const cityCents = isApprovedBuyer && shown.unit != null && !noneAvailable
    ? ((choiceRequired && !selected)
      ? sharedCityExciseCents(p, variants.filter(available), accountShipTo(profile))
      : cityExciseCents(p, selected, accountShipTo(profile)))
    : null;
  const cityNote = cityCents != null
    ? <p className="city-excise pd-city-excise">{cityExciseLabel(cityCents)}</p>
    : null;
  const exciseNote = isApprovedBuyer && shown.unit != null && showsExciseNote(p, selected) && cityNote == null
    ? <p className="excise-note pd-excise-note">{LOCAL_EXCISE_NOTE}</p>
    : null;
  // The price leads on a desktop and follows the add row in the compact
  // layout (AW-150).
  const priceFirst = !compact || noneAvailable;

  return (
    <section>
      <div className="page-head is-flush">
        <ProductBack product={p} />
      </div>
      <div className="pd-grid">
        <figure className="pd-figure">
          <div className={slides.length > 1 ? 'pd-media has-photos' : 'pd-media'}>
            {slides.length > 1 ? (
              <div className="pd-photo-strip" ref={stripRef} onScroll={onStripScroll} onPointerDown={() => { stripFromCode.current = false; }}>
                {slides.map((s) => {
                  const shown = s.variant === viewing || s.variants.includes(viewing);
                  return (
                    <div key={s.variant} className={shown ? 'pd-photo-slide is-shown' : 'pd-photo-slide'}>
                      <ProductPhoto product={s.product} sizes={SIZES.detail} priority={s === slides[0]} />
                      {s.product.picture?.src && <button type="button" className="pd-zoom" aria-label={`Enlarge photo of ${p.name}`} tabIndex={shown ? 0 : -1} aria-hidden={shown ? undefined : true} onClick={(e) => { e.currentTarget.focus(); setZoomOpen(true); }} />}
                    </div>
                  );
                })}
              </div>
            ) : (
              <>
                <ProductPhoto product={shownPhoto} sizes={SIZES.detail} priority />
                {/* Focused on click too (Safari doesn't), so closing the dialog brings focus back here. */}
                {shownPhoto.picture?.src && <button type="button" className="pd-zoom" aria-label={`Enlarge photo of ${p.name}`} onClick={(e) => { e.currentTarget.focus(); setZoomOpen(true); }} />}
              </>
            )}
            {slides.length > 1 && (
              <>
                <button type="button" className="icon-btn pd-photo-prev" aria-label="Previous photo" onClick={(e) => { e.stopPropagation(); stepPhoto(-1); }}>
                  <Icon name="chevron-left" />
                </button>
                <button type="button" className="icon-btn pd-photo-next" aria-label="Next photo" onClick={(e) => { e.stopPropagation(); stepPhoto(1); }}>
                  <Icon name="chevron-right" />
                </button>
                <p className="pd-photo-count">{`${photoIndex + 1} of ${slides.length}`}</p>
              </>
            )}
          </div>
          {credit && (
            <figcaption className="photo-credit">
              <PhotoCaption credit={credit} />
            </figcaption>
          )}
        </figure>
        <div className="pd-info">
          {/* Site settings can hide this on every product. Warehouse photos keep theirs. */}
          {showsNicotineWarning(p) && !site.hideNicotineWarnings && <NicotineWarning />}
          {/* The tag is a chip beside the brand line, not over the photo (AW-055). */}
          <p className="pd-brand"><span>{brand ? `${brand} · ${p.sub}` : p.sub}</span><ProductTag tag={p.tag} /></p>
          <h1>{p.name}</h1>
          {optionCountLabel(p) && <p className="pd-option-count">{optionCountLabel(p)}</p>}
          {choiceRequired && <p id="pd-variant-label" className="pd-variant-label">{`Choose a ${axis.noun}`}</p>}
          {choiceRequired && (
            // eslint-disable-next-line jsx-a11y/interactive-supports-focus -- the radios inside take focus (roving tabindex); the group only hears their keys
            <div className="variant-chips" role="radiogroup" ref={chipsRef} aria-labelledby="pd-variant-label" aria-required="true"
                 aria-invalid={variantError || undefined} aria-describedby={variantError ? 'pd-variant-error' : undefined} onKeyDown={onChipKeyDown}>
              {variants.map(v => (
                <button key={v} type="button" role="radio" aria-checked={selected === v} tabIndex={v === tabStop ? 0 : -1} disabled={!available(v)} onClick={() => choose(v)}>{available(v) ? labelOf(v) : `${labelOf(v)} (not available)`}</button>
              ))}
            </div>
          )}
          {variantError && <p id="pd-variant-error" className="form-error" role="alert">{`Select a ${axis.noun} before adding this product.`}</p>}
          {soleShown && <p className="pd-desc">{`${axis.label}: ${labelOf(soleShown)}${soleUnavailable ? ' (not available)' : ''}`}</p>}
          {savedQty > 0 && !noneAvailable && <p className="pd-saved">{`From your last visit: quantity ${savedQty}.${choiceRequired ? ` Choose a ${axis.noun}, then add it.` : ''}`}</p>}
          {/* Price, quantity and add, "Already in": price first on a
              desktop, the add row first in the compact layout (AW-150);
              or the one sentence when nothing can be ordered (NEW-052). */}
          {priceFirst && priceOrNone}
          {priceFirst && cityNote}
          {priceFirst && exciseNote}
          {addBlock}
          {inCartNote}
          {!priceFirst && priceOrNone}
          {!priceFirst && cityNote}
          {!priceFirst && exciseNote}
          {/* The description and the flavor note after the price and the add
              row, so those are in the first screen (AW-163). Staff can show
              no description (AW-023, "Show no description"): then neither the
              stored or bundled text nor the generic sentence. */}
          {!p.descriptionHidden && <p className="pd-desc">{p.description || `Wholesale ${p.sub.toLowerCase()}${brand ? ` from ${brand}` : ''}.`}</p>}
          {choiceRequired && !noneAvailable && axis.label === 'Flavor' && <p className="in-cart-note pd-flavor-note">Flavors and availability change often. The trade desk confirms what is in stock.</p>}
        </div>
      </div>
      {related.length > 0 && (
        <section className="section">
          <div className="section-head">
            <div><h2>{sameLine ? `More ${p.sub}` : `More from ${catLabel(p.cat)}`}</h2></div>
            <Link to={{ page: 'category', category: p.cat, sub: sameLine ? p.sub : null }}>View all <span className="sr-only">{sameLine ? p.sub : catLabel(p.cat)}</span></Link>
          </div>
          <div className="card-grid card-rail">
            {related.map(r => <ProductCard key={r.id} p={r} profile={profile} account={account} isApprovedBuyer={isApprovedBuyer} priceOf={priceOf} pricesStatus={pricesStatus} cart={cart} addLine={addLine} decLine={decLine} onLoginClick={onLoginClick} />)}
          </div>
        </section>
      )}
      {zoomOpen && shownPhoto.picture?.src && (
        <ModalLayer onClose={closeZoom}>
          {/* Backdrop click is a mouse shortcut; Escape, Back (ModalLayer) and the Close button are the other ways out. */}
          {/* eslint-disable-next-line jsx-a11y/click-events-have-key-events, jsx-a11y/no-static-element-interactions */}
          <div className="overlay pd-zoom-overlay" onClick={closeZoom}>
            {/* Keeps clicks inside the dialog from reaching the backdrop. */}
            {/* eslint-disable-next-line jsx-a11y/click-events-have-key-events, jsx-a11y/no-noninteractive-element-interactions */}
            <div className="dialog pd-zoom-dialog scale-in" role="dialog" aria-modal="true" aria-label={`Photo of ${p.name}`} onClick={(e) => e.stopPropagation()}>
              <button className="icon-btn" type="button" onClick={closeZoom} aria-label="Close"><Icon name="close" /></button>
              {/* Sized to the most the dialog shows, at most the zoom file's width, so the
                  browser takes the 1024 or the zoom rendition for the screen (AW-236). */}
              <Picture picture={zoomed} alt={photoAlt(p)} sizes={zoomSizes(zoomed?.width)} loading="eager" />
              {credit && <p className="photo-credit"><PhotoCaption credit={credit} /></p>}
            </div>
          </div>
        </ModalLayer>
      )}
    </section>
  );
}
