import { createSlice } from '@reduxjs/toolkit';
import {
  fetchGovCampaignsThunk,
  fetchGovCampaignByIdThunk,
  createGovCampaignThunk,
  updateGovCampaignThunk,
  deleteGovCampaignThunk,
  approveGovCampaignThunk,
  rejectGovCampaignThunk,
  startGovCampaignThunk,
  stopGovCampaignThunk,
  endGovCampaignThunk,
  verifyGovCampaignThunk,
  fetchGovMqttStatusThunk,
  shareGovPaymentLinkThunk,
  recordGovOfflinePaymentThunk,
  fetchGovEmergencyBroadcastsThunk,
  fetchGovEmergencyBroadcastByIdThunk,
  createGovBroadcastThunk,
  updateGovBroadcastThunk,
  deleteGovBroadcastThunk,
  revokeGovBroadcastThunk,
  approveGovBroadcastThunk,
  rejectGovBroadcastThunk,
  fetchGovAnalyticsThunk,
  fetchGovLiveTrackingThunk,
  fetchGovTrackingRoutesThunk,
} from '../../thunks/government/government.thunks.js';

export {
  fetchGovCampaignsThunk,
  fetchGovCampaignByIdThunk,
  createGovCampaignThunk,
  updateGovCampaignThunk,
  deleteGovCampaignThunk,
  approveGovCampaignThunk,
  rejectGovCampaignThunk,
  startGovCampaignThunk,
  stopGovCampaignThunk,
  endGovCampaignThunk,
  verifyGovCampaignThunk,
  fetchGovMqttStatusThunk,
  shareGovPaymentLinkThunk,
  recordGovOfflinePaymentThunk,
  fetchGovEmergencyBroadcastsThunk,
  fetchGovEmergencyBroadcastByIdThunk,
  createGovBroadcastThunk,
  updateGovBroadcastThunk,
  deleteGovBroadcastThunk,
  revokeGovBroadcastThunk,
  approveGovBroadcastThunk,
  rejectGovBroadcastThunk,
  fetchGovAnalyticsThunk,
  fetchGovLiveTrackingThunk,
  fetchGovTrackingRoutesThunk,
};

const initialState = {
  campaigns: [],
  currentCampaign: null,
  broadcasts: [],
  currentBroadcast: null,
  analytics: null,
  liveTracking: null,
  trackingRoutes: [],
  trackingLoading: false,
  mqttStatus: null,
  meta: null,
  broadcastsMeta: null,
  loading: false,
  error: null,
};

