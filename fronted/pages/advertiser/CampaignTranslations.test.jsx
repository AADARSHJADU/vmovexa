import React from 'react';
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { render, screen, fireEvent, cleanup, waitFor } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { LOCAL_TRANSLATIONS } from '../../constants/translations';
import { translateCampaignLabel } from '../../utils/campaignTranslations';
import { CampaignsListPage } from './CampaignsListPage';
import { CreateCampaignPage } from './CreateCampaignPage';
import { CampaignAnalyticsPage } from './CampaignAnalyticsPage';
import { CampaignInventorySelector } from '../../components/campaigns/CampaignInventorySelector';

const mocks = vi.hoisted(() => ({
  loadCampaigns: vi.fn(), loadCampaignAnalytics: vi.fn(), loadCampaignReviews: vi.fn(),
  loadFleetOptions: vi.fn(), loadSlotAvailability: vi.fn(), loadCampaignDetails: vi.fn(),
  error: vi.fn(), success: vi.fn(), campaigns: [], fleetOptions: [],
}));
const t = (key, fallback = key, params = {}) => (LOCAL_TRANSLATIONS.hi[key] || fallback)
  .replace(/{{(\w+)}}/g, (_, name) => params[name] ?? '');

vi.mock('../../hooks/useTranslation', () => ({ useTranslation: () => ({ t, currentLanguage: 'hi' }) }));
vi.mock('../../hooks/useCampaignTargeting', () => ({ useCampaignTargeting: () => ({ checkAvailability: mocks.loadSlotAvailability }) }));
vi.mock('../../hooks/advertiser/useAdvertiserRole', () => ({ useAdvertiserRole: () => ({
  ...mocks, user: { role: 'ROLE-SUPER-ADMIN' },
  canCreateCampaign: true, canEditCampaign: true, canSubmitCampaign: true,
  campaignAnalytics: { isOverview: true, impressionsDelivered: 120, totalPlaybacks: 40, totalScans: 3, totalAmount: 2000 },
}) }));
vi.mock('../../hooks/government/useGovernmentRole', () => ({ useGovernmentRole: () => ({ campaigns: [], loadCampaigns: mocks.loadCampaigns }) }));
vi.mock('../../components/driver/DriverAddressPicker', () => ({ DriverAddressPicker: () => null }));
vi.mock('./CampaignSuccessPage', () => ({ CampaignSuccessModal: () => null }));
vi.mock('react-hot-toast', () => ({ default: { error: mocks.error, success: mocks.success, loading: vi.fn(), dismiss: vi.fn() } }));

beforeEach(() => {
  cleanup();
  const storage = new Map();
  vi.stubGlobal('localStorage', {
    getItem: key => storage.get(key) ?? null,
    setItem: (key, value) => storage.set(key, String(value)),
    removeItem: key => storage.delete(key),
  });
  vi.clearAllMocks();
  vi.stubGlobal('React', React);
  window.scrollTo = vi.fn();
  document.documentElement.scrollTo = vi.fn();
  mocks.campaigns = [];
  for (const name of ['loadCampaigns', 'loadCampaignAnalytics', 'loadCampaignReviews', 'loadFleetOptions', 'loadSlotAvailability', 'loadCampaignDetails']) mocks[name].mockResolvedValue([]);
});
afterEach(() => { cleanup(); vi.unstubAllGlobals(); });
const mount = (page, route) => render(<MemoryRouter initialEntries={[route]}>{page}</MemoryRouter>);

