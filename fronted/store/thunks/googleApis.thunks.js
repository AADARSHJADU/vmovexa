import { createAsyncThunk } from '@reduxjs/toolkit';
import { googleApisService } from '../../api/services/googleApis.service';
import { normalizeError, unwrap } from '../../utils/apiResponse';

export const fetchGoogleApiSettingsThunk = createAsyncThunk(
  'googleApis/fetchSettings',
  async (_, { rejectWithValue }) => {
    try {
      const res = await googleApisService.getSettings();
      return res.data;
    } catch (err) {
      return rejectWithValue(normalizeError(err));
    }
  }
);

export const updateGoogleApiSettingsThunk = createAsyncThunk(
  'googleApis/updateSettings',
  async (payload, { rejectWithValue }) => {
    try {
      const res = await googleApisService.updateSettings(payload);
      return res.data;
    } catch (err) {
      return rejectWithValue(normalizeError(err));
    }
  }
);

export const testGoogleApisThunk = createAsyncThunk(
  'googleApis/testApis',
  async (apiKey, { rejectWithValue }) => {
    try {
      const res = await googleApisService.testApis(apiKey);
      return res.data;
    } catch (err) {
      return rejectWithValue(normalizeError(err));
    }
  }
);

export const searchPlacesThunk = createAsyncThunk(
  'googleApis/searchPlaces',
  async (query, { rejectWithValue }) => {
    try {
      const res = await googleApisService.demoPlaces({ query });
      return unwrap(res);
    } catch (err) {
      return rejectWithValue(normalizeError(err));
    }
  }
);

export const geocodeLocationThunk = createAsyncThunk(
  'googleApis/geocodeLocation',
  async (payload, { rejectWithValue }) => {
    try {
      const res = await googleApisService.demoGeocode(payload);
      return unwrap(res);
    } catch (err) {
      return rejectWithValue(normalizeError(err));
    }
  }
);

export const computeRouteThunk = createAsyncThunk(
  'googleApis/computeRoute',
  async (payload, { rejectWithValue }) => {
    try {
      const res = await googleApisService.demoRoutes(payload);
      return unwrap(res);
    } catch (err) {
      return rejectWithValue(normalizeError(err));
    }
  }
);
