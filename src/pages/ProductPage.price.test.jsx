// The product page's price block for an approved buyer (AW-265): the tier's
// price, the list price and the saving from my_prices(), the SKU once it is
// known, and quantity × price = line total under the quantity. Amounts are
// test values.
import { fireEvent, render, screen } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { formatMoney } from '../lib/format.js';
import { presentMoney } from '../lib/pricing.js';
import { LOCAL_EXCISE_NOTE, stateExciseCents } from '../lib/stateExcise.js';
import { ProductPage } from './ProductPage.jsx';

vi.mock('../lib/announce.js', async (importOriginal) => ({ ...(await importOriginal()), announce: vi.fn() }));

const SNICKERS = { id: 162, sku: 'AW-SNICKERS', name: 'Snickers bars', brand: 'Snickers', cat: 'CANDIES', sub: 'Chocolate Bars', variants: ['Regular', 'King size'], variantAxis: 'Variety' };
const KITE = { id: 14, sku: 'AW-KITE', name: 'Kite cigarette tobacco', brand: 'Kite', cat: 'TOBACCO', sub: 'Cigarettes', variants: [] };
const VAPE = { id: 632, sku: '632', name: 'Pod Salt', brand: 'Pod Salt', cat: 'NOVELTIES', sub: 'Vape Pods', variants: [] };
const gadsden = { id: 'a', status: 'approved', store_city: 'Gadsden', state: 'AL' };
const SILVER = { tier: 'silver', label: 'Silver (5% off)', discountPct: 5 };
const approved = (props) => ({
  profile: { id: 'a', status: 'approved' }, isApprovedBuyer: true, pricesStatus: 'ready', priceTier: SILVER,
  priceOf: () => 32.35, listOf: () => 34.05, ...props,
});
const page = (product, props) => (
  <ProductPage productId={product.id} products={[product]} cart={{}} addLine={vi.fn(() => ({ key: 'k', qty: 1 }))} decLine={vi.fn()} profile={null} isApprovedBuyer={false} {...props} />
);
const lines = () => [...document.querySelector('.pd-price').children].map((el) => el.textContent);
const qtyNote = () => document.querySelector('.pd-line-total')?.textContent ?? null;
const qtyInput = () => screen.getByRole('group', { name: 'Quantity to add' }).querySelector('input');

