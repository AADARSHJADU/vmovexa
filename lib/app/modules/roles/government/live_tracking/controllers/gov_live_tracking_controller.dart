import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../data/models/government_models.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../data/services/government_service.dart';
import '../../../../../utils/polyline_decoder.dart';

class GovUserLocation {
  final double lat;
  final double lng;
  final String label;
  final String source; // 'gps' | 'manual' | 'place' | 'map'

  const GovUserLocation({
    required this.lat,
    required this.lng,
    required this.label,
    required this.source,
  });

  GovUserLocation copyWith({String? label}) {
    return GovUserLocation(
      lat: lat,
      lng: lng,
      label: label ?? this.label,
      source: source,
    );
  }
}

class GovEtaInfo {
  final String key;
  final String mode; // 'google_routes' | 'estimate'
  final String distanceKm;
  final int distanceMeters;
  final int durationMinutes;
  final String formattedDuration;
  final int? assumedSpeedKmh;
  final List<LatLng> polylineCoords;

  const GovEtaInfo({
    required this.key,
    required this.mode,
    required this.distanceKm,
    required this.distanceMeters,
    required this.durationMinutes,
    required this.formattedDuration,
    this.assumedSpeedKmh,
    required this.polylineCoords,
  });
}

class GovLiveTrackingController extends GetxController {
  static const LatLng defaultMapCenter = LatLng(23.0102, 75.8354);
  static const MethodChannel _locationChannel = MethodChannel('com.vmovexa.vmovexa/location');

  final GovernmentService _govService = GovernmentService.to;
  final MapController mapController = MapController();

  // Filter & Pagination States (Exact parity with GovLiveTrackingPage.jsx)
  final RxString selectedRoute = 'all'.obs;
  final RxString selectedStatus = 'All'.obs; // 'All' | 'Broadcasting' | 'Standby' | 'Offline'
  final TextEditingController listSearchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString debouncedSearch = ''.obs;

  final TextEditingController vehicleSearchController = TextEditingController();
  final RxString vehicleSearchQuery = ''.obs;

  final RxString viewMode = 'card'.obs; // 'card' | 'table'
  final RxInt currentPage = 1.obs;
  final RxInt itemsPerPage = 6.obs;

  // Map & Single-Bus Isolation State
  final RxString mapStyle = 'roadmap'.obs; // 'roadmap' | 'satellite' | 'traffic' | 'terrain'
  final RxnString activeVehicleId = RxnString();

  // User Current Location & ETA State
  final TextEditingController locationInputController = TextEditingController();
  final RxString locationInput = ''.obs;
  final RxList<GooglePlaceItemModel> placeSuggestions = <GooglePlaceItemModel>[].obs;
  final RxBool searchingPlaces = false.obs;
  final RxBool locatingAuto = false.obs;
  final RxBool locatingManual = false.obs;
  final RxBool isPickingOnMap = false.obs;
  final Rxn<GovUserLocation> userLocation = Rxn<GovUserLocation>();
  final RxBool etaLoading = false.obs;
  final Rxn<GovEtaInfo> etaInfo = Rxn<GovEtaInfo>();

  // API Data Observables
  final RxBool isInitialLoading = true.obs;
  final RxBool trackingLoading = false.obs;
  final Rx<LiveTrackingDataModel> liveTracking = LiveTrackingDataModel().obs;
  final RxList<TrackingRouteModel> trackingRoutes = <TrackingRouteModel>[].obs;

