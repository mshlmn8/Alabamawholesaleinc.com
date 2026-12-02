// The sign-in dialog after a sign-in: status, close, or a clear message when
// the account does not load (AW-089), and a sign-in from another tab (AW-335).
// Resending the confirmation email (AW-016) and the guard on a half-typed
// application (AW-018). The dialog renders in its own ModalLayer (a portal
// on document.body), which screen queries still reach.
import { act, fireEvent, render, screen } from '@testing-library/react';
import { StrictMode } from 'react';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { AuthContext } from '../lib/auth.jsx';
import { AuthModal, CHECKING_TIMEOUT_MS, RESEND_COOLDOWN_MS, RESEND_RATE_LIMITED } from './AuthModal.jsx';

const SESSION = { access_token: 't', user: { id: 'u1', email: 'buyer@example.test' } };

function authValue(overrides = {}) {
  return {
    session: null, loading: false, profile: null, profileReady: false, profileRefreshing: false,
    isBackendConfigured: true,
    signIn: vi.fn(async () => {}), signUp: vi.fn(), resetPassword: vi.fn(), resendConfirmation: vi.fn(async () => {}),
    refreshProfile: vi.fn(async () => null),
    ...overrides,
  };
}

function setup(initial, props = {}) {
  const onClose = vi.fn();
  const onSignOut = vi.fn();
  let value = authValue(initial);
  const ui = () => (
    <AuthContext.Provider value={value}>
      <AuthModal onClose={onClose} onSignOut={onSignOut} {...props} />
    </AuthContext.Provider>
  );
  const view = render(ui());
  const update = (changes) => { value = { ...value, ...changes }; view.rerender(ui()); };
  return { onClose, onSignOut, update, get value() { return value; } };
}

const signInWith = async () => {
  fireEvent.change(screen.getByLabelText('Business email'), { target: { value: 'buyer@example.test' } });
  fireEvent.change(screen.getByLabelText('Password'), { target: { value: 'test-password-1' } });
  await act(async () => { fireEvent.click(screen.getByRole('button', { name: /^Sign in/ })); });
};

// Every answer the application requires: it checks them before it sends
// (AW-173). `answers` replaces any of them, by label.
const APPLICATION = { Email: 'new@example.test', Password: 'test-password-1' };
const fillApplication = (answers = {}) => {
  for (const [label, value] of Object.entries({ ...APPLICATION, ...answers })) {
    fireEvent.change(screen.getByLabelText(label), { target: { value } });
  }
};

afterEach(() => vi.useRealTimers());

describe('AuthModal after sign-in', () => {
  it('shows a pending account its status', async () => {
    const t = setup();
    await signInWith();
    expect(screen.getByRole('heading', { name: 'Signing you in…' })).toBeTruthy();
    t.update({ session: SESSION, profileReady: true, profile: { id: 'u1', status: 'pending', email: 'buyer@example.test' } });
    expect(screen.getByRole('heading', { name: 'Your account is pending approval' })).toBeTruthy();
    expect(t.onClose).not.toHaveBeenCalled();
  });

  it('closes for an approved account', async () => {
    const t = setup();
    await signInWith();
    t.update({ session: SESSION, profileReady: true, profile: { id: 'u1', status: 'approved' } });
    expect(t.onClose).toHaveBeenCalledTimes(1);
  });

  it('says so when the account does not load, with Try again and Sign out (AW-089)', async () => {
    const t = setup();
    await signInWith();
    t.update({ session: SESSION, profileReady: true, profile: null, profileError: 'failed' });
    expect(screen.getByRole('heading', { name: 'We couldn’t load your account' })).toBeTruthy();
    expect(t.onClose).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole('button', { name: 'Sign out' }));
    expect(t.onSignOut).toHaveBeenCalled();
    // The provider marks the profile as refreshing while it loads again.
    t.value.refreshProfile.mockImplementation(() => { t.value.profileRefreshing = true; });
    fireEvent.click(screen.getByRole('button', { name: /Try again/ }));
    expect(t.value.refreshProfile).toHaveBeenCalled();
    expect(screen.getByRole('heading', { name: 'Signing you in…' })).toBeTruthy();
    t.update({ profileRefreshing: false, profile: { id: 'u1', status: 'approved' }, profileError: null });
    expect(t.onClose).toHaveBeenCalledTimes(1);
  });

  it('does not close on its own when the account is slow (AW-089)', async () => {
    vi.useFakeTimers();
    const t = setup();
    await signInWith();
    t.update({ session: SESSION, profileReady: false });
    act(() => { vi.advanceTimersByTime(CHECKING_TIMEOUT_MS + 10); });
    expect(t.onClose).not.toHaveBeenCalled();
    expect(screen.getByRole('heading', { name: 'We couldn’t load your account' })).toBeTruthy();
  });

  it('offers a new confirmation link to an unconfirmed account (AW-015)', async () => {
    const t = setup({ signIn: vi.fn(async () => { throw Object.assign(new Error('Email not confirmed'), { code: 'email_not_confirmed' }); }) });
    await signInWith();
    expect(screen.getByRole('heading', { name: 'Confirm your email first' })).toBeTruthy();
    const desc = document.querySelector('[role="dialog"] > .desc').textContent;
    await act(async () => { fireEvent.click(screen.getByRole('button', { name: /Send a new confirmation link/ })); });
    expect(t.value.resendConfirmation).toHaveBeenCalledWith('buyer@example.test');
    // Said once, in the status line; the description stays as it was (NEW-069).
    expect(screen.getByText(/^Sent again to buyer@example.test\. It can take a few minutes/)).toBeTruthy();
    expect(document.querySelector('[role="dialog"] > .desc').textContent).toBe(desc);
    expect(desc).toBe('buyer@example.test isn’t confirmed yet. Open the confirmation link we emailed when you opened the account, or send a new one. Links work once and expire after a while.');
    expect(screen.queryByText(/We sent a new confirmation link/)).toBeNull();
  });
});

