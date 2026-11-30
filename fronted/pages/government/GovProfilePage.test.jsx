// eslint-disable-next-line no-unused-vars
import React from 'react';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { LOCAL_TRANSLATIONS } from '../../constants/translations';

let activeLang = 'en';

vi.mock('../../hooks/useTranslation', () => ({
  useTranslation: () => ({
    currentLanguage: activeLang,
    t: (k, d = '') => LOCAL_TRANSLATIONS?.[activeLang]?.[k] || d || k,
  }),
}));

vi.mock('../../hooks/useAuth', () => ({
  useAuth: () => ({
    user: {
      id: 42,
      name: 'R. Verma',
      email: 'officer@transport.gov.in',
      enrollment_no: 'GOV-2026-42',
      role: 'Government Agency',
      organization: { name: 'MP State Transit Authority' },
      city: 'Indore',
      status: 'verified',
    },
    logout: vi.fn().mockResolvedValue({}),
    updateProfile: vi.fn().mockResolvedValue({}),
  }),
}));

vi.mock('../../api/services/upload.service', () => ({
  resolveFileUrl: (u) => u || '',
  uploadFile: vi.fn().mockResolvedValue({ url: 'https://cdn.example.com/avatar.png' }),
}));

vi.mock('react-hot-toast', () => ({
  default: {
    success: vi.fn(),
    error: vi.fn(),
    promise: vi.fn((p) => p),
  },
}));

import { GovProfilePage } from './GovProfilePage';

function renderProfile() {
  return render(
    <MemoryRouter initialEntries={['/government/profile']}>
      <GovProfilePage />
    </MemoryRouter>
  );
}

describe('GovProfilePage & Government Portal i18n completeness', () => {
  beforeEach(() => {
    activeLang = 'en';
  });

  it('renders resolved labels in English without exposing raw translation keys', () => {
    const { container } = renderProfile();

    expect(screen.getByText('Profile & Authority Account')).toBeTruthy();
    expect(screen.getAllByText('Edit Profile').length).toBeGreaterThanOrEqual(2);
    expect(screen.getByText('Change Photo')).toBeTruthy();
    expect(screen.getByText('Logout Account')).toBeTruthy();
    expect(screen.getByText('Account Settings')).toBeTruthy();
    expect(screen.getByText('Security & Password')).toBeTruthy();
    expect(screen.getByText('Notification Settings')).toBeTruthy();
    expect(screen.getByText('Help & Support')).toBeTruthy();
    expect(screen.getByText('Privacy Policy')).toBeTruthy();
    expect(screen.getByText('Terms & Conditions')).toBeTruthy();
    expect(container.querySelector('label[title="Change Photo"]')).toBeTruthy();

    // Ensure no raw dotted i18n keys leak into DOM text or title attributes
    expect(container.textContent).not.toMatch(/\b(?:gov|common|nav|roles|driver|advertiser|ag)\.[a-z0-9_]+\.[a-z0-9_.]+/i);
    const titled = [...container.querySelectorAll('[title]')].map((el) => el.getAttribute('title') || '');
    for (const val of titled) {
      expect(val).not.toMatch(/\b(?:gov|common|nav)\.[a-z0-9_.]+/i);
    }
  });

  it('renders Hindi translations for GovProfilePage when language is set to hi', () => {
    activeLang = 'hi';
    const { container } = renderProfile();

    expect(screen.getAllByText(LOCAL_TRANSLATIONS.hi['gov.profile.edit_profile']).length).toBeGreaterThanOrEqual(2);
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['gov.profile.change'])).toBeTruthy();
    expect(container.textContent).not.toMatch(/\b(?:gov|common|nav|roles|driver|advertiser|ag)\.[a-z0-9_]+\.[a-z0-9_.]+/i);
  });

  it('guarantees every static t(key) in Government portal pages exists in EN and HI dictionaries', () => {
    const currentDir = path.dirname(fileURLToPath(import.meta.url));
    const govDir = path.resolve(currentDir);
    const breadcrumbFile = path.resolve(currentDir, '../../components/ui/Breadcrumb.jsx');
    const files = fs.readdirSync(govDir)
      .filter((fn) => fn.endsWith('.jsx') && !fn.endsWith('.test.jsx'))
      .map((fn) => path.join(govDir, fn));
    files.push(breadcrumbFile);

    const tCallRe = /(?<![\w$])t\(\s*(['"])([^'"]+)\1\s*(?:,|\))/g;
    const missingEn = [];
    const missingHi = [];

    for (const fp of files) {
      const src = fs.readFileSync(fp, 'utf8');
      tCallRe.lastIndex = 0;
      let match;
      while ((match = tCallRe.exec(src)) !== null) {
        const key = match[2];
        const name = path.basename(fp);
        if (!(key in LOCAL_TRANSLATIONS.en)) missingEn.push(`${name}:${key}`);
        if (!(key in LOCAL_TRANSLATIONS.hi)) missingHi.push(`${name}:${key}`);
      }
    }

    expect(missingEn).toEqual([]);
    expect(missingHi).toEqual([]);
  });
});
