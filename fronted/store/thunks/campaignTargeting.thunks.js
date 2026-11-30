import { createAsyncThunk } from '@reduxjs/toolkit';
import { campaignTargetingService } from '../../api/services/campaignTargeting.service';
import { normalizeError } from '../../utils/apiResponse';
const task = (name) => createAsyncThunk(`campaignTargeting/${name}`, async (arg, { rejectWithValue }) => {
  try { return await campaignTargetingService[name](arg); }
  catch (error) { return rejectWithValue(normalizeError(error)); }
});
export const searchCampaignLocation = task('search');
export const previewCampaignTargeting = task('preview');
export const checkCampaignGeoAvailability = task('availability');
export const fetchCampaignLocations = task('locations');
