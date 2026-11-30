// eslint-disable-next-line no-unused-vars
import React, { useState, useEffect, useRef, useCallback, useMemo } from 'react';
import { useLocation } from 'react-router-dom';
import toast from 'react-hot-toast';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { FleetIcons } from '../../components/FleetIcons';
import { RefreshButton } from '../../components/ui/RefreshButton';
import { ViewModeToggle } from '../../components/ui/ViewModeToggle';
import { Breadcrumb } from '../../components/ui/Breadcrumb';
import { Pagination } from '../../components/ui/Pagination';
import { useTranslation } from '../../hooks/useTranslation';
import { useGovernmentRole } from '../../hooks/government/useGovernmentRole';
import { useGoogleApis } from '../../hooks/useGoogleApis';
import { useVehicleTracking } from '../../hooks/fleet/useVehicleTracking';
import { decodePolyline } from '../../utils/polyline';
import {
  getBrowserPosition,
  parseLatLngInput,
  haversineDistanceKm,
  estimateEtaMinutes,
  formatEtaDuration,
} from '../../utils/geolocation';

const DEFAULT_MAP_CENTER = [23.0102, 75.8354];

const escapeHtml = (value) =>
  String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');

const getGoogleTileUrl = (style) => {
  switch (style) {
    case 'satellite':
      return 'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}';
    case 'traffic':
      return 'https://mt1.google.com/vt/lyrs=m,traffic&x={x}&y={y}&z={z}';
    case 'terrain':
      return 'https://mt1.google.com/vt/lyrs=p&x={x}&y={y}&z={z}';
    case 'roadmap':
    default:
      return 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}';
  }
};

const trackStatus = (t, s) =>
  ({
    All: t('common.all', 'All'),
    Broadcasting: t('gov.tracking.status_broadcasting', 'Broadcasting'),
    Standby: t('gov.tracking.status_standby', 'Standby'),
    Offline: t('common.offline', 'Offline'),
  })[s] || s;

const formatSignal = (signal, t) => {
  const s = String(signal || '').toLowerCase();
  if (s === 'no_fix' || s === 'no signal' || !s) {
    return { label: t('gov.tracking.signal_no_fix', 'No Fix'), color: 'text-slate-400 dark:text-zinc-500' };
  }
  if (s === 'good' || s === 'gps fix' || s === 'online') {
    return { label: t('technician.edge_setup.gps_fix', 'GPS Fix'), color: 'text-emerald-600 dark:text-emerald-400' };
  }
  return { label: String(signal).replace(/_/g, ' '), color: 'text-blue-600 dark:text-blue-400' };
};

const getStatusBadge = (status) => {
  switch (status) {
    case 'Broadcasting':
      return 'bg-emerald-50 dark:bg-emerald-950/50 text-emerald-700 dark:text-emerald-300 border-emerald-200 dark:border-emerald-800';
    case 'Standby':
      return 'bg-amber-50 dark:bg-amber-950/50 text-amber-700 dark:text-amber-300 border-amber-200 dark:border-amber-800';
    case 'Offline':
    default:
      return 'bg-zinc-100 dark:bg-zinc-800 text-zinc-700 dark:text-zinc-300 border-zinc-200 dark:border-zinc-700';
  }
};

