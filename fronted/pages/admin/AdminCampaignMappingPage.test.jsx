// eslint-disable-next-line no-unused-vars
import React from 'react';
import { describe, expect, it, vi, beforeEach } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';

const getMock = vi.fn();

vi.mock('../../api/client.js', () => ({
  apiClient: {
    get: (...args) => getMock(...args),
    post: vi.fn(),
  },
}));

vi.mock('../../hooks/useTranslation', () => ({
  useTranslation: () => ({ t: (_key, fallback) => fallback || _key }),
}));

import { AdminCampaignMappingPage } from './AdminCampaignMappingPage';

const campaignResponse = {
  data: {
    data: [{
      id: 42,
      code: 'CMP-42',
      title: 'Road Safety Campaign',
      status: 'live',
      client_name: 'Transport Department',
      targets: [{
        fleet_name: 'City Fleet',
        route_id: 7,
        vehicle_ids: [11],
        vehicles_count: 1,
        screens_count: 2,
      }],
    }],
  },
};

const renderAt = (path) => render(
  <MemoryRouter initialEntries={[path]}>
    <AdminCampaignMappingPage />
  </MemoryRouter>,
);

describe('AdminCampaignMappingPage details navigation', () => {
  beforeEach(() => {
    getMock.mockReset();
    getMock.mockResolvedValue(campaignResponse);
  });

  it('keeps Tenant Admin users inside the Admin portal', async () => {
    renderAt('/admin/campaigns/mapping');

    expect(await screen.findByRole('link', { name: 'Details' })).toHaveAttribute('href', '/admin/campaigns/42');
  });

  it('keeps the SuperAdmin embedded mapping page inside the SuperAdmin portal', async () => {
    renderAt('/superadmin/campaigns/mapping');

    expect(await screen.findByRole('link', { name: 'Details' })).toHaveAttribute('href', '/superadmin/campaigns/42');
  });
});
