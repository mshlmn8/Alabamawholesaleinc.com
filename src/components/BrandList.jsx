// Brand chips. Each one opens that brand's products. The mark is the brand
// name (or its initials), not a product photo. `rail` is the home row, which
// scrolls sideways on a phone.

import { brandMark } from '../lib/brands.js';
import { Link } from '../lib/router.js';

export function BrandList({ brands, rail = false }) {
  return (
    <ul className={rail ? 'brand-row brand-rail' : 'brand-row'}>
      {brands.map((brand) => {
        const mark = brandMark(brand.label);
        const named = mark !== brand.label;
        return (
          <li key={brand.slug}>
            <Link className="brand-tile" to={{ page: 'brand', slug: brand.slug }} aria-label={brand.label}>
              <span className="brand-mark" aria-hidden={named || undefined}>{mark}</span>
              {named && <span className="brand-tile-name">{brand.label}</span>}
            </Link>
          </li>
        );
      })}
    </ul>
  );
}
