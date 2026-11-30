// eslint-disable-next-line no-unused-vars
import React from 'react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { LOCAL_TRANSLATIONS } from '../../constants/translations';

let activeLang = 'hi';

vi.mock('../../hooks/useTranslation', () => ({
  useTranslation: () => ({
    currentLanguage: activeLang,
    t: (k, d = '') => LOCAL_TRANSLATIONS?.[activeLang]?.[k] || d || k,
  }),
}));

const loadPageMock = vi.fn();
const dbPages = {
  'help:ROLE-GOVT-AGENCY': {
    title: 'DB Help Title Override',
    summary: 'DB Help Summary Override',
    sections: {
      contact: {
        theme: 'dark',
        badge: 'DB Badge',
        title: 'db@example.com',
        description: 'DB Desc',
      },
      guides: [{ title: 'DB Guide 1', desc: 'DB Desc 1', docUrl: '/uploads/sop-civic.pdf' }],
      faqs: [{ q: 'DB Question?', a: 'DB Answer' }],
    },
  },
  'privacy:ROLE-GOVT-AGENCY': {
    version: 1,
    title: 'DB Privacy Override',
    summary: 'DB Privacy Summary.',
    sections: [{ id: 'db-1', title: 'DB Privacy Section', content: 'DB Content' }],
  },
  'terms:ROLE-GOVT-AGENCY': {
    version: 1,
    title: 'DB Terms Override',
    summary: 'DB Terms Summary.',
    sections: [{ id: 'db-t-1', title: 'DB Terms Section', content: 'DB Terms Content' }],
  },
};

vi.mock('../../hooks/shared/useContent', () => ({
  useContent: () => ({
    loadPage: loadPageMock,
    getPage: (type, roleCode) => dbPages[`${type}:${roleCode}`] || null,
    status: 'succeeded',
  }),
}));

vi.mock('../../components/VideoTutorialsModal', () => ({
  VideoTutorialsModal: () => null,
}));

vi.mock('../../api/services/upload.service.js', () => ({
  resolveFileUrl: (u) => (u ? `https://cdn.example.com${u}` : null),
}));

import { GovHelpSupportPage } from './GovHelpSupportPage';
import { GovPrivacyPolicyPage } from './GovPrivacyPolicyPage';
import { GovTermsPage } from './GovTermsPage';

describe('Government Help, Privacy, and Terms database content', () => {
  beforeEach(() => {
    activeLang = 'hi';
    loadPageMock.mockClear();
  });

  it('renders Help database content verbatim even when Hindi is active', () => {
    render(
      <MemoryRouter initialEntries={['/government/help']}>
        <GovHelpSupportPage />
      </MemoryRouter>
    );

    expect(loadPageMock).toHaveBeenCalledWith('help', 'ROLE-GOVT-AGENCY');
    expect(screen.getAllByText('DB Help Title Override').length).toBeGreaterThanOrEqual(1);
    expect(screen.getByText('DB Help Summary Override')).toBeTruthy();
    expect(screen.getByText('DB Badge')).toBeTruthy();
    expect(screen.getByText('DB Guide 1')).toBeTruthy();
    expect(screen.getByText('DB Question?')).toBeTruthy();
    expect(screen.queryByText(LOCAL_TRANSLATIONS.hi['gov.help.title'])).toBeNull();
  });

  it('renders Privacy database content verbatim even when Hindi is active', () => {
    render(
      <MemoryRouter initialEntries={['/government/privacy']}>
        <GovPrivacyPolicyPage />
      </MemoryRouter>
    );

    expect(loadPageMock).toHaveBeenCalledWith('privacy', 'ROLE-GOVT-AGENCY');
    expect(screen.getByText('v1.0')).toBeTruthy();
    expect(screen.getAllByText('DB Privacy Override').length).toBeGreaterThanOrEqual(1);
    expect(screen.getByText('DB Privacy Summary.')).toBeTruthy();
    expect(screen.getByText('DB Privacy Section')).toBeTruthy();
    expect(screen.getByText('DB Content')).toBeTruthy();
    expect(screen.queryByText(LOCAL_TRANSLATIONS.hi['gov.privacy.title'])).toBeNull();
  });

  it('renders Terms database content verbatim even when Hindi is active', () => {
    render(
      <MemoryRouter initialEntries={['/government/terms']}>
        <GovTermsPage />
      </MemoryRouter>
    );

    expect(loadPageMock).toHaveBeenCalledWith('terms', 'ROLE-GOVT-AGENCY');
    expect(screen.getByText('v1.0')).toBeTruthy();
    expect(screen.getAllByText('DB Terms Override').length).toBeGreaterThanOrEqual(1);
    expect(screen.getByText('DB Terms Summary.')).toBeTruthy();
    expect(screen.getByText('DB Terms Section')).toBeTruthy();
    expect(screen.getByText('DB Terms Content')).toBeTruthy();
    expect(screen.queryByText(LOCAL_TRANSLATIONS.hi['gov.terms.title'])).toBeNull();
  });
});