describe('ProductPage price context (AW-265)', () => {
  it('shows a city excise line equal to the state amount for a Gadsden ship-to', () => {
    const state = stateExciseCents(VAPE);
    const view = render(page(VAPE, approved({ profile: gadsden })));
    const price = document.querySelector('.pd-price b').textContent;
    expect(price).toBe(presentMoney(32.35, VAPE));
    expect(price).not.toBe(presentMoney(32.35 + state / 100, VAPE));
    expect(document.querySelector('.city-excise').textContent).toBe(`City excise ${formatMoney(state / 100)}`);
    expect(document.querySelector('.excise-note')).toBeNull();
    view.rerender(page(VAPE, approved({ profile: { ...gadsden, store_city: 'Birmingham' } })));
    expect(document.querySelector('.city-excise')).toBeNull();
    expect(document.querySelector('.pd-price b').textContent).toBe(price);
    expect(document.querySelector('.excise-note').textContent).toBe(LOCAL_EXCISE_NOTE);
    view.rerender(page(KITE, approved({ profile: gadsden })));
    expect(document.querySelector('.city-excise')).toBeNull();
  });

  it('names the local excise once under a taxed price, and not on grocery', () => {
    const view = render(page(KITE, approved()));
    expect(document.querySelector('.excise-note').textContent).toBe(LOCAL_EXCISE_NOTE);
    view.rerender(page(SNICKERS, approved()));
    expect(document.querySelector('.excise-note')).toBeNull();
  });

  it('names the tier, strikes through the list price and says what is saved', () => {
    render(page(KITE, approved()));
    expect(lines()).toEqual(['$32.35 + tax', 'Silver price', 'list $34.05 · you save 5%']);
    expect(document.querySelector('.pd-sku')).toBeNull();
    const save = document.querySelector('.pd-save');
    expect(save.querySelector('s').textContent).toBe('$34.05');
    expect(save.querySelector('strong').textContent).toBe('5%');
  });

  it('asks to "Choose a variety", and names the chosen variant’s SKU once there is one', () => {
    render(page(SNICKERS, approved()));
    expect(lines()).toEqual(['$32.35', 'Silver price', 'list $34.05 · you save 5%']);
    expect(document.querySelector('.pd-variant-label').textContent).toBe('Choose a variety');
    expect(document.querySelector('.pd-sku')).toBeNull();
    fireEvent.click(screen.getByRole('radio', { name: 'King size' }));
    expect(document.body.textContent).not.toMatch(/AW-SNICKERS/);
  });

  it('shows no quantity × price line under the quantity', () => {
    render(page(KITE, approved()));
    expect(qtyNote()).toBeNull();
    fireEvent.change(qtyInput(), { target: { value: '6' } });
    fireEvent.blur(qtyInput());
    expect(qtyNote()).toBeNull();
    expect(document.body.textContent).not.toMatch(/× \$/);
  });

  it('leaves out the saving and the line total where they would not be one figure', () => {
    // Variants priced differently: "From", no list price, no line total.
    const view = render(page(SNICKERS, approved({ priceOf: (id, v) => (v === 'King size' ? 40.5 : 32.35), listOf: (id, v) => (v === 'King size' ? 42.6 : 34.05) })));
    expect(lines()).toEqual(['From $32.35', 'Silver price']);
    expect(qtyNote()).toBeNull();
    fireEvent.click(screen.getByRole('radio', { name: 'King size' }));
    expect(lines()).toEqual(['$40.50', 'Silver price', 'list $42.60 · you save 5%']);
    expect(qtyNote()).toBeNull();
    // A standard tier: the price, and no "Standard price" label.
    view.rerender(page(KITE, approved({ priceTier: { tier: 'standard', discountPct: 0 }, priceOf: () => 34.05 })));
    expect(lines()).toEqual(['$34.05 + tax']);
    // Price on request, or prices still loading: no tier price, no line total.
    view.rerender(page(KITE, approved({ priceOf: () => null, listOf: () => null })));
    expect(lines()).toEqual(['Price on request', 'Wholesale unit price']);
    expect(qtyNote()).toBeNull();
    view.rerender(page(KITE, approved({ priceOf: () => null, listOf: () => null, pricesStatus: 'loading', priceTier: null })));
    expect(lines()).toEqual(['Loading price…', 'Wholesale unit price']);
  });

  // Prices that didn't load (NEW-054): a sentence in body type, not a word in
  // price type; the site notice (pricesNotices.js) says why, with Try again.
  it('says the price didn’t load in a sentence, with no price figure, tier or line total', () => {
    const view = render(page(KITE, approved({ priceOf: () => null, listOf: () => null, pricesStatus: 'error', priceTier: null })));
    const slot = document.querySelector('.pd-price');
    expect(slot.className).toBe('pd-price is-locked');
    expect(slot.querySelector('b')).toBeNull();
    expect(lines()).toEqual(['Your price didn’t load.']);
    expect(slot.firstElementChild.tagName).toBe('P');
    expect(qtyNote()).toBeNull();
    expect(document.body.textContent).not.toMatch(/Wholesale unit price|Price didn’t load/);
    // Before a variant is chosen too.
    view.rerender(page(SNICKERS, approved({ priceOf: () => null, listOf: () => null, pricesStatus: 'error', priceTier: null })));
    expect(lines()).toEqual(['Your price didn’t load.']);
    // A price kept from an earlier load is still shown.
    view.rerender(page(KITE, approved({ pricesStatus: 'error' })));
    expect(lines()).toEqual(['$32.35 + tax', 'Silver price', 'list $34.05 · you save 5%']);
  });

  // The locked slot's own wording is AW-133's (ProductPage.locked.test.jsx).
  it('shows guests and accounts awaiting approval none of it', () => {
    const view = render(page(KITE, { priceOf: () => 32.35, listOf: () => 34.05, priceTier: SILVER }));
    expect(lines()[0]).toBe('Prices are shown to approved accounts.');
    expect(qtyNote()).toBeNull();
    expect(document.body.textContent).not.toMatch(/\$3[24]\.|you save|Silver price/);
    view.rerender(page(KITE, { profile: { id: 'p', status: 'pending' }, priceOf: () => 32.35, listOf: () => 34.05, priceTier: SILVER }));
    expect(lines()[0]).toBe('Pricing unlocks after your account is approved.');
    expect(qtyNote()).toBeNull();
    expect(document.body.textContent).not.toMatch(/\$3[24]\.|you save|Silver price/);
  });
});
