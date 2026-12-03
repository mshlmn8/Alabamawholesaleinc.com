// Tobacco and vape prices are the merchandise price. Tax is extra: a real
// price shows "+ tax", and that tax is added after the price in the cart, at
// checkout, and on the order. The catalog has no single rate (Alabama tax
// differs by the product), so the amount is not folded into the unit price
// or the subtotal the order saves.

export const TAX_MARK = '+ tax';

// The tobacco department and vape lines (disposable vapes and vape pods).
// Hemp, rolling papers, cones, and cigarette tubes are not taxed. A filtered
// cigar that was filed under tubes still is. Hookah tobacco is taxed;
// charcoal and the other hookah gear are not.
export function priceAddsTax(product) {
  if (!product) return false;
  const name = String(product.name || product.product_name || '');
  const sub = String(product.sub || '');
  if (product.cat === 'NOVELTIES' && /vape/i.test(sub)) return true;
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
