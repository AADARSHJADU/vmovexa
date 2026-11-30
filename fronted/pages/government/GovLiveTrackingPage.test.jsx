import React from 'react';
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { LOCAL_TRANSLATIONS } from '../../constants/translations';

const leafletSpies = vi.hoisted(() => ({
  mapInstance: {
    remove: vi.fn(),
    fitBounds: vi.fn(),
    flyTo: vi.fn(),
    setView: vi.fn(),
    invalidateSize: vi.fn(),
    on: vi.fn(),
    off: vi.fn(),
  },
  markerCalls: [],
  activeMarkers: new Set(),
  polylineCalls: [],
}));

vi.mock('leaflet', () => {
  const polyline = { addTo: () => polyline, remove: vi.fn() };
  return {
    default: {
      map: () => leafletSpies.mapInstance,
      tileLayer: () => ({ addTo: () => ({ setUrl: vi.fn() }) }),
      marker: (...args) => {
        leafletSpies.markerCalls.push(args);
        const instance = {
          latlng: args[0],
          addTo: () => {
            leafletSpies.activeMarkers.add(instance);
            return instance;
          },
          remove: () => {
            leafletSpies.activeMarkers.delete(instance);
          },
          on: vi.fn(),
        };
        return instance;
      },
      polyline: (...args) => {
        leafletSpies.polylineCalls.push(args);
        return polyline;
      },
      divIcon: (cfg) => cfg,
      latLngBounds: (pts) => ({ pts }),
    },
  };
});
vi.mock('leaflet/dist/leaflet.css', () => ({}));

vi.mock('react-hot-toast', () => ({
  default: {
    success: vi.fn(),
    error: vi.fn(),
  },
}));

vi.mock('../../hooks/useTranslation', () => ({
  useTranslation: () => ({
    t: (k, d) => LOCAL_TRANSLATIONS?.en?.[k] || d || k,
  }),
}));

const loadLiveTracking = vi.fn();
const loadTrackingRoutes = vi.fn();
let mockLiveTrackingData = null;
let mockTrackingRoutes = [];

vi.mock('../../hooks/government/useGovernmentRole', () => ({
  useGovernmentRole: () => ({
    liveTracking: mockLiveTrackingData,
    trackingRoutes: mockTrackingRoutes,
    trackingLoading: false,
    loadLiveTracking,
    loadTrackingRoutes,
  }),
}));

const searchPlaces = vi.fn();
const geocodeLocation = vi.fn();
const computeRoute = vi.fn();

vi.mock('../../hooks/useGoogleApis', () => ({
  useGoogleApis: () => ({
    searchPlaces,
    geocodeLocation,
    computeRoute,
  }),
}));

vi.mock('../../hooks/fleet/useVehicleTracking', () => ({
  useVehicleTracking: () => ({
    positions: {},
    connected: true,
    getPosition: () => null,
  }),
}));

import { GovLiveTrackingPage } from './GovLiveTrackingPage';

function renderPage() {
  return render(
    <MemoryRouter initialEntries={['/government/tracking']}>
      <GovLiveTrackingPage />
    </MemoryRouter>
  );
}