describe('AuthModal and a sign-in in another tab (AW-335)', () => {
  it('closes the password form when an approved account signs in elsewhere', () => {
    const t = setup();
    expect(screen.getByRole('heading', { name: 'Sign in' })).toBeTruthy();
    t.update({ session: SESSION, profileReady: false });
    expect(t.onClose).not.toHaveBeenCalled();
    t.update({ profileReady: true, profile: { id: 'u1', status: 'approved' } });
    expect(t.onClose).toHaveBeenCalledTimes(1);
  });

  it('shows a pending account its status instead', () => {
    const t = setup();
    t.update({ session: SESSION, profileReady: true, profile: { id: 'u1', status: 'pending', email: 'buyer@example.test' } });
    expect(screen.getByRole('heading', { name: 'Your account is pending approval' })).toBeTruthy();
  });

  it('leaves the application checklist open for a signed-in visitor', () => {
    const t = setup({ session: SESSION, profileReady: true, profile: { id: 'u1', status: 'approved' } }, { initialMode: 'signup' });
    expect(screen.getByRole('heading', { name: 'Apply for an account' })).toBeTruthy();
    t.update({ profile: { id: 'u1', status: 'approved', name: 'x' } });
    expect(t.onClose).not.toHaveBeenCalled();
  });

  it('leaves a half-typed application alone when a session appears', () => {
    const t = setup({}, { initialMode: 'application' });
    fireEvent.change(screen.getByLabelText('Email'), { target: { value: 'typed@example.test' } });
    t.update({ session: SESSION, profileReady: true, profile: { id: 'u1', status: 'approved' } });
    expect(t.onClose).not.toHaveBeenCalled();
    expect(screen.getByLabelText('Email').value).toBe('typed@example.test');
  });
});

describe('AuthModal account form', () => {
  it('asks for an email and a password, and sends only those', async () => {
    const signUp = vi.fn(async () => ({ session: null }));
    setup({ signUp }, { initialMode: 'application' });
    const email = screen.getByLabelText('Email');
    const password = screen.getByLabelText('Password');
    expect(email.required && password.required).toBe(true);
    expect(email.getAttribute('autocomplete')).toBe('email');
    expect(password.getAttribute('autocomplete')).toBe('new-password');
    expect(screen.queryByLabelText('Federal EIN')).toBeNull();
    expect(screen.queryByRole('checkbox')).toBeNull();
    fillApplication();
    await act(async () => { fireEvent.click(screen.getByRole('button', { name: 'Create account' })); });
    expect(signUp).toHaveBeenCalledWith({ email: 'new@example.test', password: 'test-password-1' });
    expect(screen.getByRole('heading', { name: 'Check your inbox' })).toBeTruthy();
  });
});

const pressEscape = () => act(() => { fireEvent.keyDown(document.activeElement || document.body, { key: 'Escape' }); });
// The × in the dialog's top row (the status screen also has a 'Close' link).
const closeButton = () => document.querySelector('.dialog-top .icon-btn');
const discardBar = () => screen.queryByRole('group', { name: /Discard your application\?/ });

