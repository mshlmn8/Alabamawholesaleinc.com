// Municipal vapor products tax for three Alabama cities, beside the state
// vapor excise (src/lib/stateExcise.js). Gadsden (Etowah County), Jasper
// (Walker County), and Oxford (Calhoun County) each levy their own vapor
// products tax at the same 10¢/mL as the state. Counties levy no vapor tax,
// so there is no county line.
//
// The city amount equals the state amount already on that consumable vapor
// item. It is its own line. It is not added into the state figure, and it
// does not change the wholesale price.
//
// Jasper's police jurisdiction, outside the city limits and within 3 miles,
// is 5¢/mL. This module does not apply that half rate. A ship-to city of
// Jasper, Gadsden, or Oxford gets the full rate. Staff set that city on the
// account when the address is inside the city limits.

import { formatMoney } from './format.js';
import { isConsumableVapor } from './priceTax.js';
import { stateExciseCents } from './stateExcise.js';

const CITY_NAMES = new Set(['gadsden', 'jasper', 'oxford']);

export const JASPER_POLICE_JURISDICTION_NOTE = 'Jasper police jurisdiction (outside the city limits, within 3 miles) is 5¢/mL. The full city rate applies when the ship-to city is Gadsden, Jasper, or Oxford. Staff decide which accounts are inside those city limits.';

// "City of Gadsden" and "Gadsden, AL" are the same city. "North Jasper" is not.
export function shipToCityName(value) {
  return String(value ?? '')
    .trim()
    .toLowerCase()
    .replace(/\./g, '')
    .replace(/^city of\s+/, '')
    .replace(/,.*$/, '')
    .replace(/\s+/g, ' ')
    .trim();
}

// A blank state is Alabama: these accounts buy from an Alabama wholesaler.
// An explicit other state does not get this municipal tax.
export function shipToStateCode(value) {
  const text = String(value ?? '').trim().toLowerCase().replace(/\./g, '');
  if (!text || text === 'al' || text === 'alabama') return 'AL';
  return text.toUpperCase();
}

export function cityVaporTaxApplies(city, state) {
  if (shipToStateCode(state) !== 'AL') return false;
  return CITY_NAMES.has(shipToCityName(city));
}

export function accountShipTo(profile) {
  if (!profile) return null;
  return { city: profile.store_city, state: profile.state };
}

// Will-call is pickup at the warehouse, so it has no city ship-to.
export function checkoutShipTo(form) {
  if (!form || form.delivery === 'willcall') return null;
  return { city: form.shipCity, state: form.shipState };
}

export function orderShipTo(order) {
  if (!order || order.delivery === 'willcall') return null;
  return { city: order.ship_city ?? order.shipCity, state: order.ship_state ?? order.shipState };
}

function placeOf(place) {
  if (!place) return null;
  return cityVaporTaxApplies(place.city, place.state) ? place : null;
}

// Cents of city vapor excise for one unit, or null when this ship-to or
// this item has none. Equal to the state cents already on the item.
export function cityExciseCents(product, variant = null, place = null) {
  if (!placeOf(place)) return null;
  if (!isConsumableVapor(product)) return null;
  const stateCents = stateExciseCents(product, variant);
  return stateCents == null ? null : stateCents;
}

// One city figure for a card or a product still waiting on a flavor, when
// every flavor shares it. Null when they differ or any flavor has no amount.
export function sharedCityExciseCents(product, variants, place = null) {
  const list = (variants || []).filter((variant) => variant != null && variant !== '');
  if (list.length === 0) return cityExciseCents(product, null, place);
  const amounts = list.map((variant) => cityExciseCents(product, variant, place));
  if (amounts.some((cents) => cents == null) || amounts.some((cents) => cents !== amounts[0])) return null;
  return amounts[0];
}

export function cityExciseLabel(cents, qty = 1) {
  if (cents == null) return '';
  const unit = formatMoney(cents / 100);
  const n = Math.round(Number(qty) || 0);
  if (n > 1) return `City excise ${unit} each · ${formatMoney((cents * n) / 100)}`;
  return `City excise ${unit}`;
}

export function sumCityExciseCents(items, place = null) {
  if (!placeOf(place)) return null;
  let total = 0;
  let any = false;
  for (const item of items || []) {
    if (item?.needsVariant || item?.unavailable) continue;
    const cents = cityExciseCents(item, item?.variant, place);
    if (cents == null) continue;
    const qty = Math.round(Number(item?.qty) || 0);
    if (qty <= 0) continue;
    any = true;
    total += cents * qty;
  }
  return any ? total : null;
}

export function cityExciseTotalLabel(items, place = null) {
  const cents = sumCityExciseCents(items, place);
  return cents == null ? '' : formatMoney(cents / 100);
}
