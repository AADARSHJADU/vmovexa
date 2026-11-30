// eslint-disable-next-line no-unused-vars
import React from 'react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen, waitFor } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';

// Mock leaflet (jsdom has no real map).
const { mockMap, mockTileLayer, mockMarker, leafletMocks } = vi.hoisted(() => {
  const map = { remove: vi.fn(), fitBounds: vi.fn(), invalidateSize: vi.fn() };
  const tileLayer = { addTo: vi.fn(), on: vi.fn(), setUrl: vi.fn() };
  const marker = { addTo: vi.fn(), remove: vi.fn(), on: vi.fn() };
  marker.addTo.mockReturnValue(marker);
  tileLayer.addTo.mockReturnValue(tileLayer);

  return {
    mockMap: map,
    mockTileLayer: tileLayer,
    mockMarker: marker,
    leafletMocks: {
      map: vi.fn(() => map),
      tileLayer: vi.fn(() => tileLayer),
      marker: vi.fn(() => marker),
      divIcon: vi.fn(() => ({})),
      latLngBounds: vi.fn(() => ({})),
      polyline: vi.fn(() => ({ addTo: () => ({}) })),
    },
  };
});

vi.mock('leaflet', () => ({
  default: leafletMocks,
}));
vi.mock('leaflet/dist/leaflet.css', () => ({}));

import { LOCAL_TRANSLATIONS } from '../../constants/translations';

vi.mock('../../hooks/useTranslation', () => ({
  useTranslation: () => ({
    t: (k, d) => LOCAL_TRANSLATIONS?.en?.[k] || d || k,
  }),
}));

vi.mock('../../hooks/useAuth', () => ({
  useAuth: () => ({ user: { name: 'State Transit Dept' }, hasPermission: () => true }),
}));

const loadBroadcasts = vi.fn().mockResolvedValue([]);
const loadCampaigns = vi.fn().mockResolvedValue([]);
const loadAgencyAnalytics = vi.fn().mockResolvedValue({});

let hookState = {};
vi.mock('../../hooks/government/useGovernmentRole', () => ({
  useGovernmentRole: () => ({
    broadcasts: hookState.broadcasts,
    campaigns: hookState.campaigns,
    analytics: hookState.analytics,
    loadBroadcasts, loadCampaigns, loadAgencyAnalytics,
  }),
}));

const getLiveTracking = vi.fn();
vi.mock('../../api/services/government/government.service', () => ({
  governmentService: { getLiveTracking: (...a) => getLiveTracking(...a) },
}));

import { GovernmentDashboardPage } from './GovernmentDashboardPage';

function renderPage() {
  return render(<MemoryRouter><GovernmentDashboardPage /></MemoryRouter>);
}

