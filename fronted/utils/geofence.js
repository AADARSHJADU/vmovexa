/** Validate a single circular geofence object (100m to 50km radius). */
export const validGeofence = (f) =>
  f?.latitude != null && f?.longitude != null &&
  String(f.latitude).trim() !== '' && String(f.longitude).trim() !== '' &&
  Number.isFinite(Number(f?.latitude)) &&
  Math.abs(Number(f.latitude)) <= 90 &&
  Number.isFinite(Number(f?.longitude)) &&
  Math.abs(Number(f.longitude)) <= 180 &&
  Number.isInteger(Number(f?.radius_m)) && Number(f?.radius_m) >= 100 &&
  Number(f?.radius_m) <= 50000;
