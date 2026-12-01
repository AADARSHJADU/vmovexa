import React from 'react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { MemoryRouter } from 'react-router-dom';

vi.mock('react-hot-toast', () => ({ default: { success: vi.fn(), error: vi.fn() } }));
vi.mock('../../hooks/useTranslation', () => ({ useTranslation: () => ({ t: (_k, d) => d }) }));
vi.mock('../../hooks/useAuth', () => ({ useAuth: () => ({ user: { name: 'Adv User' } }) }));
vi.mock('../../utils/storage', () => ({ storage: { getAccessToken: () => 'tok' } }));

// Capture PaymentProcessingModal props to assert it opens on Pay Bill.
let modalProps = null;
vi.mock('../../components/PaymentProcessingModal', () => ({
  PaymentProcessingModal: (props) => { modalProps = props; return props.isOpen ? <div data-testid="pay-modal" /> : null; },
}));

const loadCampaigns = vi.fn().mockResolvedValue([]);
const loadWallet = vi.fn().mockResolvedValue({});
const loadInvoices = vi.fn().mockResolvedValue([]);
const loadTransactions = vi.fn().mockResolvedValue([]);
const confirmPayment = vi.fn().mockResolvedValue({});
const payInvoice = vi.fn().mockResolvedValue({});

let campaignsData = [];
let invoicesData = [];
let transactionsData = [];
vi.mock('../../hooks/advertiser/useAdvertiserRole', () => ({
  useAdvertiserRole: () => ({
    campaigns: campaignsData,
    loadCampaigns,
    invoices: invoicesData,
    transactions: transactionsData,
    loadWallet,
    loadInvoices,
    loadTransactions,
    confirmPayment,
    payInvoice,
  }),
}));

const loadGovCampaigns = vi.fn().mockResolvedValue([]);
vi.mock('../../hooks/government/useGovernmentRole', () => ({
  useGovernmentRole: () => ({
    campaigns: [],
    loadCampaigns: loadGovCampaigns,
  }),
}));

import { BillingPaymentsPage } from './BillingPaymentsPage';

function renderPage() {
  return render(<MemoryRouter initialEntries={['/advertiser/billing']}><BillingPaymentsPage /></MemoryRouter>);
}

