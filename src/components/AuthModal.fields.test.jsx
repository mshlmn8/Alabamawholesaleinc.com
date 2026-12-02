// The account dialog's forms check themselves before they send (AW-173):
// sign-in, the application and the reset email name what is missing or
// mistyped under each field, mark it invalid and focus the first. A separate
// file from AuthModal.test.jsx, which other changes edit.
import { act, fireEvent, render } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { AuthContext } from '../lib/auth.jsx';
import { AuthModal } from './AuthModal.jsx';

function setup(initialMode, overrides = {}) {
  const value = {
    session: null, loading: false, profile: null, profileReady: false, profileRefreshing: false, isBackendConfigured: true,
    signIn: vi.fn(async () => {}), signUp: vi.fn(async () => ({ session: null })), resetPassword: vi.fn(async () => {}),
    resendConfirmation: vi.fn(async () => {}), refreshProfile: vi.fn(async () => null),
    ...overrides,
  };
  render(
    <AuthContext.Provider value={value}>
      <AuthModal open initialMode={initialMode} onClose={vi.fn()} onSignOut={vi.fn()} />
    </AuthContext.Provider>,
  );
  return value;
}
const byId = (id) => document.getElementById(id);
const submitFormOf = (id) => act(async () => { fireEvent.submit(byId(id).closest('form')); });

describe('AuthModal forms check themselves (AW-173)', () => {
  it('sign-in: names the empty fields, focuses the email and does not call signIn', async () => {
    const auth = setup('signin');
    await submitFormOf('aw-email');
    expect(auth.signIn).not.toHaveBeenCalled();
    expect(byId('aw-email-error').textContent).toBe('Enter business email.');
    expect(byId('aw-pass-error').textContent).toBe('Enter password.');
    expect(byId('aw-email').getAttribute('aria-invalid')).toBe('true');
    expect(byId('aw-email').getAttribute('aria-describedby')).toBe('aw-email-error');
    expect(document.activeElement).toBe(byId('aw-email'));
    // The dialog's own alert stays for the server's answer.
    expect(document.querySelector('.dialog p.form-error[role="alert"]').textContent).toBe('');

    fireEvent.change(byId('aw-email'), { target: { value: 'buyer.example.test' } });
    fireEvent.change(byId('aw-pass'), { target: { value: 'test-password-1' } });
    await submitFormOf('aw-email');
    expect(byId('aw-email-error').textContent).toBe('Enter an email address, for example name@yourstore.com.');
    expect(byId('aw-pass-error').textContent).toBe('');
    expect(auth.signIn).not.toHaveBeenCalled();
    fireEvent.change(byId('aw-email'), { target: { value: 'buyer@example.test' } });
    await submitFormOf('aw-email');
    expect(auth.signIn).toHaveBeenCalledWith({ email: 'buyer@example.test', password: 'test-password-1' });
  });

  it('application: names the missing email and password', async () => {
    const auth = setup('application');
    await submitFormOf('aw-su-email');
    expect(auth.signUp).not.toHaveBeenCalled();
    expect(byId('aw-su-email').getAttribute('aria-invalid')).toBe('true');
    expect(byId('aw-su-email-error').textContent).toBe('Enter email.');
    expect(byId('aw-su-pass').getAttribute('aria-invalid')).toBe('true');
    expect(byId('aw-su-pass-error').textContent).toBe('Enter password.');
    expect(document.activeElement).toBe(byId('aw-su-email'));
  });

  it('application: a mistyped email shows its format, not the browser’s bubble', async () => {
    setup('application');
    fireEvent.change(byId('aw-su-email'), { target: { value: 'not-an-email' } });
    fireEvent.change(byId('aw-su-pass'), { target: { value: 'test-password-1' } });
    await submitFormOf('aw-su-email');
    expect(byId('aw-su-email-error').textContent).toBe('Enter an email address, for example name@yourstore.com.');
    expect(byId('aw-su-email').getAttribute('aria-invalid')).toBe('true');
    fireEvent.change(byId('aw-su-email'), { target: { value: 'new@example.test' } });
    expect(byId('aw-su-email-error').textContent).toBe('');
    expect(byId('aw-su-email').hasAttribute('aria-invalid')).toBe(false);
  });

  it('reset: asks for the email before sending a link', async () => {
    const auth = setup('reset');
    await submitFormOf('aw-reset-email');
    expect(auth.resetPassword).not.toHaveBeenCalled();
    expect(byId('aw-reset-email-error').textContent).toBe('Enter business email.');
    expect(document.activeElement).toBe(byId('aw-reset-email'));
    fireEvent.change(byId('aw-reset-email'), { target: { value: 'buyer@example.test' } });
    await submitFormOf('aw-reset-email');
    expect(auth.resetPassword).toHaveBeenCalledWith('buyer@example.test');
  });
});