// AW-018: a stray click, Escape, × or Back never throws away a half-typed
// application without asking.
describe('AuthModal guards a half-typed application (AW-018)', () => {
  it('closes at once while nothing is typed: ×, Escape and the backdrop', () => {
    const t = setup({}, { initialMode: 'application' });
    fireEvent.click(closeButton());
    expect(t.onClose).toHaveBeenCalledTimes(1);
    pressEscape();
    expect(t.onClose).toHaveBeenCalledTimes(2);
    fireEvent.click(document.querySelector('.overlay'));
    expect(t.onClose).toHaveBeenCalledTimes(3);
    expect(discardBar()).toBeNull();
  });

  it('asks on × and Escape once an email is typed; Keep editing keeps the answers and the focus', () => {
    const t = setup({}, { initialMode: 'application' });
    const name = screen.getByLabelText('Email');
    name.focus();
    fireEvent.change(name, { target: { value: 'typed@example.test' } });

    fireEvent.click(closeButton());
    expect(t.onClose).not.toHaveBeenCalled();
    const bar = discardBar();
    expect(bar).toBeTruthy();
    expect(bar.textContent).toContain('What you’ve typed will be lost.');
    // The bar sits under the dialog's top row, where the × is.
    expect(bar.previousElementSibling.className).toBe('dialog-top');
    const keep = screen.getByRole('button', { name: 'Keep editing' });
    expect(document.activeElement).toBe(keep);
    expect(keep.getAttribute('aria-describedby')).toBe('aw-discard-title');

    fireEvent.click(keep);
    expect(discardBar()).toBeNull();
    expect(screen.getByLabelText('Email').value).toBe('typed@example.test');
    expect(document.activeElement).toBe(screen.getByLabelText('Email'));

    pressEscape();
    expect(t.onClose).not.toHaveBeenCalled();
    expect(discardBar()).toBeTruthy();
    // A second Escape answers Keep editing, like the browser's Back would.
    pressEscape();
    expect(discardBar()).toBeNull();
    expect(t.onClose).not.toHaveBeenCalled();
    expect(document.activeElement).toBe(screen.getByLabelText('Email'));

    pressEscape();
    fireEvent.click(screen.getByRole('button', { name: 'Discard' }));
    expect(t.onClose).toHaveBeenCalledTimes(1);
  });

  it('ignores a backdrop click while there are typed answers', () => {
    const t = setup({}, { initialMode: 'application' });
    fireEvent.change(screen.getByLabelText('Password'), { target: { value: 'test-password-1' } });
    fireEvent.click(document.querySelector('.overlay'));
    expect(t.onClose).not.toHaveBeenCalled();
    expect(discardBar()).toBeNull();
    expect(screen.getByLabelText('Password').value).toBe('test-password-1');
  });

  it('keeps guarding the answers on the sign-in screen', () => {
    const t = setup({}, { initialMode: 'application' });
    fireEvent.change(screen.getByLabelText('Email'), { target: { value: 'typed@example.test' } });
    fireEvent.click(screen.getByRole('button', { name: 'Already have an account? Sign in' }));
    pressEscape();
    expect(discardBar()).toBeTruthy();
    expect(t.onClose).not.toHaveBeenCalled();
  });

  it('closes without asking once the account is created', async () => {
    const signUp = vi.fn(async () => ({ session: null }));
    const t = setup({ signUp }, { initialMode: 'application' });
    fillApplication();
    await act(async () => { fireEvent.submit(screen.getByLabelText('Email').closest('form')); });
    expect(screen.getByRole('heading', { name: 'Check your inbox' })).toBeTruthy();
    fireEvent.click(closeButton());
    expect(discardBar()).toBeNull();
    expect(t.onClose).toHaveBeenCalledTimes(1);
  });

  it('closes without asking after a sign-in here: that account is the one in use', async () => {
    const t = setup({}, { initialMode: 'application' });
    fireEvent.change(screen.getByLabelText('Email'), { target: { value: 'typed@example.test' } });
    fireEvent.click(screen.getByRole('button', { name: 'Already have an account? Sign in' }));
    await signInWith();
    t.update({ session: SESSION, profileReady: true, profile: { id: 'u1', status: 'pending', email: 'buyer@example.test' } });
    expect(screen.getByRole('heading', { name: 'Your account is pending approval' })).toBeTruthy();
    fireEvent.click(closeButton());
    expect(discardBar()).toBeNull();
    expect(t.onClose).toHaveBeenCalledTimes(1);
  });
});

