import { createSlice } from '@reduxjs/toolkit';
import {
  fetchCampaignsThunk,
  fetchSuperCampaignThunk,
  fetchApprovalsThunk,
  approveCampaignThunk,
  rejectCampaignThunk,
  shareSuperCampaignPaymentLinkThunk,
  fetchAllReviewsThunk,
  updateReviewStatusThunk,
  exportReviewsThunk,
} from '../../thunks/superadmin/campaign.thunks.js';

export {
  fetchCampaignsThunk,
  fetchSuperCampaignThunk,
  fetchApprovalsThunk,
  approveCampaignThunk,
  rejectCampaignThunk,
  shareSuperCampaignPaymentLinkThunk,
  fetchAllReviewsThunk,
  updateReviewStatusThunk,
  exportReviewsThunk,
};

const initialState = {
  campaigns: [],
  campaignsPagination: null,
  selectedCampaign: null,
  approvals: [],
  reviewsData: null,
  reviewsLoading: false,
  status: 'idle',
  error: null,
};

const superCampaignSlice = createSlice({
  name: 'superCampaign',
  initialState,
  reducers: {},
  extraReducers: (builder) => {
    builder
      .addCase(fetchCampaignsThunk.pending, (state) => { state.status = 'loading'; })
      .addCase(fetchCampaignsThunk.fulfilled, (state, action) => {
        state.status = 'succeeded';
        state.campaigns = Array.isArray(action.payload) ? action.payload : (action.payload?.rows || []);
        if (action.payload?.meta) state.campaignsPagination = action.payload.meta;
      })
      .addCase(fetchSuperCampaignThunk.fulfilled, (state, action) => {
        state.selectedCampaign = action.payload;
      })
      .addCase(fetchApprovalsThunk.fulfilled, (state, action) => {
        state.approvals = action.payload;
      })
      .addCase(fetchAllReviewsThunk.pending, (state) => {
        state.reviewsLoading = true;
      })
      .addCase(fetchAllReviewsThunk.fulfilled, (state, action) => {
        state.reviewsLoading = false;
        state.reviewsData = action.payload;
      })
      .addCase(fetchAllReviewsThunk.rejected, (state) => {
        state.reviewsLoading = false;
      })
      .addCase(updateReviewStatusThunk.fulfilled, (state, action) => {
        const updated = action.payload;
        if (updated && state.reviewsData?.reviews) {
          state.reviewsData.reviews = state.reviewsData.reviews.map((r) =>
            r.id === updated.id ? { ...r, status: updated.status, reviewedAt: updated.reviewedAt } : r
          );
        }
      });
  },
});

export default superCampaignSlice.reducer;
export const selectSuperCampaigns = (state) => state.superCampaign.campaigns;
export const selectSuperCampaignsPagination = (state) => state.superCampaign.campaignsPagination;
export const selectSuperApprovals = (state) => state.superCampaign.approvals;
export const selectSuperSelectedCampaign = (state) => state.superCampaign.selectedCampaign;
export const selectSuperReviewsData = (state) => state.superCampaign.reviewsData;
export const selectSuperReviewsLoading = (state) => state.superCampaign.reviewsLoading;
