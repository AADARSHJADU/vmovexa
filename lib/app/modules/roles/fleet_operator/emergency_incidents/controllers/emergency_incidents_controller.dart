import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import '../../../../../data/models/fleet_models.dart';
import '../../../../../data/models/incident_model.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../data/services/http_client_service.dart';
import '../../../../../data/services/storage_service.dart';
import '../../../../../theme/app_theme.dart';

class EmergencyIncidentsController extends GetxController {
  final FleetService _fleetService = FleetService.to;
  final ImagePicker _picker = ImagePicker();

  // --- List State (Admin IncidentManagementView Parity) ---
  final RxBool isLoading = false.obs;
  final RxList<IncidentItemModel> incidents = <IncidentItemModel>[].obs;
  final RxString selectedSeverity = 'ALL'.obs; // 'ALL', 'Critical', 'High', 'Medium', 'Low'
  final RxString selectedStatus = 'ALL'.obs; // 'ALL', 'open', 'contacted', 'investigating', 'recovering', 'resolved', 'closed'
  final RxString selectedCategory = 'ALL'.obs; // 'ALL', 'Accident', 'Breakdown', 'Road Condition', 'Traffic Issue', 'Safety Concern'
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();

  final List<String> quickCategories = const [
    'ALL',
    'Accident',
    'Breakdown',
    'Road Condition',
    'Traffic Issue',
    'Safety Concern',
  ];

  final List<String> severityFilterOptions = const [
    'ALL',
    'Critical',
    'High',
    'Medium',
    'Low',
  ];

  final List<String> statusFilterOptions = const [
    'ALL',
    'open',
    'contacted',
    'investigating',
    'recovering',
    'resolved',
    'closed',
  ];

  // Role authority check (Fleet Operator has no clearance to change status or recovered)
  bool get isSuperAdmin => false;

  // --- Detail View State ---
  final RxBool isDetailLoading = false.obs;
  final Rxn<IncidentItemModel> selectedIncident = Rxn<IncidentItemModel>();

  // --- Resolution Form State ---
  final RxBool isUpdatingResolution = false.obs;
  final RxString resolutionStatus = 'contacted'.obs;
  final RxBool contactedDriver = true.obs;
  final TextEditingController contactNotesController = TextEditingController();
  final RxBool recovered = false.obs;
  final TextEditingController resolutionNotesController = TextEditingController();

  // --- Report Incident Stepper State ---
  final RxInt currentStep = 1.obs; // 1: Type & Resources, 2: GPS Location, 3: Medical & Severity, 4: Media & Submit
  final RxBool isSuccessState = false.obs;
  final Rxn<IncidentItemModel> createdIncident = Rxn<IncidentItemModel>();

  // Resources
  final RxBool isResourcesLoading = false.obs;
  final RxBool isSubmittingReport = false.obs;
  final RxBool isDetectingGps = false.obs;
  final RxList<VehicleItemModel> vehiclesList = <VehicleItemModel>[].obs;
  final RxList<DriverItemModel> driversList = <DriverItemModel>[].obs;

  // Step 1: Type & Resources
  final RxnString reportVehicleId = RxnString();
  final RxnString reportDriverId = RxnString();
  final RxString reportIncidentType = 'Road Condition'.obs;
  final TextEditingController reportDescriptionCtrl = TextEditingController();
  final RxList<String> affectedParties = <String>['Vehicle'].obs;

  // Step 2: GPS Location
  final TextEditingController reportLocationCtrl = TextEditingController();
  final TextEditingController reportAddressCtrl = TextEditingController();
  final TextEditingController reportCityCtrl = TextEditingController();
  final TextEditingController reportStateCtrl = TextEditingController();
  final TextEditingController reportPincodeCtrl = TextEditingController();
  final TextEditingController reportCountryCtrl = TextEditingController(text: 'default_country_india'.tr);
  final TextEditingController reportLandmarkCtrl = TextEditingController();
  final TextEditingController reportLatitudeCtrl = TextEditingController();
  final TextEditingController reportLongitudeCtrl = TextEditingController();
  final RxnDouble reportLatitude = RxnDouble();
  final RxnDouble reportLongitude = RxnDouble();
  final RxString reportWeatherConditions = 'Clear'.obs;
  final RxString reportRoadType = 'City Street'.obs;
  final RxString reportMapStyle = 'roadmap'.obs; // 'roadmap' | 'satellite'
  final MapController mapController = MapController();
  final RxBool isReverseGeocoding = false.obs;