// AW-016: the confirmation email can be sent again from 'Check your inbox'
// and from 'Confirm your email first', once a minute.
describe('AuthModal resends the confirmation email (AW-016)', () => {
  const sendApplication = async (overrides = {}) => {
    const t = setup({ signUp: vi.fn(async () => ({ session: null })), ...overrides }, { initialMode: 'application' });
    fillApplication();
    await act(async () => { fireEvent.submit(screen.getByLabelText('Email').closest('form')); });
    expect(screen.getByRole('heading', { name: 'Check your inbox' })).toBeTruthy();
    return t;
  };
  // The resend line, not the documents' upload line (AW-085).
  const status = () => screen.getAllByRole('status').find((el) => el.closest('[role="dialog"]') && !el.classList.contains('proof-status'));

  it('sends again from the inbox step, then waits a minute', async () => {
    vi.useFakeTimers();
    const t = await sendApplication();
    const resend = screen.getByRole('button', { name: 'Resend confirmation email' });
    expect(status().textContent).toBe('');
    resend.focus(); // a click focuses the button in the browser, not in jsdom
    await act(async () => { fireEvent.click(resend); });
    expect(t.value.resendConfirmation).toHaveBeenCalledWith('new@example.test');
    expect(resend.disabled).toBe(true);
    expect(status().textContent).toBe('Sent again to new@example.test. It can take a few minutes; check your spam folder too. You can ask for another in a minute.');
    // Focus left the disabled button for the dialog's heading, not <body>.
    expect(document.activeElement).toBe(screen.getByRole('heading', { name: 'Check your inbox' }));
    act(() => { vi.advanceTimersByTime(RESEND_COOLDOWN_MS - 1); });
    expect(resend.disabled).toBe(true);
    act(() => { vi.advanceTimersByTime(1); });
    expect(resend.disabled).toBe(false);
    expect(status().textContent).toBe('');
  });

  it('says to wait a minute when Supabase refuses another email so soon', async () => {
    const limited = Object.assign(new Error('For security purposes, you can only request this after 41 seconds.'), { code: 'over_email_send_rate_limit', status: 429 });
    await sendApplication({ resendConfirmation: vi.fn(async () => { throw limited; }) });
    const resend = screen.getByRole('button', { name: 'Resend confirmation email' });
    resend.focus();
    await act(async () => { fireEvent.click(resend); });
    expect(screen.getByRole('alert').textContent).toBe(RESEND_RATE_LIMITED);
    expect(screen.queryByText(/For security purposes/)).toBeNull();
    // Nothing went, so the button can be used again at once, and has focus.
    expect(resend.disabled).toBe(false);
    expect(document.activeElement).toBe(resend);
  });

  it('brings back “Send a new confirmation link” after the minute, for an unconfirmed sign-in', async () => {
    vi.useFakeTimers();
    const t = setup({ signIn: vi.fn(async () => { throw Object.assign(new Error('Email not confirmed'), { code: 'email_not_confirmed' }); }) });
    await signInWith();
    screen.getByRole('button', { name: /Send a new confirmation link/ }).focus();
    await act(async () => { fireEvent.click(screen.getByRole('button', { name: /Send a new confirmation link/ })); });
    expect(t.value.resendConfirmation).toHaveBeenCalledWith('buyer@example.test');
    expect(screen.queryByRole('button', { name: /Send a new confirmation link/ })).toBeNull();
    expect(status().textContent).toMatch(/^Sent again to buyer@example.test\./);
    expect(document.activeElement).toBe(screen.getByRole('heading', { name: 'Confirm your email first' }));
    act(() => { vi.advanceTimersByTime(RESEND_COOLDOWN_MS); });
    expect(screen.getByRole('button', { name: /Send a new confirmation link/ })).toBeTruthy();
    expect(status().textContent).toBe('');
  });

  it('cannot send while the account service is not set up', async () => {
    const t = await sendApplication();
    expect(screen.getByRole('button', { name: 'Resend confirmation email' }).disabled).toBe(false);
    t.update({ isBackendConfigured: false });
    expect(screen.getByRole('button', { name: 'Resend confirmation email' }).disabled).toBe(true);
  });
});


