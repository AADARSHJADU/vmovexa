import { apiClient } from '../client';
import { ENDPOINTS } from '../endpoints';
import { unwrap } from '../../utils/apiResponse';
import { googleApisService } from './googleApis.service';
export const campaignTargetingService = {
  search: async (query) => {
    const response = await googleApisService.demoPlaces({ query });
    return response?.data?.places || response?.places || [];
  },
  preview: async (data) => unwrap((await apiClient.post(ENDPOINTS.CAMPAIGNS.TARGETING_PREVIEW, data)).data),
  availability: async (data) => unwrap((await apiClient.post(ENDPOINTS.CAMPAIGNS.TARGETING_AVAILABILITY, data)).data),
  locations: async (id) => unwrap((await apiClient.get(ENDPOINTS.CAMPAIGNS.LOCATIONS(id))).data),
};
