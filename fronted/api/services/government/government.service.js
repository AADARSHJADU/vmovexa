import { apiClient } from '../../client.js';
import { ENDPOINTS } from '../../endpoints.js';
import { unwrap, normalizeError } from '../../../utils/apiResponse.js';

async function call(promise) {
  try { return unwrap((await promise).data); }
  catch (err) { throw normalizeError(err); }
}

const sanitizeGeofences = (geofences) =>
  (Array.isArray(geofences) ? geofences : []).map((f) => ({
    label: String(f?.label ?? '').slice(0, 200),
    address: String(f?.address ?? '').slice(0, 500),
    latitude: Number(f?.latitude),
    longitude: Number(f?.longitude),
    radius_m: Math.round(Number(f?.radius_m)),
  }));

const sanitizeEmergencyMedia = (media) =>
  (Array.isArray(media) ? media : []).map((m) => ({
    mediaUrl: m.mediaUrl,
    mediaType: m.mediaType,
    ...(m.name !== undefined ? { name: String(m.name).slice(0, 255) } : {}),
    displayDurationSec: Math.round(Number(m.displayDurationSec) || 15),
  }));

/** Build a backend-valid emergency payload (geofences instead of legacy targets). */
const buildEmergencyPayload = (data = {}, { partial = false } = {}) => {
  const hasScope = data.targetScope !== undefined || data.target_scope !== undefined;
  const rawScope = data.targetScope || data.target_scope || 'all';
  const targetScope = rawScope === 'geofence' ? 'geofence' : 'all';

  const payload = {
    ...(data.title !== undefined || data.headline !== undefined || !partial
      ? {
          title: data.title || data.headline,
          headline: data.headline || data.title,
        }
      : {}),
    ...(data.message !== undefined || data.bodyText !== undefined || data.body_text !== undefined
      ? {
          message: data.message || data.bodyText || data.body_text,
          bodyText: data.bodyText || data.message || data.body_text,
        }
      : {}),
    ...(data.authority !== undefined || !partial
      ? { authority: data.authority || 'Department of Public Safety' }
      : {}),
    ...(data.severity !== undefined || !partial
      ? { severity: String(data.severity || 'high').toLowerCase() }
      : {}),
    ...(hasScope || !partial
      ? {
          targetScope,
          geofences: targetScope === 'geofence' ? sanitizeGeofences(data.geofences) : [],
        }
      : data.geofences !== undefined
        ? { geofences: sanitizeGeofences(data.geofences) }
        : {}),
    ...(data.targetArea !== undefined || data.target_area !== undefined || !partial
      ? { targetArea: data.targetArea ?? data.target_area ?? null }
      : {}),
    ...(data.tickerText !== undefined || data.ticker_text !== undefined || data.message !== undefined || !partial
      ? { tickerText: data.tickerText ?? data.ticker_text ?? data.message ?? null }
      : {}),
    ...(data.emergencyNumber !== undefined || data.emergency_number !== undefined || !partial
      ? { emergencyNumber: data.emergencyNumber ?? data.emergency_number ?? null }
      : {}),
    ...(Array.isArray(data.media) ? { media: sanitizeEmergencyMedia(data.media) } : {}),
    ...(data.mediaUrl !== undefined || data.media_url !== undefined || !partial
      ? { mediaUrl: data.mediaUrl || data.media_url || null }
      : {}),
    ...(data.mediaType !== undefined || data.media_type !== undefined || !partial
      ? { mediaType: data.mediaType || data.media_type || null }
      : {}),
    ...(data.pushNotification !== undefined || data.push_notification !== undefined || !partial
      ? {
          pushNotification:
            typeof data.pushNotification === 'boolean'
              ? data.pushNotification
              : typeof data.push_notification === 'boolean'
                ? data.push_notification
                : true,
        }
      : {}),
    ...(data.sirenSound !== undefined || data.siren_sound !== undefined || !partial
      ? { sirenSound: !!(data.sirenSound || data.siren_sound) }
      : {}),
    ...(data.audioChime !== undefined || data.audio_chime_enabled !== undefined || !partial
      ? { audioChime: !!(data.audioChime || data.audio_chime_enabled) }
      : {}),
    ...(data.autoExpireMinutes !== undefined || data.durationHours !== undefined || !partial
      ? {
          autoExpireMinutes:
            data.autoExpireMinutes || (data.durationHours ? Number(data.durationHours) * 60 : 120),
        }
      : {}),
  };

  return payload;
};

