// Order lines keep a product id, not the department. The bundled catalog says
// which of those ids are tobacco or vape, so a past order and the order
// email can still mark "+ tax". Cart lines carry cat and sub themselves
// (priceTax.js) and do not use this.

import { ALL_PRODUCTS } from '../data/products.js';
import { priceAddsTax } from './priceTax.js';

const TAXABLE_IDS = new Set(ALL_PRODUCTS.filter((product) => priceAddsTax(product)).map((product) => product.id));

export function taxableOrderLine(item) {
  if (priceAddsTax(item)) return item;
  const id = item?.productId ?? item?.product_id;
  if (id != null && TAXABLE_IDS.has(Number(id))) return { cat: 'TOBACCO' };
  return null;
}
