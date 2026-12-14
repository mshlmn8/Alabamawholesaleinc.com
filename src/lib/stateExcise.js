// Alabama state excise is a flat dollar amount per wholesale unit, from the
// office tax file, matched to each product's item number. Sales tax is not
// added: these customers buy for resale. City vapor excise is not in the
// file. Gadsden, Jasper, and Oxford show an equal city line beside this
// state amount (src/lib/cityVaporTax.js). The price includes the state
// amount only.
//
// src/data/stateExcise.json holds cents by product id. A variant key
// ("625:10-count-light-flav") is used when that flavor's item is taxed
// differently from the product. A product in `unknown` is taxed, but the
// file has no amount yet, so the price keeps "+ tax". A product in neither
// list is not taxed.

import table from '../data/stateExcise.json' with { type: 'json' };
import { variantSlug } from './lines.js';
import { priceAddsTax } from './priceTax.js';

const CENTS = table.cents;
const VARIANTS = table.variants;
const UNKNOWN = new Set(table.unknown);

export const LOCAL_EXCISE_NOTE = 'Local city/county excise, where it applies, is added on the invoice.';

function productIdOf(product) {
  const id = Number(product?.id ?? product?.productId ?? product?.product_id);
  return Number.isFinite(id) ? id : null;
}

// Cents of state excise for one unit, or null when this product has no
// amount in the file.
export function stateExciseCents(product, variant = null) {
  const id = productIdOf(product);
  if (id == null) return null;
  if (variant) {
    const own = VARIANTS[`${id}:${variantSlug(variant)}`];
    if (own != null) return own;
  }
  const amount = CENTS[String(id)];
  return amount == null ? null : amount;
}

// 'amount' the state figure is known, 'mark' the item is taxed but the
// amount is not in the file, 'none' it is not taxed.
export function taxKind(product, variant = null) {
  if (stateExciseCents(product, variant) != null) return 'amount';
  const id = productIdOf(product);
  if (id != null && UNKNOWN.has(id)) return 'mark';
  if (priceAddsTax(product)) return 'mark';
  return 'none';
}

export function showsExciseNote(value, variant = null) {
  if (Array.isArray(value)) return value.some((item) => taxKind(item, item?.variant) !== 'none');
  return taxKind(value, variant) !== 'none';
}
