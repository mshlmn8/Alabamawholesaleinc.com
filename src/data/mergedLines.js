// Office rows folded into one parent product (20261202200000,
// 20261202300000). An old /product/:id address and a saved order for the
// child open the parent. `variant` is the choice that single row became.
// A child that already had several flavors has no single choice; the saved
// flavor is used when it still matches a label on the parent. Seneca
// filtered cigars (#1731) stay their own product.

export const MERGED_LINES = Object.freeze({
  // Black & Mild 25 count → #854
  643: Object.freeze({ productId: 854, variant: null }),
  638: Object.freeze({ productId: 854, variant: null }),
  760: Object.freeze({ productId: 854, variant: null }),
  688: Object.freeze({ productId: 854, variant: null }),
  1261: Object.freeze({ productId: 854, variant: null }),
  2574: Object.freeze({ productId: 854, variant: 'Casino plastic tip (9996)' }),
  682: Object.freeze({ productId: 854, variant: 'Jazz plastic (10270)' }),
  626: Object.freeze({ productId: 854, variant: 'Regular (675)' }),
  694: Object.freeze({ productId: 854, variant: 'Regular nice price (12030)' }),
  732: Object.freeze({ productId: 854, variant: 'Sweet plastic (13407)' }),
  1042: Object.freeze({ productId: 854, variant: 'Wine, 99¢' }),
  // Black & Mild 5-pack → #702
  623: Object.freeze({ productId: 702, variant: 'Regular (668)' }),
  653: Object.freeze({ productId: 702, variant: null }),
  766: Object.freeze({ productId: 702, variant: null }),
  1856: Object.freeze({ productId: 702, variant: 'Jazz plastic (10786)' }),
  // Swisher Sweets BLK at $14.99 → #681. Cherry ($14.59) and the 30-count
  // grape ($27.86) stay their own products.
  662: Object.freeze({ productId: 681, variant: 'Wine (11066)' }),
  // Swisher Sweets minis → #712
  1762: Object.freeze({ productId: 712, variant: null }),
  2298: Object.freeze({ productId: 712, variant: 'Grape, 3/$1.79' }),
  1575: Object.freeze({ productId: 712, variant: 'Diamond 6-pack (6074)' }),
  1477: Object.freeze({ productId: 712, variant: 'Buy one get one (1589)' }),
  // Scales, one parent per brand name.
  1104: Object.freeze({ productId: 1760, variant: 'Blade-100 (2490)' }),
  1260: Object.freeze({ productId: 1760, variant: 'AWS-220 (11192)' }),
  1401: Object.freeze({ productId: 1760, variant: 'AWS-501 (10591)' }),
  1766: Object.freeze({ productId: 1760, variant: 'Scoop-300 (11197)' }),
  1653: Object.freeze({ productId: 1760, variant: 'Scoop-650 (11198)' }),
  2052: Object.freeze({ productId: 1110, variant: 'AWS-100 (4391)' }),
  1100: Object.freeze({ productId: 1110, variant: 'MS-750 (12318)' }),
  1883: Object.freeze({ productId: 1110, variant: 'Micro-250 (12319)' }),
  2530: Object.freeze({ productId: 1110, variant: 'ES-600 (6984)' }),
  2166: Object.freeze({ productId: 1110, variant: 'Bolt-250 (12320)' }),
  2380: Object.freeze({ productId: 1110, variant: 'Note-250 (12322)' }),
  1119: Object.freeze({ productId: 1110, variant: 'Axis-100 (12317)' }),
  975: Object.freeze({ productId: 1148, variant: 'AWS-600 (1400)' }),
  1878: Object.freeze({ productId: 1148, variant: 'DT-A201 (11946)' }),
  // Seneca 100s, king size and 10-count cigars → #625. Filtered cigars stay.
  655: Object.freeze({ productId: 625, variant: null }),
  1321: Object.freeze({ productId: 625, variant: null }),
  1524: Object.freeze({ productId: 625, variant: '10 count Full Flav' }),
});

export function mergedLine(id) {
  return MERGED_LINES[Number(id)] || null;
}

// Varieties whose office code was the only thing telling them apart. The
// stored name is now the tip or the deal. A saved line still carrying the
// old slug resolves to that name.
export const VARIANT_RENAMES = Object.freeze({
  854: Object.freeze({
    'wine-673': 'Wine, wood tip',
    'wine-12761': 'Wine, $1.19',
    'wine-9554': 'Wine, 99¢',
    'sweet-9344': 'Sweet, plastic tip',
    'sweet-10356': 'Sweet, plastic tip, $1.19',
    'sweet-11255': 'Sweet, nice price',
    'casino-9411': 'Casino, plastic tip',
    'casino-11439': 'Casino, nice price',
    'jazz-10311': 'Jazz, plastic tip, $1.19',
    'jazz-1585': 'Jazz, wood tip',
    'reg-10432': 'Regular, $1.19',
  }),
  702: Object.freeze({
    'wine-664': 'Wine, wood tip',
    'original-666': 'Original, wood tip',
    'original-6257': 'Original, filter tip',
  }),
  712: Object.freeze({
    'grape-10410': 'Grape, 3/$1.79',
  }),
});

export function renamedVariant(productId, slug) {
  return VARIANT_RENAMES[Number(productId)]?.[slug] || null;
}
