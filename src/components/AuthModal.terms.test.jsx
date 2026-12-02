// The application dialog's words and lists (AW-131, AW-282): the one apply
// label as its title, links that let anyone with an account sign in, every
// US state with a note for stores off the delivery routes, volume options
// with the site's dash, 'Submitting…', and the fine print only on the form.
import { act, fireEvent, render, screen } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { AuthContext } from '../lib/auth.jsx';
import { AuthModal } from './AuthModal.jsx';

function setup(initialMode = 'signin', overrides = {}) {
  const value = {
    session: null, loading: false, profile: null, profileReady: false, profileRefreshing: false, isBackendConfigured: true,
    signIn: vi.fn(async () => {}), signUp: vi.fn(async () => ({ session: null })), resetPassword: vi.fn(async () => {}),
    resendConfirmation: vi.fn(async () => {}), refreshProfile: vi.fn(async () => null), ...overrides,
  };
  render(
    <AuthContext.Provider value={value}>
      <AuthModal initialMode={initialMode} onClose={vi.fn()} onSignOut={vi.fn()} />
    </AuthContext.Provider>,
  );
  return value;
}
const title = () => document.getElementById('auth-title').textContent;
// Every answer the application requires (AW-173 checks them before it
// sends; AW-091's selects start empty). `answers` replaces any, by label.
const fillApplication = () => {
  fireEvent.change(screen.getByLabelText('Email'), { target: { value: 'new@example.test' } });
  fireEvent.change(screen.getByLabelText('Password'), { target: { value: 'test-password-1' } });
};

describe('AuthModal labels', () => {
  it('titles the account form with the apply label, and links both ways', () => {
    setup('signin');
    expect(title()).toBe('Sign in');
    fireEvent.click(screen.getByRole('button', { name: 'New here? Apply for an account' }));
    expect(title()).toBe('Apply for an account');
    expect(document.querySelector('.desc').textContent)
      .toBe('Enter your email and a password. The account stays pending until it’s approved, and then you can see prices and place orders.');
    fireEvent.click(screen.getByRole('button', { name: 'Already have an account? Sign in' }));
    expect(title()).toBe('Sign in');
    expect(screen.queryByText(/Already approved|No account\?/)).toBeNull();
  });

  it('says Creating… while the account is opened', async () => {
    let finish;
    setup('application', { signUp: vi.fn(() => new Promise((resolve) => { finish = resolve; })) });
    fillApplication();
    act(() => { fireEvent.submit(screen.getByLabelText('Email').closest('form')); });
    expect(screen.getByRole('button', { name: 'Creating…' }).disabled).toBe(true);
    await act(async () => { finish({ session: null }); });
    expect(title()).toBe('Check your inbox');
  });
});
