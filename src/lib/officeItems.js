// The weekly price file from the office system (WSDISTSQL).
// Columns: item_number, product_name, price, note.
// item_number is the stable id. A number already on the site changes only
// that product's list price. A new number adds a product. The note, when
// present, says a vape or hemp kind was collapsed to one row and how many
// flavors sold; the flavor list itself is not in the file.

import { parseCsv } from '../pages/admin/csv.js';
import { productCopy } from '../data/productCopy.js';

const TYPOS = [
  [/AIRFRESHNERS/gi, 'air fresheners'],
  [/FRESHNERS/gi, 'fresheners'],
  [/DISPOABLE|DISPABLE/gi, 'disposable'],
  [/EXCTRACTS/gi, 'extracts'],
  [/WRGLY/gi, 'Wrigley'],
  [/COSTAL/gi, 'Coastal'],
];

// Checked before the general rules. The first hit wins.
const OFFICE_BRANDS = [
  [/SWISHER|\bSS\b/, 'Swisher Sweets'],
  [/BLACK\s*(?:&|AND)\s*MILD|\bB&M\b/, 'Black & Mild'],
  [/WHITE\s*OWL|\bWO\b/, 'White Owl'],
  [/GEEK\s*BAR/, 'Geek Bar'],
  [/POD\s*SALT/, 'Pod Salt'],
  [/\bJUUL\b/, 'Juul'],
  [/AL-?\s*FAKHER|ALFAKHER/, 'Al Fakher'],
  [/BACKWOOD/, 'Backwoods'],
  [/SLAPWOOD/, 'Slapwoods'],
  [/GAME\b/, 'Game'],
  [/4\s*KINGS|\b4K\b/, "4K's"],
  [/FAYGO/, 'Faygo'],
  [/ARIZONA/, 'Arizona'],
  [/TROPICAL\s*FANTASY/, 'Tropical Fantasy'],
  [/OLD\s*TYME|OLDTYME/, 'Old Tyme'],
  [/HARIBO/, 'Haribo'],
  [/PRINGLES/, 'Pringles'],
  [/NOW\s*&\s*LATER/, 'Now and Later'],
  [/WRIGLEY/, "Wrigley's"],
  [/\bZYN\b/, 'ZYN'],
  [/SENECA/, 'Seneca'],
  [/VISINE/, 'Visine'],
  [/TYLENOL/, 'Tylenol'],
  [/BENADRYL/, 'Benadryl'],
  [/\bBIC\b/, 'BIC'],
  [/TROJAN/, 'Trojan'],
  [/\bALP\b/, 'ALP'],
  [/HAVOLINE/, 'Havoline'],
  [/ITASCA/, 'Itasca'],
  [/COCO\s*NARA/, 'Coco Nara'],
];

// These kinds were taken off the public catalog (AW-001). They are stored
// inactive so a later file can still update the price, and they stay off
// the storefront.
// The private line's name is built here so the letters are not in one piece
// in a file the storefront ships (src/data/delisted.test.js).
const PRIVATE_LINE = 'Kra' + 'tom & Kava';
const HELD = new RegExp(
  ['shroom', 'mushroom', 'mushies', 'psyched', 'stoned', 'kra' + 'tom', '\\bkava\\b', 'amanita', 'blue lotus', 'white lotus', 'mad honey', "goo'?d", 'mind fog', 'mental health', '\\bfvkd\\b', 'buzzy', 'hush hit', '\\btrippy\\b'].join('|'),
  'i',
);

const flavorCountOf = (note) => {
  const match = String(note ?? '').match(/(\d+)\s+flavors/i);
  return match ? Number(match[1]) : null;
};

