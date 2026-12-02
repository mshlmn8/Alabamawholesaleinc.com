import { describe, expect, it } from 'vitest';
import { ALL_PRODUCTS } from '../data/products.js';
import { taxableOrderLine } from './priceTaxCatalog.js';
import { addedWithTax, moneyWithTax, priceAddsTax } from './priceTax.js';

const kite = ALL_PRODUCTS.find((p) => p.sku === 'AW-KITE');
const vape = ALL_PRODUCTS.find((p) => p.cat === 'NOVELTIES' && /vape/i.test(p.sub));
const hookah = ALL_PRODUCTS.find((p) => p.sub === 'Hookah & Shisha');
const candy = ALL_PRODUCTS.find((p) => p.cat === 'CANDIES');

describe('priceAddsTax', () => {
  it('marks tobacco and vapes, and leaves other products alone', () => {
    expect(priceAddsTax(kite)).toBe(true);
    expect(priceAddsTax(vape)).toBe(true);
    expect(priceAddsTax(hookah)).toBe(false);
    expect(priceAddsTax(candy)).toBe(false);
    expect(priceAddsTax(null)).toBe(false);
  });

  it('recognizes an order line by its product id', () => {
    expect(taxableOrderLine({ product_id: kite.id })).toEqual({ cat: 'TOBACCO' });
    expect(taxableOrderLine({ productId: vape.id })).toEqual({ cat: 'TOBACCO' });
    expect(taxableOrderLine({ product_id: candy.id })).toBeNull();
    expect(taxableOrderLine({ cat: 'CANDIES', sub: 'Chocolate Bars' })).toBeNull();
  });

  it('puts "+ tax" after a money figure and leaves a status sentence', () => {
    expect(moneyWithTax('$12.50', kite)).toBe('$12.50 + tax');
    expect(moneyWithTax('From $12.50', vape)).toBe('From $12.50 + tax');
    expect(moneyWithTax('$12.50 each', kite)).toBe('$12.50 each + tax');
    expect(moneyWithTax('$12.50 + tax', kite)).toBe('$12.50 + tax');
    expect(moneyWithTax('Price on request', kite)).toBe('Price on request');
    expect(moneyWithTax('Loading price…', kite)).toBe('Loading price…');
    expect(moneyWithTax('$12.50', candy)).toBe('$12.50');
  });

  it('says tax is added after the price when that product is added', () => {
    expect(addedWithTax('Added 2 × Kite cigarette tobacco to your order.', kite))
      .toBe('Added 2 × Kite cigarette tobacco to your order. Tax is added after the price.');
    expect(addedWithTax('Added 1 × Snickers bars to your order.', candy))
      .toBe('Added 1 × Snickers bars to your order.');
  });
});