// Supabase's own text never reaches the dialog (AW-084): each failure says
// what to do in the site's words.
describe('AuthModal error messages (AW-084)', () => {
  const apiError = (message, code, status, extra = {}) => Object.assign(new Error(message), { name: 'AuthApiError', code, status, ...extra });
  const alert = () => screen.getAllByRole('alert').find((el) => el.textContent);
  let warn;
  beforeEach(() => { warn = vi.spyOn(console, 'warn').mockImplementation(() => {}); });
  afterEach(() => warn.mockRestore());

  it('says the email and password don’t match, never “Invalid login credentials”', async () => {
    setup({ signIn: vi.fn(async () => { throw apiError('Invalid login credentials', 'invalid_credentials', 400); }) });
    await signInWith();
    expect(alert().textContent).toBe('That email and password don’t match. Try again or reset your password.');
    expect(screen.queryByText(/Invalid login credentials/)).toBeNull();
    expect(screen.getByRole('heading', { name: 'Sign in' })).toBeTruthy();
    expect(warn).toHaveBeenCalledWith('[auth]', 'invalid_credentials');
  });

  it('falls back to its own sentence for an error it doesn’t know', async () => {
    setup({ signIn: vi.fn(async () => { throw apiError('Database error querying schema', 'unexpected_failure', 400); }) });
    await signInWith();
    expect(alert().textContent).toBe('We couldn’t sign you in. Try again in a moment.');
    expect(screen.queryByText(/Database error/)).toBeNull();
  });

  it('says sign-in is unavailable, with the trade desk, when the network fails', async () => {
    setup({ signIn: vi.fn(async () => { throw Object.assign(new TypeError('Failed to fetch'), { name: 'AuthRetryableFetchError', status: 0 }); }) });
    await signInWith();
    expect(alert().textContent).toMatch(/^Account sign-in is unavailable right now\. Call .+ or email .+ and a trade rep will help you\.$/);
  });

  // Both are about one field, so they are said under it (NEW-003).
  it('tells an applicant whose email is taken to sign in or reset, never “User already registered”', async () => {
    setup({ signUp: vi.fn(async () => { throw apiError('User already registered', 'user_already_exists', 422); }) }, { initialMode: 'application' });
    fillApplication();
    await act(async () => { fireEvent.submit(screen.getByLabelText('Email').closest('form')); });
    expect(document.getElementById('aw-su-email-error').textContent).toBe('An account already uses this email. Sign in or reset your password.');
    expect(screen.queryByText(/User already registered/)).toBeNull();
  });

  it('says what a weak password needs', async () => {
    const weak = Object.assign(new Error('Password should be at least 8 characters.'), { name: 'AuthWeakPasswordError', code: 'weak_password', status: 422, reasons: ['length'] });
    setup({ signUp: vi.fn(async () => { throw weak; }) }, { initialMode: 'application' });
    fillApplication();
    await act(async () => { fireEvent.submit(screen.getByLabelText('Email').closest('form')); });
    expect(document.getElementById('aw-su-pass-error').textContent).toBe('Choose a stronger password: at least 8 characters.');
  });

  it('asks for a minute’s wait when the reset email is refused, never Supabase’s seconds count', async () => {
    setup({ resetPassword: vi.fn(async () => { throw apiError('For security purposes, you can only request this after 49 seconds.', 'over_email_send_rate_limit', 429); }) }, { initialMode: 'reset' });
    fireEvent.change(screen.getByLabelText('Business email'), { target: { value: 'buyer@example.test' } });
    await act(async () => { fireEvent.submit(screen.getByLabelText('Business email').closest('form')); });
    expect(alert().textContent).toBe('Please wait a minute before trying again.');
    expect(screen.queryByText(/49 seconds/)).toBeNull();
  });

  it('keeps the unconfirmed-email step and the resend wording', async () => {
    setup({ signIn: vi.fn(async () => { throw apiError('Email not confirmed', 'email_not_confirmed', 400); }) });
    await signInWith();
    expect(screen.getByRole('heading', { name: 'Confirm your email first' })).toBeTruthy();
  });
});

