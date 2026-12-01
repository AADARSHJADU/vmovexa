// JSX test/runtime compatibility for the project's current transform.
// eslint-disable-next-line no-unused-vars
import React from 'react';
import { FleetIcons } from '../FleetIcons';
import { useTranslation } from '../../hooks/useTranslation';
import { isTaxKey } from '../../constants/breakdownKeys';

const CAMPAIGN_BREAKDOWN_KEYS = [
  'GST_CGST',
  'GST_SGST',
  'GST_IGST',
  'GST_CESS',
  'FEE_BASE_PLAN',
  'CUSTOM',
];

const formatMoney = (value) => Number(value || 0).toLocaleString('en-IN', {
  maximumFractionDigits: 2,
});

const cleanAmount = (value) => {
  const normalized = String(value ?? '').replace(/[^0-9.]/g, '');
  const [whole = '', ...decimalParts] = normalized.split('.');
  const decimal = decimalParts.join('').slice(0, 2);
  if (!decimalParts.length) return whole;
  return `${whole || '0'}.${decimal}`;
};

/**
 * Campaign-only breakdown editor shared by Advertiser and Government campaigns.
 * Its catalog and visual structure intentionally mirror the Subscription Plan
 * breakdown without coupling to or changing the SuperAdmin plan implementation.
 */
