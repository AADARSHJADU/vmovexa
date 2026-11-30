import React from 'react';
import { describe, it, expect, vi } from 'vitest';
import { render, screen, within } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { FinanceDashboardPage } from './FinanceDashboardPage';

vi.mock('react-hot-toast', () => ({
  default: { success: vi.fn(), error: vi.fn() },
}));

vi.mock('../../hooks/useTranslation', () => ({
  useTranslation: () => ({ t: (_key, fallback) => fallback || _key }),
}));

vi.mock('../../hooks/useAuth', () => ({
  useAuth: () => ({
    user: { name: 'Finance User' },
    hasPermission: () => true,
  }),
}));

vi.mock('../../hooks/finance/useFinanceRole', () => ({
  useFinanceRole: () => ({
    kpis: {
      totalRevenue: 105000,
      baseRevenue: 100000,
      taxCollected: 5000,
      cgst: 1800,
      sgst: 1800,
      igst: 0,
      cess: 500,
      otherStatutoryTax: 900,
      totalInvoices: 1,
      paidInvoices: 1,
    },
    invoices: [],
    subscriptions: [],
    status: 'succeeded',
    loadKpis: vi.fn().mockResolvedValue({}),
    loadInvoices: vi.fn().mockResolvedValue([]),
    loadSubscriptions: vi.fn().mockResolvedValue([]),
  }),
}));

describe('FinanceDashboardPage tax breakdown', () => {
  it('shows all statutory tax heads and their combined total', async () => {
    render(
      <MemoryRouter initialEntries={['/finance/dashboard']}>
        <FinanceDashboardPage />
      </MemoryRouter>
    );

    const heading = await screen.findByText('Saved tax breakdown');
    const section = heading.closest('section');
    const taxPanel = within(section);

    expect(taxPanel.getByText('CGST')).toBeInTheDocument();
    expect(taxPanel.getByText('SGST')).toBeInTheDocument();
    expect(taxPanel.getByText('IGST')).toBeInTheDocument();
    expect(taxPanel.getByText('GST Compensation Cess')).toBeInTheDocument();
    expect(taxPanel.getByText('Other statutory tax')).toBeInTheDocument();
    expect(taxPanel.getByText('Total tax collected')).toBeInTheDocument();
    expect(taxPanel.getByText('₹5,000')).toBeInTheDocument();
    expect(taxPanel.getByText('₹500')).toBeInTheDocument();
    expect(taxPanel.getByText('₹900')).toBeInTheDocument();
  });
});