// An account on hold can only call or email the trade desk, so those are its
// actions; 'View account status' is for an applicant under review (AW-097).
describe('AuthModal status step actions (AW-097)', () => {
  const showStatus = (status) => {
    const t = setup();
    t.update({ session: SESSION, profileReady: true, profile: { id: 'u1', status, email: 'buyer@example.test' } });
    return t;
  };
  const actions = () => [...document.querySelector('[role="dialog"] .dialog-actions').children]
    .map((el) => [el.tagName.toLowerCase(), el.className, el.textContent, el.getAttribute('href')]);

  it('offers Call and Email the trade desk, then Close, to an account on hold', () => {
    const t = showStatus('suspended');
    expect(screen.getByRole('heading', { name: 'Your account needs attention' })).toBeTruthy();
    const [call, email, close] = actions();
    expect(call).toEqual(['a', 'button', expect.stringMatching(/^Call /), expect.stringMatching(/^tel:/)]);
    expect(email).toEqual(['a', 'button ghost', 'Email the trade desk', expect.stringMatching(/^mailto:/)]);
    expect(close).toEqual(['button', 'text-link', 'Close', null]);
    expect(actions()).toHaveLength(3);
    expect(screen.getByRole('link', { name: /^Call / }).hasAttribute('data-autofocus')).toBe(true);
    expect(screen.queryByRole('link', { name: 'View account status' })).toBeNull();
    expect(screen.queryByRole('link', { name: 'Browse the catalog' })).toBeNull();
    // The links in the description are the trade desk's phone and email.
    const desc = document.querySelector('[role="dialog"] > .desc');
    expect([...desc.querySelectorAll('a')].map((a) => a.getAttribute('href'))).toEqual([expect.stringMatching(/^tel:/), expect.stringMatching(/^mailto:/)]);
    fireEvent.click(screen.getByText('Close', { selector: '.dialog-actions > button.text-link' }));
    expect(t.onClose).toHaveBeenCalled();
  });

  it('keeps View account status and Browse the catalog for an applicant under review', () => {
    showStatus('pending');
    expect(actions().map(([, , text]) => text)).toEqual(['View account status', 'Browse the catalog', 'Close']);
    expect(screen.queryByRole('link', { name: 'Email the trade desk' })).toBeNull();
  });
});

// Each step starts at the top with focus on its heading, also on a return to
// the step the dialog opened on (AW-090, AW-096). The step's kicker shares
// the top row with the × (AW-245).
describe('AuthModal step changes (AW-090, AW-096, AW-245)', () => {
  const title = () => document.getElementById('auth-title');
  const press = (name) => {
    const button = screen.getByRole('button', { name });
    button.focus(); // a click focuses the button in the browser, not in jsdom
    fireEvent.click(button);
  };

  it('keeps the opening step’s first field focused, under StrictMode too', () => {
    render(
      <StrictMode>
        <AuthContext.Provider value={authValue()}>
          <AuthModal open onClose={() => {}} />
        </AuthContext.Provider>
      </StrictMode>,
    );
    expect(document.activeElement).toBe(screen.getByLabelText('Business email'));
  });

  it('focuses the email field when the account form opens', () => {
    setup({}, { initialMode: 'signup' });
    expect(document.activeElement).toBe(screen.getByLabelText('Email'));
    expect(screen.getByRole('heading', { name: 'Apply for an account' })).toBeTruthy();
  });

  it('focuses the heading on a return to Sign in', () => {
    setup();
    press('New here? Apply for an account');
    expect(document.activeElement).toBe(title());
    press('Already have an account? Sign in');
    expect(title().textContent).toBe('Sign in');
    expect(document.activeElement).toBe(title());
  });

  it('starts each step at the top of the dialog', () => {
    setup({}, { initialMode: 'application' });
    const dialog = screen.getByRole('dialog');
    dialog.scrollTop = 500;
    press('Already have an account? Sign in');
    expect(dialog.scrollTop).toBe(0);
    dialog.scrollTop = 500;
    press('New here? Apply for an account');
    expect(dialog.scrollTop).toBe(0);
    dialog.scrollTop = 500;
    press('Already have an account? Sign in');
    expect(dialog.scrollTop).toBe(0);
  });

  it('starts the confirmation step at the top after the long form was scrolled to Submit', async () => {
    setup({ signUp: vi.fn(async () => ({ session: null })) }, { initialMode: 'application' });
    const dialog = screen.getByRole('dialog');
    dialog.scrollTop = 905;
    fillApplication();
    await act(async () => { fireEvent.submit(screen.getByLabelText('Email').closest('form')); });
    expect(screen.getByRole('heading', { name: 'Check your inbox' })).toBeTruthy();
    expect(dialog.scrollTop).toBe(0);
    expect(document.activeElement).toBe(title());
  });

  it('shows the step’s kicker in the top row beside the ×, with no second eyebrow', () => {
    setup();
    const top = document.querySelector('[role="dialog"] .dialog-top');
    expect([...top.children].map((el) => el.className)).toEqual(['kicker', 'icon-btn']);
    expect(top.querySelector('.kicker').textContent).toBe('EXISTING ACCOUNTS');
    expect(screen.queryByText('ACCOUNT')).toBeNull();
    expect(document.querySelectorAll('[role="dialog"] .kicker')).toHaveLength(1);
    press('New here? Apply for an account');
    expect(top.querySelector('.kicker').textContent).toBe('NEW ACCOUNTS');
  });
});

