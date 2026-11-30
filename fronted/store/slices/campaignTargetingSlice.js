import { createSlice } from '@reduxjs/toolkit';
import { searchCampaignLocation, previewCampaignTargeting, checkCampaignGeoAvailability, fetchCampaignLocations } from '../thunks/campaignTargeting.thunks';
const initialState = { search: null, preview: null, availability: null, locations: null, pending: {}, requests: {} };
const slice = createSlice({ name: 'campaignTargeting', initialState, reducers: { clearTargeting: () => initialState }, extraReducers: (builder) => {
  for (const [name, thunk] of Object.entries({ search: searchCampaignLocation, preview: previewCampaignTargeting, availability: checkCampaignGeoAvailability, locations: fetchCampaignLocations })) {
    builder.addCase(thunk.pending, (s, a) => { s.pending[name] = true; s.requests[name] = a.meta.requestId; });
    builder.addCase(thunk.fulfilled, (s, a) => { if (s.requests[name] !== a.meta.requestId) return; s.pending[name] = false; s[name] = a.payload; });
    builder.addCase(thunk.rejected, (s, a) => { if (s.requests[name] !== a.meta.requestId) return; s.pending[name] = false; s[name] = null; });
  }
} });
export const { clearTargeting } = slice.actions;
export default slice.reducer;
