import { describe, expect, it } from 'vitest';
import { approvalOutcome } from './accountApproval.js';

describe('approvalOutcome', () => {
  it('names each result of the approval link', () => {
    expect(approvalOutcome('approved').title).toBe('Account approved');
    expect(approvalOutcome('already').title).toBe('Already approved');
    expect(approvalOutcome('expired').title).toBe('This link has expired');
    expect(approvalOutcome('closed').detail).toMatch(/Admin/);
    expect(approvalOutcome('invalid').title).toBe('This link isn’t valid');
    expect(approvalOutcome(null).title).toBe('This link isn’t valid');
  });
});
