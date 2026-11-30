// eslint-disable-next-line no-unused-vars
import React from 'react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen, fireEvent } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router-dom';

vi.mock('../../../hooks/useTranslation', () => ({
  useTranslation: () => ({ t: (_k, d) => d || _k }),
}));

const loadCampaigns = vi.fn().mockResolvedValue({});
const loadCampaign = vi.fn().mockResolvedValue({});

const sampleCampaign = {
  id: 13,
  code: 'CMP-13',
  title: 'Summer Transit Promo',
  status: 'live',
  owner_type: 'advertiser',
  payment_status: 'paid',
  broadcast_start_time: '08:00:00',
  broadcast_end_time: '20:00:00',
  schedule_status: 'running',
  targets: [{ id: 1, route_id: 2, vehicles_count: 3, screens_count: 6, vehicles: [], screens: [] }],
  slots: [
    {
      id: 1,
      route_id: 2,
      start_date: '2026-11-01',
      end_date: '2026-11-30',
      start_time: '08:00',
      end_time: '20:00',
      status: 'active',
    },
  ],
  media: [],
};

vi.mock('../../../hooks/superadmin/useSuperCampaign', () => ({
  useSuperCampaign: () => ({
    campaigns: [sampleCampaign],
    campaignsPagination: { total: 1, totalPages: 1 },
    selectedCampaign: sampleCampaign,
    loadCampaigns,
    loadCampaign,
  }),
}));

import { SuperCampaignsPage } from './SuperCampaignsPage';
import { SuperCampaignDetailsPage } from './SuperCampaignDetailsPage';

describe('SuperAdmin Campaign UI & removals', () => {
  beforeEach(() => {
    loadCampaigns.mockClear();
    loadCampaign.mockClear();
  });

  it('renders modernized UI without the Inventory column and supports card/table view on /superadmin/campaigns', () => {
    render(
      <MemoryRouter initialEntries={['/superadmin/campaigns']}>
        <SuperCampaignsPage />
      </MemoryRouter>
    );

    expect(screen.getByRole('navigation', { name: 'Breadcrumb' })).toBeInTheDocument();
    expect(screen.getByRole('heading', { name: 'Global Campaign Control' })).toBeInTheDocument();
    expect(screen.getByText('Summer Transit Promo')).toBeInTheDocument();
    expect(screen.queryByText('Inventory')).not.toBeInTheDocument();
    expect(screen.getByRole('table')).toBeInTheDocument();

    const cardBtn = screen.getByRole('button', { name: /Grid View/i });
    fireEvent.click(cardBtn);
    expect(screen.queryByRole('table')).not.toBeInTheDocument();
    expect(screen.getByText('Summer Transit Promo')).toBeInTheDocument();
  });

  it('omits Routes, buses, screens & edge devices and Booked slots sections on /superadmin/campaigns/:id', () => {
    render(
      <MemoryRouter initialEntries={['/superadmin/campaigns/13']}>
        <Routes>
          <Route path="/superadmin/campaigns/:id" element={<SuperCampaignDetailsPage />} />
        </Routes>
      </MemoryRouter>
    );

    expect(screen.getByRole('navigation', { name: 'Breadcrumb' })).toBeInTheDocument();
    expect(screen.getByText('Summer Transit Promo')).toBeInTheDocument();
    expect(screen.getByRole('link', { name: /View customer ratings/i })).toHaveAttribute(
      'href',
      '/superadmin/ratings?campaignId=13'
    );
    expect(screen.getByText('Campaign Flight Schedule & Broadcast Window')).toBeInTheDocument();
    expect(screen.getByText('Campaign Media Creatives')).toBeInTheDocument();
    expect(screen.queryByText('Routes, buses, screens & edge devices')).not.toBeInTheDocument();
    expect(screen.queryByText('Booked slots')).not.toBeInTheDocument();
  });
});
