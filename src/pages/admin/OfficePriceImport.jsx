// Weekly prices from the office system. The file is item_number,
// product_name, price, note. Item numbers already on the site change only
// the list price. New numbers are added. Nothing is saved until staff confirm.

import { useState } from 'react';
import { supabase } from '../../lib/supabase.js';
import { MISSING_FUNCTION_CODES } from '../../lib/pricing.js';
import { officeItemProblems, parseOfficeCsv } from '../../lib/officeItems.js';
import { CsvError } from './csv.js';
import { ConfirmDialog } from './ConfirmDialog.jsx';
import { adminErrorMessage, withStatus } from './adminData.js';
import { plural } from './ProductBulk.jsx';

const BATCH = 800;

async function importBatch(client, rows) {
  const result = await client.rpc('admin_import_office_items', { p_rows: rows });
  return { data: result?.data ?? null, error: withStatus(result || {}) };
}

export function OfficePriceImport({ fileName, items, onCancel, onApplied }) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const problems = officeItemProblems(items);
  const held = items.filter((item) => !item.active).length;
  const flavors = items.filter((item) => item.flavorCount);
  const payload = items.map(({
    item_number, price, name, brand, cat, sub, sell_unit, description, variant_axis, variants, active,
  }) => ({
    item_number, price, name, brand, cat, sub, sell_unit, description, variant_axis, variants, active,
  }));

  const apply = async () => {
    if (problems.length) return;
    setBusy(true);
    setError('');
    let updated = 0;
    let created = 0;
    for (let i = 0; i < payload.length; i += BATCH) {
      const { data, error: rpcError } = await importBatch(supabase, payload.slice(i, i + BATCH));
      if (rpcError) {
        setBusy(false);
        setError(MISSING_FUNCTION_CODES.includes(String(rpcError.code))
          ? 'Office price import needs the latest database update (see BACKEND.md).'
          : adminErrorMessage(rpcError));
        return;
      }
      updated += Number(data?.updated) || 0;
      created += Number(data?.created) || 0;
    }
    setBusy(false);
    onApplied?.({ updated, created });
  };

  return (
    <ConfirmDialog
      title="Update office prices?"
      body={`${fileName}: ${plural(items.length, 'item')}. Item numbers already on the site change only the price. New numbers are added.`}
      confirmLabel={busy ? 'Updating…' : 'Update prices'}
      busy={busy}
      onConfirm={apply}
      onCancel={onCancel}
    >
      {held > 0 && <p>{`${plural(held, 'item')} stay off the storefront. They are in the lines the catalog already keeps private.`}</p>}
      {flavors.length > 0 && <p>{`${plural(flavors.length, 'kind')} was sent as one product. The flavor list is still to be added.`}</p>}
      {problems.length > 0 && (
        <ul>{problems.slice(0, 8).map((problem) => <li key={problem}>{problem}</li>)}</ul>
      )}
      {error && <p role="alert">{error}</p>}
    </ConfirmDialog>
  );
}

export function readOfficeFile(text) {
  try {
    return { items: parseOfficeCsv(text), error: '' };
  } catch (error) {
    return { items: [], error: error instanceof CsvError || error instanceof Error ? error.message : 'That file could not be read.' };
  }
}
