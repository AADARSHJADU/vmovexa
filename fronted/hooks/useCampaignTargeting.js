import { useCallback } from 'react';
import { useAppDispatch, useAppSelector } from '../store/hooks';
import { searchCampaignLocation, previewCampaignTargeting, checkCampaignGeoAvailability, fetchCampaignLocations } from '../store/thunks/campaignTargeting.thunks';
export function useCampaignTargeting() {
  const dispatch = useAppDispatch();
  const state = useAppSelector((s) => s.campaignTargeting);
  return { ...state,
    searchLocation: useCallback((q) => dispatch(searchCampaignLocation(q)).unwrap(), [dispatch]),
    previewTargeting: useCallback((data) => dispatch(previewCampaignTargeting(data)).unwrap(), [dispatch]),
    checkAvailability: useCallback((data) => dispatch(checkCampaignGeoAvailability(data)).unwrap(), [dispatch]),
    loadLocations: useCallback((id) => dispatch(fetchCampaignLocations(id)).unwrap(), [dispatch]),
  };
}
