// eslint-disable-next-line no-unused-vars
import React from 'react';
import { describe, expect, it, vi } from 'vitest';
import { fireEvent, render, screen } from '@testing-library/react';

vi.mock('../../hooks/useTranslation', () => ({
  useTranslation: () => ({
    t: (_key, fallback, values = {}) => Object.entries(values).reduce(
      (text, [name, value]) => String(text).replaceAll(`{${name}}`, value),
      fallback,
    ),
  }),
}));

import { CampaignBreakdownEditor } from './CampaignBreakdownEditor';

const baseProps = {
  taxableBase: 1000,
  taxTotal: 180,
  total: 1180,
  onAddItem: vi.fn(),
  onSelectPreset: vi.fn(),
  onUpdateItem: vi.fn(),
  onRemoveItem: vi.fn(),
};

describe('CampaignBreakdownEditor', () => {
  it('uses only the Subscription Plan catalog options for new campaign items', () => {
    render(
      <CampaignBreakdownEditor
        {...baseProps}
        items={[{ id: 'one', key: 'FEE_BASE_PLAN', label: 'Base Subscription / License Fee', amount: 1000, type: 'charge' }]}
      />,
    );

    expect(screen.getAllByRole('option').map((option) => option.value)).toEqual([
      'GST_CGST',
      'GST_SGST',
      'GST_IGST',
      'GST_CESS',
      'FEE_BASE_PLAN',
      'CUSTOM',
    ]);
    expect(screen.getByText('₹1,000')).toBeInTheDocument();
    expect(screen.getByText('₹180')).toBeInTheDocument();
    expect(screen.getByText('₹1,180')).toBeInTheDocument();
  });

  it('forwards add, edit, preset and remove actions to the shared campaign form', () => {
    const handlers = {
      onAddItem: vi.fn(),
      onSelectPreset: vi.fn(),
      onUpdateItem: vi.fn(),
      onRemoveItem: vi.fn(),
    };
    render(
      <CampaignBreakdownEditor
        {...baseProps}
        {...handlers}
        items={[{ id: 'one', key: 'FEE_BASE_PLAN', label: 'Base Subscription / License Fee', amount: '', type: 'charge' }]}
      />,
    );

    fireEvent.click(screen.getByRole('button', { name: 'Add Breakdown Item' }));
    fireEvent.change(screen.getByRole('combobox'), { target: { value: 'GST_CGST' } });
    fireEvent.change(screen.getByPlaceholderText('e.g. Enterprise Base Access'), { target: { value: 'Campaign base fee' } });
    fireEvent.change(screen.getByPlaceholderText('0'), { target: { value: '250.50' } });
    fireEvent.click(screen.getAllByTitle('Remove component')[0]);

    expect(handlers.onAddItem).toHaveBeenCalledOnce();
    expect(handlers.onSelectPreset).toHaveBeenCalledWith('one', 'GST_CGST');
    expect(handlers.onUpdateItem).toHaveBeenCalledWith('one', 'label', 'Campaign base fee');
    expect(handlers.onUpdateItem).toHaveBeenCalledWith('one', 'amount', '250.50');
    expect(handlers.onRemoveItem).toHaveBeenCalledWith('one');
  });

  it('keeps an existing legacy campaign item editable without adding it to the new catalog', () => {
    render(
      <CampaignBreakdownEditor
        {...baseProps}
        items={[{ id: 'legacy', key: 'FEE_HARDWARE_RENTAL', label: 'Hardware Rental', amount: 500, type: 'charge' }]}
      />,
    );

    expect(screen.getByRole('option', { name: 'Hardware Rental (Existing)' })).toHaveValue('FEE_HARDWARE_RENTAL');
  });
});
