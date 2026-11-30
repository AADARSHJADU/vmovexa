const asId = (value) => (value === null || value === undefined || value === '' ? null : String(value));

/**
 * Keep the route-first UI, but submit one campaign target per fleet operator.
 * A route may legitimately contain vehicles operated by different fleets, while
 * the backend requires every vehicle in a target to belong to target.fleet_id.
 */
export const buildFleetScopedCampaignTargets = (selectedTargets = [], transitRoutes = []) => {
  return selectedTargets.flatMap((target) => {
    const selectedVehicleIds = Array.isArray(target.vehicleIds) ? target.vehicleIds : [];
    const route = transitRoutes.find((candidate) =>
      asId(candidate.id) === asId(target.routeId)
      || (candidate.routeKey && target.routeKey && candidate.routeKey === target.routeKey)
    );

    if (!route || selectedVehicleIds.length === 0) {
      return [{
        organizationId: target.organizationId || undefined,
        fleet_name: target.fleetName,
        route_id: target.routeId,
        vehicle_ids: selectedVehicleIds,
        screen_ids: target.screenIds || [],
        fleet_id: target.fleetId || undefined,
        screens_per_vehicle: target.screensPerVehicle || 1,
        screens_count: Number(target.totalScreens) || (target.screenIds || []).length || 0,
        vehicles_count: Number(target.vehicleCount) || selectedVehicleIds.length || 0,
        city: target.city || 'Transit Network',
      }];
    }

    const vehiclesById = new Map((route.vehicles || []).map((vehicle) => [asId(vehicle.id), vehicle]));
    const selectedScreenIds = new Set((target.screenIds || []).map(asId));
    const groups = new Map();

    selectedVehicleIds.forEach((vehicleId) => {
      const vehicle = vehiclesById.get(asId(vehicleId));
      const fleetId = vehicle?.fleetId || vehicle?.fleet_id || target.fleetId || null;
      const groupKey = asId(fleetId) || 'unscoped';
      if (!groups.has(groupKey)) {
        groups.set(groupKey, {
          fleetId,
          fleetName: vehicle?.fleetName || target.fleetName,
          organizationId: vehicle?.organizationId || target.organizationId,
          vehicleIds: [],
          screenIds: [],
          screensCount: 0,
        });
      }

      const group = groups.get(groupKey);
      group.vehicleIds.push(vehicleId);
      group.screensCount += Math.max(Number(vehicle?.displaysCount) || 0, Number(target.screensPerVehicle) || 1);
      (vehicle?.screens || []).forEach((screen) => {
        if (selectedScreenIds.has(asId(screen.id))) group.screenIds.push(screen.id);
      });
    });

    return Array.from(groups.values()).map((group) => ({
      organizationId: group.organizationId || undefined,
      fleet_name: group.fleetName,
      route_id: target.routeId,
      vehicle_ids: group.vehicleIds,
      screen_ids: group.screenIds,
      fleet_id: group.fleetId || undefined,
      screens_per_vehicle: target.screensPerVehicle || 1,
      screens_count: group.screenIds.length || group.screensCount,
      vehicles_count: group.vehicleIds.length,
      city: target.city || 'Transit Network',
    }));
  });
};
