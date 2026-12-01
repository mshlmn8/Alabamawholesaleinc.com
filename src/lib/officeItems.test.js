import { describe, expect, it } from 'vitest';
import { displayOfficeName, linkExistingProducts, officeItemProblems, parseOfficeCsv, prepareOfficeItem } from './officeItems.js';

const FILE = [
  'item_number,product_name,price,note',
  '12695,CGR SS BLK SMOOTH 2/1.69 2PK-15CT,18.29,',
  '1297,FAYGO CAN 12OZ 24CT,9.49,',
  '11674,VAPE SHROOM PUFF DISPOSABLE 3G PINEAPPLE,11.99,5 flavors of this kind sold in Nov (ask for full list)',
  '3336,KLEENEX TOILET PAPER SINGLE,0.69,',
].join('\n');

describe('prepareOfficeItem', () => {
  it('cleans the warehouse name and keeps the item number as the key', () => {
    const item = prepareOfficeItem({ item_number: '12695', product_name: 'CGR SS BLK SMOOTH 2/1.69 2PK-15CT', price: '18.29', note: '' });
    expect(item.item_number).toBe('12695');
    expect(item.sku).toBe('12695');
    expect(item.brand).toBe('Swisher Sweets');
    expect(item.cat).toBe('TOBACCO');
    expect(item.sub).toBe('Cigars & Cigarillos');
    expect(item.sell_unit).toBe('15-count');
    expect(item.active).toBe(true);
    expect(item.price).toBe(18.29);
    expect(displayOfficeName('BLUNTPOWER AIRFRESHNERS ASSORTED')).toBe('Bluntpower Air Fresheners Assorted');
  });

  it('keeps a collapsed flavor kind as one product and holds mushroom items off the storefront', () => {
    const vape = prepareOfficeItem({
      item_number: '11674', product_name: 'VAPE SHROOM PUFF DISPOSABLE 3G PINEAPPLE', price: '11.99',
      note: '5 flavors of this kind sold in Nov (ask for full list)',
    });
    expect(vape.flavorCount).toBe(5);
    expect(vape.active).toBe(false);
    expect(vape.description).toMatch(/Sold in 5 flavors/);
    expect(vape.variant_axis).toBe('Flavor');
    expect(vape.sub).toBe('Mushroom Products');
    const leaf = prepareOfficeItem({ item_number: '9001', product_name: 'KRATOM BALI POWDER 100G', price: '8.00', note: '' });
    expect(leaf.active).toBe(false);
    expect(leaf.sub).toBe('Kratom & Kava');
  });

  it('reads the office file', () => {
    const items = parseOfficeCsv(FILE);
    expect(items.map((item) => item.item_number)).toEqual(['12695', '1297', '11674', '3336']);
    expect(items[1]).toMatchObject({ brand: 'Faygo', cat: 'DRINKS & BAGS', sub: 'Sodas', sell_unit: '24-count' });
    expect(items[3]).toMatchObject({ brand: 'Kleenex', cat: 'GROCERY', sub: 'Paper & Plastic' });
    expect(officeItemProblems(items)).toEqual([]);
  });

  it('links a brand only when the file and the site each have that brand once', () => {
    const items = [
      prepareOfficeItem({ item_number: '40', product_name: 'MED VISINE ADV 0.28oz', price: '2.69', note: '' }),
      prepareOfficeItem({ item_number: '41', product_name: 'CGR SS DIAMOND 2/1.39 30CT', price: '26', note: '' }),
    ];
    const links = linkExistingProducts(items, [
      { id: 30, name: 'Visine redness-relief eye drops', brand: 'Visine' },
      { id: 1, name: 'Swisher Sweets cigarillos', brand: 'Swisher Sweets' },
      { id: 4, name: 'Swisher Sweets BLK', brand: 'Swisher Sweets' },
    ]);
    expect(links).toEqual([{ item_number: '40', id: 30, price: 2.69 }]);
  });
});