export const GovLiveTrackingPage = () => {
  const { t } = useTranslation();
  const location = useLocation();
  const isSuperAdmin = location.pathname.startsWith('/superadmin');
  const basePath = isSuperAdmin ? '/superadmin/government' : '/government';

  const {
    liveTracking,
    trackingRoutes,
    trackingLoading,
    loadLiveTracking,
    loadTrackingRoutes,
  } = useGovernmentRole();

  const { searchPlaces, geocodeLocation, computeRoute } = useGoogleApis();

  const actionsRef = useRef({
    t,
    searchPlaces,
    geocodeLocation,
    computeRoute,
    loadLiveTracking,
    loadTrackingRoutes,
  });
  useEffect(() => {
    actionsRef.current = {
      t,
      searchPlaces,
      geocodeLocation,
      computeRoute,
      loadLiveTracking,
      loadTrackingRoutes,
    };
  });

  // Filter & Pagination States
  const [selectedRoute, setSelectedRoute] = useState('all');
  const [selectedStatus, setSelectedStatus] = useState('All');
  const [searchQuery, setSearchQuery] = useState('');
  const [vehicleSearchQuery, setVehicleSearchQuery] = useState('');
  const [debouncedSearch, setDebouncedSearch] = useState('');
  const [viewMode, setViewMode] = useState('card');
  const [currentPage, setCurrentPage] = useState(1);
  const [itemsPerPage, setItemsPerPage] = useState(6);

  // Map & Single-Bus Isolation State
  const [mapStyle, setMapStyle] = useState('roadmap');
  const [activeVehicleId, setActiveVehicleId] = useState(null);

  // User Current Location & ETA State
  const [locationInput, setLocationInput] = useState('');
  const [placeSuggestions, setPlaceSuggestions] = useState([]);
  const [searchingPlaces, setSearchingPlaces] = useState(false);
  const [locatingAuto, setLocatingAuto] = useState(false);
  const [locatingManual, setLocatingManual] = useState(false);
  const [isPickingOnMap, setIsPickingOnMap] = useState(false);
  const [userLocation, setUserLocation] = useState(null); // { lat, lng, label, source }
  const [etaLoading, setEtaLoading] = useState(false);
  const [etaInfo, setEtaInfo] = useState(null); // { distanceKm, distanceMeters, durationMinutes, formattedDuration, mode, assumedSpeedKmh, polylineCoords }
  const [etaRefreshSeed, setEtaRefreshSeed] = useState(0);

  // Map Refs
  const mapContainerRef = useRef(null);
  const mapInstanceRef = useRef(null);
  const tileLayerRef = useRef(null);
  const markersRef = useRef({});
  const userMarkerRef = useRef(null);
  const routePolylineRef = useRef(null);
  const lastFitKeyRef = useRef('');
  const skipNextAutocompleteRef = useRef(false);

  // Real-time vehicle positions via Socket.IO
  const selectedNumericVehicleId = useMemo(() => {
    if (!activeVehicleId) return null;
    const pool = [
      ...(Array.isArray(liveTracking?.vehicleOptions) ? liveTracking.vehicleOptions : []),
      ...(Array.isArray(liveTracking?.vehicles) ? liveTracking.vehicles : []),
      ...(Array.isArray(liveTracking?.mapPins) ? liveTracking.mapPins : []),
    ];
    const found = pool.find((v) => v.id === activeVehicleId);
    return found?.vehicleId || null;
  }, [activeVehicleId, liveTracking]);

  const { positions: socketPositions } = useVehicleTracking(selectedNumericVehicleId);

  // Debounce list search
  useEffect(() => {
    const handler = setTimeout(() => {
      setDebouncedSearch(searchQuery);
      setCurrentPage(1);
    }, 300);
    return () => clearTimeout(handler);
  }, [searchQuery]);

  // Fetch tracking telemetry & routes via RTK hook
  const fetchTracking = useCallback(() => {
    return actionsRef.current
      .loadLiveTracking({
        routeId: selectedRoute,
        status: selectedStatus,
        search: debouncedSearch,
        page: currentPage,
        limit: itemsPerPage,
      })
      .catch((err) => {
        toast.error(err?.message || actionsRef.current.t('gov.tracking.failed_to_load', 'Failed to load live tracking'));
      });
  }, [selectedRoute, selectedStatus, debouncedSearch, currentPage, itemsPerPage]);

  useEffect(() => {
    fetchTracking();
  }, [fetchTracking]);

  useEffect(() => {
    actionsRef.current.loadTrackingRoutes().catch(() => {});
  }, []);

  useEffect(() => {
    const interval = setInterval(() => {
      if (typeof document === 'undefined' || !document.hidden) {
        fetchTracking();
      }
    }, 15000);
    return () => clearInterval(interval);
  }, [fetchTracking]);

  // Merge API vehicle data with live Socket.IO GPS updates
  const applySocketPosition = useCallback(
    (vehicle) => {
      if (!vehicle) return vehicle;
      const livePos = socketPositions?.[vehicle.vehicleId];
      if (!livePos || livePos.lat == null || livePos.lng == null) return vehicle;
      const lat = Number(livePos.lat);
      const lng = Number(livePos.lng);
      if (!Number.isFinite(lat) || !Number.isFinite(lng)) return vehicle;
      const rawSpeed = livePos.speed != null ? Number(livePos.speed) : vehicle.speedKmh;
      const speedKmh = Number.isFinite(rawSpeed) ? Math.max(0, Math.round(rawSpeed)) : 0;
      return {
        ...vehicle,
        lat,
        lng,
        hasGps: true,
        speedKmh,
        speed: livePos.speed != null ? `${speedKmh} km/h` : vehicle.speed,
        signal: 'GPS Fix',
        lastTelemetryAt: livePos.at || vehicle.lastTelemetryAt,
      };
    },
    [socketPositions]
  );

  const rawVehicles = useMemo(
    () => (Array.isArray(liveTracking?.vehicles) ? liveTracking.vehicles : []),
    [liveTracking]
  );

  const vehicles = useMemo(
    () => rawVehicles.map(applySocketPosition),
    [rawVehicles, applySocketPosition]
  );

  const stats = useMemo(
    () => liveTracking?.stats || { total: 0, broadcasting: 0, standby: 0, offline: 0, withGps: 0 },
    [liveTracking]
  );

  const pagination = useMemo(
    () =>
      liveTracking?.pagination || {
        currentPage: 1,
        totalPages: 1,
        totalItems: vehicles.length,
        pageSize: itemsPerPage,
      },
    [liveTracking, vehicles.length, itemsPerPage]
  );

  const routes = Array.isArray(trackingRoutes) ? trackingRoutes : [];

  // Complete list of vehicles for the top selector (so vehicles without GPS or on other pages stay selectable)
  const vehicleOptions = useMemo(() => {
    const base =
      Array.isArray(liveTracking?.vehicleOptions) && liveTracking.vehicleOptions.length > 0
        ? liveTracking.vehicleOptions
        : (() => {
            const byId = new Map();
            (Array.isArray(liveTracking?.mapPins) ? liveTracking.mapPins : []).forEach((v) =>
              byId.set(v.id, v)
            );
            rawVehicles.forEach((v) => {
              if (!byId.has(v.id)) byId.set(v.id, v);
            });
            return Array.from(byId.values());
          })();
    return base.map(applySocketPosition);
  }, [liveTracking, rawVehicles, applySocketPosition]);

  const filteredVehicleOptions = useMemo(() => {
    const query = vehicleSearchQuery.trim().toLowerCase();
    if (!query) return vehicleOptions;

    return vehicleOptions.filter((vehicle) =>
      [vehicle.id, vehicle.vehicleNumber, vehicle.registrationNumber, vehicle.registration, vehicle.vehicleNo]
        .filter(Boolean)
        .some((value) => String(value).toLowerCase().includes(query))
    );
  }, [vehicleOptions, vehicleSearchQuery]);

  // All pins with valid GPS coordinates
  const allGpsPins = useMemo(() => {
    const sourcePins =
      Array.isArray(liveTracking?.mapPins) && liveTracking.mapPins.length > 0
        ? liveTracking.mapPins
        : rawVehicles.filter((v) => v.lat != null && v.lng != null);
    return sourcePins
      .map(applySocketPosition)
      .filter((v) => v.lat != null && v.lng != null && Number.isFinite(Number(v.lat)) && Number.isFinite(Number(v.lng)));
  }, [liveTracking, rawVehicles, applySocketPosition]);

  // When a vehicle number is selected above the map, show ONLY that bus on the map
  const visibleMapPins = useMemo(() => {
    if (!activeVehicleId) return allGpsPins;
    return allGpsPins.filter((v) => v.id === activeVehicleId);
  }, [allGpsPins, activeVehicleId]);

  const activeVehicle = useMemo(() => {
    if (!activeVehicleId) return null;
    return (
      allGpsPins.find((v) => v.id === activeVehicleId) ||
      vehicleOptions.find((v) => v.id === activeVehicleId) ||
      vehicles.find((v) => v.id === activeVehicleId) ||
      null
    );
  }, [activeVehicleId, allGpsPins, vehicleOptions, vehicles]);

  // Helper: reverse-geocode coordinates into a readable label via hook, fallback to OSM/coords
  const resolveReadableLabel = useCallback(
    async (lat, lng, fallbackLabel) => {
      try {
        const res = await actionsRef.current.geocodeLocation({ lat, lng });
        const addr = res?.firstMatch?.formatted_address || res?.results?.[0]?.formatted_address;
        if (addr) return addr;
      } catch {
        // Fallback to OpenStreetMap Nominatim when Google geocode fails
      }

      try {
        const resp = await fetch(
          `https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${lat}&lon=${lng}`,
          { headers: { Accept: 'application/json' } }
        );
        if (resp.ok) {
          const nom = await resp.json();
          if (nom?.display_name) return nom.display_name;
        }
      } catch {
        // Fallback to raw coordinate label when offline
      }

      return fallbackLabel;
    },
    []
  );

  // Set user current location consistently
  const applyUserLocation = useCallback((lat, lng, label, source) => {
    const numLat = Number(lat);
    const numLng = Number(lng);
    if (!Number.isFinite(numLat) || !Number.isFinite(numLng)) return;
    skipNextAutocompleteRef.current = true;
    setUserLocation({ lat: numLat, lng: numLng, label, source });
    setLocationInput(label);
    setPlaceSuggestions([]);
    setIsPickingOnMap(false);
    lastFitKeyRef.current = '';
  }, []);

  // Auto-fetch user current GPS from browser
  const handleAutoFetchLocation = async () => {
    setLocatingAuto(true);
    try {
      const pos = await getBrowserPosition({ enableHighAccuracy: true, timeout: 10000 });
      const lat = Number(pos.coords.latitude.toFixed(6));
      const lng = Number(pos.coords.longitude.toFixed(6));
      const fallbackLabel = `${lat.toFixed(5)}, ${lng.toFixed(5)}`;
      applyUserLocation(lat, lng, fallbackLabel, 'gps');
      toast.success(t('gov.tracking.gps_fetched', 'Current location detected'));

      const readable = await resolveReadableLabel(lat, lng, fallbackLabel);
      if (readable && readable !== fallbackLabel) {
        skipNextAutocompleteRef.current = true;
        setUserLocation((prev) =>
          prev && prev.lat === lat && prev.lng === lng ? { ...prev, label: readable } : prev
        );
        setLocationInput(readable);
      }
    } catch (err) {
      toast.error(
        err?.message ||
          t('gov.tracking.gps_permission_error', 'Could not detect location. Allow browser location or type address.')
      );
    } finally {
      setLocatingAuto(false);
    }
  };

  // Manual place autocomplete suggestions when typing 3+ chars (unless coordinates)
  useEffect(() => {
    if (skipNextAutocompleteRef.current) {
      skipNextAutocompleteRef.current = false;
      return undefined;
    }
    const q = locationInput.trim();
    if (q.length < 3 || parseLatLngInput(q)) {
      return undefined;
    }
    let cancelled = false;
    const timer = setTimeout(() => {
      setSearchingPlaces(true);
      actionsRef.current
        .searchPlaces(q)
        .then((res) => {
          if (!cancelled) {
            const list = Array.isArray(res?.places) ? res.places : [];
            setPlaceSuggestions(list.slice(0, 6));
          }
        })
        .catch(() => {
          if (!cancelled) setPlaceSuggestions([]);
        })
        .finally(() => {
          if (!cancelled) setSearchingPlaces(false);
        });
    }, 400);

    return () => {
      cancelled = true;
      clearTimeout(timer);
    };
  }, [locationInput]);

  // Apply manually entered address or lat/lng coordinates
  const handleManualLocationSubmit = async (e) => {
    if (e?.preventDefault) e.preventDefault();
    const q = locationInput.trim();
    if (!q) {
      toast.error(t('gov.tracking.enter_location', 'Enter an address, landmark, or lat, lng coordinates'));
      return;
    }

    const parsedCoords = parseLatLngInput(q);
    if (parsedCoords) {
      const coordLabel = `${parsedCoords.lat.toFixed(5)}, ${parsedCoords.lng.toFixed(5)}`;
      applyUserLocation(parsedCoords.lat, parsedCoords.lng, coordLabel, 'manual');
      const readable = await resolveReadableLabel(parsedCoords.lat, parsedCoords.lng, coordLabel);
      if (readable && readable !== coordLabel) {
        skipNextAutocompleteRef.current = true;
        setUserLocation((prev) =>
          prev && prev.lat === parsedCoords.lat && prev.lng === parsedCoords.lng ? { ...prev, label: readable } : prev
        );
        setLocationInput(readable);
      }
      return;
    }

    setLocatingManual(true);
    try {
      const res = await geocodeLocation({ address: q });
      const first = res?.firstMatch || res?.results?.[0];
      const geoLoc = first?.geometry?.location;
      if (geoLoc && geoLoc.lat != null && geoLoc.lng != null) {
        applyUserLocation(
          Number(geoLoc.lat),
          Number(geoLoc.lng),
          first.formatted_address || q,
          'manual'
        );
        return;
      }

      // Fallback: OpenStreetMap Nominatim forward search
      const nomResp = await fetch(
        `https://nominatim.openstreetmap.org/search?format=jsonv2&limit=1&q=${encodeURIComponent(q)}`,
        { headers: { Accept: 'application/json' } }
      );
      if (nomResp.ok) {
        const nomList = await nomResp.json();
        const hit = Array.isArray(nomList) ? nomList[0] : null;
        if (hit && hit.lat != null && hit.lon != null) {
          applyUserLocation(Number(hit.lat), Number(hit.lon), hit.display_name || q, 'manual');
          return;
        }
      }

      toast.error(t('gov.tracking.location_not_found', 'Location not found. Try a clearer name or lat, lng.'));
    } catch (err) {
      toast.error(err?.message || t('gov.tracking.location_not_found', 'Could not resolve location'));
    } finally {
      setLocatingManual(false);
    }
  };

  const handleSelectPlaceSuggestion = (place) => {
    const lat = place?.location?.latitude ?? place?.geometry?.location?.lat;
    const lng = place?.location?.longitude ?? place?.geometry?.location?.lng;
    if (lat == null || lng == null) return;
    const label = place?.displayName?.text || place?.formattedAddress || `${lat}, ${lng}`;
    applyUserLocation(lat, lng, label, 'place');
  };

  const handleClearUserLocation = () => {
    setUserLocation(null);
    setLocationInput('');
    setPlaceSuggestions([]);
    setEtaInfo(null);
    setIsPickingOnMap(false);
    lastFitKeyRef.current = '';
  };

  // Compute ETA & Distance whenever selected bus with GPS + userLocation exist
  const activeBusLat = activeVehicle?.lat != null && Number.isFinite(Number(activeVehicle.lat)) ? Number(activeVehicle.lat) : null;
  const activeBusLng = activeVehicle?.lng != null && Number.isFinite(Number(activeVehicle.lng)) ? Number(activeVehicle.lng) : null;
  const activeBusSpeedKmh = activeVehicle?.speedKmh ?? 0;
  const userLocLat = userLocation?.lat != null ? Number(userLocation.lat) : null;
  const userLocLng = userLocation?.lng != null ? Number(userLocation.lng) : null;
  const etaTargetKey =
    activeVehicle?.id && activeBusLat != null && activeBusLng != null && userLocLat != null && userLocLng != null
      ? `${activeVehicle.id}:${activeBusLat.toFixed(4)},${activeBusLng.toFixed(4)}->${userLocLat.toFixed(5)},${userLocLng.toFixed(5)}`
      : null;

  useEffect(() => {
    if (!etaTargetKey || activeBusLat == null || activeBusLng == null || userLocLat == null || userLocLng == null) {
      return undefined;
    }

    let cancelled = false;
    const busLat = activeBusLat;
    const busLng = activeBusLng;
    const userLat = userLocLat;
    const userLng = userLocLng;

    const buildFallbackEta = () => {
      const distKm = haversineDistanceKm(busLat, busLng, userLat, userLng);
      const distMeters = Math.round(distKm * 1000);
      const { durationMinutes, assumedSpeedKmh } = estimateEtaMinutes(distKm, activeBusSpeedKmh);
      return {
        key: etaTargetKey,
        mode: 'estimate',
        distanceKm: distKm.toFixed(1),
        distanceMeters: distMeters,
        durationMinutes,
        formattedDuration: formatEtaDuration(durationMinutes, distMeters),
        assumedSpeedKmh,
        polylineCoords: [
          [busLat, busLng],
          [userLat, userLng],
        ],
      };
    };

    const timer = setTimeout(async () => {
      setEtaLoading(true);
      try {
        const res = await actionsRef.current.computeRoute({
          origin: { lat: busLat, lng: busLng },
          destination: { lat: userLat, lng: userLng },
          travelMode: 'DRIVE',
        });
        if (cancelled) return;

        const distMeters = Number(res?.distanceMeters || 0);
        const durSeconds = Number(res?.durationSeconds || 0);
        const durMinutes = res?.durationMinutes != null ? Number(res.durationMinutes) : Math.round(durSeconds / 60);
        const decoded = res?.polyline ? decodePolyline(res.polyline) : [];

        if (distMeters > 0 || decoded.length > 1) {
          setEtaInfo({
            key: etaTargetKey,
            mode: 'google_routes',
            distanceKm: (distMeters / 1000).toFixed(1),
            distanceMeters: distMeters,
            durationMinutes: durMinutes,
            formattedDuration: formatEtaDuration(durMinutes, distMeters),
            assumedSpeedKmh: null,
            polylineCoords:
              decoded.length > 1
                ? decoded
                : [
                    [busLat, busLng],
                    [userLat, userLng],
                  ],
          });
        } else {
          setEtaInfo(buildFallbackEta());
        }
      } catch {
        if (!cancelled) setEtaInfo(buildFallbackEta());
      } finally {
        if (!cancelled) setEtaLoading(false);
      }
    }, 200);

    return () => {
      cancelled = true;
      clearTimeout(timer);
    };
  }, [etaTargetKey, activeBusLat, activeBusLng, activeBusSpeedKmh, userLocLat, userLocLng, etaRefreshSeed]);

  const activeEta = etaTargetKey && etaInfo?.key === etaTargetKey ? etaInfo : null;

  // 1. Initialize Leaflet Map once
  useEffect(() => {
    if (!mapContainerRef.current || mapInstanceRef.current) return undefined;

    const map = L.map(mapContainerRef.current, {
      center: DEFAULT_MAP_CENTER,
      zoom: 12,
      zoomControl: false,
      attributionControl: false,
    });

    const tileLayer = L.tileLayer(getGoogleTileUrl('roadmap'), {
      maxZoom: 20,
      subdomains: ['mt0', 'mt1', 'mt2', 'mt3'],
    }).addTo(map);

    tileLayerRef.current = tileLayer;
    mapInstanceRef.current = map;

    return () => {
      if (mapInstanceRef.current) {
        mapInstanceRef.current.remove();
        mapInstanceRef.current = null;
        tileLayerRef.current = null;
      }
    };
  }, []);

  // Invalidate map size after load
  useEffect(() => {
    const timer = setTimeout(() => {
      mapInstanceRef.current?.invalidateSize?.();
    }, 200);
    return () => clearTimeout(timer);
  }, [trackingLoading]);

  // Switch map tile layer
  useEffect(() => {
    tileLayerRef.current?.setUrl?.(getGoogleTileUrl(mapStyle));
  }, [mapStyle]);

  // Map click handler for Pick-on-Map current location selection
  useEffect(() => {
    const map = mapInstanceRef.current;
    if (!map || !map.on || !isPickingOnMap) return undefined;

    const onClick = async (e) => {
      const lat = Number(e.latlng.lat.toFixed(6));
      const lng = Number(e.latlng.lng.toFixed(6));
      const fallback = `${lat.toFixed(5)}, ${lng.toFixed(5)}`;
      applyUserLocation(lat, lng, fallback, 'map');
      toast.success(actionsRef.current.t('gov.tracking.location_pinned', 'Location pinned on map'));
      const readable = await resolveReadableLabel(lat, lng, fallback);
      if (readable && readable !== fallback) {
        skipNextAutocompleteRef.current = true;
        setUserLocation((prev) =>
          prev && prev.lat === lat && prev.lng === lng ? { ...prev, label: readable } : prev
        );
        setLocationInput(readable);
      }
    };

    map.on('click', onClick);
    return () => {
      map.off?.('click', onClick);
    };
  }, [isPickingOnMap, applyUserLocation, resolveReadableLabel]);

  // Sync Bus Markers + User Pin + Route Polyline on Leaflet Map
  useEffect(() => {
    const map = mapInstanceRef.current;
    if (!map) return;

    Object.values(markersRef.current).forEach((m) => m.remove());
    markersRef.current = {};

    if (userMarkerRef.current) {
      userMarkerRef.current.remove();
      userMarkerRef.current = null;
    }

    if (routePolylineRef.current) {
      routePolylineRef.current.remove();
      routePolylineRef.current = null;
    }

    // Add visible bus markers (only selected bus if activeVehicleId is set, else all buses with GPS)
    visibleMapPins.forEach((v) => {
      const isSelected = activeVehicleId === v.id;
      const markerColor =
        v.screenStatus === 'Broadcasting' ? '#10b981' : v.screenStatus === 'Standby' ? '#f59e0b' : '#64748b';

      const customIcon = L.divIcon({
        className: 'custom-vehicle-pin',
        html: `
          <div style="position: relative; display: flex; flex-direction: column; align-items: center; cursor: pointer;">
            <div style="position: relative; width: 30px; height: 30px; display: flex; align-items: center; justify-content: center;">
              <div style="position: absolute; width: 28px; height: 28px; background: ${markerColor}40; border-radius: 50%; animation: custom-pin-ping 1.6s cubic-bezier(0, 0, 0.2, 1) infinite;"></div>
              <div style="width: 18px; height: 18px; background: ${markerColor}; border: 2.5px solid #ffffff; border-radius: 50%; box-shadow: 0 2px 8px rgba(0,0,0,0.35); ${
                isSelected ? 'transform: scale(1.25); box-shadow: 0 0 12px ' + markerColor + ';' : ''
              }"></div>
            </div>
            <div style="background: rgba(15, 23, 42, 0.94); border: 1px solid rgba(255,255,255,0.22); padding: 2px 8px; border-radius: 6px; margin-top: 2px; box-shadow: 0 4px 12px rgba(0,0,0,0.25); white-space: nowrap;">
              <span style="font-size: 10px; font-weight: 800; font-family: monospace; color: #ffffff;">${escapeHtml(v.id)}</span>
              <span style="font-size: 9px; color: #94a3b8; margin-left: 4px;">${escapeHtml(v.speed)}</span>
            </div>
          </div>
        `,
        iconSize: [130, 52],
        iconAnchor: [65, 26],
      });

      const marker = L.marker([v.lat, v.lng], { icon: customIcon, zIndexOffset: isSelected ? 1000 : 100 }).addTo(map);
      marker.on('click', () => {
        setActiveVehicleId(v.id);
        lastFitKeyRef.current = '';
      });
      markersRef.current[v.id] = marker;
    });

    // Add user current location marker if set
    if (userLocation) {
      const userIcon = L.divIcon({
        className: 'custom-user-pin',
        html: `
          <div style="position: relative; display: flex; flex-direction: column; align-items: center;">
            <div style="width: 18px; height: 18px; background: #4f46e5; border: 3px solid #ffffff; border-radius: 50%; box-shadow: 0 2px 10px rgba(79, 70, 229, 0.55);"></div>
            <div style="background: #312e81; color: #ffffff; border: 1px solid rgba(255,255,255,0.3); padding: 2px 7px; border-radius: 6px; margin-top: 3px; font-size: 10px; font-weight: 700; white-space: nowrap; box-shadow: 0 3px 10px rgba(0,0,0,0.25);">
              You
            </div>
          </div>
        `,
        iconSize: [70, 42],
        iconAnchor: [35, 21],
      });

      userMarkerRef.current = L.marker([userLocation.lat, userLocation.lng], {
        icon: userIcon,
        zIndexOffset: 900,
      }).addTo(map);
    }

    // Draw route polyline between selected bus & current location
    if (activeVehicleId && activeVehicle?.lat != null && activeVehicle?.lng != null && userLocation && activeEta?.polylineCoords?.length > 1) {
      routePolylineRef.current = L.polyline(activeEta.polylineCoords, {
        color: activeEta.mode === 'google_routes' ? '#2563eb' : '#4f46e5',
        weight: 4.5,
        opacity: 0.9,
        dashArray: activeEta.mode === 'google_routes' ? null : '6, 8',
        lineCap: 'round',
        lineJoin: 'round',
      }).addTo(map);
    }

    // Smart auto-fit only when selection/points change cleanly
    const fitKey = [
      activeVehicleId || 'ALL',
      visibleMapPins.map((v) => `${v.id}:${Number(v.lat).toFixed(3)},${Number(v.lng).toFixed(3)}`).join('|'),
      userLocation ? `${userLocation.lat.toFixed(4)},${userLocation.lng.toFixed(4)}` : 'NO_USER',
      activeEta?.polylineCoords?.length || 0,
    ].join('::');

    if (lastFitKeyRef.current !== fitKey) {
      lastFitKeyRef.current = fitKey;
      const pts = visibleMapPins.map((v) => [v.lat, v.lng]);
      if (userLocation) pts.push([userLocation.lat, userLocation.lng]);
      if (activeEta?.polylineCoords?.length > 1 && activeVehicleId) {
        activeEta.polylineCoords.forEach((p) => pts.push(p));
      }

      if (pts.length === 1) {
        map.flyTo(pts[0], 14, { duration: 0.7 });
      } else if (pts.length > 1) {
        try {
          const bounds = L.latLngBounds(pts);
          map.fitBounds(bounds, { padding: [55, 55], maxZoom: 15 });
        } catch {
          // Ignore invalid map bounds during unmount
        }
      }
    }
  }, [visibleMapPins, activeVehicleId, activeVehicle, userLocation, activeEta, mapStyle]);

  const handleSelectVehicle = (vehicleIdOrEmpty) => {
    const nextId = vehicleIdOrEmpty ? String(vehicleIdOrEmpty) : null;
    setActiveVehicleId(nextId);
    lastFitKeyRef.current = '';
  };

  const handleRecenterMap = () => {
    const map = mapInstanceRef.current;
    if (!map) return;

    const pts = visibleMapPins.map((v) => [v.lat, v.lng]);
    if (userLocation) pts.push([userLocation.lat, userLocation.lng]);
    if (activeEta?.polylineCoords?.length > 1 && activeVehicleId) {
      activeEta.polylineCoords.forEach((p) => pts.push(p));
    }

    if (pts.length === 1) {
      map.flyTo(pts[0], 14, { duration: 0.7 });
    } else if (pts.length > 1) {
      try {
        map.fitBounds(L.latLngBounds(pts), { padding: [55, 55], maxZoom: 15 });
      } catch {
        // Ignore invalid bounds
      }
    } else {
      map.flyTo(DEFAULT_MAP_CENTER, 12, { duration: 0.7 });
    }
  };

  return (
    <div className="w-full space-y-5 pb-12 animate-in fade-in duration-200">
      <style>{`
        @keyframes custom-pin-ping {
          0% { transform: scale(1); opacity: 0.8; }
          75%, 100% { transform: scale(2.1); opacity: 0; }
        }
      `}</style>

      {/* 1. Compact Header Banner */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-slate-200 dark:border-zinc-800 pb-4">
        <div>
          <Breadcrumb
            items={[
              {
                label: isSuperAdmin ? t('nav.superadmin', 'Super Admin') : t('nav.government', 'Government'),
                path: `${basePath}/dashboard`,
                icon: FleetIcons.Dashboard,
              },
              { label: t('gov.tracking.breadcrumb', 'GPS Transit Tracking') },
            ]}
            className="mb-2"
          />
          <h1 className="text-xl sm:text-2xl font-black text-slate-900 dark:text-zinc-100 tracking-tight">
            {t('gov.tracking.title', 'Live Transit Telemetry')}
          </h1>
          <div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-slate-500 dark:text-zinc-400 mt-1">
            <span>
              <strong className="text-slate-800 dark:text-zinc-200">{stats.total}</strong> {t('common.buses', 'buses')}
            </span>
            <span aria-hidden="true">·</span>
            <span className="text-emerald-600 dark:text-emerald-400 font-semibold">
              {stats.broadcasting} {t('gov.tracking.status_broadcasting', 'Broadcasting')}
            </span>
            <span aria-hidden="true">·</span>
            <span className="text-amber-600 dark:text-amber-400 font-semibold">
              {stats.standby} {t('gov.tracking.status_standby', 'Standby')}
            </span>
            <span aria-hidden="true">·</span>
            <span className="text-blue-600 dark:text-blue-400 font-semibold">
              {stats.withGps} {t('gov.tracking.on_live_gps_badge', 'on live GPS')}
            </span>
          </div>
        </div>

        <div className="flex items-center gap-2.5 w-full sm:w-auto">
          <span className="flex-1 sm:flex-none px-3.5 py-2 rounded-xl bg-emerald-50 dark:bg-emerald-950/50 text-emerald-700 dark:text-emerald-300 border border-emerald-200 dark:border-emerald-800 text-xs font-bold flex items-center justify-center gap-2">
            <span className="w-2 h-2 rounded-full bg-emerald-500 animate-pulse" />
            <span>{stats.withGps} {t('gov.tracking.on_live_gps_badge', 'on live GPS')}</span>
          </span>
          <RefreshButton onClick={fetchTracking} loading={trackingLoading} />
        </div>
      </div>

      {/* 2. Top Controls Card ABOVE the Map: Vehicle Number + Current Location / ETA */}
      <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl p-4 shadow-sm space-y-4">
        {/* Row 1: Vehicle Number & Route Filter */}
        <div className="grid grid-cols-1 md:grid-cols-12 gap-3 items-end">
          <div className="md:col-span-7 space-y-1.5">
            <div className="flex items-center justify-between gap-2">
              <label
                htmlFor="gov-vehicle-select"
                className="text-xs font-bold text-slate-700 dark:text-zinc-300 flex items-center gap-1.5"
              >
                <FleetIcons.Bus className="w-4 h-4 text-blue-600 dark:text-blue-400" />
                <span>{t('gov.tracking.vehicle_number', 'Vehicle Number')}</span>
              </label>
              {activeVehicleId && (
                <button
                  type="button"
                  onClick={() => handleSelectVehicle(null)}
                  className="text-[11px] font-bold text-blue-600 dark:text-blue-400 hover:underline cursor-pointer"
                >
                  {t('gov.tracking.show_all_buses', 'Show all buses')}
                </button>
              )}
            </div>
            <div className="relative">
              <FleetIcons.Search className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400 dark:text-zinc-500" />
              <input
                type="search"
                aria-label={t('gov.tracking.search_vehicle_number', 'Search vehicle number')}
                value={vehicleSearchQuery}
                onChange={(e) => setVehicleSearchQuery(e.target.value)}
                placeholder={t('gov.tracking.search_vehicle_number', 'Search vehicle number')}
                className="w-full h-10 pl-9 pr-9 rounded-xl border border-slate-200 dark:border-zinc-800 bg-white dark:bg-zinc-950 text-xs font-medium text-slate-900 dark:text-zinc-100 placeholder:text-slate-400 dark:placeholder:text-zinc-500 focus:outline-none focus:ring-2 focus:ring-blue-500"
              />
              {vehicleSearchQuery && (
                <button
                  type="button"
                  onClick={() => setVehicleSearchQuery('')}
                  aria-label={t('common.clear', 'Clear')}
                  className="absolute right-2 top-1/2 -translate-y-1/2 rounded-md px-1.5 py-1 text-slate-400 hover:bg-slate-100 hover:text-slate-700 dark:hover:bg-zinc-800 dark:hover:text-zinc-200 cursor-pointer"
                >
                  ×
                </button>
              )}
            </div>
            <select
              id="gov-vehicle-select"
              aria-label={t('gov.tracking.vehicle_number', 'Vehicle Number')}
              value={activeVehicleId || ''}
              onChange={(e) => handleSelectVehicle(e.target.value)}
              className="w-full h-10 px-3 rounded-xl border border-slate-200 dark:border-zinc-800 bg-slate-50 dark:bg-zinc-950 text-xs font-bold text-slate-900 dark:text-zinc-100 focus:outline-none focus:ring-2 focus:ring-blue-500 cursor-pointer"
            >
              <option value="">
                {t('gov.tracking.all_vehicles', 'All Vehicles')} ({vehicleOptions.length})
              </option>
              {filteredVehicleOptions.map((v) => (
                <option key={v.id} value={v.id}>
                  {v.id} — {v.route} ({v.hasGps ? v.speed : t('gov.tracking.signal_no_fix', 'No Fix')})
                </option>
              ))}
            </select>
            {vehicleSearchQuery && filteredVehicleOptions.length === 0 && (
              <p className="text-[11px] font-medium text-slate-500 dark:text-zinc-400">
                {t('gov.tracking.no_vehicle_found', 'No vehicle found for this number')}
              </p>
            )}
          </div>

          <div className="md:col-span-5 space-y-1.5">
            <label
              htmlFor="gov-route-select"
              className="text-xs font-bold text-slate-700 dark:text-zinc-300 flex items-center gap-1.5"
            >
              <FleetIcons.Route className="w-4 h-4 text-slate-500 dark:text-zinc-400" />
              <span>{t('gov.tracking.select_route', 'Transit Route')}</span>
            </label>
            <select
              id="gov-route-select"
              aria-label={t('gov.tracking.select_route', 'Transit Route')}
              value={selectedRoute}
              onChange={(e) => {
                setSelectedRoute(e.target.value);
                setCurrentPage(1);
                setActiveVehicleId(null);
                lastFitKeyRef.current = '';
              }}
              className="w-full h-10 px-3 rounded-xl border border-slate-200 dark:border-zinc-800 bg-slate-50 dark:bg-zinc-950 text-xs font-bold text-slate-900 dark:text-zinc-100 focus:outline-none focus:ring-2 focus:ring-blue-500 cursor-pointer"
            >
              <option value="all">{`${t('common.all_routes', 'All Routes')} (${stats.total} ${t('common.buses', 'buses')})`}</option>
              {routes.map((r) => (
                <option key={r.id} value={r.id}>
                  {r.name} {r.code ? `(${r.code})` : ''}
                </option>
              ))}
            </select>
          </div>
        </div>

        {/* Quick 1-click Vehicle Number pills above map */}
        {vehicleOptions.length > 0 && (
          <div className="flex items-center gap-1.5 overflow-x-auto no-scrollbar pb-0.5">
            <button
              type="button"
              onClick={() => handleSelectVehicle(null)}
              className={`px-3 py-1.5 rounded-lg text-xs font-bold whitespace-nowrap transition-colors cursor-pointer border ${
                !activeVehicleId
                  ? 'bg-blue-600 text-white border-blue-600 shadow-xs'
                  : 'bg-slate-50 dark:bg-zinc-950 text-slate-600 dark:text-zinc-300 border-slate-200 dark:border-zinc-800 hover:bg-slate-100 dark:hover:bg-zinc-800'
              }`}
            >
              {t('common.all', 'All')} ({vehicleOptions.length})
            </button>
            {filteredVehicleOptions.map((v) => {
              const selected = activeVehicleId === v.id;
              return (
                <button
                  key={v.id}
                  type="button"
                  onClick={() => handleSelectVehicle(selected ? null : v.id)}
                  className={`px-3 py-1.5 rounded-lg text-xs font-mono font-bold whitespace-nowrap transition-colors cursor-pointer border flex items-center gap-1.5 ${
                    selected
                      ? 'bg-blue-600 text-white border-blue-600 shadow-xs'
                      : 'bg-slate-50 dark:bg-zinc-950 text-slate-700 dark:text-zinc-200 border-slate-200 dark:border-zinc-800 hover:bg-slate-100 dark:hover:bg-zinc-800'
                  }`}
                >
                  <span
                    className={`w-2 h-2 rounded-full shrink-0 ${
                      v.hasGps ? 'bg-emerald-400' : 'bg-slate-400 dark:bg-zinc-500'
                    }`}
                  />
                  <span>{v.id}</span>
                </button>
              );
            })}
          </div>
        )}

        {/* Row 2: Current Location Input + Auto Fetch GPS + Map Pick */}
        <form
          onSubmit={handleManualLocationSubmit}
          className="pt-3 border-t border-slate-100 dark:border-zinc-800 space-y-2"
        >
          <div className="flex items-center justify-between gap-2">
            <label
              htmlFor="gov-current-location"
              className="text-xs font-bold text-slate-700 dark:text-zinc-300 flex items-center gap-1.5"
            >
              <FleetIcons.Pin className="w-4 h-4 text-indigo-600 dark:text-indigo-400" />
              <span>{t('gov.tracking.current_location_eta', 'Your Current Location (Measure Bus Arrival Time)')}</span>
            </label>
            {userLocation && (
              <button
                type="button"
                onClick={handleClearUserLocation}
                className="text-[11px] font-bold text-slate-500 hover:text-rose-600 dark:text-zinc-400 dark:hover:text-rose-400 cursor-pointer"
              >
                {t('common.clear', 'Clear')}
              </button>
            )}
          </div>

          <div className="flex flex-col sm:flex-row gap-2">
            <div className="relative flex-1">
              <span className="absolute inset-y-0 left-0 flex items-center pl-3 pointer-events-none text-slate-400">
                <FleetIcons.Search className="w-4 h-4 text-slate-400" />
              </span>
              <input
                id="gov-current-location"
                type="text"
                value={locationInput}
                onChange={(e) => {
                  const nextVal = e.target.value;
                  setLocationInput(nextVal);
                  if (nextVal.trim().length < 3 || parseLatLngInput(nextVal)) {
                    setPlaceSuggestions([]);
                    setSearchingPlaces(false);
                  }
                }}
                placeholder={t(
                  'gov.tracking.location_placeholder',
                  'Type address / stop name or coordinates (e.g. 22.7533, 75.8937)'
                )}
                className="w-full h-10 pl-9 pr-3 rounded-xl border border-slate-200 dark:border-zinc-800 bg-slate-50 dark:bg-zinc-950 text-xs text-slate-900 dark:text-zinc-100 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-indigo-500"
              />

              {/* Autocomplete suggestions dropdown */}
              {(searchingPlaces || placeSuggestions.length > 0) && (
                <div className="absolute left-0 right-0 top-11 z-40 bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-700 rounded-xl shadow-xl overflow-hidden max-h-60 overflow-y-auto">
                  {searchingPlaces && (
                    <div className="px-3 py-2 text-xs text-slate-500 dark:text-zinc-400">
                      {t('common.loading', 'Loading...')}
                    </div>
                  )}
                  {placeSuggestions.map((place, idx) => (
                    <button
                      key={place.id || idx}
                      type="button"
                      onClick={() => handleSelectPlaceSuggestion(place)}
                      className="w-full px-3 py-2.5 text-left hover:bg-slate-50 dark:hover:bg-zinc-800 border-b last:border-b-0 border-slate-100 dark:border-zinc-800 cursor-pointer"
                    >
                      <div className="text-xs font-bold text-slate-900 dark:text-zinc-100 truncate">
                        {place.displayName?.text || place.formattedAddress}
                      </div>
                      {place.formattedAddress && (
                        <div className="text-[11px] text-slate-500 dark:text-zinc-400 truncate">
                          {place.formattedAddress}
                        </div>
                      )}
                    </button>
                  ))}
                </div>
              )}
            </div>

            <div className="flex items-center gap-2 flex-wrap sm:flex-nowrap">
              <button
                type="submit"
                disabled={locatingManual}
                className="h-10 px-4 rounded-xl bg-slate-900 dark:bg-zinc-100 text-white dark:text-zinc-900 hover:bg-slate-800 dark:hover:bg-zinc-200 text-xs font-bold transition-colors disabled:opacity-50 cursor-pointer whitespace-nowrap w-full sm:w-auto"
              >
                {locatingManual ? t('common.loading', 'Finding...') : t('gov.tracking.set_location', 'Set Location')}
              </button>

              <button
                type="button"
                onClick={handleAutoFetchLocation}
                disabled={locatingAuto}
                className="h-10 px-3.5 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white text-xs font-bold transition-colors flex items-center justify-center gap-1.5 disabled:opacity-60 cursor-pointer whitespace-nowrap w-full sm:w-auto"
              >
                <FleetIcons.Target className="w-3.5 h-3.5 text-white" />
                <span>
                  {locatingAuto
                    ? t('gov.tracking.detecting_gps', 'Detecting...')
                    : t('gov.tracking.auto_fetch_gps', 'Auto Fetch')}
                </span>
              </button>

              <button
                type="button"
                onClick={() => setIsPickingOnMap((prev) => !prev)}
                className={`h-10 px-3.5 rounded-xl text-xs font-bold transition-colors flex items-center justify-center gap-1.5 border cursor-pointer whitespace-nowrap w-full sm:w-auto ${
                  isPickingOnMap
                    ? 'bg-indigo-50 dark:bg-indigo-950/60 text-indigo-700 dark:text-indigo-300 border-indigo-400 dark:border-indigo-700'
                    : 'bg-slate-100 dark:bg-zinc-800 text-slate-700 dark:text-zinc-200 border-slate-200 dark:border-zinc-700 hover:bg-slate-200 dark:hover:bg-zinc-700'
                }`}
              >
                <FleetIcons.Pin className="w-3.5 h-3.5 text-indigo-500 dark:text-indigo-400" />
                <span>{isPickingOnMap ? t('gov.tracking.tap_map_cancel', 'Cancel Map Pick') : t('gov.tracking.pick_on_map', 'Pick on Map')}</span>
              </button>
            </div>
          </div>

          {isPickingOnMap && (
            <p className="text-xs font-semibold text-indigo-600 dark:text-indigo-400">
              {t('gov.tracking.tap_map_hint', 'Click anywhere on the map below to set your current location.')}
            </p>
          )}
        </form>

        {/* Live ETA & Distance Measurement Strip */}
        {userLocation && (
          <div className="rounded-xl border border-indigo-200 dark:border-indigo-900/70 bg-indigo-50/70 dark:bg-indigo-950/30 p-3 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            {!activeVehicle ? (
              <div className="flex items-center gap-2 text-xs text-indigo-900 dark:text-indigo-200">
                <FleetIcons.Bus className="w-4 h-4 text-indigo-600 dark:text-indigo-400 shrink-0" />
                <span>
                  {t('gov.tracking.select_bus_for_eta', 'Your location is set')}:{' '}
                  <strong>{userLocation.label}</strong>.{' '}
                  {t('gov.tracking.choose_vehicle_above', 'Select a vehicle number above to view only that bus and measure arrival time.')}
                </span>
              </div>
            ) : activeVehicle.lat == null || activeVehicle.lng == null ? (
              <div className="flex items-center gap-2 text-xs text-amber-800 dark:text-amber-300">
                <FleetIcons.Alert className="w-4 h-4 text-amber-600 dark:text-amber-400 shrink-0" />
                <span>
                  <strong>{activeVehicle.id}</strong>{' '}
                  {t('gov.tracking.no_gps_for_eta', 'has no live GPS fix yet — cannot measure arrival time until GPS reports a location.')}
                </span>
              </div>
            ) : (
              <>
                <div className="flex flex-wrap items-center gap-4">
                  <div className="flex items-center gap-2">
                    <FleetIcons.Clock className="w-4 h-4 text-indigo-600 dark:text-indigo-400" />
                    <div>
                      <span className="text-[10px] uppercase tracking-wider font-bold text-indigo-700/80 dark:text-indigo-300/80 block">
                        {t('gov.tracking.estimated_time', 'Estimated Time')}
                      </span>
                      <span className="text-base font-black text-slate-900 dark:text-white">
                        {etaLoading ? t('common.calculating', 'Calculating...') : activeEta?.formattedDuration || '—'}
                      </span>
                    </div>
                  </div>

                  <div className="h-7 w-px bg-indigo-200 dark:bg-indigo-800 hidden sm:block" />

                  <div>
                    <span className="text-[10px] uppercase tracking-wider font-bold text-indigo-700/80 dark:text-indigo-300/80 block">
                      {t('common.distance', 'Distance')}
                    </span>
                    <span className="text-sm font-bold text-slate-900 dark:text-white font-mono">
                      {activeEta ? `${activeEta.distanceKm} km` : '—'}
                    </span>
                  </div>

                  <div className="h-7 w-px bg-indigo-200 dark:bg-indigo-800 hidden sm:block" />

                  <div className="min-w-0 max-w-xs">
                    <span className="text-[10px] uppercase tracking-wider font-bold text-indigo-700/80 dark:text-indigo-300/80 block">
                      {activeVehicle.id} ({activeVehicle.speed})
                    </span>
                    <span className="text-xs font-medium text-slate-700 dark:text-zinc-300 truncate block">
                      {userLocation.label}
                    </span>
                  </div>
                </div>

                <div className="flex items-center gap-2 shrink-0">
                  {activeEta && (
                    <span className="px-2.5 py-1 rounded-lg bg-white dark:bg-zinc-900 border border-indigo-200 dark:border-indigo-800 text-[11px] font-bold text-indigo-700 dark:text-indigo-300">
                      {activeEta.mode === 'google_routes'
                        ? t('gov.tracking.traffic_eta', 'Live Road ETA')
                        : `${t('gov.tracking.estimated_eta', 'Est. ETA')} (${activeEta.assumedSpeedKmh} km/h)`}
                    </span>
                  )}
                  <button
                    type="button"
                    onClick={() => setEtaRefreshSeed((s) => s + 1)}
                    disabled={etaLoading}
                    className="px-2.5 py-1 rounded-lg bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-700 text-[11px] font-bold text-slate-700 dark:text-zinc-200 hover:bg-slate-100 dark:hover:bg-zinc-800 cursor-pointer disabled:opacity-50"
                  >
                    {t('common.recalculate', 'Recalculate')}
                  </button>
                </div>
              </>
            )}
          </div>
        )}
      </div>

      {/* 3. Interactive Map Hero Card */}
      <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl p-4 shadow-sm space-y-3">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2">
          <div className="flex items-center gap-2">
            <span className="w-2.5 h-2.5 rounded-full bg-blue-600 animate-pulse" />
            <h2 className="text-xs sm:text-sm font-bold text-slate-900 dark:text-zinc-100">
              {activeVehicleId
                ? `${t('gov.tracking.showing_single_bus', 'Tracking Single Bus')}: ${activeVehicleId}`
                : `${t('gov.tracking.showing_all_buses', 'Live GPS Fleet Map')} (${visibleMapPins.length})`}
            </h2>
          </div>

          <div className="flex items-center gap-2 flex-wrap sm:flex-nowrap">
            <div className="flex items-center bg-slate-100 dark:bg-zinc-800 p-1 rounded-xl border border-slate-200 dark:border-zinc-700">
              {[
                { id: 'roadmap', label: t('gov.tracking.layer_map', 'Map') },
                { id: 'satellite', label: t('gov.tracking.layer_satellite', 'Satellite') },
                { id: 'traffic', label: t('gov.tracking.layer_traffic', 'Traffic') },
                { id: 'terrain', label: t('gov.tracking.layer_terrain', 'Terrain') },
              ].map((style) => (
                <button
                  key={style.id}
                  type="button"
                  onClick={() => setMapStyle(style.id)}
                  className={`px-2.5 py-1 text-xs font-bold rounded-lg transition-all cursor-pointer ${
                    mapStyle === style.id
                      ? 'bg-white dark:bg-zinc-900 text-slate-900 dark:text-zinc-100 shadow-sm'
                      : 'text-slate-600 dark:text-zinc-400 hover:text-slate-900 dark:hover:text-zinc-100'
                  }`}
                >
                  {style.label}
                </button>
              ))}
            </div>

            <button
              type="button"
              onClick={handleRecenterMap}
              className="px-3 py-1.5 bg-slate-100 dark:bg-zinc-800 hover:bg-slate-200 dark:hover:bg-zinc-700 text-slate-700 dark:text-zinc-200 text-xs font-bold rounded-xl border border-slate-200 dark:border-zinc-700 transition-colors flex items-center gap-1.5 cursor-pointer"
            >
              <FleetIcons.Target className="w-3.5 h-3.5 text-blue-600 dark:text-blue-400" />
              <span>{t('gov.tracking.center_map', 'Center Map')}</span>
            </button>
          </div>
        </div>

        {/* Map Canvas */}
        <div
          className={`relative w-full h-[400px] sm:h-[460px] md:h-[500px] rounded-2xl border border-slate-200 dark:border-zinc-800 overflow-hidden bg-zinc-950 ${
            isPickingOnMap ? 'cursor-crosshair' : ''
          }`}
        >
          <div ref={mapContainerRef} className="w-full h-full z-10" />

          {/* Clean non-intrusive notice if selected bus has no GPS yet */}
          {activeVehicle && (activeVehicle.lat == null || activeVehicle.lng == null) && (
            <div className="absolute bottom-3 left-1/2 -translate-x-1/2 z-20 bg-slate-900/95 text-white border border-amber-500/50 px-3.5 py-2 rounded-xl shadow-lg text-xs font-semibold flex items-center gap-2 whitespace-nowrap max-w-[92%] truncate">
              <span className="w-2 h-2 rounded-full bg-amber-400 shrink-0" />
              <span className="truncate">
                {activeVehicle.id}: {t('gov.tracking.waiting_gps_signal', 'Waiting for live GPS signal')}
              </span>
            </div>
          )}
        </div>

        {/* Clean Selected Vehicle Summary Bar Below Map (keeps map uncluttered) */}
        {activeVehicle && (
          <div className="rounded-xl border border-slate-200 dark:border-zinc-800 bg-slate-50 dark:bg-zinc-950 p-3 flex flex-col lg:flex-row lg:items-center justify-between gap-3">
            <div className="flex flex-wrap items-center gap-3 min-w-0">
              <span className="font-mono font-black text-sm text-slate-900 dark:text-zinc-100">
                {activeVehicle.id}
              </span>
              <span
                className={`inline-flex items-center gap-1.5 text-[10px] font-bold px-2.5 py-0.5 rounded-full border ${getStatusBadge(
                  activeVehicle.screenStatus
                )}`}
              >
                <span className="w-1.5 h-1.5 rounded-full bg-current" />
                <span>{trackStatus(t, activeVehicle.screenStatus)}</span>
              </span>
              <span className="text-xs text-slate-600 dark:text-zinc-300 truncate">
                {activeVehicle.route}
              </span>
            </div>

            <div className="flex flex-wrap items-center gap-x-5 gap-y-1 text-xs">
              <span className="text-slate-500 dark:text-zinc-400">
                {t('common.driver', 'Driver')}:{' '}
                <strong className="text-slate-800 dark:text-zinc-200">{activeVehicle.driver}</strong>
              </span>
              <span className="text-slate-500 dark:text-zinc-400">
                {t('common.speed', 'Speed')}:{' '}
                <strong className="font-mono text-slate-800 dark:text-zinc-200">{activeVehicle.speed}</strong>
              </span>
              <span className={`font-bold ${formatSignal(activeVehicle.signal, t).color}`}>
                {formatSignal(activeVehicle.signal, t).label}
              </span>
              {activeVehicle.campaign && activeVehicle.campaign !== '—' && (
                <span className="font-bold text-blue-600 dark:text-blue-400">{activeVehicle.campaign}</span>
              )}
              <button
                type="button"
                onClick={() => handleSelectVehicle(null)}
                className="p-1 rounded-lg text-slate-400 hover:text-slate-700 dark:hover:text-zinc-200 hover:bg-slate-200/60 dark:hover:bg-zinc-800 cursor-pointer"
                title={t('ag.government.govlivetrackingpage.close', 'Close')}
                aria-label={t('ag.government.govlivetrackingpage.close', 'Close')}
              >
                <FleetIcons.Close className="w-3.5 h-3.5" />
              </button>
            </div>
          </div>
        )}
      </div>

      {/* 4. Simplified Fleet List Section */}
      <div className="space-y-3">
        <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-3 p-3.5 rounded-2xl bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 shadow-sm">
          <div className="relative w-full lg:w-72">
            <span className="absolute inset-y-0 left-0 flex items-center pl-3 pointer-events-none text-slate-400">
              <FleetIcons.Search className="w-4 h-4 text-slate-400" />
            </span>
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              placeholder={t('driver.trips.search_ph', 'Search by bus #, driver, route...')}
              className="w-full h-9 pl-9 pr-3 rounded-xl bg-slate-50 dark:bg-zinc-950 border border-slate-200 dark:border-zinc-800 text-xs text-slate-900 dark:text-zinc-100 placeholder-slate-400 focus:outline-none focus:border-blue-500"
            />
          </div>

          <div className="flex items-center justify-between sm:justify-end gap-2 flex-wrap">
            <div className="flex items-center gap-1.5 overflow-x-auto no-scrollbar">
              {['All', 'Broadcasting', 'Standby', 'Offline'].map((status) => (
                <button
                  key={status}
                  type="button"
                  onClick={() => {
                    setSelectedStatus(status);
                    setCurrentPage(1);
                  }}
                  className={`px-3 py-1.5 rounded-xl text-xs font-bold transition-colors whitespace-nowrap cursor-pointer ${
                    selectedStatus === status
                      ? 'bg-blue-600 text-white'
                      : 'bg-slate-100 dark:bg-zinc-800 text-slate-600 dark:text-zinc-300 hover:bg-slate-200 dark:hover:bg-zinc-700'
                  }`}
                >
                  {trackStatus(t, status)}
                </button>
              ))}
            </div>

            <ViewModeToggle
              viewMode={viewMode}
              onViewModeChange={setViewMode}
              tableValue="table"
              cardValue="card"
            />
          </div>
        </div>

        {viewMode === 'card' ? (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3">
            {vehicles.map((v) => {
              const sig = formatSignal(v.signal, t);
              const isSelected = activeVehicleId === v.id;
              return (
                <div
                  key={v.id}
                  onClick={() => handleSelectVehicle(v.id)}
                  className={`p-4 rounded-2xl bg-white dark:bg-zinc-900 border transition-all cursor-pointer space-y-2.5 ${
                    isSelected
                      ? 'border-blue-500 ring-2 ring-blue-500/20 shadow-md'
                      : 'border-slate-200 dark:border-zinc-800 hover:border-slate-400 dark:hover:border-zinc-600 shadow-sm'
                  }`}
                >
                  <div className="flex items-center justify-between gap-2">
                    <div className="flex items-center gap-2.5 min-w-0">
                      <div className="w-9 h-9 rounded-xl bg-blue-50 dark:bg-blue-950/50 border border-blue-200 dark:border-blue-800 flex items-center justify-center shrink-0">
                        <FleetIcons.Bus className="w-4 h-4 text-blue-600 dark:text-blue-400" />
                      </div>
                      <div className="min-w-0">
                        <h3 className="font-mono font-bold text-sm text-slate-900 dark:text-zinc-100 truncate">
                          {v.id}
                        </h3>
                        <p className="text-xs text-slate-500 dark:text-zinc-400 truncate">{v.route}</p>
                      </div>
                    </div>

                    <span
                      className={`inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-[10px] font-bold shrink-0 border ${getStatusBadge(
                        v.screenStatus
                      )}`}
                    >
                      <span className="w-1.5 h-1.5 rounded-full bg-current" />
                      <span>{trackStatus(t, v.screenStatus)}</span>
                    </span>
                  </div>

                  <div className="flex items-center justify-between text-xs pt-2 border-t border-slate-100 dark:border-zinc-800 text-slate-500 dark:text-zinc-400">
                    <span className="truncate">
                      {t('common.driver', 'Driver')}:{' '}
                      <strong className="text-slate-800 dark:text-zinc-200">{v.driver}</strong>
                    </span>
                    <div className="flex items-center gap-3 shrink-0 font-mono">
                      <span className="text-slate-800 dark:text-zinc-200 font-bold">{v.speed}</span>
                      <span className={`font-sans font-semibold ${sig.color}`}>{sig.label}</span>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        ) : (
          <div className="bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl overflow-hidden shadow-sm">
            <div className="overflow-x-auto no-scrollbar">
              <table className="w-full min-w-[600px] text-left text-xs text-slate-700 dark:text-zinc-300">
                <thead className="bg-slate-50 dark:bg-zinc-950 border-b border-slate-200 dark:border-zinc-800 text-[11px] uppercase tracking-wider text-slate-500 dark:text-zinc-400 font-bold">
                  <tr>
                    <th className="py-3 px-4">{t('common.vehicle_id', 'Vehicle ID')}</th>
                    <th className="py-3 px-4">{t('common.route', 'Route')}</th>
                    <th className="py-3 px-4">{t('common.driver', 'Driver')}</th>
                    <th className="py-3 px-4">{t('common.speed', 'Speed')}</th>
                    <th className="py-3 px-4">{t('gov.tracking.gps_signal', 'GPS Signal')}</th>
                    <th className="py-3 px-4">{t('common.status', 'Status')}</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-100 dark:divide-zinc-800">
                  {vehicles.map((v) => {
                    const sig = formatSignal(v.signal, t);
                    const isSelected = activeVehicleId === v.id;
                    return (
                      <tr
                        key={v.id}
                        onClick={() => handleSelectVehicle(v.id)}
                        className={`hover:bg-slate-50 dark:hover:bg-zinc-800/50 transition-colors cursor-pointer ${
                          isSelected ? 'bg-blue-50/70 dark:bg-blue-950/30' : ''
                        }`}
                      >
                        <td className="py-3 px-4 font-mono font-bold text-slate-900 dark:text-zinc-100">{v.id}</td>
                        <td className="py-3 px-4 text-slate-800 dark:text-zinc-200 font-medium">{v.route}</td>
                        <td className="py-3 px-4 text-slate-500 dark:text-zinc-400">{v.driver}</td>
                        <td className="py-3 px-4 font-mono text-slate-800 dark:text-zinc-200">{v.speed}</td>
                        <td className={`py-3 px-4 font-semibold ${sig.color}`}>{sig.label}</td>
                        <td className="py-3 px-4">
                          <span
                            className={`inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-[10px] font-bold shrink-0 border ${getStatusBadge(
                              v.screenStatus
                            )}`}
                          >
                            <span className="w-1.5 h-1.5 rounded-full bg-current" />
                            <span>{trackStatus(t, v.screenStatus)}</span>
                          </span>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {vehicles.length === 0 && !trackingLoading && (
          <div className="w-full bg-white dark:bg-zinc-900 border border-slate-200 dark:border-zinc-800 rounded-2xl py-10 text-center space-y-2 shadow-sm">
            <div className="w-10 h-10 rounded-xl bg-slate-100 dark:bg-zinc-800 flex items-center justify-center mx-auto">
              <FleetIcons.Search className="w-5 h-5 text-blue-500 dark:text-blue-400" />
            </div>
            <h3 className="text-sm font-bold text-slate-900 dark:text-zinc-100">
              {t('gov.tracking.no_vehicles', 'No vehicles match filter')}
            </h3>
            <p className="text-xs text-slate-500 dark:text-zinc-400 max-w-sm mx-auto">
              {t('ag.government.govlivetrackingpage.try_adjusting_your_search_query_or_route_sel', 'Try adjusting your search query or route selection.')}
            </p>
          </div>
        )}

        <Pagination
          currentPage={pagination.currentPage || currentPage}
          totalPages={pagination.totalPages || 1}
          totalItems={pagination.totalItems ?? vehicles.length}
          pageSize={pagination.pageSize || itemsPerPage}
          onPageChange={setCurrentPage}
          onPageSizeChange={(size) => {
            setItemsPerPage(size);
            setCurrentPage(1);
          }}
          pageSizeOptions={[6, 12, 24, 48]}
        />
      </div>
    </div>
  );
};

export default GovLiveTrackingPage;
