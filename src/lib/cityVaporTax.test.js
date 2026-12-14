import { describe, expect, it } from 'vitest';
import { formatMoney } from './format.js';
import { finalUnit } from './pricing.js';
import { stateExciseCents } from './stateExcise.js';
import {
  JASPER_POLICE_JURISDICTION_NOTE,
  accountShipTo, checkoutShipTo, cityExciseCents, cityExciseLabel, cityExciseTotalLabel,
  cityVaporTaxApplies, orderShipTo, sharedCityExciseCents,
} from './cityVaporTax.js';

// Product 632 has a filed state amount. The test product is classified as
// consumable vapor by its line, so the city figure can be compared to that
// state amount without depending on what 632 is in the warehouse file.
const VAPE = { id: 632, name: 'Pod Salt', cat: 'NOVELTIES', sub: 'Vape Pods' };
const CIGAR = { id: 625, name: 'Seneca', cat: 'TOBACCO', sub: 'Cigarettes' };
const GADSDEN = { city: 'Gadsden', state: 'AL' };
const JASPER = { city: 'Jasper', state: 'AL' };
const OXFORD = { city: 'Oxford', state: 'AL' };

describe('city vapor excise', () => {
  it('matches the state amount for a consumable vapor item in Gadsden, Jasper, and Oxford', () => {
    const state = stateExciseCents(VAPE);
    expect(state).toBeGreaterThan(0);
    for (const place of [GADSDEN, JASPER, OXFORD]) {
      expect(cityExciseCents(VAPE, null, place)).toBe(state);
    }
    expect(cityExciseLabel(state)).toBe(`City excise ${formatMoney(state / 100)}`);
    expect(cityExciseLabel(state, 4)).toBe(`City excise ${formatMoney(state / 100)} each · ${formatMoney((state * 4) / 100)}`);
    // The price the buyer already reads stays wholesale plus state only.
    expect(finalUnit(10, VAPE)).toBe(10 + state / 100);
  });

  it('accepts the three city names in any case, and a blank state as Alabama', () => {
    expect(cityVaporTaxApplies('  city of gadsden ', '')).toBe(true);
    expect(cityVaporTaxApplies('JASPER', 'alabama')).toBe(true);
    expect(cityVaporTaxApplies('Oxford, AL', null)).toBe(true);
    expect(cityVaporTaxApplies('Oxford', 'GA')).toBe(false);
    expect(cityVaporTaxApplies('Birmingham', 'AL')).toBe(false);
    expect(cityVaporTaxApplies('North Jasper', 'AL')).toBe(false);
    expect(cityVaporTaxApplies('', 'AL')).toBe(false);
  });

  it('leaves tobacco, hardware, herbal vapor, and items with no state amount alone', () => {
    expect(stateExciseCents(CIGAR)).toBeGreaterThan(0);
    expect(cityExciseCents(CIGAR, null, GADSDEN)).toBeNull();
    expect(cityExciseCents({ ...VAPE, name: 'Vape charger' }, null, JASPER)).toBeNull();
    expect(cityExciseCents({ ...VAPE, name: 'Blue Lotus disposable' }, null, OXFORD)).toBeNull();
    expect(cityExciseCents({ id: 999999, name: 'New juice', sub: 'Vape Juice' }, null, GADSDEN)).toBeNull();
    expect(cityExciseCents(VAPE, null, { city: 'Birmingham', state: 'AL' })).toBeNull();
  });

  it('keeps Jasper at the full city rate and records the police-jurisdiction half rate', () => {
    const state = stateExciseCents(VAPE);
    const city = cityExciseCents(VAPE, null, JASPER);
    expect(city).toBe(state);
    expect(city).toBeGreaterThan(state / 2);
    expect(JASPER_POLICE_JURISDICTION_NOTE).toMatch(/5¢\/mL/);
    expect(JASPER_POLICE_JURISDICTION_NOTE).toMatch(/Gadsden, Jasper, or Oxford/);
  });

  it('sums city excise across vapor lines and skips a cigar in the same order', () => {
    const state = stateExciseCents(VAPE);
    const items = [
      { ...VAPE, qty: 2, variant: null },
      { ...CIGAR, qty: 6, variant: '100s Blue' },
    ];
    expect(cityExciseTotalLabel(items, GADSDEN)).toBe(formatMoney((state * 2) / 100));
    expect(cityExciseTotalLabel(items, { city: 'Hoover', state: 'AL' })).toBe('');
  });

  it('uses the account city, the checkout ship-to, and the saved order address', () => {
    expect(accountShipTo({ store_city: 'Oxford', state: 'AL' })).toEqual(OXFORD);
    expect(accountShipTo(null)).toBeNull();
    expect(checkoutShipTo({ delivery: 'delivery', shipCity: 'Gadsden', shipState: 'AL' })).toEqual(GADSDEN);
    expect(checkoutShipTo({ delivery: 'willcall', shipCity: 'Gadsden', shipState: 'AL' })).toBeNull();
    expect(orderShipTo({ delivery: 'delivery', ship_city: 'Jasper', ship_state: 'AL' })).toEqual(JASPER);
    expect(orderShipTo({ delivery: 'willcall', ship_city: 'Jasper', ship_state: 'AL' })).toBeNull();
    expect(cityExciseCents(VAPE, null, checkoutShipTo({ delivery: 'willcall', shipCity: 'Jasper', shipState: 'AL' }))).toBeNull();
  });

  it('shows one city figure when every flavor shares it', () => {
    const state = stateExciseCents(VAPE);
    expect(sharedCityExciseCents(VAPE, ['Mint', 'Tobacco'], GADSDEN)).toBe(state);
    expect(sharedCityExciseCents(CIGAR, ['100s Blue', 'King Blue'], GADSDEN)).toBeNull();
  });
});