describe('BillingPaymentsPage (cleaned)', () => {
  beforeEach(() => {
    modalProps = null;
    campaignsData = [
      { id: 10, code: 'CMP-10', title: 'Approved Pending', status: 'approved', payment_status: 'unpaid', budget: 10000, targets: [] },
    ];
    invoicesData = [];
    transactionsData = [];
  });

  it('does NOT show any Add Payment Method button or Saved Payment Methods section', async () => {
    renderPage();
    await screen.findByText('Approved Pending');
    expect(screen.queryByText(/Add Payment Method/i)).not.toBeInTheDocument();
    expect(screen.queryByText(/Saved Payment Methods/i)).not.toBeInTheDocument();
    expect(screen.queryByText(/Set Primary/i)).not.toBeInTheDocument();
  });

  it('shows no dummy data — empty invoices and transactions render honest empty states', async () => {
    campaignsData = [];
    renderPage();
    expect(await screen.findByText(/No Matching Invoices Found/i)).toBeInTheDocument();
    expect(screen.getByText(/No Transaction Records/i)).toBeInTheDocument();
  });

  it('renders View Details link for pending campaigns pointing to the campaign details page', async () => {
    renderPage();
    await screen.findByText('Approved Pending');
    const detailsLink = screen.getByRole('link', { name: /View Details/i });
    expect(detailsLink).toBeInTheDocument();
    expect(detailsLink).toHaveAttribute('href', '/advertiser/campaigns/CMP-10');
  });

  it('renders View Details link for invoice items matching campaign', async () => {
    invoicesData = [{ id: 5, code: 'INV-5', total: 5900, status: 'issued', issued_at: new Date().toISOString(), po_reference: 'CMP-10' }];
    renderPage();
    await screen.findByText('Approved Pending');
    const detailsLinks = await screen.findAllByRole('link', { name: /View Details/i });
    expect(detailsLinks.length).toBeGreaterThan(0);
    expect(detailsLinks[0]).toHaveAttribute('href', '/advertiser/campaigns/CMP-10');
  });

  it('renders formatted transaction dates in table view from paid_at, createdAt, and created_at', async () => {
    const paidAtIso = '2026-11-30T07:41:00.000Z';
    const createdAtCamelIso = '2026-11-29T10:00:00.000Z';
    const createdAtSnakeIso = '2026-11-28T10:00:00.000Z';

    transactionsData = [
      {
        id: 101,
        code: 'PAY-1796021012146',
        method: 'razorpay',
        status: 'success',
        amount: 3000,
        paid_at: paidAtIso,
        created_at: null,
        invoice: { code: 'INV-CMP-MX2WH1Y0' },
      },
      {
        id: 102,
        code: 'PAY-CAMEL-102',
        method: 'upi',
        status: 'pending',
        amount: 1500,
        paid_at: null,
        createdAt: createdAtCamelIso,
        invoice: { code: 'INV-CMP-102' },
      },
      {
        id: 103,
        code: 'PAY-SNAKE-103',
        method: 'wire',
        status: 'success',
        amount: 2200,
        created_at: createdAtSnakeIso,
        invoice: { code: 'INV-CMP-103' },
      },
    ];

    renderPage();
    const row1 = (await screen.findByText('PAY-1796021012146')).closest('tr');
    const row2 = screen.getByText('PAY-CAMEL-102').closest('tr');
    const row3 = screen.getByText('PAY-SNAKE-103').closest('tr');

    expect(row1).toHaveTextContent(new Date(paidAtIso).toLocaleDateString());
    expect(row2).toHaveTextContent(new Date(createdAtCamelIso).toLocaleDateString());
    expect(row3).toHaveTextContent(new Date(createdAtSnakeIso).toLocaleDateString());
    expect(screen.queryByText('Invalid Date')).not.toBeInTheDocument();
  });

  it('renders formatted transaction dates in card view and guards invalid dates', async () => {
    const user = userEvent.setup();
    const paidAtIso = '2026-11-30T07:41:00.000Z';

    transactionsData = [
      {
        id: 201,
        code: 'PAY-CARD-201',
        method: 'razorpay',
        status: 'success',
        amount: 4200,
        paid_at: paidAtIso,
        created_at: null,
        campaign: { code: 'CMP-CARD-201' },
      },
      {
        id: 202,
        code: 'PAY-CARD-INVALID',
        method: 'wire',
        status: 'pending',
        amount: 500,
        created_at: 'not-a-valid-date',
        invoice: { code: 'INV-INVALID-1' },
      },
    ];

    renderPage();
    await screen.findByText('PAY-CARD-201');
    await user.click(screen.getByRole('button', { name: /Grid View/i }));

    expect(await screen.findByText(new RegExp(`${new Date(paidAtIso).toLocaleDateString().replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}.*CMP-CARD-201`))).toBeInTheDocument();
    expect(screen.getByText(/— · INV-INVALID-1/)).toBeInTheDocument();
    expect(screen.queryByText('Invalid Date')).not.toBeInTheDocument();
  });

  it('does NOT render the Transaction History section and Sanction Pending card in government mode', async () => {
    render(
      <MemoryRouter initialEntries={['/government/billing']}>
        <BillingPaymentsPage ownerType="government" showTransactions={false} showPendingCard={false} />
      </MemoryRouter>
    );
    expect(screen.queryByText(/Transaction History/i)).not.toBeInTheDocument();
    expect(screen.queryByText(/No Transaction Records/i)).not.toBeInTheDocument();
    expect(screen.queryByText(/Sanction Pending/i)).not.toBeInTheDocument();
    expect(screen.queryByText(/Payment Pending/i)).not.toBeInTheDocument();
  });
});
