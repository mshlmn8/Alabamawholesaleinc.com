import { describe, expect, it } from 'vitest';
import { finalUnit, presentLineTotal, presentMoney, totalLabel } from './pricing.js';
import { LOCAL_EXCISE_NOTE, showsExciseNote, stateExciseCents, taxKind } from './stateExcise.js';

const seneca = { id: 625, name: 'Seneca', cat: 'TOBACCO', sub: 'Cigarettes' };
const swisher = { id: 628, name: 'Swisher Sweets 30 count', cat: 'TOBACCO', sub: 'Cigars & Cigarillos' };
const candy = { id: 162, name: 'Snickers bars', cat: 'CANDIES', sub: 'Chocolate Bars' };

describe('state excise', () => {
  it('adds the flat state amount to the wholesale price', () => {
    expect(stateExciseCents(seneca, '100s Blue')).toBe(675);
    expect(stateExciseCents(seneca, 'King Blue')).toBe(675);
    expect(finalUnit(29.29, seneca, '100s Blue')).toBe(36.04);
    expect(presentMoney(29.29, seneca, '100s Blue', { each: true })).toBe('$36.04 each');
    expect(stateExciseCents(swisher, 'Blueberry')).toBe(243);
    expect(finalUnit(26.86, swisher, 'Blueberry')).toBe(29.29);
    expect(presentLineTotal(26.86, swisher, 1, 'Blueberry')).toBe('$29.29');
  });

  it('uses the 10-count cigar amount on those Seneca flavors', () => {
    expect(stateExciseCents(seneca, '10 count Light Flav')).toBe(300);
    expect(stateExciseCents(seneca, '10 count Menthol')).toBe(300);
    expect(stateExciseCents(seneca, '10 count Full Flav')).toBe(300);
    expect(finalUnit(10, seneca, '10 count Full Flav')).toBe(13);
  });

  it('leaves a taxed item with no amount as "+ tax", and a grocery item unmarked', () => {
    const unknown = { id: 1179, name: 'Untaxed amount', cat: 'TOBACCO' };
    expect(stateExciseCents(unknown)).toBeNull();
    expect(taxKind(unknown)).toBe('mark');
    expect(presentMoney(5, unknown)).toBe('$5.00 + tax');
    expect(taxKind(candy)).toBe('none');
    expect(presentMoney(3.25, candy)).toBe('$3.25');
    expect(showsExciseNote(candy)).toBe(false);
    expect(showsExciseNote([seneca, candy])).toBe(true);
  });

  it('puts the state amount in the estimated total and keeps the saved subtotal separate', () => {
    const lines = [
      { productId: 625, variant: '100s Blue', price: 29.29, qty: 1, cat: 'TOBACCO' },
      { productId: 628, variant: 'Blueberry', price: 26.86, qty: 1, cat: 'TOBACCO' },
    ];
    expect(totalLabel(lines, 56.15, 'ready')).toBe('$65.33');
    expect(LOCAL_EXCISE_NOTE).toBe('Local city/county excise, where it applies, is added on the invoice.');
  });

  it('keeps "+ tax" on a taxed product that is not in the file', () => {
    const kite = { productId: 14, price: 13.4, qty: 3, cat: 'TOBACCO', name: 'Kite' };
    expect(totalLabel([kite], 40.2, 'ready')).toBe('$40.20 + tax');
  });
});
