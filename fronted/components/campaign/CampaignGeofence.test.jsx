import React from 'react';
import { describe, it, expect, vi, afterEach } from 'vitest';
import { render, screen, fireEvent, cleanup, act } from '@testing-library/react';
import { CampaignGeofence, CampaignGeofenceSummary, validGeofence } from './CampaignGeofence';
import L from 'leaflet';
// jsdom has no SVG feature detection; the browser has an SVG renderer.
L.Browser.svg = true;
const t = (_key, fallback) => fallback;
const targeting = { searchLocation: vi.fn(async () => []), previewTargeting: vi.fn(async () => ({})), loadLocations: vi.fn(async () => ({})) };
vi.mock('../../hooks/useTranslation', () => ({ useTranslation: () => ({ t }) }));
vi.mock('../../hooks/useCampaignTargeting', () => ({ useCampaignTargeting: () => targeting }));
afterEach(() => { cleanup(); vi.useRealTimers(); vi.clearAllMocks(); });
const fence = { latitude: 22.7, longitude: 75.8, radius_m: 2000, label: 'Central stop' };
describe('Geofence selection and reporting', () => {
  it('clears the search spinner when an in-flight query is cleared', async () => {
    vi.useFakeTimers();
    let resolveSearch;
    targeting.searchLocation.mockImplementationOnce(() => new Promise((resolve) => { resolveSearch = resolve; }));
    render(<CampaignGeofence value={fence} onChange={vi.fn()} />);
    fireEvent.change(screen.getByLabelText('Search a location'), { target: { value: 'Indore' } });
    await act(async () => { await vi.advanceTimersByTimeAsync(450); });
    expect(screen.getByText('Loading...')).toBeTruthy();
    fireEvent.change(screen.getByLabelText('Search a location'), { target: { value: '' } });
    expect(screen.queryByText('Loading...')).toBeNull();
    await act(async () => { resolveSearch([{ id: 'old', displayName: { text: 'Stale search result' } }]); });
    expect(screen.queryByText('Stale search result')).toBeNull();
  });
  it('accepts zero coordinates but rejects blank coordinates and unsafe radius', () => {
    expect(validGeofence({ ...fence, latitude: 0, longitude: 0 })).toBe(true);
    expect(validGeofence({ ...fence, latitude: '' })).toBe(false);
    expect(validGeofence({ ...fence, radius_m: 50001 })).toBe(false);
  });
  it('shows saved area and actual device counts without fixed screen targeting', () => {
    render(<CampaignGeofenceSummary campaign={{ delivery_mode: 'geofence', geofences: [fence], delivery_summary: { ready_devices: 10, inside_vehicles: 3, playing_devices: 2, reported_devices: 10 } }} />);
    expect(screen.getByText(/Central stop.*2 km/)).toBeTruthy();
    expect(screen.getByText(/Ready devices.*10.*Buses inside.*3.*Playing devices.*2/)).toBeTruthy();
  });
  it('converts radius kilometers to meters and supports read-only detail maps', () => {
    const changed = vi.fn();
    const view = render(<CampaignGeofence value={fence} onChange={changed} />);
    fireEvent.change(screen.getByLabelText('Radius (km)'), { target: { value: '3.5' } });
    expect(changed).toHaveBeenCalledWith({ ...fence, radius_m: 3500 });
    view.rerender(<CampaignGeofence value={fence} readOnly campaignId={1} />);
    expect(screen.queryByLabelText('Radius (km)')).toBeNull();
    expect(screen.getByLabelText('Campaign geofence map')).toBeTruthy();
  });
  it('adds beyond 25 locations and keeps existing locations intact', () => {
    const fences = Array.from({ length: 25 }, (_, i) => ({ ...fence, label: `Location ${i + 1}` }));
    const changed = vi.fn();
    render(<CampaignGeofence values={fences} onChange={changed} />);
    fireEvent.click(screen.getByRole('button', { name: /add location/i }));
    expect(changed).toHaveBeenCalledWith([...fences, expect.objectContaining({ latitude: null, longitude: null, radius_m: 2000 })]);
  });
});
