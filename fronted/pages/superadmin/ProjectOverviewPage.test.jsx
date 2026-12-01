import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import React from 'react';
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { render, screen, fireEvent, cleanup } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { LOCAL_TRANSLATIONS } from '../../constants/translations';
import { PORTAL_ORDER } from '../../data/projectOverviewData';
import { ProjectOverviewPage } from './ProjectOverviewPage';

const mocks = vi.hoisted(() => ({
  lang: 'en',
  navigate: vi.fn(),
}));

const translate = (key, fallback = '', params = {}) => {
  const dict = LOCAL_TRANSLATIONS[mocks.lang] || LOCAL_TRANSLATIONS.en;
  const raw = dict[key] || LOCAL_TRANSLATIONS.en[key] || fallback || key;
  return String(raw).replace(/\{\{(\w+)\}\}/g, (_, name) => params[name] ?? '');
};

vi.mock('../../hooks/useTranslation', () => ({
  useTranslation: () => ({ t: translate, currentLanguage: mocks.lang }),
}));

vi.mock('react-router-dom', async () => {
  const actual = await vi.importActual('react-router-dom');
  return {
    ...actual,
    useNavigate: () => mocks.navigate,
  };
});

beforeEach(() => {
  cleanup();
  vi.stubGlobal('React', React);
  mocks.lang = 'en';
  mocks.navigate.mockReset();
});

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

describe('ProjectOverviewPage', () => {
  it('defaults to Organization Admin portal divided by sidebar sections with approvals and bullets', () => {
    const { container } = render(
      <MemoryRouter>
        <ProjectOverviewPage />
      </MemoryRouter>,
    );

    expect(screen.getByText('ROLE-TENANT-ADMIN')).toBeInTheDocument();
    expect(screen.getByText('0. Onboarding & Subscription Gate')).toBeInTheDocument();
    expect(screen.getByText('1. Overview')).toBeInTheDocument();
    expect(screen.getByText('2. Fleet Operations')).toBeInTheDocument();
    expect(screen.getByText('3. Organization & Access')).toBeInTheDocument();
    expect(screen.getByText('4. Finance, Billing & Settings')).toBeInTheDocument();
    expect(screen.getByText('Vehicle Onboarding, Quota Check & Admin Approval')).toBeInTheDocument();
    expect(screen.getByText('Driver Registration & 2-Step KYC Approval')).toBeInTheDocument();

    // Every step renders bullet points in compact list items
    expect(container.querySelectorAll('section ul li').length).toBeGreaterThan(20);
  });

  it('switches cleanly across all 8 portal tabs and renders each portal sidebar workflow', () => {
    render(
      <MemoryRouter>
        <ProjectOverviewPage />
      </MemoryRouter>,
    );

    const tabs = screen.getAllByRole('tab');
    expect(tabs).toHaveLength(PORTAL_ORDER.length);

    const expectedRoleCodes = [
      'ROLE-TENANT-ADMIN',
      'ROLE-SUPER-ADMIN',
      'ROLE-FLEET-OPERATOR',
      'ROLE-DRIVER',
      'ROLE-ADVERTISER',
      'ROLE-GOVT-AGENCY',
      'ROLE-FINANCE-OFFICER',
      'ROLE-CENTRAL-TECH',
    ];

    tabs.forEach((tab, idx) => {
      fireEvent.click(tab);
      expect(tab).toHaveAttribute('aria-selected', 'true');
      expect(screen.getByText(expectedRoleCodes[idx])).toBeInTheDocument();
    });
  });

  it('toggles the Master Approval Matrix and filters steps with reset support', () => {
    render(
      <MemoryRouter>
        <ProjectOverviewPage />
      </MemoryRouter>,
    );

    const matrixBtn = screen.getByRole('button', { name: 'Approval Matrix' });
    fireEvent.click(matrixBtn);
    expect(screen.getByText('Master Approval & Action Responsibility Matrix')).toBeInTheDocument();
    expect(screen.getByText('Emergency SOS Broadcast')).toBeInTheDocument();

    const searchInput = screen.getByPlaceholderText('Search sidebar, approval, route...');
    fireEvent.change(searchInput, { target: { value: 'zzzz-no-match' } });
    expect(screen.getByText('No workflow steps match your filter')).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: 'Reset Filter' }));
    expect(screen.getByText('Tenant Registration & SuperAdmin Review')).toBeInTheDocument();
  });

  it('renders full Hindi translations when language is hi and has zero missing keys or emojis', () => {
    mocks.lang = 'hi';
    const { container } = render(
      <MemoryRouter>
        <ProjectOverviewPage />
      </MemoryRouter>,
    );

    expect(screen.getByText('VMOVEXA परियोजना प्रवाह और पोर्टल संरचना')).toBeInTheDocument();
    expect(screen.getByText('0. ऑनबोर्डिंग और सदस्यता गेट')).toBeInTheDocument();

    // Verify zero unicode emojis in rendered DOM
    const emojiPattern = /\p{Extended_Pictographic}/u;
    expect(emojiPattern.test(container.textContent || '')).toBe(false);

    // Static completeness audit on every t('key', ...) call across page + data
    const currentDir = path.dirname(fileURLToPath(import.meta.url));
    const pageSrc = fs.readFileSync(path.resolve(currentDir, './ProjectOverviewPage.jsx'), 'utf8');
    const dataSrc = fs.readFileSync(path.resolve(currentDir, '../../data/projectOverviewData.js'), 'utf8');
    const re = /t\(\s*'([^']+)'/g;
    const keys = new Set([
      ...[...pageSrc.matchAll(re)].map((m) => m[1]),
      ...[...dataSrc.matchAll(re)].map((m) => m[1]),
    ]);

    expect(keys.size).toBeGreaterThan(400);
    for (const key of keys) {
      expect(LOCAL_TRANSLATIONS.en[key], `Missing EN key: ${key}`).toBeTruthy();
      expect(LOCAL_TRANSLATIONS.hi[key], `Missing HI key: ${key}`).toBeTruthy();
      expect(LOCAL_TRANSLATIONS.hi[key], `HI same as EN for: ${key}`).not.toBe(LOCAL_TRANSLATIONS.en[key]);
    }
  });

  it('navigates to SuperAdmin-accessible routes when clicking Open', () => {
    render(
      <MemoryRouter>
        <ProjectOverviewPage />
      </MemoryRouter>,
    );

    const openButtons = screen.getAllByRole('button', { name: 'Open' });
    expect(openButtons.length).toBeGreaterThan(0);
    fireEvent.click(openButtons[0]);
    expect(mocks.navigate).toHaveBeenCalledWith('/superadmin/tenants');
  });
});