  // Step 3: Medical & Severity
  final RxString reportSeverity = 'low'.obs;
  final RxInt reportCasualtyCount = 0.obs;
  final RxInt reportInjuredCount = 0.obs;
  final TextEditingController reportHospitalCtrl = TextEditingController();
  final RxBool reportAmbulanceAssigned = false.obs;
  final TextEditingController reportAmbulanceTimingCtrl = TextEditingController();
  final RxBool reportPoliceNotified = false.obs;
  final TextEditingController reportPoliceStationCtrl = TextEditingController();
  final RxBool reportTowingRequested = false.obs;
  final RxString reportTrafficDisruption = 'none'.obs;

  // Step 4: Media & Submit
  final TextEditingController reportImmediateActionCtrl = TextEditingController();
  final TextEditingController reportContactPhoneCtrl = TextEditingController();
  final RxList<String> reportPhotos = <String>[].obs;
  final RxBool isUploadingPhoto = false.obs;
  final RxList<String> reportVideos = <String>[].obs;
  final RxBool isUploadingVideo = false.obs;

  // Lists matching Web Admin Panel
  final List<String> incidentTypes = const [
    'Accident',
    'Breakdown',
    'Road Condition',
    'Traffic Issue',
    'Passenger Issue',
    'Infrastructure',
    'Safety Concern',
    'Other',
  ];

  final List<String> severityLevels = const [
    'low',
    'medium',
    'high',
    'critical',
  ];

  final List<String> weatherOptions = const [
    'Clear',
    'Rainy / Wet',
    'Fog / Low Visibility',
    'Storm / High Wind',
    'Extreme Heat',
  ];

  final List<String> roadTypeOptions = const [
    'City Street',
    'Highway / Expressway',
    'Transit Corridor / Bus Lane',
    'Intersection / Junction',
    'Bridge / Flyover',
    'Depot / Station Yard',
  ];

  final List<String> trafficDisruptionOptions = const [
    'none',
    'minor_delay',
    'lane_blocked',
    'total_gridlock',
  ];

  final List<String> affectedOptions = const [
    'Passengers',
    'Driver',
    'Vehicle',
    'Infrastructure',
    'Other',
  ];

  // --- Admin Panel Parity Helpers (Active Vehicles, Verified Drivers & Scoping) ---
  static const Set<String> _activeVehicleStatuses = {'active', 'in_depot', 'on_route'};
  static const Set<String> _assignableDriverStatuses = {'available', 'on_duty', 'off_duty'};

  bool isActiveVehicle(VehicleItemModel v) {
    return _activeVehicleStatuses.contains(v.status.trim().toLowerCase());
  }



