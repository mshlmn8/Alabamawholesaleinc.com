// Tobacco and vape prices are the merchandise price. Tax is extra: a real
// price shows "+ tax", and that tax is added after the price in the cart, at
// checkout, and on the order. The catalog has no single rate (Alabama tax
// differs by the product), so the amount is not folded into the unit price
// or the subtotal the order saves.

export const TAX_MARK = '+ tax';

// The whole tobacco department, and vape lines in novelties (disposable
// vapes and vape pods). Other novelties are not vapes.
export function priceAddsTax(product) {
  if (!product) return false;
  if (product.cat === 'TOBACCO') return true;
  return product.cat === 'NOVELTIES' && /vape/i.test(String(product.sub || ''));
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