describe('Hindi campaign pages', () => {
  it('filters by the canonical status after clicking a Hindi status tab', () => {
    mocks.campaigns = [
      { id: 1, title: 'Live test campaign', status: 'live', targets: [] },
      { id: 2, title: 'Draft test campaign', status: 'draft', targets: [] },
      { id: 3, title: 'Paused test campaign', status: 'paused', targets: [] },
    ];
    mount(<CampaignsListPage />, '/superadmin/advertiser/campaigns');
    expect(screen.queryByRole('button', { name: /^Running\s/ })).toBeNull();
    expect(screen.queryByRole('button', { name: /^paused\s/i })).toBeNull();
    fireEvent.click(screen.getByRole('button', { name: 'प्रसारित 1' }));
    expect(screen.getByText('Live test campaign')).toBeTruthy();
    expect(screen.queryByText('Draft test campaign')).toBeNull();
    fireEvent.click(screen.getByRole('button', { name: 'रोक दिया गया 1' }));
    expect(screen.getByText('Paused test campaign')).toBeTruthy();
    expect(screen.queryByText('Live test campaign')).toBeNull();
    expect(translateCampaignLabel(t, 'live')).toBe('प्रसारित');
    expect(translateCampaignLabel(t, 'paused')).toBe('रोक दिया गया');
  });

  it('translates wizard validation errors', () => {
    mount(<CreateCampaignPage />, '/superadmin/advertiser/campaigns/create');
    expect(screen.getByRole('option', { name: t('campaign_create.obj_brand_awareness', 'Increase Brand Awareness') })).toBeTruthy();
    fireEvent.click(screen.getByRole('button', { name: t('campaign_create.next_step', 'Next Step') }));
    expect(mocks.error).toHaveBeenCalledWith('कृपया अभियान का नाम दर्ज करें');
  });

  it.each(['advertiser', 'government'])('uses map targeting in step 3 for %s campaigns', (ownerType) => {
    localStorage.setItem('vmovexa_draft_campaign', JSON.stringify({ name: 'Area test', savedStep: 3, deliveryMode: 'geofence' }));
    mount(<CreateCampaignPage ownerType={ownerType} />, `/${ownerType}/campaigns/create`);
    fireEvent.click(screen.getByRole('button', { name: t('campaign_create.restore_draft') }));
    expect(screen.getByLabelText('Campaign geofence map')).toBeTruthy();
    expect(screen.getByLabelText('Radius (km)')).toBeTruthy();
    fireEvent.click(screen.getByRole('button', { name: t('campaign_create.next_step', 'Next Step') }));
    expect(mocks.error).toHaveBeenCalledWith(t('geofence.invalid', 'Choose one or more map locations and a radius between 0.1 and 50 km for each.'));
  });

  it('restores a schedule draft and saves canonical weekday values from Hindi presets', () => {
    localStorage.setItem('vmovexa_draft_campaign', JSON.stringify({ name: 'Schedule test', savedStep: 4 }));
    mount(<CreateCampaignPage />, '/superadmin/advertiser/campaigns/create');
    fireEvent.click(screen.getByRole('button', { name: t('campaign_create.restore_draft') }));
    fireEvent.click(screen.getByText(t('ag.fleet.addvehicleslotmodal.weekdays_only', 'Weekdays Only')).closest('button'));
    fireEvent.click(screen.getByRole('button', { name: t('campaign_create.save_draft') }));
    const saved = JSON.parse(localStorage.getItem('vmovexa_draft_campaign'));
    expect(saved.repeat).toBe('Weekdays');
    expect(saved.selectedDays).toEqual(['Mon', 'Tue', 'Wed', 'Thu', 'Fri']);
  });

  it('loads analytics using the all identifier and renders translated metrics', async () => {
    mount(<CampaignAnalyticsPage />, '/superadmin/advertiser/analytics');
    await waitFor(() => expect(mocks.loadCampaignAnalytics).toHaveBeenCalledWith('all'));
    expect(screen.getByRole('combobox').value).toBe('all');
    expect(screen.getByText('कुल अभियान राशि')).toBeTruthy();
    expect(screen.getByText('120')).toBeTruthy();
    expect(screen.queryByRole('button', { name: t('advertiser.analytics.tab_routes') })).toBeNull();
    fireEvent.click(screen.getByRole('button', { name: t('advertiser.analytics.tab_qr') }));
    expect(screen.getAllByText('3').length).toBeGreaterThan(0);
    expect(screen.queryByText(t('ag.advertiser.campaignanalyticspage.qr_attribution_is_not_configured', 'QR attribution is not configured'))).toBeNull();
  });

  it('keeps city option values stable while translating the All option', () => {
    mount(<CampaignInventorySelector routes={[{ id: 1, name: 'Test route', city: 'Pune', vehicles: [] }]} onChange={vi.fn()} />, '/');
    const cities = screen.getByRole('combobox');
    expect(cities.value).toBe('All');
    expect(screen.getByRole('option', { name: translateCampaignLabel(t, 'All') }).value).toBe('All');
    fireEvent.change(cities, { target: { value: 'Pune' } });
    expect(screen.getByText('Test route')).toBeTruthy();
  });

  it('translates /advertiser/campaigns card view, table view, fallback labels, Client prefix, Cities, and Unpaid badge in Hindi', () => {
    mocks.campaigns = [
      {
        id: 11,
        code: 'CMP-11',
        title: '',
        category: 'Commercial Ad',
        client_name: 'Sharma Traders',
        status: 'pending_approval',
        payment_status: 'unpaid',
        budget: 12000,
        targets: [
          { city: 'Indore', screens_count: 4 },
          { city: 'Bhopal', screens_count: 6 },
        ],
        media: [{ media_type: 'video', file_url: '/v.mp4' }],
      },
    ];

    const { container } = mount(<CampaignsListPage />, '/advertiser/campaigns');

    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['campaigns_list.title'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['campaigns_list.create_btn'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['campaign_extra.untitled_campaign'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['ag.superadmin.supercampaigndetailspage.commercial_ad'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['campaigns_list.client_prefix'])).toBeTruthy();
    expect(screen.getByText(/2 शहर/)).toBeTruthy();
    expect(screen.getByText(new RegExp(`${LOCAL_TRANSLATIONS.hi['campaigns_list.payment_prefix']}\\s*अदत्त`))).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['ag.driver.driverdocumentsubmittedpage.under_review'])).toBeTruthy();
    expect(screen.queryByText(/\(Unpaid\)/)).toBeNull();
    expect(screen.queryByText(/^Cities$/)).toBeNull();

    // Switch to table view via translated toggle title
    fireEvent.click(screen.getByRole('button', { name: LOCAL_TRANSLATIONS.hi['common.table_view'] }));
    expect(screen.getByText(/व्यावसायिक विज्ञापन · ग्राहक: Sharma Traders/)).toBeTruthy();
    expect(screen.getByText(/2 शहर/)).toBeTruthy();
    expect(screen.queryByText(/Client:/)).toBeNull();
    expect(screen.queryByText(/2 Cities/)).toBeNull();
    expect(container.textContent).not.toMatch(/\b(campaigns_list|campaign_extra|ag\.advertiser|advertiser\.campaigns)\.[a-z0-9_.]+\b/i);
  });

  it('translates /advertiser/campaigns/create steps, breakdown card, and preview labels without mixed Hinglish', () => {
    localStorage.setItem('vmovexa_draft_campaign', JSON.stringify({
      name: 'Festive Bus Campaign',
      savedStep: 5,
      baseAmount: '10000',
      budget: '10000',
    }));

    const { container } = mount(<CreateCampaignPage />, '/advertiser/campaigns/create');
    fireEvent.click(screen.getByRole('button', { name: t('campaign_create.restore_draft') }));

    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['ag.advertiser.createcampaignpage.live_calculation'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['advertiser.create.subtotal_net'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['advertiser.create.total_payable_amount'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['advertiser.create.notice'])).toBeTruthy();
    expect(screen.queryByText(/लाइव Calculation/)).toBeNull();
    expect(container.textContent).not.toMatch(/\b(campaign_create|campaign_extra|advertiser\.create|ag\.advertiser\.createcampaignpage)\.[a-z0-9_.]+\b/i);
  });

  it('translates CampaignSuccessModal headings, Customer / Brand, Days, and Transit Screens Booked in Hindi', async () => {
    const { CampaignSuccessModal: RealCampaignSuccessModal } = await vi.importActual('./CampaignSuccessPage');
    render(
      <MemoryRouter initialEntries={['/advertiser/campaigns/create']}>
        <RealCampaignSuccessModal
          isOpen={true}
          onClose={vi.fn()}
          onReset={vi.fn()}
          data={{
            campaignCode: 'CMP-99',
            dbId: 99,
            campaignName: 'Diwali Offer',
            clientName: 'Sharma Traders',
            clientPhone: '9876543210',
            startDate: '2026-11-01',
            endDate: '2026-11-05',
            durationDays: 5,
            totalScreens: 12,
            budget: 15000,
          }}
        />
      </MemoryRouter>
    );

    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['campaign_create.success_title_advertiser'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['campaign_create.success_desc_advertiser'])).toBeTruthy();
    expect(screen.getByText(LOCAL_TRANSLATIONS.hi['campaign_create.customer_brand_label'])).toBeTruthy();
    expect(screen.getByText(/5 दिन · 2026-11-01 → 2026-11-05/)).toBeTruthy();
    expect(screen.getByText(new RegExp(`12 ${LOCAL_TRANSLATIONS.hi['ag.advertiser.campaignsuccesspage.transit_screens_booked']}`))).toBeTruthy();
    expect(screen.queryByText(/Campaign Submitted Successfully/i)).toBeNull();
    expect(screen.queryByText(/Customer \/ Brand/i)).toBeNull();
    expect(screen.queryByText(/5 Days/i)).toBeNull();
    expect(screen.queryByText(/पारगमन स्क्रीन Booked/)).toBeNull();
  });
});
