import React from 'react';
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { I18nProvider } from '../../contexts/I18nContext';
import { i18nService } from '../../api/services/i18n.service';
import { LOCAL_TRANSLATIONS } from '../../constants/translations';

vi.mock('../../hooks/useAuth', () => ({
  useAuth: () => ({ user: { name: 'Brand Co' }, hasPermission: () => true }),
}));

const loadCampaigns = vi.fn().mockResolvedValue([]);
const loadCampaignAnalytics = vi.fn().mockResolvedValue({});

let hookState = {};
vi.mock('../../hooks/advertiser/useAdvertiserRole', () => ({
  useAdvertiserRole: () => ({
    campaigns: hookState.campaigns,
    campaignAnalytics: hookState.campaignAnalytics,
    loadCampaigns,
    loadCampaignAnalytics,
  }),
}));

import { AdvertiserDashboardPage } from './AdvertiserDashboardPage';

function renderPage() {
  return render(<MemoryRouter><AdvertiserDashboardPage /></MemoryRouter>);
}

beforeEach(() => {
  const storage = new Map();
  vi.stubGlobal('localStorage', {
    getItem: (k) => storage.get(k) ?? null,
    setItem: (k, v) => storage.set(k, String(v)),
    removeItem: (k) => storage.delete(k),
    clear: () => storage.clear(),
  });
  vi.stubGlobal('React', React);
  loadCampaigns.mockReset().mockResolvedValue([]);
  loadCampaignAnalytics.mockReset().mockResolvedValue({});
  vi.spyOn(i18nService, 'getLanguages').mockResolvedValue([]);
  vi.spyOn(i18nService, 'getBundle').mockResolvedValue({
    keys: { 'common.view_all': 'View Full Fleet Registry' },
  });
  hookState = {
    campaigns: [
      { id: 1, code: 'CMP-1', title: 'Metro Ad', status: 'live', budget: 100000, start_date: '2026-03-01', end_date: '2026-03-10' },
    ],
    campaignAnalytics: {
      isOverview: true,
      totalCampaigns: 5,
      activeCampaigns: 2,
      budget: 500000,
      spent: 125000,
      impressionsDelivered: 8400,
      totalPlaybacks: 320,
      totalScans: 180,
      daily: [
        { date: '2026-03-01', impressions: 1000, screens_played: 40 },
        { date: '2026-03-02', impressions: 1400, screens_played: 55 },
      ],
    },
  };
});