  Timer? _searchDebounce;
  Timer? _placesDebounce;
  Timer? _pollTimer;
  String _lastFitKey = '';
  bool _skipNextAutocomplete = false;
  int _etaRequestToken = 0;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args is Map && args['vehicleId'] != null) {
      activeVehicleId.value = args['vehicleId'].toString();
    }

    listSearchController.addListener(() {
      final val = listSearchController.text;
      if (searchQuery.value == val) return;
      searchQuery.value = val;
      _searchDebounce?.cancel();
      _searchDebounce = Timer(const Duration(milliseconds: 300), () {
        debouncedSearch.value = val.trim();
        currentPage.value = 1;
        fetchTracking();
      });
    });

    vehicleSearchController.addListener(() {
      vehicleSearchQuery.value = vehicleSearchController.text;
    });

    _initialLoad();

    // Auto-refresh telemetry every 15s (matching GovLiveTrackingPage.jsx)
    _pollTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      fetchTracking(silent: true);
    });
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    _placesDebounce?.cancel();
    _pollTimer?.cancel();
    listSearchController.dispose();
    vehicleSearchController.dispose();
    locationInputController.dispose();
    mapController.dispose();
    super.onClose();
  }

  Future<void> _initialLoad() async {
    isInitialLoading.value = true;
    try {
      await Future.wait([
        fetchTracking(silent: true),
        loadTrackingRoutes(),
      ]);
    } finally {
      isInitialLoading.value = false;
    }
  }

  Future<void> loadTrackingRoutes() async {
    try {
      final res = await _govService.getTrackingRoutes();
      if (res.success && res.data != null) {
        trackingRoutes.assignAll(res.data!);
      }
    } catch (_) {}
  }

  Future<void> fetchTracking({bool silent = false}) async {
    trackingLoading.value = true;
    try {
      final res = await _govService.getLiveTracking(
        routeId: selectedRoute.value,
        status: selectedStatus.value,
        search: debouncedSearch.value,
        page: currentPage.value,
        limit: itemsPerPage.value,
      );
      if (res.success && res.data != null) {
        liveTracking.value = res.data!;
        _syncMapFitIfNeeded();
        _recomputeEtaIfReady();
      } else if (!silent) {
        final errMsg = res.message;
        _showError(errMsg != null && errMsg.isNotEmpty ? errMsg : 'gov_tracking.failed_to_load'.tr);
      }
    } catch (e) {
      if (!silent) {
        _showError('gov_tracking.failed_to_load'.tr);
      }
    } finally {
      trackingLoading.value = false;
    }
  }

  // Computed Data Getters (matching GovLiveTrackingPage.jsx)
  List<LiveTrackingVehicle> get vehicles => liveTracking.value.vehicles;
  LiveTrackingPagination get pagination => liveTracking.value.pagination;
  int get statTotal => liveTracking.value.total;
  int get statBroadcasting => liveTracking.value.broadcasting;
  int get statStandby => liveTracking.value.standby;
  int get statOffline => liveTracking.value.offline;
  int get statWithGps => liveTracking.value.withGps;

  List<LiveTrackingVehicle> get vehicleOptions {
    final opts = liveTracking.value.vehicleOptions;
    if (opts.isNotEmpty) return opts;
    final byId = <String, LiveTrackingVehicle>{};
    for (final v in liveTracking.value.mapPins) {
      byId[v.id] = v;
    }
    for (final v in vehicles) {
      byId.putIfAbsent(v.id, () => v);
    }
    return byId.values.toList();
  }

  List<LiveTrackingVehicle> get filteredVehicleOptions {
    final q = vehicleSearchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return vehicleOptions;
    return vehicleOptions.where((v) {
      return [v.id, v.vehicleNumber, v.registrationNumber]
          .whereType<String>()
          .any((val) => val.toLowerCase().contains(q));
    }).toList();
  }

  List<LiveTrackingVehicle> get allGpsPins {
    final pins = liveTracking.value.mapPins;
    final src = pins.isNotEmpty
        ? pins
        : vehicles.where((v) => v.lat != null && v.lng != null).toList();
    return src.where((v) => v.lat != null && v.lng != null && v.lat!.isFinite && v.lng!.isFinite).toList();
  }

  List<LiveTrackingVehicle> get visibleMapPins {
    final id = activeVehicleId.value;
    if (id == null || id.isEmpty) return allGpsPins;
    return allGpsPins.where((v) => v.id == id).toList();
  }

  LiveTrackingVehicle? get activeVehicle {
    final id = activeVehicleId.value;
    if (id == null || id.isEmpty) return null;
    for (final v in allGpsPins) {
      if (v.id == id) return v;
    }
    for (final v in vehicleOptions) {
      if (v.id == id) return v;
    }
    for (final v in vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  // Filter handlers
  void selectVehicle(String? idOrNull) {
    final nextId = (idOrNull != null && idOrNull.trim().isNotEmpty) ? idOrNull.trim() : null;
    activeVehicleId.value = nextId;
    _lastFitKey = '';
    _syncMapFitIfNeeded();
    _recomputeEtaIfReady();
  }

  void selectRoute(String routeId) {
    if (selectedRoute.value == routeId) return;
    selectedRoute.value = routeId;
    currentPage.value = 1;
    activeVehicleId.value = null;
    _lastFitKey = '';
    fetchTracking();
  }

  void selectStatus(String status) {
    if (selectedStatus.value == status) return;
    selectedStatus.value = status;
    currentPage.value = 1;
    fetchTracking();
  }

  void changePage(int page) {
    if (page < 1 || page > pagination.totalPages || page == currentPage.value) return;
    currentPage.value = page;
    fetchTracking();
  }

  void changePageSize(int size) {
    if (itemsPerPage.value == size) return;
    itemsPerPage.value = size;
    currentPage.value = 1;
    fetchTracking();
  }

  void clearVehicleSearch() {
    vehicleSearchController.clear();
    vehicleSearchQuery.value = '';
  }

  void clearListSearch() {
    listSearchController.clear();
    searchQuery.value = '';
    debouncedSearch.value = '';
    currentPage.value = 1;
    fetchTracking();
  }

  // Coordinate / Geolocation Utilities (exact match with geolocation.js)
  LatLng? parseLatLngInput(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final match = RegExp(r'^(-?\d+(?:\.\d+)?)\s*[,\s]\s*(-?\d+(?:\.\d+)?)$').firstMatch(trimmed);
    if (match == null) return null;
    final lat = double.tryParse(match.group(1)!);
    final lng = double.tryParse(match.group(2)!);
    if (lat == null || lng == null || !lat.isFinite || !lng.isFinite) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return LatLng(lat, lng);
  }

  double haversineDistanceKm(double lat1, double lng1, double lat2, double lng2) {
    double toRad(double deg) => (deg * math.pi) / 180.0;
    const double r = 6371.0;
    final dLat = toRad(lat2 - lat1);
    final dLng = toRad(lng2 - lng1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(toRad(lat1)) * math.cos(toRad(lat2)) * math.pow(math.sin(dLng / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return r * c;
  }

  ({int durationMinutes, int assumedSpeedKmh}) estimateEtaMinutes(double distanceKm, double busSpeedKmh) {
    final assumedSpeedKmh = busSpeedKmh > 5 ? busSpeedKmh.round() : 30;
    final durationMinutes = math.max(0, ((distanceKm / assumedSpeedKmh) * 60).round());
    return (durationMinutes: durationMinutes, assumedSpeedKmh: assumedSpeedKmh);
  }

  String formatEtaDuration(int durationMinutes, {int? distanceMeters}) {
    if (distanceMeters != null && distanceMeters < 50) {
      return 'gov_tracking.arriving_now'.tr;
    }
    if (durationMinutes < 1) {
      return 'gov_tracking.arriving_now'.tr;
    }
    if (durationMinutes < 60) {
      return '$durationMinutes ${'gov_tracking.min_unit'.tr}';
    }
    final hrs = durationMinutes ~/ 60;
    final rem = durationMinutes % 60;
    return rem > 0
        ? '$hrs ${'gov_tracking.hr_unit'.tr} $rem ${'gov_tracking.min_unit'.tr}'
        : '$hrs ${'gov_tracking.hr_unit'.tr}';
  }

  Future<String> resolveReadableLabel(double lat, double lng, String fallbackLabel) async {
    // 1. Primary: Google Geocoding API via backend proxy
    try {
      final res = await _govService.geocodeLocation(lat: lat, lng: lng);
      if (res.success && res.data != null) {
        final data = res.data!;
        final first = data['firstMatch'] is Map ? Map<String, dynamic>.from(data['firstMatch']) : null;
        final results = data['results'] is List ? data['results'] as List : null;
        final addr = first?['formatted_address']?.toString() ??
            (results != null && results.isNotEmpty && results.first is Map
                ? results.first['formatted_address']?.toString()
                : null);
        if (addr != null && addr.trim().isNotEmpty) return addr.trim();
      }
    } catch (_) {}

    // 2. Fallback: OpenStreetMap Nominatim
    try {
      final uri = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lng');
      final resp = await http.get(uri, headers: {
        'Accept': 'application/json',
        'User-Agent': 'VmovexaDOOHApp/1.0',
      }).timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final nom = jsonDecode(resp.body);
        if (nom is Map && nom['display_name'] != null && nom['display_name'].toString().trim().isNotEmpty) {
          return nom['display_name'].toString().trim();
        }
      }
    } catch (_) {}

    return fallbackLabel;
  }

  void applyUserLocation(double lat, double lng, String label, String source) {
    if (!lat.isFinite || !lng.isFinite) return;
    _skipNextAutocomplete = true;
    userLocation.value = GovUserLocation(lat: lat, lng: lng, label: label, source: source);
    locationInputController.text = label;
    locationInput.value = label;
    placeSuggestions.clear();
    searchingPlaces.value = false;
    isPickingOnMap.value = false;
    _lastFitKey = '';
    _syncMapFitIfNeeded();
    _recomputeEtaIfReady();
  }

  // Location Input & Places Autocomplete
  void onLocationInputChanged(String val) {
    locationInput.value = val;
    if (_skipNextAutocomplete) {
      _skipNextAutocomplete = false;
      return;
    }
    _placesDebounce?.cancel();
    final q = val.trim();
    if (q.length < 3 || parseLatLngInput(q) != null) {
      placeSuggestions.clear();
      searchingPlaces.value = false;
      return;
    }
    searchingPlaces.value = true;
    _placesDebounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final res = await FleetService.to.searchGooglePlaces(q);
        if (res.success && res.data != null) {
          placeSuggestions.assignAll(res.data!.take(6).toList());
        } else {
          placeSuggestions.clear();
        }
      } catch (_) {
        placeSuggestions.clear();
      } finally {
        searchingPlaces.value = false;
      }
    });
  }

  void selectPlaceSuggestion(GooglePlaceItemModel place) {
    final lat = place.latitude;
    final lng = place.longitude;
    if (lat == null || lng == null) return;
    final label = place.name.isNotEmpty
        ? place.name
        : (place.formattedAddress.isNotEmpty
            ? place.formattedAddress
            : '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}');
    applyUserLocation(lat, lng, label, 'place');
  }

  Future<void> handleManualLocationSubmit() async {
    final q = locationInputController.text.trim();
    if (q.isEmpty) {
      _showError('gov_tracking.enter_location'.tr);
      return;
    }

    final parsedCoords = parseLatLngInput(q);
    if (parsedCoords != null) {
      final coordLabel = '${parsedCoords.latitude.toStringAsFixed(5)}, ${parsedCoords.longitude.toStringAsFixed(5)}';
      applyUserLocation(parsedCoords.latitude, parsedCoords.longitude, coordLabel, 'manual');
      final readable = await resolveReadableLabel(parsedCoords.latitude, parsedCoords.longitude, coordLabel);
      final cur = userLocation.value;
      if (readable != coordLabel && cur != null && cur.lat == parsedCoords.latitude && cur.lng == parsedCoords.longitude) {
        _skipNextAutocomplete = true;
        userLocation.value = cur.copyWith(label: readable);
        locationInputController.text = readable;
        locationInput.value = readable;
      }
      return;
    }

    locatingManual.value = true;
    try {
      final res = await _govService.geocodeLocation(address: q);
      if (res.success && res.data != null) {
        final data = res.data!;
        final first = data['firstMatch'] is Map
            ? Map<String, dynamic>.from(data['firstMatch'])
            : (data['results'] is List && (data['results'] as List).isNotEmpty && (data['results'] as List).first is Map
                ? Map<String, dynamic>.from((data['results'] as List).first)
                : null);
        final geoLoc = first?['geometry'] is Map ? (first!['geometry'] as Map)['location'] : null;
        if (geoLoc is Map && geoLoc['lat'] != null && geoLoc['lng'] != null) {
          final lat = double.tryParse(geoLoc['lat'].toString());
          final lng = double.tryParse(geoLoc['lng'].toString());
          if (lat != null && lng != null) {
            applyUserLocation(lat, lng, first?['formatted_address']?.toString() ?? q, 'manual');
            return;
          }
        }
      }

      // Fallback: OpenStreetMap Nominatim forward search
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search?format=jsonv2&limit=1&q=${Uri.encodeQueryComponent(q)}',
      );
      final nomResp = await http.get(uri, headers: {
        'Accept': 'application/json',
        'User-Agent': 'VmovexaDOOHApp/1.0',
      }).timeout(const Duration(seconds: 6));
      if (nomResp.statusCode == 200) {
        final nomList = jsonDecode(nomResp.body);
        if (nomList is List && nomList.isNotEmpty && nomList.first is Map) {
          final hit = nomList.first as Map;
          final lat = double.tryParse(hit['lat']?.toString() ?? '');
          final lng = double.tryParse(hit['lon']?.toString() ?? '');
          if (lat != null && lng != null) {
            applyUserLocation(lat, lng, hit['display_name']?.toString() ?? q, 'manual');
            return;
          }
        }
      }

      _showError('gov_tracking.location_not_found'.tr);
    } catch (_) {
      _showError('gov_tracking.location_not_found'.tr);
    } finally {
      locatingManual.value = false;
    }
  }

  Future<void> handleAutoFetchLocation() async {
    locatingAuto.value = true;
    try {
      final res = await _locationChannel.invokeMethod<dynamic>('getCurrentLocation');
      if (res is Map && res['lat'] != null && res['lng'] != null) {
        final lat = double.tryParse(res['lat'].toString());
        final lng = double.tryParse(res['lng'].toString());
        if (lat != null && lng != null) {
          final roundedLat = double.parse(lat.toStringAsFixed(6));
          final roundedLng = double.parse(lng.toStringAsFixed(6));
          final fallbackLabel = '${roundedLat.toStringAsFixed(5)}, ${roundedLng.toStringAsFixed(5)}';
          applyUserLocation(roundedLat, roundedLng, fallbackLabel, 'gps');
          _showSuccess('gov_tracking.gps_fetched'.tr);

          final readable = await resolveReadableLabel(roundedLat, roundedLng, fallbackLabel);
          final cur = userLocation.value;
          if (readable != fallbackLabel && cur != null && cur.lat == roundedLat && cur.lng == roundedLng) {
            _skipNextAutocomplete = true;
            userLocation.value = cur.copyWith(label: readable);
            locationInputController.text = readable;
            locationInput.value = readable;
          }
          return;
        }
      }
      _showError('gov_tracking.gps_permission_error'.tr);
    } catch (_) {
      _showError('gov_tracking.gps_permission_error'.tr);
    } finally {
      locatingAuto.value = false;
    }
  }

  void togglePickOnMap() {
    isPickingOnMap.value = !isPickingOnMap.value;
  }

  Future<void> handleMapTap(LatLng point) async {
    if (!isPickingOnMap.value) return;
    final lat = double.parse(point.latitude.toStringAsFixed(6));
    final lng = double.parse(point.longitude.toStringAsFixed(6));
    final fallback = '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
    applyUserLocation(lat, lng, fallback, 'map');
    _showSuccess('gov_tracking.location_pinned'.tr);

    final readable = await resolveReadableLabel(lat, lng, fallback);
    final cur = userLocation.value;
    if (readable != fallback && cur != null && cur.lat == lat && cur.lng == lng) {
      _skipNextAutocomplete = true;
      userLocation.value = cur.copyWith(label: readable);
      locationInputController.text = readable;
      locationInput.value = readable;
    }
  }

  void clearUserLocation() {
    _skipNextAutocomplete = true;
    userLocation.value = null;
    locationInputController.clear();
    locationInput.value = '';
    placeSuggestions.clear();
    etaInfo.value = null;
    isPickingOnMap.value = false;
    _lastFitKey = '';
    _syncMapFitIfNeeded();
  }

  // ETA Computation
  String? get _etaTargetKey {
    final bus = activeVehicle;
    final uLoc = userLocation.value;
    if (bus == null || bus.lat == null || bus.lng == null || uLoc == null) return null;
    return '${bus.id}:${bus.lat!.toStringAsFixed(4)},${bus.lng!.toStringAsFixed(4)}->${uLoc.lat.toStringAsFixed(5)},${uLoc.lng.toStringAsFixed(5)}';
  }

  void recalculateEta() {
    _recomputeEtaIfReady(force: true);
  }

  Future<void> _recomputeEtaIfReady({bool force = false}) async {
    final key = _etaTargetKey;
    final bus = activeVehicle;
    final uLoc = userLocation.value;
    if (key == null || bus == null || bus.lat == null || bus.lng == null || uLoc == null) {
      etaInfo.value = null;
      return;
    }
    if (!force && etaInfo.value?.key == key) return;

    final token = ++_etaRequestToken;
    final busLat = bus.lat!;
    final busLng = bus.lng!;
    final userLat = uLoc.lat;
    final userLng = uLoc.lng;
    final busSpeed = bus.speedKmh;

    GovEtaInfo buildFallbackEta() {
      final distKm = haversineDistanceKm(busLat, busLng, userLat, userLng);
      final distMeters = (distKm * 1000).round();
      final est = estimateEtaMinutes(distKm, busSpeed);
      return GovEtaInfo(
        key: key,
        mode: 'estimate',
        distanceKm: distKm.toStringAsFixed(1),
        distanceMeters: distMeters,
        durationMinutes: est.durationMinutes,
        formattedDuration: formatEtaDuration(est.durationMinutes, distanceMeters: distMeters),
        assumedSpeedKmh: est.assumedSpeedKmh,
        polylineCoords: [LatLng(busLat, busLng), LatLng(userLat, userLng)],
      );
    }

    etaLoading.value = true;
    try {
      final res = await _govService.computeTrackingRoute(
        originLat: busLat,
        originLng: busLng,
        destLat: userLat,
        destLng: userLng,
      );
      if (token != _etaRequestToken) return;

      if (res.success && res.data != null) {
        final data = res.data!;
        final distMeters = (double.tryParse(data['distanceMeters']?.toString() ?? '0') ?? 0).round();
        final durSeconds = (double.tryParse(data['durationSeconds']?.toString() ?? '0') ?? 0).round();
        final durMinutes = data['durationMinutes'] != null
            ? (int.tryParse(data['durationMinutes'].toString()) ?? (durSeconds / 60).round())
            : (durSeconds / 60).round();
        final encoded = data['polyline']?.toString() ?? '';
        final decoded = encoded.isNotEmpty ? decodePolyline(encoded) : <LatLng>[];

        if (distMeters > 0 || decoded.length > 1) {
          etaInfo.value = GovEtaInfo(
            key: key,
            mode: 'google_routes',
            distanceKm: (distMeters / 1000.0).toStringAsFixed(1),
            distanceMeters: distMeters,
            durationMinutes: durMinutes,
            formattedDuration: formatEtaDuration(durMinutes, distanceMeters: distMeters),
            polylineCoords: decoded.length > 1 ? decoded : [LatLng(busLat, busLng), LatLng(userLat, userLng)],
          );
          _syncMapFitIfNeeded();
          return;
        }
      }
      etaInfo.value = buildFallbackEta();
      _syncMapFitIfNeeded();
    } catch (_) {
      if (token == _etaRequestToken) {
        etaInfo.value = buildFallbackEta();
        _syncMapFitIfNeeded();
      }
    } finally {
      if (token == _etaRequestToken) {
        etaLoading.value = false;
      }
    }
  }

  // Map Fitting & Recentering
  void _syncMapFitIfNeeded() {
    final pins = visibleMapPins;
    final uLoc = userLocation.value;
    final activeEta = (_etaTargetKey != null && etaInfo.value?.key == _etaTargetKey) ? etaInfo.value : null;

    final fitKey = [
      activeVehicleId.value ?? 'ALL',
      pins.map((v) => '${v.id}:${v.lat!.toStringAsFixed(3)},${v.lng!.toStringAsFixed(3)}').join('|'),
      uLoc != null ? '${uLoc.lat.toStringAsFixed(4)},${uLoc.lng.toStringAsFixed(4)}' : 'NO_USER',
      activeEta?.polylineCoords.length ?? 0,
    ].join('::');

    if (_lastFitKey == fitKey) return;
    _lastFitKey = fitKey;
    recenterMap();
  }

  void recenterMap() {
    final pts = <LatLng>[];
    for (final v in visibleMapPins) {
      if (v.lat != null && v.lng != null) pts.add(LatLng(v.lat!, v.lng!));
    }
    final uLoc = userLocation.value;
    if (uLoc != null) pts.add(LatLng(uLoc.lat, uLoc.lng));
    final activeEta = (_etaTargetKey != null && etaInfo.value?.key == _etaTargetKey) ? etaInfo.value : null;
    if (activeEta != null && activeVehicleId.value != null && activeEta.polylineCoords.length > 1) {
      pts.addAll(activeEta.polylineCoords);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        if (pts.length == 1) {
          mapController.move(pts.first, 14.0);
        } else if (pts.length > 1) {
          double minLat = pts.first.latitude;
          double maxLat = pts.first.latitude;
          double minLng = pts.first.longitude;
          double maxLng = pts.first.longitude;
          for (final p in pts) {
            if (p.latitude < minLat) minLat = p.latitude;
            if (p.latitude > maxLat) maxLat = p.latitude;
            if (p.longitude < minLng) minLng = p.longitude;
            if (p.longitude > maxLng) maxLng = p.longitude;
          }
          // Expand slightly if identical points
          if ((maxLat - minLat).abs() < 0.0005 && (maxLng - minLng).abs() < 0.0005) {
            mapController.move(pts.first, 14.0);
          } else {
            final bounds = LatLngBounds(LatLng(minLat, minLng), LatLng(maxLat, maxLng));
            mapController.fitCamera(
              CameraFit.bounds(
                bounds: bounds,
                padding: const EdgeInsets.all(48),
                maxZoom: 15.0,
              ),
            );
          }
        } else {
          mapController.move(defaultMapCenter, 12.0);
        }
      } catch (_) {}
    });
  }

  String getGoogleTileUrl(String style) {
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
  }

  String localizedStatus(String s) {
    switch (s.trim().toLowerCase()) {
      case 'broadcasting':
        return 'gov_tracking.status_broadcasting'.tr;
      case 'standby':
        return 'gov_tracking.status_standby'.tr;
      case 'offline':
        return 'gov_tracking.status_offline'.tr;
      case 'all':
      default:
        return 'gov_tracking.tab_all'.tr;
    }
  }

  ({String label, Color color}) formatSignal(String signal) {
    final s = signal.trim().toLowerCase();
    if (s == 'no_fix' || s == 'no_signal' || s == 'no signal' || s.isEmpty) {
      return (label: 'gov_tracking.signal_no_fix'.tr, color: const Color(0xFF94A3B8));
    }
    if (s == 'good' || s == 'gps_fix' || s == 'gps fix' || s == 'online' || s == 'active') {
      return (label: 'gov_tracking.signal_gps_fix'.tr, color: const Color(0xFF10B981));
    }
    if (s == 'weak' || s == 'weak_signal' || s == 'weak signal' || s == 'poor') {
      return (label: 'weak_signal'.tr, color: const Color(0xFFF59E0B));
    }
    if (s == 'fair' || s == 'moderate') {
      return (label: 'strength_fair'.tr, color: const Color(0xFFF59E0B));
    }
    if (s == 'strong' || s == 'excellent') {
      return (label: 'strength_strong'.tr, color: const Color(0xFF10B981));
    }
    if (s == 'offline' || s == 'disconnected') {
      return (label: 'gov_tracking.status_offline'.tr, color: const Color(0xFF94A3B8));
    }
    return (label: 'wo_urgency_unknown'.tr, color: const Color(0xFF60A5FA));
  }

  void _showSuccess(String msg) {
    Get.snackbar(
      'gov_tracking.title'.tr,
      msg,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(14),
    );
  }

  void _showError(String msg) {
    Get.snackbar(
      'gov_tracking.title'.tr,
      msg,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFEF4444),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(14),
    );
  }
}