// AW-259: 'Check your inbox' after a reset request names the trade desk, can
// send the link again on its own minute, and the email typed on either form
// carries over to the other.
describe('AuthModal password reset (AW-259)', () => {
  const dialogStatus = () => screen.getAllByRole('status').find((el) => el.closest('[role="dialog"]'));
  const requestReset = async (resetPassword = vi.fn(async () => {})) => {
    const t = setup({ resetPassword }, { initialMode: 'reset' });
    fireEvent.change(screen.getByLabelText('Business email'), { target: { value: 'buyer@example.test' } });
    await act(async () => { fireEvent.submit(screen.getByLabelText('Business email').closest('form')); });
    expect(screen.getByRole('heading', { name: 'Check your inbox' })).toBeTruthy();
    return t;
  };

  it('names the email alone in its element and points to the trade desk', async () => {
    await requestReset();
    const desc = document.querySelector('[role="dialog"] > .desc');
    expect(desc.querySelector('strong').textContent).toBe('buyer@example.test');
    expect(desc.textContent).toMatch(/^If an account exists for buyer@example\.test, a password reset link is on its way\. The link works once\. If it doesn’t arrive within a few minutes, check your spam folder\. Still nothing\? Call .+ or email .+\.$/);
    expect([...desc.querySelectorAll('a')].map((a) => a.getAttribute('href'))).toEqual([expect.stringMatching(/^tel:/), expect.stringMatching(/^mailto:/)]);
  });

  it('sends the link again once its minute is over, then waits another minute', async () => {
    vi.useFakeTimers();
    const t = await requestReset();
    const again = screen.getByRole('button', { name: 'Send again' });
    // The first link just went: Send again waits out its minute, and the
    // line under it says why it can't be used yet.
    expect(again.disabled).toBe(true);
    expect(dialogStatus().textContent).toBe('You can ask for another link in a minute.');
    act(() => { vi.advanceTimersByTime(RESEND_COOLDOWN_MS); });
    expect(again.disabled).toBe(false);
    expect(dialogStatus().textContent).toBe('');
    again.focus(); // a click focuses the button in the browser, not in jsdom
    await act(async () => { fireEvent.click(again); });
    expect(t.value.resetPassword).toHaveBeenCalledTimes(2);
    expect(t.value.resetPassword).toHaveBeenLastCalledWith('buyer@example.test');
    expect(again.disabled).toBe(true);
    expect(dialogStatus().textContent).toBe('Sent again to buyer@example.test. You can ask for another in a minute.');
    // Focus left the disabled button for the heading, not <body>.
    expect(document.activeElement).toBe(screen.getByRole('heading', { name: 'Check your inbox' }));
    act(() => { vi.advanceTimersByTime(RESEND_COOLDOWN_MS - 1); });
    expect(again.disabled).toBe(true);
    act(() => { vi.advanceTimersByTime(1); });
    expect(again.disabled).toBe(false);
    expect(dialogStatus().textContent).toBe('');
  });

  it('says to wait a minute when Supabase refuses another link so soon', async () => {
    vi.useFakeTimers();
    const limited = Object.assign(new Error('For security purposes, you can only request this after 12 seconds.'), { code: 'over_email_send_rate_limit', status: 429 });
    const resetPassword = vi.fn(async () => {});
    await requestReset(resetPassword);
    act(() => { vi.advanceTimersByTime(RESEND_COOLDOWN_MS); });
    resetPassword.mockImplementation(async () => { throw limited; });
    const again = screen.getByRole('button', { name: 'Send again' });
    again.focus();
    await act(async () => { fireEvent.click(again); });
    expect(screen.getByRole('alert').textContent).toBe(RESEND_RATE_LIMITED);
    expect(screen.queryByText(/For security purposes/)).toBeNull();
    // Nothing went: the button can be used again at once, and keeps focus.
    expect(again.disabled).toBe(false);
    expect(document.activeElement).toBe(again);
    expect(dialogStatus().textContent).toBe('');
  });

  it('keeps the confirmation email’s minute separate from the reset link’s', async () => {
    vi.useFakeTimers();
    const t = setup({ signIn: vi.fn(async () => { throw Object.assign(new Error('Email not confirmed'), { code: 'email_not_confirmed' }); }), resetPassword: vi.fn(async () => {}) });
    await signInWith();
    await act(async () => { fireEvent.click(screen.getByRole('button', { name: /Send a new confirmation link/ })); });
    expect(t.value.resendConfirmation).toHaveBeenCalledTimes(1);
    act(() => { vi.advanceTimersByTime(40000); });
    fireEvent.click(screen.getByRole('button', { name: 'Back to sign in' }));
    fireEvent.click(screen.getByRole('button', { name: 'Forgot password?' }));
    await act(async () => { fireEvent.submit(screen.getByLabelText('Business email').closest('form')); });
    expect(t.value.resetPassword).toHaveBeenCalledWith('buyer@example.test');
    const again = screen.getByRole('button', { name: 'Send again' });
    // The confirmation email's minute ends; the reset link's runs on.
    act(() => { vi.advanceTimersByTime(RESEND_COOLDOWN_MS - 40000); });
    expect(again.disabled).toBe(true);
    act(() => { vi.advanceTimersByTime(40000); });
    expect(again.disabled).toBe(false);
  });

  it('carries the email between Sign in and the reset form, both ways', async () => {
    setup({ resetPassword: vi.fn(async () => {}) });
    const email = () => document.getElementById('aw-email');
    const resetField = () => document.getElementById('aw-reset-email');
    fireEvent.change(email(), { target: { value: 'buyer@example.test' } });
    fireEvent.click(screen.getByRole('button', { name: 'Forgot password?' }));
    expect(resetField().value).toBe('buyer@example.test');
    fireEvent.change(resetField(), { target: { value: 'owner@example.test' } });
    fireEvent.click(screen.getByRole('button', { name: 'Back to sign in' }));
    expect(email().value).toBe('owner@example.test');
    // An empty sign-in field still opens the reset form with the email typed there.
    fireEvent.change(email(), { target: { value: '' } });
    fireEvent.click(screen.getByRole('button', { name: 'Forgot password?' }));
    expect(resetField().value).toBe('owner@example.test');
    await act(async () => { fireEvent.submit(resetField().closest('form')); });
    fireEvent.click(screen.getByRole('button', { name: 'Back to sign in' }));
    expect(screen.getByRole('heading', { name: 'Sign in' })).toBeTruthy();
    expect(email().value).toBe('owner@example.test');
  });
});