afterEach(() => {
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

describe('AdvertiserDashboardPage', () => {

  it('loads campaigns and aggregate analytics on mount', () => {
    renderPage();
    expect(loadCampaigns).toHaveBeenCalled();
    expect(loadCampaignAnalytics).toHaveBeenCalledWith('all');
  });

  it('renders real KPI values from analytics overview', () => {
    renderPage();
    expect(screen.getByText('Active Campaigns')).toBeInTheDocument();
    expect(screen.getByText('8,400')).toBeInTheDocument();      // impressions
    expect(screen.getByText('180')).toBeInTheDocument();         // QR scan leads
    expect(screen.getByText('Impressions Delivered')).toBeInTheDocument();
    expect(screen.getByText('QR Scan Leads')).toBeInTheDocument();
    expect(screen.queryByText('Budget Spent')).not.toBeInTheDocument();
    expect(screen.queryByText('Actual spend across all campaigns')).not.toBeInTheDocument();
  });

  it('renders a real performance chart from daily telemetry (no permanent empty placeholder)', () => {
    renderPage();
    const bar = screen.getByTitle(/Mar 1: 1000 impressions, 40 playbacks/i);
    expect(bar).toBeInTheDocument();
    expect(bar.parentElement.className).toContain('max-w-[30px]');
    expect(bar.parentElement.className).toContain('h-52');
    expect(screen.queryByText('advertiser.dashboard.no_performance')).not.toBeInTheDocument();
  });

  it('keeps single-day telemetry bar slim and tall instead of stretching full width', () => {
    hookState.campaignAnalytics = {
      isOverview: true,
      totalCampaigns: 1,
      activeCampaigns: 1,
      impressionsDelivered: 119,
      totalPlaybacks: 10,
      totalScans: 0,
      daily: [{ date: '2026-11-30', impressions: 119, screens_played: 10 }],
    };
    renderPage();
    const singleBar = screen.getByTitle(/Nov 30: 119 impressions, 10 playbacks/i);
    expect(singleBar).toHaveStyle({ height: '100%' });
    expect(singleBar.parentElement.className).toContain('max-w-[30px]');
    expect(singleBar.parentElement.className).toContain('h-52');
  });

  it('shows empty performance state when no daily data', () => {
    hookState.campaignAnalytics = { isOverview: true, totalCampaigns: 0, activeCampaigns: 0, daily: [] };
    hookState.campaigns = [];
    renderPage();
    expect(screen.getByText('No performance data yet')).toBeInTheDocument();
    expect(screen.getByText('No campaigns yet')).toBeInTheDocument();
  });

  it('lists recent campaigns from real data', () => {
    renderPage();
    expect(screen.getByText('Metro Ad')).toBeInTheDocument();
  });

  it('does not show unrelated fleet telemetry', () => {
    renderPage();
    expect(screen.queryByText(/Fleet Telemetry/i)).not.toBeInTheDocument();
  });
});

describe('AdvertiserDashboardPage i18n coverage (en & hi)', () => {
  it('renders clean English UI without View Full Fleet Registry or raw keys', async () => {
    localStorage.setItem('vmovexa_lang', 'en');
    localStorage.setItem('vmovexa_lang_user_selected', 'true');

    const { container } = render(
      <MemoryRouter>
        <I18nProvider>
          <AdvertiserDashboardPage />
        </I18nProvider>
      </MemoryRouter>
    );

    expect(await screen.findByText('Active Campaigns')).toBeInTheDocument();
    expect(screen.queryByText(/View Full Fleet Registry/i)).not.toBeInTheDocument();
    expect(screen.getAllByText('View All').length).toBe(2);
    expect(screen.getByText('Create New Campaign')).toBeInTheDocument();
    expect(screen.getByText('Running')).toBeInTheDocument();
    expect(container.textContent).not.toMatch(/\b(advertiser|ag\.advertiser|common)\.[a-z0-9_.]+\b/i);
  });

  it('translates every section, KPI, quick action, chart tooltip, and status badge in Hindi', async () => {
    localStorage.setItem('vmovexa_lang', 'hi');
    localStorage.setItem('vmovexa_lang_user_selected', 'true');
    hookState.campaigns = [
      { id: 1, code: 'CMP-1', title: 'Metro Ad', status: 'live', budget: 100000, start_date: '2026-03-01', end_date: '2026-03-10' },
      { id: 2, code: 'CMP-2', title: 'Bus Shelter Ad', status: 'pending_approval', budget: 50000, start_date: '2026-03-02', end_date: '2026-03-12' },
    ];

    const { container } = render(
      <MemoryRouter>
        <I18nProvider>
          <AdvertiserDashboardPage />
        </I18nProvider>
      </MemoryRouter>
    );

    expect(await screen.findByText(LOCAL_TRANSLATIONS.hi['advertiser.dashboard.kpi_active'])).toBeInTheDocument();

    const expectedHiTexts = [
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.overview_sub'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.kpi_active'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.kpi_impressions'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.kpi_scans'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.recorded_scans'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.performance'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.last_7_days'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.daily_impressions'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.quick_actions'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.qa_create'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.qa_campaigns'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.qa_reports'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.qa_billing'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.qa_help'],
      LOCAL_TRANSLATIONS.hi['advertiser.dashboard.recent_campaigns'],
      LOCAL_TRANSLATIONS.hi['common.refresh'],
      LOCAL_TRANSLATIONS.hi['campaigns.status.running'],
      LOCAL_TRANSLATIONS.hi['ag.driver.driverdocumentsubmittedpage.under_review'],
    ];

    for (const label of expectedHiTexts) {
      expect(screen.getAllByText(label).length).toBeGreaterThan(0);
    }

    expect(screen.getAllByText(LOCAL_TRANSLATIONS.hi['advertiser.dashboard.view_all']).length).toBe(2);
    expect(screen.getByText(/5 कुल अभियान/)).toBeInTheDocument();
    expect(screen.getByText(/320 रिपोर्ट किए गए प्लेबैक/)).toBeInTheDocument();
    expect(screen.getByTitle(/1000 इंप्रेशन, 40 प्लेबैक/)).toBeInTheDocument();

    // Ensure no untranslated English leaks or raw dotted keys
    for (const leaked of [
      'Active Campaigns',
      'Impressions Delivered',
      'QR Scan Leads',
      'Smart QR Leads',
      'View All',
      'View Full Fleet Registry',
      'Quick Actions',
      'Create New Campaign',
      'Recent Campaigns',
      'Under समीक्षा करें',
    ]) {
      expect(screen.queryByText(leaked)).not.toBeInTheDocument();
    }
    expect(container.textContent).not.toMatch(/\b(advertiser|ag\.advertiser|common)\.[a-z0-9_.]+\b/i);
  });
});