  bool validateLocationStep() {
    final missing = <String>[
      if (reportAddressCtrl.text.trim().isEmpty) 'street_address_label'.tr,
      if (reportCityCtrl.text.trim().isEmpty) 'city_label'.tr,
      if (reportStateCtrl.text.trim().isEmpty) 'state_label'.tr,
      if (reportPincodeCtrl.text.trim().isEmpty) 'lbl_pincode'.tr,
    ];
    if (missing.isEmpty) return true;

    Get.snackbar(
      'required_field'.tr,
      missing.join(', '),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFF59E0B),
      colorText: Colors.white,
    );
    return false;
  }

  void goToStep(int step) {
    final target = step.clamp(1, 4);
    if (target > 2 && !validateLocationStep()) {
      currentStep.value = 2;
      return;
    }
    currentStep.value = target;
  }

  void goToNextStep() {
    if (currentStep.value == 2 && !validateLocationStep()) return;
    if (currentStep.value < 4) currentStep.value++;
  }

  bool isApprovedDriver(DriverItemModel d) {
    final status = d.status.trim().toLowerCase();
    final userStatus = d.userStatus.trim().toLowerCase();
    return _assignableDriverStatuses.contains(status) &&
        (userStatus.isEmpty || userStatus == 'active') &&
        d.isVerified;
  }

  bool driverBelongsToVehicleScope(DriverItemModel driver, VehicleItemModel vehicle) {
    final vehicleId = vehicle.id;
    if (driver.assignedBusId != null && driver.assignedBusId!.toString() == vehicleId) {
      return true;
    }

    final vehicleFleetId = vehicle.fleetId?.toString() ?? '';
    final driverFleetIds = [
      driver.fleetId ?? '',
      driver.fleetOperatorId ?? '',
      driver.createdById,
    ].where((id) => id.trim().isNotEmpty).toList();

    if (vehicleFleetId.isNotEmpty && driverFleetIds.isNotEmpty) {
      return driverFleetIds.any((id) => id == vehicleFleetId);
    }

    final vehicleDepotId = vehicle.depotId?.toString() ?? '';
    final driverDepotId = driver.depotId?.toString() ?? '';
    return vehicleDepotId.isNotEmpty && driverDepotId.isNotEmpty && driverDepotId == vehicleDepotId;
  }

  // Helper for safe element lookup
  T? _firstOrNull<T>(Iterable<T> list, bool Function(T) test) {
    for (final item in list) {
      if (test(item)) return item;
    }
    return null;
  }

  // Auto-linking Driver / Vehicle Helpers
  VehicleItemModel? get selectedVehicle {
    if (reportVehicleId.value == null || reportVehicleId.value!.isEmpty) return null;
    return _firstOrNull(vehiclesList, (v) => v.id.toString() == reportVehicleId.value.toString());
  }

  DriverItemModel? getAssignedDriverForVehicle(VehicleItemModel? v) {
    if (v == null) return null;
    final assignedId = v.assignedDriverId?.toString() ?? '';
    if (assignedId.isNotEmpty) {
      final match = _firstOrNull(driversList, (d) => d.id.toString() == assignedId);
      if (match != null) return match;
      if (v.rawDriver != null) {
        final embedded = DriverItemModel.fromJson(v.rawDriver!);
        if (isApprovedDriver(embedded)) return embedded;
      }
      return null;
    }
    return _firstOrNull(
      driversList,
      (d) =>
          (d.assignedBusId != null && d.assignedBusId.toString() == v.id.toString()) ||
          (d.assignedVehicleReg != null && d.assignedVehicleReg!.isNotEmpty && d.assignedVehicleReg == v.registrationNumber),
    );
  }

  DriverItemModel? get assignedDriverForSelectedVeh => getAssignedDriverForVehicle(selectedVehicle);

  List<DriverItemModel> get scopedDriversForSelectedVeh {
    final v = selectedVehicle;
    if (v == null) return const [];
    return driversList.where((d) => driverBelongsToVehicleScope(d, v)).toList();
  }

  List<DriverItemModel> get otherScopedDriversForSelectedVeh {
    final assignedId = assignedDriverForSelectedVeh?.id;
    return scopedDriversForSelectedVeh
        .where((d) => assignedId == null || d.id.toString() != assignedId.toString())
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      if (args['vehicleId'] != null) {
        reportVehicleId.value = args['vehicleId'].toString();
      }
      if (args['driverId'] != null) {
        reportDriverId.value = args['driverId'].toString();
      }
    }

    searchController.addListener(() {
      searchQuery.value = searchController.text.trim();
    });
    fetchIncidents();
  }

  @override
  void onClose() {
    searchController.dispose();
    contactNotesController.dispose();
    resolutionNotesController.dispose();
    reportDescriptionCtrl.dispose();
    reportLocationCtrl.dispose();
    reportAddressCtrl.dispose();
    reportCityCtrl.dispose();
    reportStateCtrl.dispose();
    reportPincodeCtrl.dispose();
    reportCountryCtrl.dispose();
    reportLandmarkCtrl.dispose();
    reportLatitudeCtrl.dispose();
    reportLongitudeCtrl.dispose();
    reportHospitalCtrl.dispose();
    reportAmbulanceTimingCtrl.dispose();
    reportPoliceStationCtrl.dispose();
    reportImmediateActionCtrl.dispose();
    reportContactPhoneCtrl.dispose();
    mapController.dispose();
    super.onClose();
  }

  // --- KPI Getters (Admin Parity) ---
  int get totalCount => incidents.length;
  int get criticalCount => incidents.where((i) => i.isCritical).length;
  int get contactedCount => incidents.where((i) => i.contactedDriver).length;
  int get openCount => incidents.where((i) => !i.isResolved).length;

  bool get hasActiveFilters =>
      searchQuery.value.isNotEmpty ||
      selectedSeverity.value != 'ALL' ||
      selectedCategory.value != 'ALL' ||
      selectedStatus.value != 'ALL';

  void resetFilters() {
    searchController.clear();
    searchQuery.value = '';
    selectedSeverity.value = 'ALL';
    selectedCategory.value = 'ALL';
    selectedStatus.value = 'ALL';
  }

  // --- Filtered List (Admin IncidentManagementView Parity) ---
  List<IncidentItemModel> get filteredIncidents {
    return incidents.where((inc) {
      // 1. Severity Dropdown Filter
      final sev = inc.severity.trim().isNotEmpty ? inc.severity.toLowerCase() : 'low';
      final matchesSeverity = selectedSeverity.value == 'ALL' ||
          sev == selectedSeverity.value.toLowerCase();
      if (!matchesSeverity) return false;

      // 2. Status Dropdown Filter
      final st = inc.status.trim().isNotEmpty ? inc.status.toLowerCase() : 'open';
      final matchesStatus = selectedStatus.value == 'ALL' ||
          st == selectedStatus.value.toLowerCase();
      if (!matchesStatus) return false;

      // 3. Quick Category Filter (Admin substring matching)
      final type = inc.incidentType.toLowerCase();
      final matchesType = selectedCategory.value == 'ALL' ||
          type.contains(selectedCategory.value.toLowerCase());
      if (!matchesType) return false;

      // 4. Search Query Filter (9 Admin fields)
      if (searchQuery.value.isNotEmpty) {
        final q = searchQuery.value.toLowerCase();
        final vehCode = inc.vehicle != null
            ? (inc.vehicle!['code'] ??
                    inc.vehicle!['bus_number'] ??
                    inc.vehicle!['registration_number'] ??
                    inc.vehicle!['registrationNumber'] ??
                    '')
                .toString()
                .toLowerCase()
            : inc.displayVehicleNumber.toLowerCase();
        final drvName = inc.driver != null
            ? (inc.driver!['name'] ?? inc.driver!['user']?['name'] ?? '')
                .toString()
                .toLowerCase()
            : inc.displayDriverName.toLowerCase();

        final matchesSearch = inc.id.toLowerCase().contains(q) ||
            type.contains(q) ||
            inc.description.toLowerCase().contains(q) ||
            (inc.location ?? '').toLowerCase().contains(q) ||
            (inc.landmark ?? '').toLowerCase().contains(q) ||
            drvName.contains(q) ||
            vehCode.contains(q) ||
            (inc.hospitalName ?? '').toLowerCase().contains(q) ||
            (inc.policeStationName ?? '').toLowerCase().contains(q);

        if (!matchesSearch) return false;
      }

      return true;
    }).toList();
  }

  // --- API Calls ---
  Future<void> fetchIncidents() async {
    isLoading.value = true;
    try {
      final res = await _fleetService.getIncidents(limit: 100);
      if (res.success && res.data != null) {
        incidents.assignAll(res.data!);
      } else {
        if (incidents.isEmpty) {
          incidents.clear();
        }
      }
    } catch (e) {
      Get.snackbar(
        'notice'.tr,
        'could_not_refresh_incidents'.trParams({'err': e.toString()}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: FleetOpPalette.current.dialogBg,
        colorText: FleetOpPalette.current.textPrimary,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectIncidentForDetail(IncidentItemModel inc) async {
    selectedIncident.value = inc;
    resolutionStatus.value = inc.status.isNotEmpty ? inc.status : 'contacted';
    contactedDriver.value = inc.contactedDriver;
    contactNotesController.text = inc.contactNotes ?? '';
    recovered.value = inc.recovered;
    resolutionNotesController.text = inc.resolutionNotes ?? '';

    isDetailLoading.value = true;
    try {
      final res = await _fleetService.getIncidentById(inc.id);
      if (res.success && res.data != null) {
        selectedIncident.value = res.data;
        resolutionStatus.value = res.data!.status;
        contactedDriver.value = res.data!.contactedDriver;
        contactNotesController.text = res.data!.contactNotes ?? '';
        recovered.value = res.data!.recovered;
        resolutionNotesController.text = res.data!.resolutionNotes ?? '';
      }
    } catch (_) {
      // Keep existing data
    } finally {
      isDetailLoading.value = false;
    }
  }

  void toggleRecovered() {
    if (!isSuperAdmin) {
      Get.snackbar(
        'access_restricted'.tr,
        'super_admin_recovery_restricted'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFF59E0B),
        colorText: Colors.white,
        icon: const Icon(Icons.lock_rounded, color: Colors.white),
        duration: const Duration(seconds: 3),
      );
      return;
    }
    recovered.value = !recovered.value;
  }

  void notifyStatusRestricted() {
    Get.snackbar(
      'access_restricted'.tr,
      'super_admin_status_restricted'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFF59E0B),
      colorText: Colors.white,
      icon: const Icon(Icons.lock_rounded, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

  Future<void> saveResolution() async {
    final inc = selectedIncident.value;
    if (inc == null) return;

    isUpdatingResolution.value = true;
    try {
      // In Fleet Operator role, only driver voice contact and notes are allowed to be updated.
      // Status and recovered are guarded for Super Admin only.
      final payload = isSuperAdmin
          ? {
              'status': resolutionStatus.value,
              'contactedDriver': contactedDriver.value,
              'contactNotes': contactNotesController.text.trim(),
              'recovered': recovered.value,
              'resolutionNotes': resolutionNotesController.text.trim(),
            }
          : {
              'contactedDriver': contactedDriver.value,
              'contactNotes': contactNotesController.text.trim(),
              'resolutionNotes': resolutionNotesController.text.trim(),
            };

      final res = await _fleetService.updateIncidentResolution(inc.id, payload);
      if (res.success) {
        Get.snackbar(
          'updated_successfully'.tr,
          'driver_contact_notes_saved_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        await fetchIncidents();
        await selectIncidentForDetail(inc);
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_update_resolution'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isUpdatingResolution.value = false;
    }
  }

  // --- Report Incident Actions ---
  Future<void> loadReportResources() async {
    isResourcesLoading.value = true;
    try {
      final vRes = await _fleetService.getVehicles(
        limit: 100,
        excludeStatus: 'pending_approval,pending,rejected,maintenance,offline',
      );
      if (vRes.success && vRes.data != null) {
        vehiclesList.assignAll(vRes.data!.where(isActiveVehicle).toList());
      }

      final dRes = await _fleetService.getDrivers(
        limit: 100,
        excludeStatus: 'pending_approval,pending,rejected',
      );
      if (dRes.success && dRes.data != null) {
        driversList.assignAll(dRes.data!.where(isApprovedDriver).toList());
      }

      // Auto-link driver if vehicle was passed from trip details
      if (reportVehicleId.value != null && reportVehicleId.value!.isNotEmpty && (reportDriverId.value == null || reportDriverId.value!.isEmpty)) {
        final foundVeh = _firstOrNull(vehiclesList, (v) => v.id.toString() == reportVehicleId.value.toString());
        if (foundVeh != null) {
          final assigned = getAssignedDriverForVehicle(foundVeh);
          if (assigned != null) {
            reportDriverId.value = assigned.id;
          }
        }
      }
    } catch (_) {
      // Non-critical fallback
    } finally {
      isResourcesLoading.value = false;
    }
  }

  void onReportVehicleChanged(String? vId) {
    if (vId == null || vId.isEmpty) {
      reportVehicleId.value = null;
      reportDriverId.value = null;
      return;
    }

    reportVehicleId.value = vId;
    reportDriverId.value = null;
    final foundVeh = _firstOrNull(vehiclesList, (v) => v.id.toString() == vId.toString());
    if (foundVeh != null) {
      // If vehicle has coordinates and none is set yet, initialize map pin
      if (reportLatitude.value == null && foundVeh.startLatitude != null && foundVeh.startLongitude != null) {
        setLocationFromCoordinates(foundVeh.startLatitude!, foundVeh.startLongitude!, fetchAddress: true);
      }
      final assigned = getAssignedDriverForVehicle(foundVeh);
      if (assigned != null) {
        reportDriverId.value = assigned.id;
        Get.snackbar(
          'driver_auto_linked'.tr,
          'driver_auto_selected_msg'.trParams({'driver': assigned.name, 'bus': foundVeh.registrationNumber}),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: AppTheme.gradientBlue,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    }
  }

  void onReportDriverChanged(String? dId) {
    reportDriverId.value = (dId == null || dId.isEmpty) ? null : dId;
    if (dId != null && dId.isNotEmpty && (reportVehicleId.value == null || reportVehicleId.value!.isEmpty)) {
      final foundDriver = _firstOrNull(driversList, (d) => d.id.toString() == dId.toString());
      if (foundDriver != null && foundDriver.assignedBusId != null && foundDriver.assignedBusId!.isNotEmpty) {
        final foundVeh = _firstOrNull(vehiclesList, (v) => v.id.toString() == foundDriver.assignedBusId.toString());
        if (foundVeh != null) {
          reportVehicleId.value = foundVeh.id;
          Get.snackbar(
            'vehicle_auto_linked'.tr,
            'bus_auto_selected_msg'.trParams({'bus': foundVeh.registrationNumber, 'driver': foundDriver.name}),
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: AppTheme.gradientBlue,
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
        }
      }
    }
  }

  void toggleAffectedParty(String party) {
    if (affectedParties.contains(party)) {
      affectedParties.remove(party);
    } else {
      affectedParties.add(party);
    }
  }

  void moveMapTo(double lat, double lng, {double zoom = 15.0}) {
    try {
      mapController.move(LatLng(lat, lng), zoom);
    } catch (_) {}
  }

  void zoomInMap() {
    try {
      final currentZoom = mapController.camera.zoom;
      final center = mapController.camera.center;
      mapController.move(center, (currentZoom + 1.0).clamp(3.0, 18.0));
    } catch (_) {}
  }

  void zoomOutMap() {
    try {
      final currentZoom = mapController.camera.zoom;
      final center = mapController.camera.center;
      mapController.move(center, (currentZoom - 1.0).clamp(3.0, 18.0));
    } catch (_) {}
  }

  void recenterMapToPin() {
    final hasPin = reportLatitude.value != null && reportLongitude.value != null;
    final lat = reportLatitude.value ?? 20.5937;
    final lng = reportLongitude.value ?? 78.9629;
    moveMapTo(lat, lng, zoom: hasPin ? 15.0 : 5.0);
  }

  Future<void> setLocationFromCoordinates(double lat, double lng, {bool fetchAddress = true}) async {
    reportLatitude.value = lat;
    reportLongitude.value = lng;
    reportLatitudeCtrl.text = lat.toStringAsFixed(6);
    reportLongitudeCtrl.text = lng.toStringAsFixed(6);

    moveMapTo(lat, lng);

    if (fetchAddress) {
      isReverseGeocoding.value = true;
      try {
        final uri = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lng');
        final res = await http.get(uri, headers: {'User-Agent': 'VmovexaDOOHApp/1.0'});
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          if (data is Map<String, dynamic>) {
            final addressMap = data['address'] as Map<String, dynamic>?;
            final displayName = data['display_name']?.toString() ?? '';
            final city = addressMap?['city'] ?? addressMap?['town'] ?? addressMap?['village'] ?? addressMap?['county'] ?? '';
            final state = addressMap?['state'] ?? '';
            final postcode = addressMap?['postcode'] ?? '';
            final country = addressMap?['country'] ?? '';
            final road = addressMap?['road'] ?? addressMap?['suburb'] ?? addressMap?['neighbourhood'] ?? '';

            if (displayName.isNotEmpty) {
              reportLocationCtrl.text = displayName;
              reportAddressCtrl.text = displayName;
            }
            if (city.toString().isNotEmpty) reportCityCtrl.text = city.toString();
            if (state.toString().isNotEmpty) reportStateCtrl.text = state.toString();
            if (postcode.toString().isNotEmpty) reportPincodeCtrl.text = postcode.toString();
            if (country.toString().isNotEmpty) reportCountryCtrl.text = country.toString();
            if (road.toString().isNotEmpty && reportLandmarkCtrl.text.isEmpty) {
              reportLandmarkCtrl.text = road.toString();
            }
          }
        }
      } catch (_) {
        if (reportLocationCtrl.text.isEmpty) {
          reportLocationCtrl.text = 'incident_pin_coords'.trParams({
            'lat': lat.toStringAsFixed(4),
            'lng': lng.toStringAsFixed(4),
          });
        }
      } finally {
        isReverseGeocoding.value = false;
      }
    }
  }

  void onReportPlaceSelected(GooglePlaceItemModel place) {
    if (place.formattedAddress.isNotEmpty) {
      reportLocationCtrl.text = place.formattedAddress;
      reportAddressCtrl.text = place.formattedAddress;
    } else if (place.name.isNotEmpty) {
      reportLocationCtrl.text = place.name;
      reportAddressCtrl.text = place.name;
    }
    if (place.city != null && place.city!.isNotEmpty) {
      reportCityCtrl.text = place.city!;
    }
    if (place.state != null && place.state!.isNotEmpty) {
      reportStateCtrl.text = place.state!;
    }
    if (place.pincode != null && place.pincode!.isNotEmpty) {
      reportPincodeCtrl.text = place.pincode!;
    }
    if (place.latitude != null) {
      reportLatitude.value = place.latitude;
      reportLatitudeCtrl.text = place.latitude.toString();
    }
    if (place.longitude != null) {
      reportLongitude.value = place.longitude;
      reportLongitudeCtrl.text = place.longitude.toString();
    }
    if (place.latitude != null && place.longitude != null) {
      moveMapTo(place.latitude!, place.longitude!, zoom: 15.0);
    }
  }

  Future<void> detectCurrentGps() async {
    isDetectingGps.value = true;
    try {
      final veh = selectedVehicle;
      double? lat = double.tryParse(reportLatitudeCtrl.text.trim()) ?? reportLatitude.value;
      double? lng = double.tryParse(reportLongitudeCtrl.text.trim()) ?? reportLongitude.value;

      if ((lat == null || lng == null) && veh != null && veh.startLatitude != null && veh.startLongitude != null) {
        lat = veh.startLatitude;
        lng = veh.startLongitude;
      }

      if (lat == null || lng == null) {
        Get.snackbar(
          'gps_coords_unavailable_title'.tr,
          'gps_coords_unavailable_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFF59E0B),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      await setLocationFromCoordinates(lat, lng, fetchAddress: true);

      Get.snackbar(
        'gps_locked'.tr,
        'gps_coords_locked_msg'.trParams({'lat': reportLatitudeCtrl.text, 'lng': reportLongitudeCtrl.text}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } finally {
      isDetectingGps.value = false;
    }
  }

  Future<void> pickPhoto() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked != null) {
        isUploadingPhoto.value = true;
        final uploadRes = await HttpClientService.to.uploadFile(
          filePath: picked.path,
          purpose: 'incident_photo',
        );
        if (uploadRes.success && uploadRes.data != null) {
          final url = uploadRes.data!['url'] ??
              uploadRes.data!['path'] ??
              uploadRes.data!['fileUrl'] ??
              uploadRes.data!['filePath'];
          if (url != null) {
            reportPhotos.add(url.toString());
            Get.snackbar(
              'evidence_attached'.tr,
              'photo_uploaded_successfully'.tr,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xFF10B981),
              colorText: Colors.white,
            );
          } else {
            reportPhotos.add(picked.path);
          }
        } else {
          reportPhotos.add(picked.path);
        }
      }
    } catch (e) {
      Get.snackbar(
        'upload_error'.tr,
        'could_not_attach_photo'.trParams({'err': e.toString()}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isUploadingPhoto.value = false;
    }
  }

  void removePhoto(int index) {
    if (index >= 0 && index < reportPhotos.length) {
      reportPhotos.removeAt(index);
    }
  }

  Future<void> pickVideo() async {
    try {
      final picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked != null) {
        isUploadingVideo.value = true;
        final uploadRes = await HttpClientService.to.uploadFile(
          filePath: picked.path,
          purpose: 'incident_video',
        );
        if (uploadRes.success && uploadRes.data != null) {
          final url = uploadRes.data!['url'] ??
              uploadRes.data!['path'] ??
              uploadRes.data!['fileUrl'] ??
              uploadRes.data!['filePath'];
          if (url != null) {
            reportVideos.add(url.toString());
            Get.snackbar(
              'video_attached'.tr,
              'video_attached_success_msg'.tr,
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xFF10B981),
              colorText: Colors.white,
            );
          } else {
            reportVideos.add(picked.path);
          }
        } else {
          reportVideos.add(picked.path);
        }
      }
    } catch (e) {
      Get.snackbar(
        'upload_error'.tr,
        'could_not_attach_video'.trParams({'err': e.toString()}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isUploadingVideo.value = false;
    }
  }

  void removeVideo(int index) {
    if (index >= 0 && index < reportVideos.length) {
      reportVideos.removeAt(index);
    }
  }

  // --- Step Navigation ---
  // void goToStep(int step) {
  //   currentStep.value = step.clamp(1, 4);
  // }
  //
  // void goToNextStep() {
  //   if (currentStep.value < 4) {
  //     currentStep.value++;
  //   }
  // }

  void goToPreviousStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    }
  }

  Future<void> submitReportIncident() async {
    if (reportDescriptionCtrl.text.trim().isEmpty) {
      currentStep.value = 1;
      Get.snackbar(
        'required_field'.tr,
        'please_enter_incident_desc'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFF59E0B),
        colorText: Colors.white,
      );
      return;
    }

    isSubmittingReport.value = true;
    try {
      final cityText = reportCityCtrl.text.trim();
      final stateText = reportStateCtrl.text.trim();
      final loc = reportLocationCtrl.text.trim().isNotEmpty
          ? reportLocationCtrl.text.trim()
          : (reportAddressCtrl.text.trim().isNotEmpty
              ? reportAddressCtrl.text.trim()
              : (cityText.isNotEmpty
                  ? '$cityText${stateText.isNotEmpty ? ", $stateText" : ""}'
                  : 'incident_scene_fallback'.tr));

      final lat = double.tryParse(reportLatitudeCtrl.text.trim()) ?? reportLatitude.value;
      final lng = double.tryParse(reportLongitudeCtrl.text.trim()) ?? reportLongitude.value;

      dynamic orgId = selectedVehicle?.organizationId;
      if (orgId == null && Get.isRegistered<StorageService>()) {
        orgId = StorageService.to.getUser()?.organizationId;
      }

      final payload = {
        if (orgId != null && orgId.toString().isNotEmpty) ...{
          'organization_id': int.tryParse(orgId.toString()) ?? orgId,
          'organizationId': int.tryParse(orgId.toString()) ?? orgId,
        },
        if (reportVehicleId.value != null && reportVehicleId.value!.isNotEmpty) ...{
          'vehicle_id': reportVehicleId.value,
          'vehicleId': int.tryParse(reportVehicleId.value!) ?? reportVehicleId.value,
        },
        if (reportDriverId.value != null && reportDriverId.value!.isNotEmpty) ...{
          'driver_id': reportDriverId.value,
          'driverId': int.tryParse(reportDriverId.value!) ?? reportDriverId.value,
        },
        'incident_type': reportIncidentType.value,
        'incidentType': reportIncidentType.value,
        'severity': reportSeverity.value.toLowerCase(),
        'description': reportDescriptionCtrl.text.trim(),
        'location': loc,
        if (reportAddressCtrl.text.trim().isNotEmpty) 'address': reportAddressCtrl.text.trim(),
        if (cityText.isNotEmpty) 'city': cityText,
        if (stateText.isNotEmpty) 'state': stateText,
        if (reportPincodeCtrl.text.trim().isNotEmpty) 'pincode': reportPincodeCtrl.text.trim(),
        if (reportCountryCtrl.text.trim().isNotEmpty) 'country': reportCountryCtrl.text.trim(),
        'landmark': reportLandmarkCtrl.text.trim(),
        'latitude': ?lat,
        'longitude': ?lng,
        'dead_casualty': reportCasualtyCount.value,
        'deadCasualty': reportCasualtyCount.value,
        'injured_count': reportInjuredCount.value,
        'injuredCount': reportInjuredCount.value,
        'hospital_name': reportHospitalCtrl.text.trim(),
        'hospitalName': reportHospitalCtrl.text.trim(),
        'ambulance_assigned': reportAmbulanceAssigned.value,
        'ambulanceAssigned': reportAmbulanceAssigned.value,
        'ambulance_timing': reportAmbulanceTimingCtrl.text.trim(),
        'ambulanceTiming': reportAmbulanceTimingCtrl.text.trim(),
        'police_notified': reportPoliceNotified.value,
        'policeNotified': reportPoliceNotified.value,
        'police_station_name': reportPoliceStationCtrl.text.trim(),
        'policeStationName': reportPoliceStationCtrl.text.trim(),
        'towing_requested': reportTowingRequested.value,
        'towingRequested': reportTowingRequested.value,
        'weather_conditions': reportWeatherConditions.value,
        'weatherConditions': reportWeatherConditions.value,
        'road_type': reportRoadType.value,
        'roadType': reportRoadType.value,
        'traffic_disruption_level': reportTrafficDisruption.value,
        'trafficDisruptionLevel': reportTrafficDisruption.value,
        'immediate_action': reportImmediateActionCtrl.text.trim(),
        'immediateAction': reportImmediateActionCtrl.text.trim(),
        'contactPreference': 'Yes',
        'contact_preference': 'Yes',
        'contact_number': reportContactPhoneCtrl.text.trim(),
        'contactNumber': reportContactPhoneCtrl.text.trim(),
        'affected_parties': affectedParties.toList(),
        'affectedParties': affectedParties.toList(),
        'photos': reportPhotos.toList(),
        'videos': reportVideos.toList(),
      };

      final res = await _fleetService.createIncident(payload);
      if (res.success) {
        IncidentItemModel? inc;
        if (res.data is Map<String, dynamic>) {
          final map = res.data as Map<String, dynamic>;
          if (map['incident'] is Map<String, dynamic>) {
            inc = IncidentItemModel.fromJson(map['incident']);
          } else {
            inc = IncidentItemModel.fromJson(map);
          }
        }
        inc ??= IncidentItemModel(
          id: 'INC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
          incidentType: reportIncidentType.value,
          severity: reportSeverity.value,
          status: 'OPEN',
          description: reportDescriptionCtrl.text.trim(),
          location: loc,
          landmark: reportLandmarkCtrl.text.trim(),
          latitude: lat,
          longitude: lng,
          deadCasualty: reportCasualtyCount.value,
          injuredCount: reportInjuredCount.value,
          photos: reportPhotos.toList(),
          videos: reportVideos.toList(),
          createdAt: DateTime.now().toIso8601String(),
        );

        createdIncident.value = inc;
        isSuccessState.value = true;
        await fetchIncidents();
      } else {
        Get.snackbar(
          'submission_failed'.tr,
          res.message ?? 'could_not_log_incident'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isSubmittingReport.value = false;
    }
  }

  void resetReportForm() {
    currentStep.value = 1;
    isSuccessState.value = false;
    createdIncident.value = null;
    reportVehicleId.value = null;
    reportDriverId.value = null;
    reportIncidentType.value = 'Road Condition';
    reportSeverity.value = 'low';
    affectedParties.assignAll(['Vehicle']);
    reportDescriptionCtrl.clear();
    reportLocationCtrl.clear();
    reportAddressCtrl.clear();
    reportCityCtrl.clear();
    reportStateCtrl.clear();
    reportPincodeCtrl.clear();
    reportCountryCtrl.text = 'India';
    reportLandmarkCtrl.clear();
    reportLatitudeCtrl.clear();
    reportLongitudeCtrl.clear();
    reportLatitude.value = null;
    reportLongitude.value = null;
    reportWeatherConditions.value = 'Clear';
    reportRoadType.value = 'City Street';
    reportMapStyle.value = 'roadmap';
    reportCasualtyCount.value = 0;
    reportInjuredCount.value = 0;
    reportHospitalCtrl.clear();
    reportAmbulanceAssigned.value = false;
    reportAmbulanceTimingCtrl.clear();
    reportPoliceNotified.value = false;
    reportPoliceStationCtrl.clear();
    reportTowingRequested.value = false;
    reportTrafficDisruption.value = 'none';
    reportImmediateActionCtrl.clear();
    reportContactPhoneCtrl.clear();
    reportPhotos.clear();
    reportVideos.clear();
  }
}