// AW-260: 'Check your inbox' after an application names the address once,
// offers Sign in as a real control, and the status step lists only real
// tasks.
describe('AuthModal after the application is sent (AW-260)', () => {
  const sendApplication = async () => {
    const t = setup({ signUp: vi.fn(async () => ({ session: null })) }, { initialMode: 'application' });
    fillApplication();
    await act(async () => { fireEvent.submit(screen.getByLabelText('Email').closest('form')); });
    expect(screen.getByRole('heading', { name: 'Check your inbox' })).toBeTruthy();
    return t;
  };
  const steps = () => [...document.querySelectorAll('[role="dialog"] .next-steps li')].map((li) => li.textContent);

  it('names the email once, in the description, alone in its element', async () => {
    await sendApplication();
    const desc = document.querySelector('[role="dialog"] > .desc');
    expect(desc.querySelector('strong').textContent).toBe('new@example.test');
    expect(desc.textContent).toBe('We sent a confirmation link to new@example.test. The account stays pending until it’s approved.');
    expect(steps().join(' ')).not.toContain('new@example.test');
    expect(steps()).toEqual([
      'Confirm your email.Open the link in that email. Not there after a few minutes? Check your spam folder. Already have an account with this email? Sign in below.',
      'We approve the account.It stays pending until then. Prices and ordering unlock once it’s approved.',
    ]);
  });

  // One Sign in on the step, under the steps (NEW-069).
  it('opens Sign in with the application’s email from its one Sign in, under the steps', async () => {
    await sendApplication();
    expect(screen.queryByRole('button', { name: 'Sign in instead' })).toBeNull();
    const signIns = [...document.querySelectorAll('[role="dialog"] button, [role="dialog"] a')].filter((el) => /sign in/i.test(el.textContent));
    expect(signIns).toHaveLength(1);
    expect(signIns[0].closest('.dialog-actions')).toBeTruthy();
    fireEvent.click(signIns[0]);
    expect(screen.getByRole('heading', { name: 'Sign in' })).toBeTruthy();
    expect(document.getElementById('aw-email').value).toBe('new@example.test');
  });

  it('lists only real tasks while an application is under review', () => {
    const t = setup();
    t.update({ session: SESSION, profileReady: true, profile: { id: 'u1', status: 'pending', email: 'buyer@example.test' } });
    const items = [...document.querySelectorAll('[role="dialog"] .checklist li b')].map((b) => b.textContent);
    expect(items).toEqual(['Pricing unlocks on approval.', 'Questions?']);
    expect(screen.queryByText('Browse the catalog.')).toBeNull();
    // The action still offers the catalog.
    expect(screen.getByRole('link', { name: 'Browse the catalog' })).toBeTruthy();
  });
});
