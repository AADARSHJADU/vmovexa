import React from 'react';
import { describe, expect, it, vi } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import Breadcrumb, { normalizeGovernmentBreadcrumbs } from './Breadcrumb';

vi.mock('../../hooks/useTranslation', () => ({
  useTranslation: () => ({ t: (_key, fallback) => fallback }),
}));

describe('Government portal breadcrumbs', () => {
  it('matches the compact Government / current page style', () => {
    render(
      <MemoryRouter initialEntries={['/government/campaigns']}>
        <Breadcrumb items={[{ label: 'Government Portal', path: '/government/dashboard' }, { label: 'Government Campaigns' }]} />
      </MemoryRouter>,
    );
    expect(screen.getByRole('link', { name: 'Government' })).toHaveAttribute('href', '/government/dashboard');
    expect(screen.getByText('Public Campaigns')).toBeInTheDocument();
    expect(screen.queryByText('Government Campaigns')).not.toBeInTheDocument();
  });

  it('uses canonical wording across government top-level routes', () => {
    const routes = {
      '/government/analytics': 'Transit Analytics',
      '/government/tracking': 'Live Tracking',
      '/government/reports': 'Compliance Reports',
      '/government/billing': 'Billing & Invoices',
      '/government/notifications': 'Critical Alerts',
      '/government/profile': 'Agency Profile',
      '/government/help': 'Help & Documentation',
    };
    for (const [path, expected] of Object.entries(routes)) {
      const result = normalizeGovernmentBreadcrumbs([{ label: 'Old root' }, { label: 'Old page' }], path);
      expect(result.map((item) => item.label)).toEqual(['Government', expected]);
    }
  });

  it('keeps useful hierarchy for campaign, emergency, account and support child pages', () => {
    expect(normalizeGovernmentBreadcrumbs([
      { label: 'Government' },
      { label: 'Campaigns', path: '/government/campaigns' },
      { label: 'CMP-GOV-42', path: '/government/campaigns/CMP-GOV-42' },
      { label: 'Old analytics' },
    ], '/government/campaigns/CMP-GOV-42/analytics').map((item) => item.label))
      .toEqual(['Government', 'Public Campaigns', 'CMP-GOV-42', 'Campaign Analytics']);

    expect(normalizeGovernmentBreadcrumbs([{ label: 'Government' }], '/government/emergency/ALERT-7/edit').map((item) => item.label))
      .toEqual(['Government', 'Emergency Broadcasts', 'ALERT-7', 'Edit Broadcast']);

    expect(normalizeGovernmentBreadcrumbs([{ label: 'Government' }], '/government/settings/security').map((item) => item.label))
      .toEqual(['Government', 'Account Settings', 'Change Password']);

    expect(normalizeGovernmentBreadcrumbs([{ label: 'Government' }], '/government/help/new').map((item) => item.label))
      .toEqual(['Government', 'Help & Documentation', 'Raise Support Ticket']);

    expect(normalizeGovernmentBreadcrumbs([{ label: 'Government' }, { label: 'Edit Broadcast' }], '/government/campaigns/create').map((item) => item.label))
      .toEqual(['Government', 'Public Campaigns', 'Edit Broadcast']);
  });

  it('does not change breadcrumbs outside the Government portal', () => {
    const items = [{ label: 'Super Admin' }, { label: 'Public Campaigns' }];
    expect(normalizeGovernmentBreadcrumbs(items, '/superadmin/government/campaigns')).toBe(items);
  });
});