export const CampaignBreakdownEditor = ({
  items = [],
  taxableBase = 0,
  taxTotal = 0,
  total = 0,
  onAddItem,
  onSelectPreset,
  onUpdateItem,
  onRemoveItem,
}) => {
  const { t } = useTranslation();

  return (
    <div className="bg-white dark:bg-zinc-900 rounded-2xl border border-slate-200 dark:border-zinc-800 p-5 space-y-4 shadow-2xs">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div className="min-w-0 flex-1">
          <h3 className="text-xs font-bold uppercase tracking-wider text-slate-800 dark:text-zinc-200">
            {t('superadmin.sub_plans.itemized_breakdown', 'Itemized Cost & Tax Breakdown (Optional)')}
          </h3>
          <p className="text-[11px] text-slate-500 dark:text-zinc-400 font-medium mt-0.5">
            {t('campaign_create.itemized_breakdown_desc', 'Add itemized components (e.g. Base Price, CGST, SGST). Total campaign price: ₹{total}.', { total: formatMoney(total) })}
          </p>
        </div>
        <button
          type="button"
          onClick={onAddItem}
          className="shrink-0 whitespace-nowrap px-4 py-2 bg-blue-50 hover:bg-blue-100 dark:bg-blue-950/40 dark:hover:bg-blue-900/40 text-blue-700 dark:text-blue-400 text-xs font-bold rounded-xl border border-blue-200 dark:border-blue-800/60 transition-all flex items-center justify-center gap-1.5 cursor-pointer w-full sm:w-auto"
        >
          <FleetIcons.Plus className="w-3.5 h-3.5" />
          <span>{t('superadmin.sub_plans.add_breakdown_item', 'Add Breakdown Item')}</span>
        </button>
      </div>

      {items.length === 0 ? (
        <div className="py-6 px-4 rounded-xl border border-dashed border-slate-200 dark:border-zinc-800 text-center space-y-2">
          <p className="text-xs text-slate-500 dark:text-zinc-400 font-medium">
            {t('superadmin.sub_plans.no_breakdown_yet', 'No price breakdown added yet. (Optional)')}
          </p>
          <button
            type="button"
            onClick={onAddItem}
            className="text-xs font-bold text-blue-600 dark:text-blue-400 hover:underline inline-flex items-center gap-1 cursor-pointer"
          >
            <FleetIcons.Plus className="w-3.5 h-3.5" />
            <span>{t('superadmin.sub_plans.add_item_title', 'Add Item (Base Price, CGST, SGST)')}</span>
          </button>
        </div>
      ) : (
        <div className="space-y-3">
          <div className="hidden sm:grid sm:grid-cols-12 gap-2 text-[10px] font-bold uppercase tracking-wider text-slate-400 dark:text-zinc-500 px-1">
            <div className="sm:col-span-4">{t('superadmin.sub_plans.standard_key_catalog', 'Standard Key (Catalog)')}</div>
            <div className="sm:col-span-4">{t('superadmin.sub_plans.custom_label_desc', 'Custom Label / Description')}</div>
            <div className="sm:col-span-3">{t('superadmin.sub_plans.amount_inr', 'Amount (₹)')}</div>
            <div className="sm:col-span-1 text-center">{t('superadmin.sub_plans.action', 'Action')}</div>
          </div>

          {items.map((item, index) => {
            const isTax = isTaxKey(item.key) || item.type === 'tax';
            const isLegacyKey = item.key && !CAMPAIGN_BREAKDOWN_KEYS.includes(item.key);
            return (
              <div
                key={item.id || `${item.key || 'item'}-${index}`}
                className="flex flex-col sm:grid sm:grid-cols-12 gap-2 p-3 sm:p-0 rounded-xl bg-slate-50/70 sm:bg-transparent dark:bg-zinc-800/40 sm:dark:bg-transparent border sm:border-0 border-slate-200/80 dark:border-zinc-800"
              >
                <div className="sm:col-span-4">
                  <span className="sm:hidden text-[10px] font-bold uppercase tracking-wider text-slate-400 dark:text-zinc-500 block mb-1">
                    {t('ag.superadmin.supersubscriptionplanspage.standard_key', 'Standard Key #')}{index + 1}
                  </span>
                  <select
                    value={item.key || 'CUSTOM'}
                    onChange={(event) => onSelectPreset(item.id, event.target.value)}
                    className="w-full px-2.5 py-2 border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 rounded-xl text-xs font-bold text-slate-900 dark:text-white focus:ring-2 focus:ring-blue-500 focus:outline-none transition-all"
                  >
                    {isLegacyKey && <option value={item.key}>{item.label || item.key} ({t('campaign_create.existing_suffix', 'Existing')})</option>}
                    <optgroup label={t('superadmin.sub_plans.optgroup_statutory_gst', '── Statutory GST Taxes ──')}>
                      <option value="GST_CGST">{t('superadmin.sub_plans.cgst_label', 'CGST (Central GST)')}</option>
                      <option value="GST_SGST">{t('superadmin.sub_plans.sgst_label', 'SGST (State GST)')}</option>
                      <option value="GST_IGST">{t('superadmin.sub_plans.igst_label', 'IGST (Integrated GST)')}</option>
                      <option value="GST_CESS">{t('superadmin.sub_plans.gst_cess_label', 'GST Cess')}</option>
                    </optgroup>
                    <optgroup label={t('superadmin.sub_plans.optgroup_commercial_items', '── Commercial Line Items (Taxable) ──')}>
                      <option value="FEE_BASE_PLAN">{t('superadmin.sub_plans.base_license_fee', 'Base Subscription / License Fee')}</option>
                    </optgroup>
                    <optgroup label={t('superadmin.sub_plans.optgroup_custom', '── Custom ──')}>
                      <option value="CUSTOM">{t('superadmin.sub_plans.custom_key_item', 'Custom Key / Custom Item')}</option>
                    </optgroup>
                  </select>
                </div>

                <div className="sm:col-span-4 relative">
                  <span className="sm:hidden text-[10px] font-bold uppercase tracking-wider text-slate-400 dark:text-zinc-500 block mb-1">
                    {t('superadmin.sub_plans.component_label', 'Component Label')}
                  </span>
                  <input
                    type="text"
                    value={item.label || ''}
                    onChange={(event) => onUpdateItem(item.id, 'label', event.target.value)}
                    placeholder={t('superadmin.sub_plans.placeholder_item_desc', 'e.g. Enterprise Base Access')}
                    className="w-full px-3 py-2 pr-14 border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 rounded-xl text-xs font-semibold text-slate-900 dark:text-white focus:ring-2 focus:ring-blue-500 focus:outline-none transition-all"
                  />
                  <span className={`absolute right-2.5 top-2.5 text-[9px] font-extrabold uppercase px-1.5 py-0.2 rounded border ${
                    isTax
                      ? 'bg-purple-50 text-purple-700 border-purple-200 dark:bg-purple-950/40 dark:text-purple-300 dark:border-purple-800'
                      : 'bg-blue-50 text-blue-700 border-blue-200 dark:bg-blue-950/40 dark:text-blue-300 dark:border-blue-800'
                  }`}>
                    {isTax ? t('superadmin.sub_plans.tax_badge', 'Tax') : t('superadmin.sub_plans.fee_badge', 'Fee')}
                  </span>
                </div>

                <div className="sm:col-span-3 flex items-center gap-2">
                  <div className="relative flex-1">
                    <span className="sm:hidden text-[10px] font-bold uppercase tracking-wider text-slate-400 dark:text-zinc-500 block mb-1">
                      {t('ag.superadmin.supersubscriptionplanspage.amount', 'Amount (₹)')}
                    </span>
                    <div className="relative">
                      <span className="absolute left-3 top-2 text-xs font-bold text-slate-400">₹</span>
                      <input
                        type="text"
                        inputMode="decimal"
                        value={item.amount ?? ''}
                        onChange={(event) => onUpdateItem(item.id, 'amount', cleanAmount(event.target.value))}
                        placeholder="0"
                        className="w-full pl-7 pr-3 py-2 border border-slate-200 dark:border-zinc-700 bg-white dark:bg-zinc-900 rounded-xl text-xs font-bold text-slate-900 dark:text-white focus:ring-2 focus:ring-blue-500 focus:outline-none transition-all"
                      />
                    </div>
                  </div>
                  <div className="sm:hidden pt-4">
                    <button
                      type="button"
                      onClick={() => onRemoveItem(item.id)}
                      title={t('superadmin.sub_plans.remove_component', 'Remove component')}
                      className="p-2 text-rose-500 hover:text-rose-700 hover:bg-rose-50 dark:hover:bg-rose-950/30 rounded-xl border border-rose-200/60 dark:border-rose-900/40 transition-all cursor-pointer"
                    >
                      <FleetIcons.Trash className="w-4 h-4" />
                    </button>
                  </div>
                </div>

                <div className="hidden sm:flex sm:col-span-1 justify-center items-center">
                  <button
                    type="button"
                    onClick={() => onRemoveItem(item.id)}
                    title={t('superadmin.sub_plans.remove_component', 'Remove component')}
                    className="p-2 text-rose-500 hover:text-rose-700 hover:bg-rose-50 dark:hover:bg-rose-950/30 rounded-lg transition-all cursor-pointer"
                  >
                    <FleetIcons.Trash className="w-4 h-4" />
                  </button>
                </div>
              </div>
            );
          })}

          <div className="pt-3 border-t border-slate-100 dark:border-zinc-800 flex flex-col sm:flex-row sm:items-center justify-between gap-3 text-xs">
            <div className="flex items-center gap-3 flex-wrap">
              <div className="flex items-center gap-1.5 bg-slate-100 dark:bg-zinc-800 px-2.5 py-1 rounded-lg">
                <span className="text-[10px] uppercase font-bold text-slate-500 dark:text-zinc-400">{t('superadmin.sub_plans.taxable_base', 'Taxable Base:')}</span>
                <span className="font-mono font-bold text-slate-900 dark:text-white">₹{formatMoney(taxableBase)}</span>
              </div>
              {Number(taxTotal) > 0 && (
                <div className="flex items-center gap-1.5 bg-purple-50 dark:bg-purple-950/40 px-2.5 py-1 rounded-lg border border-purple-200 dark:border-purple-800">
                  <span className="text-[10px] uppercase font-bold text-purple-600 dark:text-purple-300">{t('superadmin.sub_plans.gst_taxes', 'GST Taxes:')}</span>
                  <span className="font-mono font-bold text-purple-700 dark:text-purple-300">₹{formatMoney(taxTotal)}</span>
                </div>
              )}
              <div className="flex items-center gap-1.5">
                <span className="text-slate-500 dark:text-zinc-400 font-medium">{t('superadmin.sub_plans.total_colon', 'Total:')}</span>
                <span className="font-mono font-black text-slate-900 dark:text-white text-sm">₹{formatMoney(total)}</span>
              </div>
            </div>
            <button
              type="button"
              onClick={onAddItem}
              className="text-xs font-bold text-blue-600 dark:text-blue-400 hover:underline flex items-center gap-1 self-start sm:self-auto cursor-pointer"
            >
              <FleetIcons.Plus className="w-3.5 h-3.5" />
              <span>{t('superadmin.sub_plans.add_another_item', 'Add Another Item')}</span>
            </button>
          </div>
        </div>
      )}
    </div>
  );
};

export default CampaignBreakdownEditor;