const governmentSlice = createSlice({
  name: 'government',
  initialState,
  reducers: {
    clearCurrentGovCampaign: (state) => {
      state.currentCampaign = null;
    },
    clearCurrentGovBroadcast: (state) => {
      state.currentBroadcast = null;
    },
    clearGovError: (state) => {
      state.error = null;
    },
  },
  extraReducers: (builder) => {
    builder
      // Fetch Campaigns
      .addCase(fetchGovCampaignsThunk.pending, (state) => {
        state.loading = true;
        state.error = null;
      })
      .addCase(fetchGovCampaignsThunk.fulfilled, (state, action) => {
        state.loading = false;
        state.campaigns = action.payload.items || action.payload.rows || action.payload || [];
        state.meta = action.payload.meta || null;
      })
      .addCase(fetchGovCampaignsThunk.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload;
      })
      // Fetch Campaign By ID
      .addCase(fetchGovCampaignByIdThunk.pending, (state) => {
        state.loading = true;
      })
      .addCase(fetchGovCampaignByIdThunk.fulfilled, (state, action) => {
        state.loading = false;
        state.currentCampaign = action.payload;
      })
      .addCase(fetchGovCampaignByIdThunk.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload;
      })
      // Create Campaign
      .addCase(createGovCampaignThunk.pending, (state) => {
        state.loading = true;
      })
      .addCase(createGovCampaignThunk.fulfilled, (state, action) => {
        state.loading = false;
        state.campaigns.unshift(action.payload);
      })
      .addCase(createGovCampaignThunk.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload;
      })
      // Approve / Reject / Update Campaign
      .addCase(approveGovCampaignThunk.fulfilled, (state, action) => {
        const idx = state.campaigns.findIndex((c) => c.id === action.payload.id);
        if (idx !== -1) state.campaigns[idx] = action.payload;
        if (state.currentCampaign?.id === action.payload.id) state.currentCampaign = action.payload;
      })
      .addCase(rejectGovCampaignThunk.fulfilled, (state, action) => {
        const idx = state.campaigns.findIndex((c) => c.id === action.payload.id);
        if (idx !== -1) state.campaigns[idx] = action.payload;
        if (state.currentCampaign?.id === action.payload.id) state.currentCampaign = action.payload;
      })
      .addCase(updateGovCampaignThunk.fulfilled, (state, action) => {
        const idx = state.campaigns.findIndex((c) => c.id === action.payload.id);
        if (idx !== -1) state.campaigns[idx] = action.payload;
        if (state.currentCampaign?.id === action.payload.id) state.currentCampaign = action.payload;
      })
      .addCase(startGovCampaignThunk.fulfilled, (state, action) => {
        const idx = state.campaigns.findIndex((c) => c.id === action.payload.id);
        if (idx !== -1) state.campaigns[idx] = action.payload;
        if (state.currentCampaign?.id === action.payload.id) state.currentCampaign = action.payload;
      })
      .addCase(stopGovCampaignThunk.fulfilled, (state, action) => {
        const idx = state.campaigns.findIndex((c) => c.id === action.payload.id);
        if (idx !== -1) state.campaigns[idx] = action.payload;
        if (state.currentCampaign?.id === action.payload.id) state.currentCampaign = action.payload;
      })
      .addCase(endGovCampaignThunk.fulfilled, (state, action) => {
        const idx = state.campaigns.findIndex((c) => c.id === action.payload.id);
        if (idx !== -1) state.campaigns[idx] = action.payload;
        if (state.currentCampaign?.id === action.payload.id) state.currentCampaign = action.payload;
      })
      .addCase(verifyGovCampaignThunk.fulfilled, (state, action) => {
        const idx = state.campaigns.findIndex((c) => c.id === action.payload.id);
        if (idx !== -1) state.campaigns[idx] = action.payload;
        if (state.currentCampaign?.id === action.payload.id) state.currentCampaign = action.payload;
      })
      .addCase(recordGovOfflinePaymentThunk.fulfilled, (state, action) => {
        const idx = state.campaigns.findIndex((c) => c.id === action.payload.id);
        if (idx !== -1) state.campaigns[idx] = action.payload;
        if (state.currentCampaign?.id === action.payload.id) state.currentCampaign = action.payload;
      })
      .addCase(fetchGovMqttStatusThunk.fulfilled, (state, action) => {
        state.mqttStatus = action.payload;
      })
      // Fetch Emergency Broadcasts
      .addCase(fetchGovEmergencyBroadcastsThunk.pending, (state) => {
        state.loading = true;
      })
      .addCase(fetchGovEmergencyBroadcastsThunk.fulfilled, (state, action) => {
        state.loading = false;
        state.broadcasts = action.payload.items || action.payload.rows || action.payload || [];
        state.broadcastsMeta = action.payload.meta || null;
      })
      .addCase(fetchGovEmergencyBroadcastsThunk.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload;
      })
      // Fetch Broadcast By ID
      .addCase(fetchGovEmergencyBroadcastByIdThunk.pending, (state) => {
        state.loading = true;
      })
      .addCase(fetchGovEmergencyBroadcastByIdThunk.fulfilled, (state, action) => {
        state.loading = false;
        state.currentBroadcast = action.payload;
      })
      .addCase(fetchGovEmergencyBroadcastByIdThunk.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload;
      })
      // Create Broadcast
      .addCase(createGovBroadcastThunk.fulfilled, (state, action) => {
        state.loading = false;
        if (action.payload && action.payload.id) {
          const exists = state.broadcasts.some((b) => b.id === action.payload.id);
          if (!exists) {
            state.broadcasts.unshift(action.payload);
          }
        }
      })
      // Delete Broadcast
      .addCase(deleteGovBroadcastThunk.fulfilled, (state, action) => {
        state.loading = false;
        const id = action.meta?.arg;
        state.broadcasts = state.broadcasts.filter((b) => b.id !== id);
        if (state.currentBroadcast?.id === id) {
          state.currentBroadcast = null;
        }
      })
      // Update Broadcast
      .addCase(updateGovBroadcastThunk.fulfilled, (state, action) => {
        state.loading = false;
        state.currentBroadcast = action.payload;
        const id = action.payload?.id;
        if (id) {
          const idx = state.broadcasts.findIndex((b) => b.id === id);
          if (idx !== -1) {
            state.broadcasts[idx] = action.payload;
          }
        }
      })
      // Revoke Broadcast
      .addCase(revokeGovBroadcastThunk.fulfilled, (state, action) => {
        state.loading = false;
        const id = action.meta?.arg;
        const idx = state.broadcasts.findIndex((b) => b.id === id);
        if (idx !== -1) {
          state.broadcasts[idx] = { ...state.broadcasts[idx], active: false, status: 'revoked' };
        }
        if (state.currentBroadcast?.id === id) {
          state.currentBroadcast = { ...state.currentBroadcast, active: false, status: 'revoked' };
        }
      })
      // Approve Broadcast
      .addCase(approveGovBroadcastThunk.fulfilled, (state, action) => {
        state.loading = false;
        const id = action.meta?.arg;
        const idx = state.broadcasts.findIndex((b) => b.id === id);
        if (idx !== -1) {
          state.broadcasts[idx] = { ...state.broadcasts[idx], active: true, status: 'approved' };
        }
        if (state.currentBroadcast?.id === id) {
          state.currentBroadcast = { ...state.currentBroadcast, active: true, status: 'approved' };
        }
      })
      // Reject Broadcast
      .addCase(rejectGovBroadcastThunk.fulfilled, (state, action) => {
        state.loading = false;
        const id = action.meta?.arg?.id;
        const idx = state.broadcasts.findIndex((b) => b.id === id);
        if (idx !== -1) {
          state.broadcasts[idx] = { ...state.broadcasts[idx], active: false, status: 'rejected' };
        }
        if (state.currentBroadcast?.id === id) {
          state.currentBroadcast = { ...state.currentBroadcast, active: false, status: 'rejected' };
        }
      })
      // Fetch Agency Analytics
      .addCase(fetchGovAnalyticsThunk.pending, (state) => {
        state.loading = true;
      })
      .addCase(fetchGovAnalyticsThunk.fulfilled, (state, action) => {
        state.loading = false;
        state.analytics = action.payload;
      })
      .addCase(fetchGovAnalyticsThunk.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload;
      })
      // Fetch Live Tracking
      .addCase(fetchGovLiveTrackingThunk.pending, (state) => {
        state.trackingLoading = true;
      })
      .addCase(fetchGovLiveTrackingThunk.fulfilled, (state, action) => {
        state.trackingLoading = false;
        state.liveTracking = action.payload;
      })
      .addCase(fetchGovLiveTrackingThunk.rejected, (state, action) => {
        state.trackingLoading = false;
        state.error = action.payload;
      })
      // Fetch Tracking Routes
      .addCase(fetchGovTrackingRoutesThunk.fulfilled, (state, action) => {
        state.trackingRoutes = Array.isArray(action.payload) ? action.payload : [];
      });
  },
});

export const { clearCurrentGovCampaign, clearCurrentGovBroadcast, clearGovError } = governmentSlice.actions;
export default governmentSlice.reducer;

const selectGovState = (state) => state.government || state.governmentRole || {};
export const selectGovCampaigns = (state) => selectGovState(state).campaigns || [];
export const selectGovCurrentCampaign = (state) => selectGovState(state).currentCampaign;
export const selectGovBroadcasts = (state) => selectGovState(state).broadcasts || [];
export const selectGovCurrentBroadcast = (state) => selectGovState(state).currentBroadcast;
export const selectGovAnalytics = (state) => selectGovState(state).analytics;
export const selectGovLiveTracking = (state) => selectGovState(state).liveTracking;
export const selectGovTrackingRoutes = (state) => selectGovState(state).trackingRoutes || [];
export const selectGovTrackingLoading = (state) => selectGovState(state).trackingLoading || false;
export const selectGovMeta = (state) => selectGovState(state).meta;
export const selectGovBroadcastsMeta = (state) => selectGovState(state).broadcastsMeta;
export const selectGovLoading = (state) => selectGovState(state).loading || false;
export const selectGovError = (state) => selectGovState(state).error;
export const selectGovMqttStatus = (state) => selectGovState(state).mqttStatus;
