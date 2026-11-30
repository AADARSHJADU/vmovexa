// eslint-disable-next-line no-unused-vars
import React from 'react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router-dom';
import { LOCAL_TRANSLATIONS } from '../../constants/translations';

let activeLang = 'hi';

vi.mock('react-hot-toast', () => ({
  default: { success: vi.fn(), error: vi.fn(), promise: (p) => p },
}));

vi.mock('../../hooks/useTranslation', () => ({
  useTranslation: () => ({
    currentLanguage: activeLang,
    t: (k, d = '', params = {}) => {
      const tpl = (activeLang === 'hi' ? LOCAL_TRANSLATIONS.hi[k] : (d || LOCAL_TRANSLATIONS.en[k])) || d || k;
      return String(tpl).replace(/\{\{(\w+)\}\}/g, (_, n) => params[n] ?? '');
    },
  }),
}));

const loadBroadcastById = vi.fn();
let currentBroadcastData = null;

vi.mock('../../hooks/government/useGovernmentRole', () => ({
  useGovernmentRole: () => ({
    currentBroadcast: currentBroadcastData,
    loadBroadcastById,
    revokeBroadcast: vi.fn().mockResolvedValue({}),
    approveBroadcast: vi.fn().mockResolvedValue({}),
    rejectBroadcast: vi.fn().mockResolvedValue({}),
    deleteBroadcast: vi.fn().mockResolvedValue({}),
  }),
}));

vi.mock('../../components/campaign/EmergencyCreativeEditor', () => ({
  EmergencyPlaylistViewer: () => <div data-testid="emergency-playlist-viewer" />,
}));

import { GovEmergencyDetailsPage } from './GovEmergencyDetailsPage';

function renderEmergencyDetails(route = '/government/emergency/2') {
  return render(
    <MemoryRouter initialEntries={[route]}>
      <Routes>
        <Route path="/government/emergency/:id" element={<GovEmergencyDetailsPage />} />
      </Routes>
    </MemoryRouter>
  );
}

describe('GovEmergencyDetailsPage translations', () => {
  beforeEach(() => {
    activeLang = 'hi';
    currentBroadcastData = {
      id: 2,
      code: 'EMG-002',
      headline: 'Heavy Rainfall Alert',
      body_text: 'Stay clear of low-lying corridors.',
      ticker_text: 'HEAVY RAIN ALERT ON CORRIDOR 2',
      emergency_number: '112',
      severity: 'critical',
      status: 'approved',
      active: true,
      target_scope: 'all',
      auto_expire: '6 Hours',
      push_notification: true,
      siren_sound: false,
      audio_chime_enabled: true,
      media: [{ mediaUrl: '/uploads/rain.png', mediaType: 'image' }],
      created_at: '2026-11-27T10:00:00Z',
    };
    loadBroadcastById.mockResolvedValue(currentBroadcastData);
  });

  it('renders Hindi UI labels and status badges without leaking broken Hinglish or hardcoded English', async () => {
    const { container } = renderEmergencyDetails();

    expect(await screen.findByRole('heading', { level: 1, name: 'Heavy Rainfall Alert' })).toBeInTheDocument();
    expect(screen.getByText(`${LOCAL_TRANSLATIONS.hi['common.critical']} ${LOCAL_TRANSLATIONS.hi['ag.government.govemergencydetailspage.priority']}`)).toBeTruthy();
    expect(screen.getByText(`${LOCAL_TRANSLATIONS.hi['ag.government.govemergencydetailspage.edit_locked']}${LOCAL_TRANSLATIONS.hi['common.approved']})`)).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['ag.government.govemergencydetailspage.transit_screen_override_visual'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['ag.government.govemergencydetailspage.urgent'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['ag.government.govemergencydetailspage.targeting_and_reach'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['ag.government.govemergencydetailspage.schedule_and_auto_expiry'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['ag.government.govemergencydetailspage.dispatch_protocols'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['ag.government.govemergencydetailspage.official_issuing_authority_and_audit'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['gov.emergency.entire_transit_network'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['gov.emergency.all_operating_zones'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['gov.emergency.all_online_displays'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['gov.emergency.dispatched_fleet_crew'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['gov.emergency.silent_preemption'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['gov.emergency.audible_chime_on'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['gov.emergency.civil_defense_oversight'])).toBeTruthy();
    expect(container.textContent).toContain(`1 ${LOCAL_TRANSLATIONS.hi['gov.emergency.creative_assets_count']}`);
    expect(container.textContent).toContain(`${LOCAL_TRANSLATIONS.hi['ag.government.govemergencydetailspage.auto_expires']} ${LOCAL_TRANSLATIONS.hi['gov.emergency.hours_6']}`);

    // Verify hardcoded English / broken Hinglish no longer appears
    expect(container.textContent).not.toContain('Dispatch Protocols');
    expect(container.textContent).not.toContain('Auto-समाप्ति');
    expect(container.textContent).not.toContain('Override Visual');
    expect(container.textContent).not.toContain('CREATIVE ASSETS');
    expect(container.textContent).not.toContain('Dispatched to Fleet & Crew');
    expect(container.textContent).not.toContain('Silent Preemption');
    expect(container.textContent).not.toContain('Audible Chime On');
    expect(container.textContent).not.toContain('Targeting & पहुँच');
  });

  it('renders clean English UI labels when active language is en', async () => {
    activeLang = 'en';
    renderEmergencyDetails();

    expect(await screen.findByRole('heading', { level: 1, name: 'Heavy Rainfall Alert' })).toBeInTheDocument();
    expect(screen.getByText('Targeting & Reach')).toBeTruthy();
    expect(screen.getByText('Dispatch Protocols')).toBeTruthy();
    expect(screen.getByText('Dispatched to Fleet & Crew')).toBeTruthy();
    expect(screen.getByText('Silent Preemption')).toBeTruthy();
  });
});
