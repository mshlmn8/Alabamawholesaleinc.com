// Live catalog rows in the shape the storefront uses (AW-204), shared by the
// CatalogProvider (src/lib/catalog.jsx) and the build, which describes each
// product page in its own head tags (scripts/build-route-heads.mjs, AW-181).
// No React and no Supabase client, so Vite's SSR loader can run it in Node.

import { productImage, sharedImageFiles } from './images.js';
import { PRODUCTS as STATIC_PRODUCTS } from '../data/products.js';
import { currentImageFile } from '../data/catalogAliases.js';
import { isDelisted } from '../data/delisted.js';

const STATIC_BY_ID = new Map(STATIC_PRODUCTS.map((p) => [Number(p.id), p]));

// A variant label mapped to its packshot ({ file, img, picture, zoom }).
// variant_images is jsonb on products; a database from before
// 20261202063000_novelty_packshots.sql has none, and every flavor keeps the
// product photo.
function variantImagesOf(raw) {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return {};
  const out = {};
  for (const [label, file] of Object.entries(raw)) {
    const name = currentImageFile(typeof file === 'string' ? file : '');
    if (!label || !name) continue;
    out[label] = { file: name, ...productImage(name) };
  }
  return out;
}

// The product as shown for a chosen variant: that flavor's packshot when it
// has one, otherwise the product's own photo.
export function photoForVariant(product, label) {
  const image = label && product?.variantImages?.[label];
  if (!image?.picture?.src) return product;
  return { ...product, img: image.img, picture: image.picture, zoom: image.zoom };
}

// One slide per distinct packshot, in variant order. A flavor with no photo
// of its own uses the product photo, so it does not add a second slide.
// One photo (or none) means no gallery: the page keeps the single picture.
export function variantPhotoSlides(product) {
  const slides = [];
  const byFile = new Map();
  for (const label of Array.isArray(product?.variants) ? product.variants : []) {
    const name = String(label || '').trim();
    if (!name) continue;
    const shown = photoForVariant(product, name);
    const file = shown?.img || shown?.picture?.src || '';
    if (!shown?.picture?.src || !file) continue;
    const existing = byFile.get(file);
    if (existing) {
      existing.variants.push(name);
      continue;
    }
    const slide = { variant: name, variants: [name], product: shown };
    byFile.set(file, slide);
    slides.push(slide);
  }
  return slides.length > 1 ? slides : [];
}

// Live rows in the shape the storefront uses. Rows saved before the product
// copy columns were filled (supabase/migrations/20260927120000_product_copy.sql
// adds them with '' as the default) take the bundled copy's description and
// sell unit for the same id, and a row without a variant axis (a database
// from before 20261009110000, or a row nobody set one on) takes the bundled
// copy's. Without unavailable_variants every variant is available, and
// without featured_rank a product has no homepage rank. A price
// that came along (select('*') on a database from before 20261009100000) is
// dropped: prices come only from usePrices(); so is the old flavors count
// (AW-332: variantCount() in lines.js counts the variants).
//
// A delisted row (src/data/delisted.js, AW-001: the Kratom & Kava and
// Mushroom Products lines) is left out, whatever its active flag says: the
// live database marks those rows active until the owner applies
// 20261014100000_delist_kratom_mushroom.sql, and they are off the site now.
export function hydrateProducts(rows, bundled = STATIC_BY_ID) {
  const onSite = rows.filter((row) => !isDelisted(row));
  // A row may still name a photo by a file name that has since changed
  // (AW-290; until 20261010131000_photo_filenames.sql is applied).
  const shared = sharedImageFiles(onSite.map((row) => ({ img: currentImageFile(row?.img) })));
  return onSite.map((row) => {
    const p = { ...row };
    delete p.price;
    delete p.flavors;
    const local = bundled.get(Number(p.id));
    const img = currentImageFile(p.img);
    return {
      ...p,
      variants: Array.isArray(p.variants) ? p.variants : [],
      variantAxis: p.variant_axis || p.variantAxis || local?.variantAxis || '',
      unavailableVariants: Array.isArray(p.unavailable_variants) ? p.unavailable_variants : [],
      // Staff can show no description at all (AW-023): an empty one alone
      // takes the bundled copy's, as rows saved before 20260927120000 have ''.
      description: p.description_hidden === true ? '' : (p.description || local?.description || ''),
      descriptionHidden: p.description_hidden === true,
      sellUnit: p.sell_unit || p.sellUnit || local?.sellUnit || '',
      // Staff's homepage rank (AW-119); null without one or before
      // 20261010120000. Read by src/lib/merchandising.js.
      featuredRank: Number.isInteger(p.featured_rank) ? p.featured_rank : null,
      // img is a filename in src/assets/products, or a full URL (e.g. Supabase Storage)
      ...productImage(img),
      // Per-flavor packshots (20261202063000). Empty until a flavor has its own file.
      variantImages: variantImagesOf(p.variant_images),
      // Another row uses the same photo file (AW-136).
      sharedPhoto: img != null && shared.has(String(img).trim()),
    };
  });
}