describe('GovernmentDashboardPage', () => {
  beforeEach(() => {
    loadBroadcasts.mockClear(); loadCampaigns.mockClear(); loadAgencyAnalytics.mockClear();
    leafletMocks.map.mockClear();
    leafletMocks.tileLayer.mockClear();
    leafletMocks.marker.mockClear();
    mockMap.remove.mockClear();
    mockMap.fitBounds.mockClear();
    mockMap.invalidateSize.mockClear();
    mockTileLayer.on.mockClear();
    mockTileLayer.addTo.mockClear();
    mockMarker.addTo.mockClear();
    getLiveTracking.mockReset().mockResolvedValue({ vehicles: [], stats: { total: 12, broadcasting: 7, withGps: 9 } });
    hookState = {
      broadcasts: [{ id: 1, status: 'approved', active: true }],
      campaigns: [
        { id: 1, code: 'CMP-G1', title: 'Road Safety PSA', status: 'live', category: 'Road Safety', impressions_delivered: 5000 },
        { id: 2, code: 'CMP-G2', title: 'Draft PSA', status: 'draft' },
      ],
      analytics: { kpis: { activeCampaigns: 3, pendingApprovals: 2, emergencyBroadcasts: 1, totalImpressions: 5000 } },
    };
  });

  it('loads campaigns, broadcasts, analytics, and live tracking on mount', async () => {
    renderPage();
    expect(loadCampaigns).toHaveBeenCalled();
    expect(loadBroadcasts).toHaveBeenCalled();
    expect(loadAgencyAnalytics).toHaveBeenCalled();
    await waitFor(() => expect(getLiveTracking).toHaveBeenCalledWith({ routeId: 'all' }));
  });

  it('renders real KPI labels and the analytics active count', async () => {
    renderPage();
    expect(screen.getByText('Active Campaigns')).toBeInTheDocument();
    expect(screen.getAllByText('Vehicles On GPS').length).toBeGreaterThan(0);
    expect(screen.getAllByText('Active Alerts').length).toBeGreaterThan(0);
    expect(screen.getByText('3')).toBeInTheDocument(); // activeCampaigns from analytics
  });

  it('lists recent non-draft campaigns only', async () => {
    renderPage();
    expect(await screen.findByText('Road Safety PSA')).toBeInTheDocument();
    expect(screen.queryByText('Draft PSA')).not.toBeInTheDocument();
  });

  it('shows no-GPS overlay when no vehicles report positions', async () => {
    getLiveTracking.mockResolvedValue({ vehicles: [], stats: { total: 0, broadcasting: 0, withGps: 0 } });
    renderPage();
    expect(await screen.findByText(/No live GPS positions yet/i)).toBeInTheDocument();
  });

  it('initializes Leaflet map and plots markers after initial loading finishes when analytics starts null', async () => {
    hookState.analytics = null;
    getLiveTracking.mockResolvedValue({
      vehicles: [
        { id: 'MP09SC11231', lat: 22.7196, lng: 75.8577, screenStatus: 'Broadcasting' },
      ],
      stats: { total: 1, broadcasting: 1, withGps: 1 },
    });

    renderPage();
    expect(screen.getByLabelText('Loading government dashboard')).toBeInTheDocument();
    expect(leafletMocks.map).not.toHaveBeenCalled();

    await waitFor(() => expect(leafletMocks.map).toHaveBeenCalledTimes(1));
    expect(leafletMocks.tileLayer).toHaveBeenCalledWith(
      'https://{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
      expect.objectContaining({ maxZoom: 20, subdomains: ['mt0', 'mt1', 'mt2', 'mt3'] })
    );
    expect(leafletMocks.marker).toHaveBeenCalledWith([22.7196, 75.8577], expect.any(Object));
    expect(mockMap.fitBounds).toHaveBeenCalled();
  });

  it('shows up to 5 recent non-draft campaigns with 12-hour AM/PM broadcast time', async () => {
    hookState.campaigns = [
      { id: 1, code: 'CMP-1', title: 'Gov Campaign 1', status: 'live', broadcast_start_time: '18:13:00', broadcast_end_time: '18:15:00' },
      { id: 2, code: 'CMP-2', title: 'Gov Campaign 2', status: 'completed', broadcast_start_time: '09:05:00', broadcast_end_time: '17:40:00' },
      { id: 3, code: 'CMP-3', title: 'Gov Campaign 3', status: 'approved' },
      { id: 4, code: 'CMP-4', title: 'Gov Campaign 4', status: 'live' },
      { id: 5, code: 'CMP-5', title: 'Gov Campaign 5', status: 'scheduled' },
      { id: 6, code: 'CMP-6', title: 'Gov Campaign 6', status: 'live' },
      { id: 7, code: 'CMP-7', title: 'Draft Campaign', status: 'draft' },
    ];

    renderPage();

    expect(await screen.findByText('Gov Campaign 1')).toBeInTheDocument();
    expect(screen.getByText('Gov Campaign 5')).toBeInTheDocument();
    expect(screen.queryByText('Gov Campaign 6')).not.toBeInTheDocument();
    expect(screen.queryByText('Draft Campaign')).not.toBeInTheDocument();
    expect(screen.getByText('6:13 PM – 6:15 PM IST')).toBeInTheDocument();
    expect(screen.getByText('9:05 AM – 5:40 PM IST')).toBeInTheDocument();
  });
});
