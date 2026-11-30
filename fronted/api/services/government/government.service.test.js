import { describe, it, expect, vi, beforeEach } from 'vitest';
import { apiClient } from '../../client';
import { governmentService } from './government.service';

vi.mock('../../client', () => ({ apiClient: { post: vi.fn(), patch: vi.fn() } }));

describe('emergency submission', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('sends every creative, its duration and the emergency number to the backend', async () => {
    const media = [
      { mediaUrl: '/uploads/first.jpg', mediaType: 'image', displayDurationSec: 9 },
      { mediaUrl: '/uploads/second.mp4', mediaType: 'video', displayDurationSec: 5 },
      { mediaUrl: '/uploads/third.pdf', mediaType: 'pdf', displayDurationSec: 20 },
    ];
    apiClient.post.mockResolvedValue({ data: { data: { id: 3, media } } });
    await governmentService.createEmergencyBroadcast({ headline: 'Alert', media, emergencyNumber: '112' });
    const sentPayload = apiClient.post.mock.calls[0][1];
    expect(apiClient.post).toHaveBeenCalledWith(expect.any(String), expect.objectContaining({
      media,
      emergencyNumber: '112',
      targetScope: 'all',
      geofences: [],
    }));
    expect(sentPayload).not.toHaveProperty('targets');
  });

  it('forwards sanitized geofences and omits disallowed targets for location-based emergency alerts', async () => {
    apiClient.post.mockResolvedValue({ data: { data: { id: 4 } } });
    await governmentService.createEmergencyBroadcast({
      headline: 'Vijay Nagar Alert',
      targetScope: 'geofence',
      geofences: [
        {
          id: 99,
          label: 'Vijay Nagar Square',
          address: 'Vijay Nagar, Indore',
          latitude: '22.7533',
          longitude: '75.8937',
          radius_m: 10000.4,
        },
      ],
      targets: [{ routeId: 1 }],
      media: [{ mediaUrl: 'https://api.vmovexa.com/uploads/emergency/alert.png', mediaType: 'image', name: 'alert.png', displayDurationSec: 15, extraUiField: 'ignored' }],
    });

    const sentPayload = apiClient.post.mock.calls[0][1];
    expect(sentPayload).not.toHaveProperty('targets');
    expect(sentPayload.targetScope).toBe('geofence');
    expect(sentPayload.geofences).toEqual([
      {
        label: 'Vijay Nagar Square',
        address: 'Vijay Nagar, Indore',
        latitude: 22.7533,
        longitude: 75.8937,
        radius_m: 10000,
      },
    ]);
    expect(sentPayload.media).toEqual([
      {
        mediaUrl: 'https://api.vmovexa.com/uploads/emergency/alert.png',
        mediaType: 'image',
        name: 'alert.png',
        displayDurationSec: 15,
      },
    ]);
  });

  it('sanitizes geofences and omits targets on updateEmergencyBroadcast', async () => {
    apiClient.patch.mockResolvedValue({ data: { data: { id: 4 } } });
    await governmentService.updateEmergencyBroadcast(4, {
      headline: 'Updated Geofence Alert',
      targetScope: 'geofence',
      geofences: [{ extra: 'drop', label: 'Square', address: '', latitude: 22.7, longitude: 75.8, radius_m: 5000 }],
      targets: [],
    });

    const sentPayload = apiClient.patch.mock.calls[0][1];
    expect(sentPayload).not.toHaveProperty('targets');
    expect(sentPayload.geofences).toEqual([
      { label: 'Square', address: '', latitude: 22.7, longitude: 75.8, radius_m: 5000 },
    ]);
  });
});
