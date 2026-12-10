// The header's way into My account (AW-267): the account link says what it
// is for above the business name, which a title gives in full. The phone
// menu says the same. Neither offers a product-code entry.
import { act, render, screen, within } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { PRODUCTS } from '../data/products.js';
import { departmentsFor } from '../lib/departments.js';
import { navigate } from '../lib/router.js';
import { Header } from './Header.jsx';
import { MobileMenu } from './MobileMenu.jsx';

const departments = departmentsFor(PRODUCTS);
const LONG = 'Birmingham Northside Convenience & Tobacco Outlet LLC';
const noop = () => {};
const renderHeader = (user, onLoginClick = vi.fn()) => {
  render(
    <Header cartCount={0} onCart={noop} products={PRODUCTS} departments={departments} user={user} isAdmin={false}
            onLoginClick={onLoginClick} onSignupClick={noop} onLogout={noop} onHelp={noop} />,
  );
  return onLoginClick;
};

beforeEach(() => {
  vi.spyOn(window, 'scrollTo').mockImplementation(() => {});
  act(() => navigate('/', { replace: true }));
});

describe('Header account link (AW-267)', () => {
  it('says My account above the business name, with the full name in its title', () => {
    renderHeader({ business: LONG, name: 'Test Buyer' });
    const link = screen.getByRole('link', { name: `My account ${LONG}` });
    expect(link.getAttribute('href')).toBe('/account');
    expect(link.getAttribute('title')).toBe(LONG);
    expect(link.hasAttribute('aria-label')).toBe(false);
    expect(link.querySelector('small.aw-account-kicker').textContent).toBe('My account');
    expect(link.querySelector('.aw-account-label').textContent).toBe(LONG);
    // The person mark leads; the words are one block the compact layout hides from sight only.
    expect(link.firstElementChild.matches('svg.icon.aw-action-icon')).toBe(true);
    expect(link.querySelector('.aw-action-text').textContent).toBe(`My account ${LONG}`);
  });

  it('falls back to the contact name, and to a plain My account while there is no name', () => {
    const view = render(
      <Header cartCount={0} onCart={noop} products={PRODUCTS} departments={departments} user={{ business: '', name: 'Test Buyer' }} isAdmin={false}
              onLoginClick={noop} onSignupClick={noop} onLogout={noop} onHelp={noop} />,
    );
    expect(screen.getByRole('link', { name: 'My account Test Buyer' }).getAttribute('title')).toBe('Test Buyer');
    view.rerender(
      <Header cartCount={0} onCart={noop} products={PRODUCTS} departments={departments} user={{ business: '', name: '' }} isAdmin={false}
              onLoginClick={noop} onSignupClick={noop} onLogout={noop} onHelp={noop} />,
    );
    const plain = screen.getByRole('link', { name: 'My account' });
    expect(plain.hasAttribute('title')).toBe(false);
    expect(plain.querySelector('.aw-account-kicker')).toBeNull();
  });
});

describe('Header and phone menu leave product codes off the navigation', () => {
  const renderMenu = (user) => render(
    <MobileMenu onClose={noop} onFollowLink={noop} departments={departments} products={PRODUCTS} user={user} isAdmin={false}
                go={{ logout: noop, signin: noop, signup: noop, help: noop }} />,
  );

  it('offers no Quick reorder link in the header, signed in or not', () => {
    renderHeader({ business: 'Test Market LLC', name: 'Test Buyer' });
    expect(screen.queryByRole('link', { name: 'Quick reorder' })).toBeNull();
    expect(document.querySelector('.aw-header').textContent).not.toMatch(/SKU/i);
  });

  it('names My account, with the business under it, and no reorder link', () => {
    renderMenu({ business: LONG, name: 'Test Buyer' });
    const group = screen.getByRole('navigation', { name: 'Account and help' });
    const account = within(group).getByRole('link', { name: `My account ${LONG}` });
    expect(account.getAttribute('href')).toBe('/account');
    expect(account.querySelector('small.menu-sub').textContent).toBe(LONG);
    expect(within(group).queryByRole('link', { name: 'Quick reorder' })).toBeNull();
  });
});