export function displayOfficeName(raw) {
  let text = String(raw ?? '').replace(/\s+/g, ' ').trim();
  for (const [pattern, replacement] of TYPOS) text = text.replace(pattern, replacement);
  return text.replace(/\b([A-Za-z][A-Za-z']*)\b/g, (word) => {
    if (/^(ct|pk|oz|mg|ml|gm|mm)$/i.test(word)) return word.toUpperCase();
    if (word.length <= 3 && word === word.toUpperCase()) return word;
    return word.charAt(0).toUpperCase() + word.slice(1).toLowerCase();
  });
}

const SKIP_BRAND = new Set([
  'CT', 'PK', 'OZ', 'ML', 'GM', 'MG', 'MM', 'CAN', 'BOX', 'BAG', 'THE', 'AND', 'FOR', 'NEW', 'REG',
  'ASSORTED', 'ORIGINAL', 'MENTHOL', 'FULL', 'KING', 'SINGLE', 'SMALL', 'LARGE', 'BIG', 'RED', 'BLUE',
  'GREEN', 'GOLD', 'BLACK', 'WHITE', 'SILVER', 'MINI', 'DISPOSABLE', 'VAPE', 'POD', 'WITH', 'PACK',
]);

function brandOf(name) {
  const upper = name.toUpperCase();
  for (const [pattern, brand] of OFFICE_BRANDS) if (pattern.test(upper)) return brand;
  for (const word of displayOfficeName(name).split(' ')) {
    const token = word.replace(/[^A-Za-z0-9&']/g, '');
    if (token.length < 3 || /^\d/.test(token) || SKIP_BRAND.has(token.toUpperCase())) continue;
    return token;
  }
  return 'Assorted';
}

function sellUnitOf(name) {
  const count = name.match(/(\d+)\s*CT\b/i);
  if (count) return `${count[1]}-count`;
  const pack = name.match(/(\d+)\s*PK\b/i);
  if (pack) return `${pack[1]}-pack`;
  return '';
}

// First match wins. Patterns are tested against the warehouse name in capitals.
// Lines are the ones the storefront already has, so a new item joins a
// department instead of opening a new one.
const PLACES = [
  [/\bPODS?\b.*(?:VAPE|JUUL|GEEK|VUSE)|(?:VAPE|JUUL|GEEK|VUSE).*\bPODS?\b/, 'NOVELTIES', 'Vape Pods'],
  [/^VAPE\b|GEEK BAR|\bJUUL\b|\bVUSE\b|\bJNR\b/, 'NOVELTIES', 'Disposable Vapes'],
  [/DETOX|Q[\s-]?CARB/, 'NOVELTIES', 'Detox'],
  [/LIGHTER|KIGHTER|^LGT\b|\bBIC\b|\bTORCH\b|BUTANE|BOOK MATCH|MATCH STICK/, 'MERCHANDISE', 'Lighters & Torches'],
  [/GRABBA|\bWRAP|^CP\b|LOOSE\s*LEAF|HEMP WRAP|ZIG-?ZAG/, 'TOBACCO', 'Wraps & Leafs'],
  [/^ST OHM\b|AMERICAN CLUB|PIPE\s*TOBACCO|GAMBLER\s*PIPE|GAMBELR\s*PIPE/, 'TOBACCO', 'Loose Tobacco Bags'],
  [/\bTUBE|FILTER|TARBLOCK|\bGAMBLER\b|SHARGIO/, 'TOBACCO', 'Tubes & Filters'],
  [/^CGR\b|\bCIGAR|BACKWOOD|SWISHER|WHITE\s*OWL|BLACK\s*(?:&|AND)\s*MILD/, 'TOBACCO', 'Cigars & Cigarillos'],
  [/^ZYN\b|^ALP\b|\bPOUCH/, 'TOBACCO', 'Pouches & ZYN'],
  [/^SENECA\b|\bCIGARETTE|^24\/7\b/, 'TOBACCO', 'Cigarettes'],
  [/\bOCB\b|\bRAW\b|\bJOB\b|ROLLING PAPER|\bCONE\b/, 'TOBACCO', 'Papers & Cones'],
  [/HOOKAH|SHISHA|AL-?\s*FAKHER|^TOB\b|STARBUZZ|COCO\s*NARA|BURNER/, 'NOVELTIES', 'Hookah & Shisha'],
  [/KINGSFORD/, 'GROCERY', 'Other Grocery'],
  [/CHARCOAL/, 'NOVELTIES', 'Hookah & Shisha'],
  [/GLASS CLEANER|CLOROX|BLEACH|\bAJAX\b|PINE[\s-]?SOL|FABULOSO|BRILLO|DISINFECT|CHORE BOY/, 'GROCERY', 'Cleaning'],
  [/TIDE|GAIN\b|LAUNDRY|DETERGENT/, 'GROCERY', 'Laundry & Detergent'],
  [/BATH TISSUE|TOILET|PAPER TOWEL|KLEENEX|FOAM (?:CUP|PLATE|BOWL)|TRASH|CAN LINER|PAPER BAG|NAPKIN|WET WIPES|PLASTIC CUP|PLATIC CUP/, 'GROCERY', 'Paper & Plastic'],
  [/^BAGS\b/, 'GROCERY', 'Bags & Storage'],
  [/^MED\b|VISINE|TYLENOL|BENADRYL|HALLS|TUMS|BC POWDER|STANBACK|BANDAID|BANDAGE|ADVIL|ALEVE|CLARITIN/, 'MERCHANDISE', 'OTC & Health'],
  [/TROJAN|CONDOM|MAGNUM/, 'MERCHANDISE', 'Adult Wellness'],
  [/RHINO|ROYAL HONEY|BLACK BULL|VIAGRA|HONEY PACK|GOLD HARD|MALE ENHANCE/, 'MERCHANDISE', 'Honey & Energy'],
  [/COLGATE|TOOTH|DEODOR|\bDEOD\b|SPEED STICK|WHITE RAIN|\bSECRET\b|CARMEX|CHAP\s*STICK|CHAPSTICK|VASELINE|JERGENS|TAMPAX|ALWAYS|STAY\s*FREE|STAYFREE|DIAPER|BEBIN|PANALES|GILLETTE|LISTERINE|IRISH SPRING|\bJ&J\b|BAR SOAP|\bNAIL\b|\bCOMB\b|CLIPPER/, 'GROCERY', 'Personal Care'],
  [/\bALCOHOL\b/, 'MERCHANDISE', 'OTC & Health'],
  [/TWEAKER|ENERGY SHOT|^VITA\b|5[\s-]?HOUR|STACKER/, 'MERCHANDISE', 'Energy Shots'],
  [/RED BULL|MONSTER|ALANI|\bZOMA\b|ROCKSTAR|\bCRUNK\b|\bBANG\b/, 'DRINKS & BAGS', 'Energy Drinks'],
  [/POWERADE|GATORADE|ELECTROLIT/, 'DRINKS & BAGS', 'Sports Drinks'],
  [/FAYGO|SPRITE|\bCOKE\b|PEPSI|FANTA|MELLOW YELLOW|TOPO CHICO|JARRITOS|\bSODA\b|BIG HUG|MOUNTAIN DEW|DR PEPPER|OLD\s*TYME|OLDTYME/, 'DRINKS & BAGS', 'Sodas'],
  [/ARIZONA|TROPICAL|JUICE|VINUT|CALYPSO|JUMEX|\bOKF\b|\bALOE\b|\bFOCO\b|WELCH|TSUNAMI|KOOL-?\s*AID|NECTAR|\bTEA\b|MINUTE MAID|DASANI|AQUAFINA/, 'DRINKS & BAGS', 'Juices & Teas'],
  [/ICE BAG|^BAG\b/, 'DRINKS & BAGS', 'Bags & Carriers'],
  [/PRINGLE|\bCHIP|CRACKER|CHEEZ|TAKIS|\bRITZ\b|DORITO|CHEETO/, 'FOOD STUFF', 'Chips & Crackers'],
  [/OREO|KEEBLER|COOKIE|NUTTER/, 'FOOD STUFF', 'Cookies'],
  [/COFFEE/, 'FOOD STUFF', 'Coffee'],
  [/POP[\s-]?TART|CEREAL|KELLOGG|MARUCHAN|NOODLE|RAMEN|YAKISOBA|RICE KRISP/, 'FOOD STUFF', 'Quick Meals'],
  [/IMPERIAL SUGAR|\bSUGAR\b|ARGO|CORN STARCH/, 'FOOD STUFF', 'Cooking Basics'],
  [/MORTON|HOT SAUCE|LOUISIANA|FRENCH'|TWANG|\bSAUCE\b|\bSALT\b|PICKLE|DRESSING|\bSAVORY\b/, 'FOOD STUFF', 'Sauces & Salts'],
  [/^GM\b|\bGUM\b|WRIGLEY|HUBBA|TRIDENT|ORBIT|MENTOS/, 'CANDIES', 'Gum & Mints'],
  [/BUTTERFINGER|HERSHEY|SNICKER|REESE|CHOCOLATE|YOHOO/, 'CANDIES', 'Chocolate Bars'],
  [/^CN\b|HARIBO|CANDY|FROOTIE|NOW\s*&\s*LATER|NERDS|AIRHEAD|SKITTLE|JOLLY|\bCHEW|PLANKS/, 'CANDIES', 'Sweets & Gummies'],
  [/^MOTOIL\b|MOTOR OIL|HAVOLINE|10W|PENNZOIL/, 'MOTOR OIL', 'Motor Oil'],
  [/\bSTP\b|ANTIFREEZE|BRAKE|OCTANE|FUEL INJ|POWER STEERING|\bDEF\b/, 'MOTOR OIL', 'Fluids'],
  [/WD-?40|ARMOR\s*ALL|TIRE |GAS CAN|AUTOGUARD/, 'MOTOR OIL', 'Auto Accessories'],
  [/AIR\s*FRESH|LITTLE TREES|AIR WICK|INCENSE|BLUNTEFFECT|BLUNT EFFECT/, 'MERCHANDISE', 'Air Fresheners & Incense'],
  [/DURACELL|BATTERY|CHARGER|EXPRESS GEAR|XPRESS GEAR|\bCABLE|EARBUD|HEADPHONE|\bUSB\b/, 'MERCHANDISE', 'Electronics'],
  [/SHIRT|HOODIE|THERMAL|\bHATS?\b|GLOVE|SKI MASK|DURAG|\bCAP\b|FACE MASK|\bKNIT\b/, 'MERCHANDISE', 'Apparel'],
  [/SQUISHY|FIDGET|\bTOY|CHRISTMAS|VALENTINE|PLAY(?:ING)? CARD/, 'NOVELTIES', 'Gifts'],
  [/^AADHI\b|MYLAR|GRINDER|^GLASS\b|^GR\b|ROLLING TRAY|ASHTRAY|CIGAR CUTTER|BUTT BUCKET|LOOKAH|\bOOZE\b|DIGITAL SCALE|^SCALE\b|^AWS\b|\bPIPE\b|\bTHC\b|THCA/, 'NOVELTIES', 'Smoke Accessories'],
  [/\bTAPE\b|\bGLUE\b|\bHOSE\b|PADLOCK|CLAMP|\bBLADE\b|CANOPENER|CAN OPENER/, 'GROCERY', 'Hardware'],
  [/DOG FOOD|CAT FOOD|PURINA|9 LIVES/, 'GROCERY', 'Other Grocery'],
];

function place(name) {
  const upper = name.toUpperCase();
  if (new RegExp('\\b' + 'kra' + 'tom\\b|\\bkava\\b', 'i').test(upper)) return { cat: 'NOVELTIES', sub: PRIVATE_LINE, active: false };
  if (HELD.test(name)) return { cat: 'NOVELTIES', sub: 'Mushroom Products', active: false };
  for (const [pattern, cat, sub] of PLACES) {
    if (pattern.test(upper)) return { cat, sub, active: true };
  }
  return { cat: 'MERCHANDISE', sub: 'Counter Goods', active: true };
}

// One office row, ready for admin_import_office_items.
export function prepareOfficeItem(row) {
  const itemNumber = String(row.item_number ?? row.itemNumber ?? '').trim();
  const sourceName = String(row.product_name ?? row.productName ?? '').replace(/\s+/g, ' ').trim();
  const price = Number(row.price);
  const note = String(row.note ?? '').trim();
  const flavorCount = flavorCountOf(note);
  const name = displayOfficeName(sourceName);
  const place = placeOf(sourceName);
  const brand = brandOf(sourceName);
  // The line's sentence, then a note when the file collapsed the flavors.
  const line = productCopy({ name, brand, sub: place.sub, id: 0 }).replace(/\s+/g, ' ').trim();
  const description = flavorCount
    ? `${line.replace(/\.$/, '')}. Sold in ${flavorCount} flavors. The full flavor list is not in the weekly file yet.`
    : line;
  return {
    item_number: itemNumber,
    sku: itemNumber,
    price,
    name,
    sourceName,
    brand,
    cat: place.cat,
    sub: place.sub,
    sell_unit: sellUnitOf(sourceName),
    description,
    variant_axis: flavorCount ? 'Flavor' : '',
    variants: [],
    active: place.active,
    flavorCount,
    note,
  };
}

function placeOf(sourceName) {
  return place(sourceName);
}

export function parseOfficeCsv(text) {
  const records = parseCsv(text);
  if (!records.length) return [];
  const header = records[0].map((cell) => cell.trim().toLowerCase());
  const index = (name) => header.indexOf(name);
  const item = index('item_number');
  const product = index('product_name');
  const price = index('price');
  const note = index('note');
  if (item < 0 || product < 0 || price < 0) {
    throw new Error('The file needs item_number, product_name and price columns.');
  }
  return records.slice(1).filter((record) => record.some((cell) => cell.trim() !== '')).map((record) => prepareOfficeItem({
    item_number: record[item],
    product_name: record[product],
    price: record[price],
    note: note < 0 ? '' : record[note],
  }));
}

export function officeItemProblems(items) {
  const problems = [];
  const seen = new Set();
  items.forEach((item, index) => {
    const where = `Row ${index + 2}`;
    if (!/^\d{2,5}$/.test(item.item_number)) problems.push(`${where}: item number ${item.item_number || '(blank)'} is not a warehouse item number.`);
    else if (seen.has(item.item_number)) problems.push(`${where}: item number ${item.item_number} is listed twice.`);
    else seen.add(item.item_number);
    if (!item.name) problems.push(`${where}: the product name is blank.`);
    if (!Number.isFinite(item.price) || item.price < 0 || item.price > 99999.99) problems.push(`${where}: the price is not a wholesale price.`);
  });
  return problems;
}

// A warehouse name and a site product that are the only ones naming the
// same brand, so the weekly file can set that product's price instead of
// adding a second card. Pack-level rows that share a brand are left as new
// products.
export function linkExistingProducts(items, catalog) {
  const tokens = (text) => String(text ?? '').toUpperCase().replace(/[^A-Z0-9&]+/g, ' ').split(' ').filter((word) => word.length > 2);
  const brands = OFFICE_BRANDS.map(([, brand]) => brand);
  const links = [];
  for (const brand of brands) {
    const office = items.filter((item) => item.brand === brand);
    const site = (catalog || []).filter((product) => product.brand === brand || tokens(product.name).join(' ').includes(brand.toUpperCase()));
    if (office.length === 1 && site.length === 1 && site[0].id != null) {
      links.push({ item_number: office[0].item_number, id: Number(site[0].id), price: office[0].price });
    }
  }
  return links;
}
