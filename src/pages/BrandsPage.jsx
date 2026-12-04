// Every brand in the catalog, A to Z. The home page shows a few of them;
// Show all opens this page. A brand opens its own products.

import { BackToTop } from '../components/BackToTop.jsx';
import { BrandList } from '../components/BrandList.jsx';
import { brandGroups, catalogBrands } from '../lib/brands.js';
import { Link } from '../lib/router.js';
import { PageHead } from './support/SupportShell.jsx';

export function BrandsPage({ products }) {
  const groups = brandGroups(catalogBrands(products));
  const idOf = (letter) => (letter === '#' ? 'brands-num' : `brands-${letter}`);
  return (
    <section className="support-page brands-page">
      <PageHead crumb="Brands" title="Brands">
        <p>Every brand stocked for licensed retailers.</p>
      </PageHead>
      {/* The list is long (two tiles a row on a phone): jump to a letter. */}
      {groups.length > 1 && (
        <nav aria-label="Brands by letter">
          <ul className="brand-jump">
            {groups.map(([letter]) => (
              <li key={letter}><Link to={`/brands#${idOf(letter)}`} aria-label={letter === '#' ? 'Brands that start with a number' : `Brands that start with ${letter}`}>{letter}</Link></li>
            ))}
          </ul>
        </nav>
      )}
      {groups.map(([letter, brands]) => {
        const id = idOf(letter);
        return (
          <section key={letter} aria-labelledby={id}>
            <h2 className="brand-letter" id={id}>{letter}</h2>
            <BrandList brands={brands} />
          </section>
        );
      })}
      <BackToTop />
    </section>
  );
}
