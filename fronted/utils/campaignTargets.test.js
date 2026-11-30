import { describe, expect, it } from 'vitest';
import { buildFleetScopedCampaignTargets } from './campaignTargets';

describe('buildFleetScopedCampaignTargets', () => {
  it('splits selected vehicles on one route into their actual fleet targets', () => {
    const selectedTargets = [{
      routeId: 10,
      routeKey: 'route-10',
      routeName: 'Central Corridor',
      vehicleIds: [101, 102, 201],
      fleetId: 1,
      fleetName: 'Fleet A',
      screensPerVehicle: 1,
      city: 'Pune',
    }];
    const routes = [{
      id: 10,
      routeKey: 'route-10',
      vehicles: [
        { id: 101, fleetId: 1, fleetName: 'Fleet A', displaysCount: 2 },
        { id: 102, fleetId: 1, fleetName: 'Fleet A', displaysCount: 1 },
        { id: 201, fleetId: 2, fleetName: 'Fleet B', displaysCount: 3 },
      ],
    }];

    expect(buildFleetScopedCampaignTargets(selectedTargets, routes)).toEqual([
      expect.objectContaining({ fleet_id: 1, vehicle_ids: [101, 102], vehicles_count: 2, screens_count: 3 }),
      expect.objectContaining({ fleet_id: 2, vehicle_ids: [201], vehicles_count: 1, screens_count: 3 }),
    ]);
  });

  it('keeps a legacy target unchanged when route inventory is unavailable', () => {
    const result = buildFleetScopedCampaignTargets([{
      routeId: 10,
      vehicleIds: [101],
      fleetId: 1,
      fleetName: 'Fleet A',
      totalScreens: 2,
    }], []);

    expect(result).toEqual([
      expect.objectContaining({ fleet_id: 1, vehicle_ids: [101], screens_count: 2 }),
    ]);
  });
});