export const governmentService = {
  // Campaign management (ownerType='government')
  getCampaigns: (params = {}) => call(apiClient.get(ENDPOINTS.CAMPAIGNS.LIST, { params: { ownerType: 'government', ...params } })),
  getCampaign: (id) => call(apiClient.get(ENDPOINTS.CAMPAIGNS.ONE(id))),
  createCampaign: (data) => {
    const payload = {
      ...data,
      owner_type: 'government',
      ownerType: 'government',
      title: data.name || data.title,
      description: data.description || null,
      priority: (data.priority || 'Normal').toLowerCase(),
      activeDays: data.activeDays || data.active_days || ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      broadcastStartTime: data.broadcastStartTime || data.broadcast_start_time || '08:00',
      broadcastEndTime: data.broadcastEndTime || data.broadcast_end_time || '20:00',
      mediaUrl: data.videoUrl || data.video_url || data.mediaUrl || data.media_url,
      contentType: data.contentType || data.mediaType || 'video',
      targets: data.targets || (data.targetCities ? data.targetCities.map((city) => ({ city, displayType: 'main' })) : []),
    };
    return call(apiClient.post(ENDPOINTS.CAMPAIGNS.LIST, payload));
  },
  updateCampaign: (id, data) => call(apiClient.put(ENDPOINTS.CAMPAIGNS.ONE(id), data)),
  deleteCampaign: (id) => call(apiClient.delete(ENDPOINTS.CAMPAIGNS.ONE(id))),
  submitCampaign: (id) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.SUBMIT(id))),
  approveCampaign: (id) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.APPROVE(id))),
  rejectCampaign: (id, reason) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.REJECT(id), { reason })),
  startCampaign: (id) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.START(id))),
  stopCampaign: (id) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.STOP(id))),
  endCampaign: (id) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.END(id))),
  verifyCampaign: (id) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.VERIFY(id))),
  getMqttStatus: () => call(apiClient.get(ENDPOINTS.CAMPAIGNS.MQTT_STATUS)),
  sharePaymentLink: (id, data) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.SHARE_PAYMENT(id), data)),
  recordOfflinePayment: (id, data) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.RECORD_OFFLINE_PAYMENT(id), data)),

  // Emergency broadcasts
  getEmergencyBroadcasts: (params) => call(apiClient.get(ENDPOINTS.CAMPAIGNS.EMERGENCY, { params })),
  getEmergencyBroadcast: (id) => call(apiClient.get(ENDPOINTS.CAMPAIGNS.EMERGENCY_ONE(id))),
  createEmergencyBroadcast: (data) =>
    call(apiClient.post(ENDPOINTS.CAMPAIGNS.EMERGENCY, buildEmergencyPayload(data))),
  updateEmergencyBroadcast: (id, data) =>
    call(apiClient.patch(ENDPOINTS.CAMPAIGNS.EMERGENCY_ONE(id), buildEmergencyPayload(data, { partial: true }))),
  deleteEmergencyBroadcast: (id) => call(apiClient.delete(ENDPOINTS.CAMPAIGNS.EMERGENCY_ONE(id))),
  approveEmergencyBroadcast: (id) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.EMERGENCY_APPROVE(id))),
  rejectEmergencyBroadcast: (id, reason) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.EMERGENCY_REJECT(id), { reason })),
  revokeEmergencyBroadcast: (id) => call(apiClient.post(ENDPOINTS.CAMPAIGNS.EMERGENCY_REVOKE(id))),

  // Agency Analytics
  getAgencyAnalytics: (params = {}) => call(apiClient.get(ENDPOINTS.CAMPAIGNS.GOV_ANALYTICS, { params })),

  // Live transit tracking (real vehicles + GPS)
  getLiveTracking: (params) => call(apiClient.get(ENDPOINTS.CAMPAIGNS.TRACKING_LIVE, { params })),
  getTrackingRoutes: () => call(apiClient.get(ENDPOINTS.CAMPAIGNS.TRACKING_ROUTES)),
};

export default governmentService;
