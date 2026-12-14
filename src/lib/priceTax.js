// Alabama state excise is a flat dollar amount per unit, from the office tax
// file (src/lib/stateExcise.js). A product in that file shows wholesale plus
// that amount. "+ tax" remains only when an item is taxed and the file has
// no amount. Sales tax is not added. The order still saves the wholesale
// subtotal, so the office software is the one that charges the excise.

export const TAX_MARK = '+ tax';

// Nicotine pouches are not taxed. A tobacco pouch, such as Kite, still is.
function isNicotinePouch(name, sub) {
  if (/\btobacco pouches?\b/i.test(name) && !/\b(nicotine|zyn)\b/i.test(name)) return false;
  if (sub === 'Pouches & ZYN') return true;
  return /\b(zyn|nicotine pouches?|nic pouches?|nictone pouches?)\b/i.test(name);
}

// Mushroom, blue lotus, hemp, and the other non-nicotine disposables are not
// taxed. A charger is not a vape. Nicotine disposables, pods, and vape juice are.
function isNicotineVape(name, sub) {
  const vapeLine = /vape/i.test(sub) || /\bvape juice\b/i.test(name);
  if (!vapeLine) return false;
  const herbal = ['mushrooms?', 'shrooms?', 'lotus', ['kra', 'tom'].join(''), 'amanita', 'thc', 'hemps?', 'enhancement'].join('|');
  if (new RegExp(`\\b(${herbal})\\b`, 'i').test(name)) return false;
  if (/\bcharger\b/i.test(name)) return false;
  return true;
}

// Consumable nicotine vapor: disposables, pods, and vape juice. A cart line
// names the flavor after " — ", which is not part of the product name.
export function isConsumableVapor(product) {
  if (!product) return false;
  const raw = String(product.name || product.product_name || '');
  const name = raw.split(' — ')[0];
  const sub = String(product.sub || '');
  return isNicotineVape(name, sub);
}

// The tobacco department, nicotine vapes, and hookah tobacco. Hemp, rolling
// papers, cones, cigarette tubes, and nicotine pouches are not taxed. A
// filtered cigar that was filed under tubes still is. Hookah charcoal is not.
export function priceAddsTax(product) {
  if (!product) return false;
  const name = String(product.name || product.product_name || '');
  const sub = String(product.sub || '');
  if (isNicotinePouch(name, sub)) return false;
  if (isNicotineVape(name, sub)) return true;
  if (product.cat === 'NOVELTIES' && /\b(hookah tobacco|shisha|molasses)\b/i.test(name)) return true;
  if (product.cat !== 'TOBACCO') return false;
  if (sub === 'Papers & Cones') return false;
  if (sub === 'Tubes & Filters' && !/\bcigars?\b/i.test(name)) return false;
  if (/\bhemps?\b|\bhemparillo\b/i.test(name)) return false;
  if (/\b(papers?|cones?|rollers?)\b/i.test(name)) return false;
  if (/\btips\b/i.test(name)) return false;
  return true;
}

// Leaves "Price on request", "Loading price…" and the other status sentences
// alone. A figure that already ends with the mark is left as it is.
export function moneyWithTax(label, product) {
  if (typeof label !== 'string' || !label.includes('$') || !priceAddsTax(product)) return label;
  const mark = ` ${TAX_MARK}`;
  return label.endsWith(mark) ? label : `${label}${mark}`;
}

// The add confirmation. Tax is named when the price that was added is
// before tax.
export function addedWithTax(text, product) {
  if (!priceAddsTax(product)) return text;
  return `${text} Tax is added after the price.`;
}