describe('GovLiveTrackingPage', () => {
  const sampleVehicles = [
    {
      id: 'BUS-01',
      vehicleId: 1,
      route: 'Indore - Ujjain Highway',
      routeId: 1,
      driver: 'Ramesh Kumar',
      screenStatus: 'Broadcasting',
      campaign: 'Swachh Bharat PSA',
      speed: '45 km/h',
      speedKmh: 45,
      signal: 'good',
      battery: '88%',
      hub: 'Depot #1',
      lat: 23.01,
      lng: 75.83,
      hasGps: true,
    },
    {
      id: 'BUS-02',
      vehicleId: 2,
      route: 'Bhopal City Loop',
      routeId: 2,
      driver: 'Suresh Singh',
      screenStatus: 'Standby',
      campaign: '—',
      speed: '0 km/h',
      speedKmh: 0,
      signal: 'no_fix',
      battery: '95%',
      hub: 'Depot #2',
      lat: 23.25,
      lng: 77.41,
      hasGps: true,
    },
    {
      id: 'BUS-03',
      vehicleId: 3,
      route: 'Vijay Nagar Loop',
      routeId: 1,
      driver: 'Mohan Patel',
      screenStatus: 'Offline',
      campaign: '—',
      speed: '0 km/h',
      speedKmh: 0,
      signal: 'no_fix',
      battery: '—',
      hub: 'Depot #3',
      lat: null,
      lng: null,
      hasGps: false,
    },
  ];

  const originalGeolocation = navigator.geolocation;

  beforeEach(() => {
    leafletSpies.markerCalls.length = 0;
    leafletSpies.activeMarkers.clear();
    leafletSpies.polylineCalls.length = 0;
    Object.values(leafletSpies.mapInstance).forEach((fn) => fn.mockClear?.());

    mockTrackingRoutes = [
      { id: 1, name: 'Indore - Ujjain Highway', code: 'RTE-101' },
      { id: 2, name: 'Bhopal City Loop', code: 'RTE-102' },
    ];

    const defaultPayload = {
      vehicles: sampleVehicles,
      vehicleOptions: sampleVehicles,
      mapPins: sampleVehicles.filter((v) => v.lat != null),
      pagination: { currentPage: 1, totalPages: 1, totalItems: sampleVehicles.length, pageSize: 6 },
      stats: { total: 3, broadcasting: 1, standby: 1, offline: 1, withGps: 2 },
    };
    mockLiveTrackingData = defaultPayload;

    loadLiveTracking.mockReset().mockImplementation((params = {}) => {
      let list = [...sampleVehicles];
      if (params.status && params.status !== 'All') {
        list = list.filter((v) => v.screenStatus.toLowerCase() === String(params.status).toLowerCase());
      }
      if (params.search) {
        const q = String(params.search).toLowerCase();
        list = list.filter((v) => v.id.toLowerCase().includes(q) || v.driver.toLowerCase().includes(q));
      }
      mockLiveTrackingData = {
        ...defaultPayload,
        vehicles: list,
        pagination: {
          currentPage: params.page || 1,
          totalPages: 1,
          totalItems: list.length,
          pageSize: params.limit || 6,
        },
      };
      return Promise.resolve(mockLiveTrackingData);
    });

    loadTrackingRoutes.mockReset().mockResolvedValue(mockTrackingRoutes);
    searchPlaces.mockReset().mockResolvedValue({ places: [] });
    geocodeLocation.mockReset().mockResolvedValue({
      firstMatch: {
        formatted_address: 'Rajwada Square, Indore, MP',
        geometry: { location: { lat: 22.7186, lng: 75.8557 } },
      },
    });
    computeRoute.mockReset().mockResolvedValue({
      distanceKm: '5.80',
      distanceMeters: 5800,
      durationMinutes: 14,
      durationSeconds: 840,
      polyline: '_p~iF~ps|U_ulLnnqC_mqNvxq`@',
    });

    Object.defineProperty(navigator, 'geolocation', {
      configurable: true,
      value: {
        getCurrentPosition: vi.fn((success) =>
          success({ coords: { latitude: 22.7186, longitude: 75.8557 } })
        ),
      },
    });
  });

  afterEach(() => {
    Object.defineProperty(navigator, 'geolocation', {
      configurable: true,
      value: originalGeolocation,
    });
  });

  it('keeps the breadcrumb header outside a rounded content card', () => {
    renderPage();
    const header = screen.getByRole('navigation', { name: 'Breadcrumb' }).parentElement.parentElement;
    expect(header).toHaveClass('border-b');
    expect(header).not.toHaveClass('rounded-2xl', 'bg-white', 'shadow-sm');
  });

  it('loads tracking telemetry and routes via government hook on mount', async () => {
    renderPage();
    await waitFor(() =>
      expect(loadLiveTracking).toHaveBeenCalledWith(
        expect.objectContaining({
          routeId: 'all',
          page: 1,
          limit: 6,
        })
      )
    );
    expect(loadTrackingRoutes).toHaveBeenCalled();
    expect(await screen.findByText('Live Transit Telemetry')).toBeInTheDocument();
    expect(screen.getAllByText(/2 on live GPS/i).length).toBeGreaterThan(0);
  });

  it('renders vehicle selector above the map and isolates only the selected bus when chosen', async () => {
    renderPage();
    await screen.findAllByText('BUS-01');

    // Initially 2 live GPS buses are active on the map
    expect(leafletSpies.activeMarkers.size).toBe(2);

    const vehicleSelect = screen.getByLabelText('Vehicle Number');
    fireEvent.change(vehicleSelect, { target: { value: 'BUS-01' } });

    await waitFor(() => {
      expect(screen.getByText(/Tracking Single Bus: BUS-01/i)).toBeInTheDocument();
    });

    // Only BUS-01 [23.01, 75.83] remains active on map, BUS-02 [23.25, 77.41] is removed
    expect(leafletSpies.activeMarkers.size).toBe(1);
    const [remaining] = Array.from(leafletSpies.activeMarkers);
    expect(remaining.latlng).toEqual([23.01, 75.83]);
  });

  it('filters the vehicle selector and quick vehicle buttons by vehicle number', async () => {
    renderPage();
    await screen.findAllByText('BUS-01');

    fireEvent.change(screen.getByLabelText('Search vehicle number'), { target: { value: '02' } });

    const vehicleSelect = screen.getByLabelText('Vehicle Number');
    expect(vehicleSelect).toHaveTextContent('BUS-02');
    expect(vehicleSelect).not.toHaveTextContent('BUS-01');
    expect(screen.getByRole('button', { name: /BUS-02/i })).toBeInTheDocument();
    expect(screen.queryByRole('button', { name: /BUS-01/i })).not.toBeInTheDocument();
  });

  it('auto-fetches current location and measures arrival time from the selected bus', async () => {
    renderPage();
    await screen.findAllByText('BUS-01');

    fireEvent.change(screen.getByLabelText('Vehicle Number'), { target: { value: 'BUS-01' } });
    fireEvent.click(screen.getByRole('button', { name: /Auto Fetch/i }));

    await waitFor(() => {
      expect(computeRoute).toHaveBeenCalledWith({
        origin: { lat: 23.01, lng: 75.83 },
        destination: { lat: 22.7186, lng: 75.8557 },
        travelMode: 'DRIVE',
      });
    });

    expect(await screen.findByText('14 min')).toBeInTheDocument();
    expect(screen.getByText('5.8 km')).toBeInTheDocument();
    expect(screen.getByText('Live Road ETA')).toBeInTheDocument();
    expect(leafletSpies.polylineCalls.length).toBeGreaterThan(0);
  });

  it('supports manual coordinates input and falls back to Haversine estimate when Routes API fails', async () => {
    computeRoute.mockRejectedValueOnce(new Error('Routes API unavailable'));

    renderPage();
    await screen.findAllByText('BUS-01');

    fireEvent.change(screen.getByLabelText('Vehicle Number'), { target: { value: 'BUS-01' } });
    const locInput = screen.getByLabelText(/Your Current Location/i);
    fireEvent.change(locInput, { target: { value: '22.7533, 75.8937' } });
    fireEvent.click(screen.getByRole('button', { name: /Set Location/i }));

    await waitFor(() => {
      expect(screen.getByText(/Est\. ETA/i)).toBeInTheDocument();
    });
    expect(screen.getByText(/km$/i)).toBeInTheDocument();
  });

  it('shows clear notice when selected vehicle has no live GPS fix yet', async () => {
    renderPage();
    await screen.findAllByText('BUS-03');

    fireEvent.change(screen.getByLabelText('Vehicle Number'), { target: { value: 'BUS-03' } });
    fireEvent.change(screen.getByLabelText(/Your Current Location/i), { target: { value: '22.7533, 75.8937' } });
    fireEvent.click(screen.getByRole('button', { name: /Set Location/i }));

    expect(
      await screen.findByText(/has no live GPS fix yet — cannot measure arrival time/i)
    ).toBeInTheDocument();
  });

  it('filters vehicles dynamically by search query and status tab and supports table toggle', async () => {
    const { rerender } = renderPage();
    expect((await screen.findAllByText('BUS-01')).length).toBeGreaterThan(0);

    const standbyBtn = screen.getByRole('button', { name: 'Standby' });
    fireEvent.click(standbyBtn);

    await waitFor(() => {
      expect(loadLiveTracking).toHaveBeenCalledWith(
        expect.objectContaining({
          status: 'Standby',
          page: 1,
        })
      );
    });

    rerender(
      <MemoryRouter initialEntries={['/government/tracking']}>
        <GovLiveTrackingPage />
      </MemoryRouter>
    );

    const searchInput = screen.getByPlaceholderText(/Search by/i);
    fireEvent.change(searchInput, { target: { value: 'Ramesh' } });

    await waitFor(() => {
      expect(loadLiveTracking).toHaveBeenCalledWith(
        expect.objectContaining({
          search: 'Ramesh',
          page: 1,
        })
      );
    });

    const tableBtn = screen.getByTitle(/table/i) || screen.getByLabelText(/table/i);
    if (tableBtn) {
      fireEvent.click(tableBtn);
      expect(screen.getByRole('table')).toBeInTheDocument();
    }
  });
});
