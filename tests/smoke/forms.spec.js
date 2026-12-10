// Forms that check themselves before sending (AW-173): at /checkout an
// approved buyer's empty submit names each missing answer under its field,
// marks it invalid and focuses Business, and no request leaves the page; a
// complete form still reaches submit_quote. The account dialog, opened
// from checkout's Apply for a guest, explains a mistyped email under the field
// instead of the browser's bubble. An approval link shows the account and
// waits for Approve. Kept apart from quote.spec.js, which
// other changes edit. Products come from the seeded catalog (./catalog.js);
// the account is mocked (./account.js); every other request that leaves the
// preview server is aborted or answered here.
import { test, expect } from '@playwright/test';
import { serveCatalog } from './catalog.js';
import { GUEST_CART, cartValue } from './cartStore.js';
import { PROFILE, mockAccount, seedAccount } from './account.js';

// An approved buyer whose profile holds no contact details, so the form
// starts empty.
const BLANK = { ...PROFILE, business: '', name: '', email: '', phone: '' };

const AGE_KEY = 'aw-age-verified'; // STORAGE.age in src/data/content.js
const ageRecord = (at) => JSON.stringify({ ok: true, at });

const isLocal = (url) => /^https?:\/\/(127\.0\.0\.1|localhost)(:\d+)?\//.test(url) || url.startsWith('data:') || url.startsWith('blob:');

function trackErrors(page) {
  const errors = [];
  page.on('pageerror', (e) => errors.push(`pageerror: ${e.message}`));
  page.on('console', (m) => {
    if (m.type() !== 'error') return;
    const source = m.location()?.url || '';
    if (source && !isLocal(source) && /Failed to load resource/.test(m.text())) return;
    errors.push(`console: ${m.text()}`);
  });
  return errors;
}

test.beforeEach(async ({ context }) => {
  await context.route('**/*', (route) => (isLocal(route.request().url()) ? route.continue() : route.abort()));
  await serveCatalog(context);
  await context.addInitScript(([ageKey, age, cartKey, cart]) => {
    try {
      localStorage.setItem(ageKey, age);
      localStorage.setItem(cartKey, cart);
    } catch { /* storage blocked */ }
  }, [AGE_KEY, ageRecord(Date.now()), GUEST_CART, cartValue({ 14: 2 })]);
});

test('an empty order names each missing answer under its field, focuses Business, and sends nothing (AW-173)', async ({ page, context }) => {
  const errors = trackErrors(page);
  await seedAccount(context, { profile: BLANK, cart: { 14: 2 } });
  const sent = await mockAccount(page, {
    profile: BLANK,
    onSubmit: () => ({ json: { id: 'smoke-order', ref_num: 'ALW-O-FORMS00001', kind: 'order', total_units: 2, subtotal: 20.2, priced_lines: 1, unpriced_lines: 0 } }),
  });
  await page.goto('/checkout');
  await expect(page.getByRole('heading', { level: 1, name: 'Checkout' })).toBeVisible();
  await expect(page.getByText('All fields are required unless marked optional.')).toBeVisible();
  await expect(page.getByLabel('Preferred date (optional)')).toHaveValue('');

  await page.getByRole('button', { name: 'Place order' }).click();
  const business = page.getByLabel('Business name', { exact: true });
  await expect(business).toBeFocused();
  await expect(business).toHaveAttribute('aria-invalid', 'true');
  await expect(page.locator('#quote-business-error')).toHaveText('Enter business name.');
  await expect(page.locator('#quote-business-error')).toBeVisible();
  await expect(business).toHaveAccessibleDescription('Enter business name.');
  for (const [label, message] of [['Email', 'Enter email.'], ['ZIP', 'Enter ZIP.']]) {
    const field = page.getByLabel(label, { exact: true });
    await expect(field, label).toHaveAttribute('aria-invalid', 'true');
    await expect(field, label).toHaveAccessibleDescription(new RegExp(message.replace(/[.*+?^${}()|[\]\\#]/g, '\\$&')));
  }
  // No licence questions for an approved account (AW-014).
  await expect(page.getByLabel('State tobacco/retail license #')).toHaveCount(0);
  // No browser bubble: the form doesn't use native validation.
  expect(await page.locator('form[aria-labelledby="quote-form-title"]').evaluate((form) => form.noValidate)).toBe(true);
  // Typing clears that field's message.
  await business.fill('Test Market LLC');
  await expect(page.locator('#quote-business-error')).toHaveText('');
  await expect(business).not.toHaveAttribute('aria-invalid', 'true');

  // The rest, then the order goes out as before.
  for (const [label, value] of [['Contact name', 'Test Buyer'], ['Email', 'buyer@example.test'], ['Phone', '205-555-0100'],
    ['Street', '1 Test Way'], ['City', 'Birmingham'], ['ZIP', '35203']]) {
    await page.getByLabel(label, { exact: true }).fill(value);
  }
  // The State lists the route states (AW-078).
  await page.getByLabel('State', { exact: true }).selectOption('AL');
  expect(sent).toHaveLength(0);
  await page.getByRole('button', { name: 'Place order' }).click();
  await expect(page.getByRole('heading', { level: 1, name: /Thank you/ })).toBeVisible();
  expect(sent).toHaveLength(1);
  expect(sent[0]).toMatchObject({ p_business: 'Test Market LLC', p_ship_zip: '35203', p_preferred_date: null });
  expect(errors).toEqual([]);
});

test('the account dialog explains a mistyped email under the field (AW-173)', async ({ page }) => {
  const errors = trackErrors(page);
  await page.goto('/checkout');
  await page.getByRole('region', { name: 'Sign in to place your order' }).getByRole('button', { name: 'Apply for an account' }).click();
  const dialog = page.getByRole('dialog', { name: 'Apply for an account' });
  const email = dialog.getByLabel('Email');
  await email.fill('not-an-email');
  await dialog.getByRole('button', { name: 'Create account' }).click();
  await expect(email).toBeFocused();
  await expect(email).toHaveAttribute('aria-invalid', 'true');
  await expect(dialog.locator('#aw-su-email-error')).toHaveText('Enter an email address, for example name@yourstore.com.');
  await expect(dialog.locator('#aw-su-email-error')).toBeVisible();
  await email.fill('new@example.test');
  await expect(dialog.locator('#aw-su-email-error')).toHaveText('');
  expect(errors).toEqual([]);
});

test('an approval link names the account and approves only when Approve is pressed', async ({ page }) => {
  const errors = trackErrors(page);
  const calls = [];
  await page.route(/\/rest\/v1\/rpc\/(account_approval_email|approve_account_with_token)/, (route) => {
    const name = new URL(route.request().url()).pathname.split('/').pop();
    calls.push(name);
    const body = name === 'account_approval_email' ? '"buyer@example.test"' : '"approved"';
    return route.fulfill({ status: 200, contentType: 'application/json', body });
  });
  const token = 'known-approval-token-0123456789abcdef';
  await page.goto(`/approve-account?token=${token}`);
  await expect(page.getByRole('heading', { name: 'Approve an account' })).toBeVisible();
  await expect(page.getByText('Approve the account for buyer@example.test?')).toBeVisible();
  await expect(page.locator('body')).not.toContainText(token);
  expect(calls).toEqual(['account_approval_email']);
  await page.getByRole('button', { name: 'Approve' }).click();
  await expect(page.getByRole('heading', { name: 'Account approved' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Approve' })).toHaveCount(0);
  expect(calls).toEqual(['account_approval_email', 'approve_account_with_token']);
  expect(errors).toEqual([]);
});
