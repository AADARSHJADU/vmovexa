import React from 'react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { MemoryRouter } from 'react-router-dom';

vi.mock('react-hot-toast', () => ({
  default: {
    success: vi.fn(),
    error: vi.fn(),
  },
}));

const translate = (_key, fallback) => fallback || _key;
vi.mock('../../../hooks/useTranslation', () => ({
  useTranslation: () => ({ t: translate }),
}));

const loadCampaigns = vi.fn();
const loadReviews = vi.fn();
const updateReviewStatus = vi.fn();
const fetchReviewsPage = vi.fn();

let mockReviewsData = null;

vi.mock('../../../hooks/superadmin/useSuperCampaign', () => ({
  useSuperCampaign: () => ({
    campaigns: [{ id: 9, title: 'Campaign A', code: 'CMP-9' }],
    reviewsData: mockReviewsData,
    reviewsLoading: false,
    loadCampaigns,
    loadReviews,
    updateReviewStatus,
    fetchReviewsPage,
  }),
}));

import SuperRatingsPage from './SuperRatingsPage';

describe('Superadmin ratings', () => {
  beforeEach(() => {
    loadCampaigns.mockReset().mockResolvedValue({});
    loadReviews.mockReset();
    updateReviewStatus.mockReset();
    fetchReviewsPage.mockReset().mockResolvedValue({ count: 0, reviews: [] });
    mockReviewsData = null;
  });

  it('shows reviews with project UI, breadcrumb, and allows an admin to mark them reviewed', async () => {
    const initial = {
      count: 1,
      page: 1,
      limit: 20,
      reviews: [
        {
          id: 7,
          campaignId: 9,
          campaignTitle: 'Campaign A',
          campaignCode: 'CMP-9',
          busNumber: 'BUS-1',
          driverRating: 1,
          busRating: 4,
          serviceRating: 5,
          createdAt: '2026-11-26T00:00:00Z',
          status: 'new',
        },
      ],
    };
    mockReviewsData = initial;
    loadReviews.mockResolvedValue(initial);
    fetchReviewsPage.mockResolvedValue({ count: 1, reviews: initial.reviews });
    updateReviewStatus.mockImplementation(async (id, status) => {
      mockReviewsData = {
        ...initial,
        reviews: initial.reviews.map((r) => (r.id === id ? { ...r, status } : r)),
      };
      return { id, status };
    });

    const { rerender } = render(
      <MemoryRouter>
        <SuperRatingsPage />
      </MemoryRouter>
    );

    expect(screen.getByRole('navigation', { name: 'Breadcrumb' })).toBeInTheDocument();
    expect(screen.getByRole('heading', { name: 'Customer Ratings' })).toBeInTheDocument();
    expect(await screen.findByText(/BUS-1/)).toBeInTheDocument();

    await userEvent.click(screen.getByRole('button', { name: 'Mark reviewed' }));
    await waitFor(() => expect(updateReviewStatus).toHaveBeenCalledWith(7, 'reviewed'));

    rerender(
      <MemoryRouter>
        <SuperRatingsPage />
      </MemoryRouter>
    );
    expect(await screen.findByRole('button', { name: 'Mark new' })).toBeInTheDocument();
  });

  it('does not render Invalid Date and shows attribution id fallbacks', async () => {
    const fallbackData = {
      count: 1,
      page: 1,
      limit: 20,
      reviews: [
        {
          id: 8,
          campaignId: 10,
          campaignTitle: 'Campaign B',
          createdAt: null,
          edgeDeviceId: 21,
          driverId: 31,
          driverRating: 5,
          busRating: 4,
          serviceRating: 3,
          status: 'new',
        },
      ],
    };
    mockReviewsData = fallbackData;
    loadReviews.mockResolvedValue(fallbackData);

    render(
      <MemoryRouter>
        <SuperRatingsPage />
      </MemoryRouter>
    );

    expect(
      await screen.findByText((_, element) => element.tagName === 'TD' && element.textContent.includes('Device #21'))
    ).toBeInTheDocument();
    expect(screen.getByText('Driver #31')).toBeInTheDocument();
    expect(screen.queryByText('Invalid Date')).not.toBeInTheDocument();
  });
});
