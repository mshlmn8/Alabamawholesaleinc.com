import { act, fireEvent, render, screen } from '@testing-library/react';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { ApproveAccountPage } from './ApproveAccountPage.jsx';

const rpc = vi.hoisted(() => vi.fn());
vi.mock('../../lib/supabase.js', () => ({ supabase: { rpc } }));

function at(search) {
  window.history.replaceState(null, '', `/approve-account${search}`);
}

beforeEach(() => {
  rpc.mockReset();
});

describe('ApproveAccountPage', () => {
  it('does nothing until Approve is pressed, then says the account is approved', async () => {
    at('?token=known-approval-token-0123456789abcdef');
    rpc.mockImplementation(async (fn) => (
      fn === 'account_approval_email'
        ? { data: 'new-account@example.com', error: null }
        : { data: 'approved', error: null }
    ));
    render(<ApproveAccountPage />);
    expect(await screen.findByText('Approve the account for new-account@example.com?')).toBeTruthy();
    expect(rpc).toHaveBeenCalledTimes(1);
    expect(rpc).toHaveBeenCalledWith('account_approval_email', { raw_token: 'known-approval-token-0123456789abcdef' });
    expect(screen.queryByText(/known-approval-token/)).toBeNull();
    await act(async () => { fireEvent.click(screen.getByRole('button', { name: 'Approve' })); });
    expect(rpc).toHaveBeenCalledWith('approve_account_with_token', { raw_token: 'known-approval-token-0123456789abcdef' });
    expect(screen.getByRole('heading', { level: 1, name: 'Account approved' })).toBeTruthy();
    expect(screen.queryByRole('button', { name: 'Approve' })).toBeNull();
  });

  it('asks for the email link when the address has no token', () => {
    at('');
    render(<ApproveAccountPage />);
    expect(screen.getByText('Open the approval link from the email.')).toBeTruthy();
    expect(rpc).not.toHaveBeenCalled();
    expect(screen.queryByRole('button', { name: 'Approve' })).toBeNull();
  });

  it('says a used link is not valid and does not offer Approve', async () => {
    at('?token=used-approval-token-0123456789abcdef');
    rpc.mockResolvedValue({ data: null, error: null });
    render(<ApproveAccountPage />);
    expect(await screen.findByText('It may have already been used.')).toBeTruthy();
    expect(screen.queryByRole('button', { name: 'Approve' })).toBeNull();
  });
});
