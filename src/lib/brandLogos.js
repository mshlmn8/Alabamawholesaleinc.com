// Company marks for the brands page and the home brand row. The file name
// is the logo; the key is the brand slug (slugify of the catalog brand).
// A brand with no file shows its name, not initials.

import logos from '../data/brandLogos.json';

export function brandLogo(slug) {
  const file = logos[slug];
  return file ? `/brand-logos/${file}` : null;
}

export function hasBrandLogo(brand) {
  return Boolean(brandLogo(brand.slug));
}
