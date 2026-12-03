// Office rows folded into one parent product (20261202200000,
// 20261202310000, 20261202320000, 20261202330000, 20261202340000). An old
// /product/:id address and a saved order for the child open the parent.
// `variant` is the choice that single row became. A child that already had
// several flavors has no single choice; the saved flavor is used when it
// still matches a label on the parent.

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
  // 24/7 100s and king size → #670. The old seed page opens it too.
  719: Object.freeze({ productId: 670, variant: '100s Full Flavor' }),
  819: Object.freeze({ productId: 670, variant: null }),
  850: Object.freeze({ productId: 670, variant: 'King Full Flavor' }),
  209: Object.freeze({ productId: 670, variant: null }),
  // Every Swisher Sweets Black and BLK → #681.
  661: Object.freeze({ productId: 681, variant: null }),
  621: Object.freeze({ productId: 681, variant: null }),
  1138: Object.freeze({ productId: 681, variant: 'Cherry, save' }),
  867: Object.freeze({ productId: 681, variant: 'Grape, 30 count' }),
  4: Object.freeze({ productId: 681, variant: null }),
  // Backwood 5-pack and 8 x 5-pack → #742.
  987: Object.freeze({ productId: 742, variant: null }),
  11: Object.freeze({ productId: 742, variant: null }),
  // Dutch 2/$1.29 and the 30 count → #1430.
  988: Object.freeze({ productId: 1430, variant: null }),
  2666: Object.freeze({ productId: 1430, variant: 'Blue Razz Fusion' }),
  // Swisher Sweets 30 count, both prices → #628.
  1349: Object.freeze({ productId: 628, variant: null }),
  // Backwood 5-pack also takes Dark Stout and the city edition.
  2068: Object.freeze({ productId: 742, variant: 'Dark Stout' }),
  1713: Object.freeze({ productId: 742, variant: null }),
  // True Wraps 5-pack. The 2-pack stays #1358.
  1238: Object.freeze({ productId: 1128, variant: 'Original' }),
  // Swisher leaf wraps. The foil 99¢ row is removed, not folded.
  756: Object.freeze({ productId: 804, variant: 'Original' }),
  1264: Object.freeze({ productId: 900, variant: 'Russian Cream' }),
  2623: Object.freeze({ productId: 804, variant: 'Cognac' }),
  1862: Object.freeze({ productId: 804, variant: 'Dark Stout' }),
  2352: Object.freeze({ productId: 804, variant: 'Green tin' }),
  // 4 Kings wraps at $19.99. The 4/$1.29 line stays #1023.
  711: Object.freeze({ productId: 1087, variant: null }),
  835: Object.freeze({ productId: 1087, variant: null }),
  942: Object.freeze({ productId: 1087, variant: null }),
  970: Object.freeze({ productId: 1087, variant: 'Fruit Punch' }),
  648: Object.freeze({ productId: 1087, variant: 'Diamond' }),
  // 4K 15 count, each deal keeps its price.
  824: Object.freeze({ productId: 642, variant: null }),
  2351: Object.freeze({ productId: 642, variant: 'Black Peach' }),
  1195: Object.freeze({ productId: 642, variant: 'Watermelon, 3/$1.19' }),
  // Optimo, both prices.
  2605: Object.freeze({ productId: 1157, variant: null }),
  // Game 30 count, and Game Leaf on its own.
  1642: Object.freeze({ productId: 640, variant: 'White Peach' }),
  2135: Object.freeze({ productId: 1655, variant: 'Natural' }),
  710: Object.freeze({ productId: 918, variant: 'Green' }),
  1831: Object.freeze({ productId: 1002, variant: 'Berries' }),
  2416: Object.freeze({ productId: 1768, variant: 'Dark Leaf' }),
  1517: Object.freeze({ productId: 1938, variant: null }),
  2606: Object.freeze({ productId: 2271, variant: 'Natural' }),
  1346: Object.freeze({ productId: 2271, variant: 'Green Haze' }),
  2526: Object.freeze({ productId: 2271, variant: 'Palma' }),
  // Slapwoods 5-packs together, singles together.
  893: Object.freeze({ productId: 949, variant: null }),
  1245: Object.freeze({ productId: 629, variant: null }),
  895: Object.freeze({ productId: 695, variant: null }),
  // Loose Leaf 2-pack and Natural Gold. The 8 x 5-pack and Diamond splits stay.
  2581: Object.freeze({ productId: 796, variant: 'Natural Gold' }),
  745: Object.freeze({ productId: 796, variant: 'Cookies Cinnamon Milk' }),
  1112: Object.freeze({ productId: 796, variant: 'Cookies Blueberry Banana' }),
  892: Object.freeze({ productId: 796, variant: null }),
  // Metro Leaf 3-pack. The 20-count singles stay #792.
  1333: Object.freeze({ productId: 907, variant: 'Cherry Bomb' }),
  // High Hemp wraps.
  2491: Object.freeze({ productId: 2449, variant: 'Pineapple' }),
  2598: Object.freeze({ productId: 2449, variant: 'Organic' }),
  2490: Object.freeze({ productId: 2449, variant: 'Bananagoo' }),
  827: Object.freeze({ productId: 2449, variant: 'Original' }),
  // Good Times flat wraps.
  991: Object.freeze({ productId: 2038, variant: null }),
  2524: Object.freeze({ productId: 2038, variant: 'Chocolate' }),
  // Djarum.
  1416: Object.freeze({ productId: 1183, variant: 'Special' }),
  1627: Object.freeze({ productId: 1183, variant: 'Ultra Menthol' }),
  // Brain Candy pre-rolls. The disposable stays #1310.
  1800: Object.freeze({ productId: 1551, variant: 'Blueberry Haze' }),
  // The two writings of Eagle Torch PT101I. Other torch models stay separate.
  2359: Object.freeze({ productId: 2050, variant: null }),
  // Tube Cut kings. Gambler 100s stay separate.
  1225: Object.freeze({ productId: 1819, variant: null }),
  // EZ Roll 25 count keeps its own price.
  665: Object.freeze({ productId: 632, variant: null }),
  // Stanback 2-pack and 6-pack.
  1351: Object.freeze({ productId: 2333, variant: '6-pack' }),
  // BC Powder 6-pack keeps its own price.
  2119: Object.freeze({ productId: 1434, variant: '6-pack' }),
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
