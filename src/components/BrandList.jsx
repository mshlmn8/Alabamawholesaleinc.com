// Brand chips. Each one opens that brand's products. The mark is the
// company's logo when we have one. Otherwise the tile is the brand's name,
// not a one- or two-letter initial. `rail` is the home row, which scrolls
// sideways on a phone.

import { useState } from 'react';
import { brandLogo } from '../lib/brandLogos.js';
import { Link } from '../lib/router.js';

function BrandMark({ src }) {
  const [failed, setFailed] = useState(false);
  if (!src || failed) return null;
  return (
    <span className="brand-mark">
      <img src={src} alt="" decoding="async" onError={() => setFailed(true)} />
    </span>
  );
}

export function BrandList({ brands, rail = false }) {
  return (
    <ul className={rail ? 'brand-row brand-rail' : 'brand-row'}>
      {brands.map((brand) => (
        <li key={brand.slug}>
          <Link className="brand-tile" to={{ page: 'brand', slug: brand.slug }} aria-label={brand.label}>
            <BrandMark src={brandLogo(brand.slug)} />
            <span className="brand-tile-name">{brand.label}</span>
          </Link>
        </li>
      ))}
    </ul>
  );
}
