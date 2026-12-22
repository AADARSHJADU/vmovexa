// lib/app/modules/roles/government/dashboard/controllers/government_dashboard_controller.dart
import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/data/services/government_service.dart';
import 'package:vmovexa/app/data/services/http_client_service.dart';
import 'package:vmovexa/app/widgets/app_logout_dialog.dart';

// Alias for backwards compatibility with any existing view references
typedef GovCampaign = GovCampaignModel;

class GovernmentDashboardController extends GetxController {
  final GovernmentService _govService = GovernmentService.to;
  final AuthService _authService = AuthService.to;

  final RxInt selectedNavIndex = 0.obs;
  final RxString selectedAnalyticsSubTab = 'Overview'.obs;

  // Loading States
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isBroadcasting = false.obs;
  final RxBool isUploadingMedia = false.obs;

  // Live Data Observables
  final Rx<GovAnalyticsModel> analytics = GovAnalyticsModel().obs;
  final RxList<GovCampaignModel> campaigns = <GovCampaignModel>[].obs;
  final RxList<GovCampaignModel> filteredCampaigns = <GovCampaignModel>[].obs;
  final RxList<EmergencyBroadcastModel> emergencyBroadcasts = <EmergencyBroadcastModel>[].obs;
  final Rx<LiveTrackingDataModel> liveTracking = LiveTrackingDataModel().obs;
  final Rxn<EmergencyBroadcastModel> activeAlert = Rxn<EmergencyBroadcastModel>();

  // Filter & Search
  static const List<String> campaignTabs = [
    'All',
    'Approved',
    'Running',
    'Under Review',
    'Scheduled',
    'Draft',
    'Completed',
    'Paused',
    'Rejected',
  ];

  final RxString campaignsFilterTab = 'All'.obs;
  final campaignSearchController = TextEditingController();
  final RxString campaignSearchQuery = ''.obs;
  final RxString sortBy = 'Recent'.obs; // 'Recent', 'Name', 'Budget-High', 'Budget-Low', 'Screens'
  final RxMap<String, int> tabCounts = <String, int>{}.obs;

  // Emergency Broadcast Form Fields (Mirroring GovEmergencyBroadcastPage.jsx)
  final alertHeadlineController = TextEditingController();
  final RxInt headlineCharLength = 0.obs;
  final emergencyNumberController = TextEditingController();
  final RxString selectedSeverity = 'Critical'.obs; // Critical, High, Medium, Low
  final RxBool targetAllScreens = true.obs;
  final RxList<Map<String, dynamic>> selectedTargets = <Map<String, dynamic>>[].obs;
  final RxBool sendPushNotification = true.obs;
  final RxString autoExpireAlert = '6 Hours'.obs;
  final RxList<EmergencyMediaItem> mediaItems = <EmergencyMediaItem>[].obs;
  final RxInt selectedPreviewIndex = 0.obs;
  final RxString activeCreativeTab = 'All'.obs; // 'All', 'Image', 'Video', 'PDF', 'URL'
  final mediaUrlInputController = TextEditingController();

  // Emergency Geofence Targeting matching Admin Panel & GeofencePicker
  final RxList<GovGeofenceModel> emergencyGeofences = <GovGeofenceModel>[].obs;
  final Rxn<TargetingPreviewModel> emergencyTargetingPreview = Rxn<TargetingPreviewModel>();
  final RxBool isLoadingEmergencyPreview = false.obs;

  final RxInt activeEmergencyGeofenceIndex = 0.obs;
  final locationSearchController = TextEditingController();
  final RxList<GooglePlaceItemModel> locationPredictions = <GooglePlaceItemModel>[].obs;
  final RxBool isSearchingLocation = false.obs;
  final RxBool isCoordinatesExpanded = false.obs;
  final latitudeInputController = TextEditingController();
  final longitudeInputController = TextEditingController();
  final radiusInputController = TextEditingController();
  Timer? _locationSearchDebounce;

  GovGeofenceModel? get activeEmergencyGeofence {
    if (emergencyGeofences.isEmpty) return null;
    final idx = activeEmergencyGeofenceIndex.value.clamp(0, emergencyGeofences.length - 1);
    return emergencyGeofences[idx];
  }

  void syncActiveEmergencyGeofenceInputs() {
    final cur = activeEmergencyGeofence;
    if (cur != null) {
      latitudeInputController.text = cur.latitude != null ? cur.latitude.toString() : '';
      longitudeInputController.text = cur.longitude != null ? cur.longitude.toString() : '';
      radiusInputController.text = cur.radiusKm.toStringAsFixed(1);
    } else {
      latitudeInputController.clear();
      longitudeInputController.clear();
      radiusInputController.text = '2.0';
    }
  }

  void setActiveEmergencyGeofence(int index) {
    if (index >= 0 && index < emergencyGeofences.length) {
      activeEmergencyGeofenceIndex.value = index;
      syncActiveEmergencyGeofenceInputs();
      final cur = emergencyGeofences[index];
      if (cur.label.isNotEmpty && !cur.label.startsWith('Zone ')) {
        locationSearchController.text = cur.label;
      } else {
        locationSearchController.clear();
      }
      locationPredictions.clear();
    }
  }

  void addEmergencyGeofence({
    String label = '',
    String address = '',
    double latitude = 22.7196,
    double longitude = 75.8577,
    int radiusM = 2000,
  }) {
    final newFence = GovGeofenceModel(
      label: label.isNotEmpty ? label : 'geofence_selected_location'.tr,
      address: address,
      latitude: latitude,
      longitude: longitude,
      radiusM: radiusM,
    );
    emergencyGeofences.add(newFence);
    activeEmergencyGeofenceIndex.value = emergencyGeofences.length - 1;
    syncActiveEmergencyGeofenceInputs();
    locationSearchController.clear();
    locationPredictions.clear();
    fetchEmergencyTargetingPreview();
  }

  void updateActiveEmergencyGeofence(GovGeofenceModel updated) {
    if (emergencyGeofences.isEmpty) {
      addEmergencyGeofence(
        label: updated.label,
        address: updated.address,
        latitude: updated.latitude ?? 22.7196,
        longitude: updated.longitude ?? 75.8577,
        radiusM: updated.radiusM,
      );
      return;
    }
    final idx = activeEmergencyGeofenceIndex.value.clamp(0, emergencyGeofences.length - 1);
    emergencyGeofences[idx] = updated;
    syncActiveEmergencyGeofenceInputs();
    fetchEmergencyTargetingPreview();
  }

  void updateEmergencyGeofence(int index, GovGeofenceModel updated) {
    if (index >= 0 && index < emergencyGeofences.length) {
      emergencyGeofences[index] = updated;
      if (index == activeEmergencyGeofenceIndex.value) {
        syncActiveEmergencyGeofenceInputs();
      }
      fetchEmergencyTargetingPreview();
    }
  }

  void removeEmergencyGeofence(int index) {
    if (index >= 0 && index < emergencyGeofences.length) {
      emergencyGeofences.removeAt(index);
      if (emergencyGeofences.isEmpty) {
        activeEmergencyGeofenceIndex.value = 0;
        syncActiveEmergencyGeofenceInputs();
        locationSearchController.clear();
        locationPredictions.clear();
        emergencyTargetingPreview.value = null;
      } else {
        if (activeEmergencyGeofenceIndex.value >= emergencyGeofences.length) {
          activeEmergencyGeofenceIndex.value = emergencyGeofences.length - 1;
        }
        syncActiveEmergencyGeofenceInputs();
        fetchEmergencyTargetingPreview();
      }
    }
  }

  void onLocationSearchChanged(String query) {
    _locationSearchDebounce?.cancel();
    if (query.trim().length < 3) {
      locationPredictions.clear();
      isSearchingLocation.value = false;
      return;
    }
    isSearchingLocation.value = true;
    _locationSearchDebounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final res = await FleetService.to.searchGooglePlaces(query.trim());
        if (res.success && res.data != null) {
          locationPredictions.assignAll(res.data!);
        } else {
          locationPredictions.clear();
        }
      } catch (e) {
        locationPredictions.clear();
      } finally {
        isSearchingLocation.value = false;
      }
    });
  }

  void selectPlacePrediction(GooglePlaceItemModel place) {
    final lat = place.latitude ?? 22.7196;
    final lng = place.longitude ?? 75.8577;
    final label = place.name.isNotEmpty
        ? place.name
        : (place.formattedAddress.isNotEmpty ? place.formattedAddress : 'geofence_selected_location'.tr);
    final address = place.formattedAddress;

    updateActiveCoordinates(lat, lng, label: label, address: address);
    locationSearchController.text = label;
    locationPredictions.clear();
  }

  void selectMapCoordinates(double lat, double lng) {
    updateActiveCoordinates(lat, lng);
  }

  void updateActiveRadiusKm(double km) {
    final cur = activeEmergencyGeofence;
    final radiusM = (km.clamp(0.1, 50.0) * 1000).round();
    if (cur != null) {
      updateActiveEmergencyGeofence(cur.copyWith(radiusM: radiusM));
    } else {
      addEmergencyGeofence(radiusM: radiusM);
    }
  }

  void updateActiveCoordinates(double? lat, double? lng, {String? label, String? address}) {
    final cur = activeEmergencyGeofence;
    if (cur != null) {
      final updated = cur.copyWith(
        latitude: lat,
        longitude: lng,
        label: label ?? cur.label,
        address: address ?? cur.address,
      );
      updateActiveEmergencyGeofence(updated);
    } else {
      addEmergencyGeofence(
        latitude: lat ?? 22.7196,
        longitude: lng ?? 75.8577,
        label: label ?? '',
        address: address ?? '',
      );
    }
  }

  Future<void> fetchEmergencyTargetingPreview() async {
    if (emergencyGeofences.isEmpty) {
      emergencyTargetingPreview.value = null;
      return;
    }
    isLoadingEmergencyPreview.value = true;
    try {
      final payload = {
        'geofences': emergencyGeofences.map((g) => g.toJson()).toList(),
      };
      final res = await _govService.previewEmergencyTargeting(payload);
      if (res.success && res.data != null) {
        emergencyTargetingPreview.value = res.data;
      }
    } catch (e) {
      debugPrint('Error previewing emergency targeting: $e');
    } finally {
      isLoadingEmergencyPreview.value = false;
    }
  }

  // Route & Vehicle Screen Picker state (Mirroring RouteVehicleScreenPicker.jsx)
  final RxList<FleetRouteOptionModel> allFleetRoutes = <FleetRouteOptionModel>[].obs;
  final RxString routeCityFilter = 'All'.obs;
  final routeSearchController = TextEditingController();
  final RxString routeSearchQuery = ''.obs;
  final RxSet<String> expandedRouteKeys = <String>{}.obs;

  // Backwards compatibility fields
  final alertMessageController = TextEditingController();
  final RxString selectedAlertArea = 'Entire Transit Network'.obs;
  final RxBool broadcastToVehicles = true.obs;
  final RxBool broadcastToDisplays = true.obs;
  final RxString attachedMediaUrl = ''.obs;
  final RxString attachedMediaName = ''.obs;
  final RxInt unreadNotificationCount = 0.obs;

  // Emergency Broadcasts List Controls & Filter (Mirroring GovEmergencyListPage.jsx)
  final emergencySearchController = TextEditingController();
  final RxString emergencySearchQuery = ''.obs;
  final RxString selectedEmergencyTab = 'All'.obs; // 'All', 'Active', 'Pending Approval', 'Approved', 'Revoked', 'Expired'
  final RxString selectedEmergencySeverity = 'all'.obs; // 'all', 'critical', 'high', 'medium', 'low'
  final RxString selectedEmergencyScope = 'all'.obs; // 'all', 'all_screens', 'partial'
  final RxString selectedEmergencySort = 'newest'.obs; // 'newest', 'oldest', 'severity'

  @override
  void onInit() {
    super.onInit();
    alertHeadlineController.addListener(() {
      headlineCharLength.value = alertHeadlineController.text.length;
    });
    routeSearchController.addListener(() {
      routeSearchQuery.value = routeSearchController.text.trim();
    });
    campaignSearchController.addListener(() {
      campaignSearchQuery.value = campaignSearchController.text.trim();
      filterCampaigns();
    });
    emergencySearchController.addListener(() {
      emergencySearchQuery.value = emergencySearchController.text.trim();
    });
    loadDashboardData();
    loadFleetOptions();
  }

  /// Loads all live data concurrently from APIs
  Future<void> loadDashboardData({bool silent = false}) async {
    if (!silent) isLoading.value = true;
    try {
      fetchUnreadNotificationCount();
      final results = await Future.wait([
        _govService.getAgencyAnalytics(),
        _govService.getCampaigns(ownerType: 'government'),
        _govService.getEmergencyBroadcasts(),
        _govService.getLiveTracking(),
      ]);

      // 1. Analytics
      final analyticsRes = results[0];
      if (analyticsRes.success && analyticsRes.data != null) {
        analytics.value = analyticsRes.data as GovAnalyticsModel;
      }

      // 2. Campaigns
      final campaignsRes = results[1];
      if (campaignsRes.success && campaignsRes.data != null) {
        campaigns.value = campaignsRes.data as List<GovCampaignModel>;
      }

      // 3. Emergency Broadcasts
      final broadcastsRes = results[2];
      if (broadcastsRes.success && broadcastsRes.data != null) {
        final list = broadcastsRes.data as List<EmergencyBroadcastModel>;
        emergencyBroadcasts.value = list;

        // Find current active emergency alert
        final activeList = list.where((b) => b.active && b.status != 'revoked').toList();
        if (activeList.isNotEmpty) {
          activeAlert.value = activeList.first;
        } else {
          activeAlert.value = null;
        }
      }

      // 4. Live Telemetry & Tracking
      final trackingRes = results[3];
      if (trackingRes.success && trackingRes.data != null) {
        liveTracking.value = trackingRes.data as LiveTrackingDataModel;
      }

      filterCampaigns();
    } catch (e) {
      debugPrint('Error loading government dashboard data: $e');
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  /// Pull-to-refresh
  Future<void> onRefresh() async {
    isRefreshing.value = true;
    await loadDashboardData(silent: true);
  }

  Future<void> fetchUnreadNotificationCount() async {
    try {
      final res = await _govService.getNotifications(limit: 50);
      if (res.success && res.data != null) {
        unreadNotificationCount.value = res.data!.where((n) => !n.isRead.value).length;
      }
    } catch (_) {}
  }

  void updateNavIndex(int index) {
    selectedNavIndex.value = index;
    if (index == 1) {
      filterCampaigns();
    }
  }

  // ==========================================
  // CAMPAIGNS FILTERING & SEARCH
  // ==========================================
  void setCampaignsFilterTab(String tab) {
    campaignsFilterTab.value = tab;
    filterCampaigns();
  }

  void computeTabCounts() {
    final Map<String, int> counts = {};
    for (final tab in campaignTabs) {
      if (tab == 'All') {
        counts[tab] = campaigns.length;
      } else {
        counts[tab] = campaigns.where((c) => c.mappedStatus == tab).length;
      }
    }
    tabCounts.value = counts;
  }

  void filterCampaigns() {
    computeTabCounts();
    final query = campaignSearchQuery.value.toLowerCase();
    final tab = campaignsFilterTab.value;

    final list = campaigns.where((camp) {
      // Tab filter
      final matchesTab = (tab == 'All') || (camp.mappedStatus == tab);

      // Search filter
      final title = (camp.title ?? camp.name ?? '').toLowerCase();
      final brand = (camp.brandName ?? camp.clientCompany ?? camp.departmentOrClient).toLowerCase();
      final client = (camp.clientName ?? '').toLowerCase();
      final code = (camp.code ?? camp.id ?? '').toLowerCase();
      final cat = (camp.category ?? '').toLowerCase();
      final loc = (camp.displayLocations).toLowerCase();

      final matchesSearch = query.isEmpty ||
          title.contains(query) ||
          brand.contains(query) ||
          client.contains(query) ||
          code.contains(query) ||
          cat.contains(query) ||
          loc.contains(query);

      return matchesTab && matchesSearch;
    }).toList();

    // Sort options: 'Recent', 'Name', 'Budget-High', 'Budget-Low', 'Screens'
    if (sortBy.value == 'Name') {
      list.sort((a, b) => a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
    } else if (sortBy.value == 'Budget-High') {
      list.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    } else if (sortBy.value == 'Budget-Low') {
      list.sort((a, b) => a.totalAmount.compareTo(b.totalAmount));
    } else if (sortBy.value == 'Screens') {
      list.sort((a, b) => b.totalScreens.compareTo(a.totalScreens));
    } else {
      // 'Recent'
      list.sort((a, b) => (b.createdAt ?? DateTime(2025)).compareTo(a.createdAt ?? DateTime(2025)));
    }

    filteredCampaigns.value = list;
  }

  // ==========================================
  // CAMPAIGN 3-DOTS ACTIONS
  // ==========================================
  Future<void> handleSubmitCampaign(GovCampaignModel c) async {
    final id = c.id ?? '';
    if (id.isEmpty) return;
    try {
      final res = await _govService.submitCampaign(id);
      if (res.success) {
        Get.snackbar(
          'gov_campaign_details.submitted_title'.tr,
          'gov_campaign_details.submitted_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        loadDashboardData(silent: true);
      } else {
        Get.snackbar('failed'.tr, res.message ?? 'submission_failed'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('error'.tr, e.toString(), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  Future<void> handleStartCampaign(GovCampaignModel c) async {
    final id = c.id ?? '';
    if (id.isEmpty) return;
    try {
      final res = await _govService.startCampaign(id);
      if (res.success) {
        Get.snackbar(
          'broadcast_started_title'.tr,
          'broadcast_started_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        loadDashboardData(silent: true);
      } else {
        Get.snackbar('failed'.tr, res.message ?? 'could_not_start_campaign'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('error'.tr, 'failed_start_campaign_err'.trParams({'error': e.toString()}), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  Future<void> handlePauseCampaign(GovCampaignModel c) async {
    final id = c.id ?? '';
    if (id.isEmpty) return;
    try {
      final res = await _govService.pauseCampaign(id);
      if (res.success) {
        Get.snackbar(
          'broadcast_paused_title'.tr,
          'broadcast_paused_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFF59E0B),
          colorText: Colors.white,
        );
        loadDashboardData(silent: true);
      } else {
        Get.snackbar('failed'.tr, res.message ?? 'could_not_pause_campaign'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('error'.tr, 'failed_pause_campaign_err'.trParams({'error': e.toString()}), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  Future<void> handleEndCampaign(GovCampaignModel c) async {
    final id = c.id ?? '';
    if (id.isEmpty) return;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('gov_confirm_end_title'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Text('gov_confirm_end_msg'.tr, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Get.back(result: true),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Confirm'.tr, maxLines: 1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        final res = await _govService.endCampaign(id);
        if (res.success) {
          Get.snackbar(
            'campaign_ended_title'.tr,
            'campaign_ended_msg'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
          loadDashboardData(silent: true);
        } else {
          Get.snackbar('failed'.tr, res.message ?? 'could_not_end_campaign'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        }
      } catch (e) {
        Get.snackbar('error'.tr, 'failed_end_campaign_err'.trParams({'error': e.toString()}), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    }
  }

  Future<void> handleApproveCampaign(GovCampaignModel c) async {
    final id = c.id ?? '';
    if (id.isEmpty) return;
    try {
      final res = await _govService.approveCampaign(id);
      if (res.success) {
        Get.snackbar(
          'broadcast_approved_title'.tr,
          'broadcast_approved_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        loadDashboardData(silent: true);
      } else {
        Get.snackbar('failed'.tr, res.message ?? 'approval_failed_msg'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('error'.tr, 'approval_failed_err'.trParams({'error': e.toString()}), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  Future<void> handleRejectCampaign(GovCampaignModel c) async {
    final id = c.id ?? '';
    if (id.isEmpty) return;
    final remarksController = TextEditingController();
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('gov_reject_dialog_title'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('gov_reject_dialog_hint'.tr, style: const TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 12),
              TextField(
                controller: remarksController,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                maxLines: 3,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  hintText: 'enter_reason_hint'.tr,
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Get.back(result: true),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Submit'.tr, maxLines: 1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final reason = remarksController.text.trim();
      try {
        final res = await _govService.rejectCampaign(id, reason.isNotEmpty ? reason : 'creative_specs_incomplete_reason'.tr);
        if (res.success) {
          Get.snackbar(
            'campaign_rejected_title'.tr,
            'campaign_rejected_msg'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
          );
          loadDashboardData(silent: true);
        } else {
          Get.snackbar('failed'.tr, res.message ?? 'could_not_reject_campaign'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        }
      } catch (e) {
        Get.snackbar('error'.tr, 'failed_reject_campaign_err'.trParams({'error': e.toString()}), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    }
  }

  Future<void> handleDeleteCampaign(GovCampaignModel c) async {
    final id = c.id ?? '';
    if (id.isEmpty) return;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('gov_confirm_delete_title'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Text('gov_confirm_delete_msg'.tr, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Get.back(result: true),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Confirm'.tr, maxLines: 1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        final res = await _govService.deleteCampaign(id);
        if (res.success) {
          Get.snackbar(
            'campaign_deleted_title'.tr,
            'campaign_deleted_msg'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
          loadDashboardData(silent: true);
        } else {
          Get.snackbar('failed'.tr, res.message ?? 'could_not_delete_campaign'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        }
      } catch (e) {
        Get.snackbar('error'.tr, 'failed_delete_campaign_err'.trParams({'error': e.toString()}), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    }
  }

  // ==========================================
  // EMERGENCY CREATIVES & TARGETING LOGIC
  // ==========================================
  final ImagePicker _mediaPicker = ImagePicker();

  String displayCityFilter(String city) {
    final c = city.trim().toLowerCase();
    if (c == 'all') return 'gov_emergency.city_all'.tr;
    if (c == 'bhopal') return 'city_bhopal'.tr;
    if (c == 'indore') return 'city_indore'.tr;
    return city;
  }

  static const List<String> _monthKeys = [
    'month_jan',
    'month_feb',
    'month_mar',
    'month_apr',
    'month_may',
    'month_jun',
    'month_jul',
    'month_aug',
    'month_sep',
    'month_oct',
    'month_nov',
    'month_dec',
  ];

  static const List<String> _weekdayKeys = [
    'weekday_monday',
    'weekday_tuesday',
    'weekday_wednesday',
    'weekday_thursday',
    'weekday_friday',
    'weekday_saturday',
    'weekday_sunday',
  ];

  static String localizedMonth(int month) {
    if (month < 1 || month > 12) return '';
    return _monthKeys[month - 1].tr;
  }

  static String localizedWeekday(int weekday) {
    if (weekday < 1 || weekday > 7) return '';
    return _weekdayKeys[weekday - 1].tr;
  }

  static String formatLocalizedDateTime(DateTime? dt, {bool includeYear = true}) {
    if (dt == null) return '—';
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final mon = localizedMonth(local.month);
    final hour12 = (local.hour % 12 == 0 ? 12 : local.hour % 12).toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'time_pm'.tr : 'time_am'.tr;
    if (includeYear) {
      return '$day $mon ${local.year}, $hour12:$min $period';
    }
    return '$day $mon, $hour12:$min $period';
  }

  static String formatLocalizedDateRange(DateTime? start, DateTime? end) {
    if (start != null && end != null) {
      final s = '${start.day} ${localizedMonth(start.month)} ${start.year}';
      final e = '${end.day} ${localizedMonth(end.month)} ${end.year}';
      return '$s – $e';
    }
    return 'active_corridors'.tr;
  }

  static String localizedSeverity(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'critical':
        return 'critical'.tr;
      case 'high':
        return 'high'.tr;
      case 'medium':
        return 'medium'.tr;
      case 'low':
        return 'low'.tr;
      default:
        return 'critical'.tr;
    }
  }

  static String localizedDuration(String? raw, {int? autoExpireMinutes}) {
    if (autoExpireMinutes != null) {
      final hours = (autoExpireMinutes / 60).round();
      if (hours == 2) return 'gov_emergency.duration_2h'.tr;
      if (hours == 6) return 'gov_emergency.duration_6h'.tr;
      if (hours == 12) return 'gov_emergency.duration_12h'.tr;
      if (hours == 24) return 'gov_emergency.duration_24h'.tr;
      return 'gov_emergency.n_hours'.trParams({'count': '$hours'});
    }
    switch ((raw ?? '').trim()) {
      case '2 Hours':
        return 'gov_emergency.duration_2h'.tr;
      case '6 Hours':
        return 'gov_emergency.duration_6h'.tr;
      case '12 Hours':
        return 'gov_emergency.duration_12h'.tr;
      case '24 Hours':
        return 'gov_emergency.duration_24h'.tr;
      default:
        return 'gov_emergency.duration_6h'.tr;
    }
  }

  static String localizedMediaType(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'video':
        return 'gov_emergency.type_video'.tr;
      case 'pdf':
        return 'gov_emergency.type_pdf'.tr;
      case 'url':
        return 'gov_emergency.type_url'.tr;
      case 'image':
      default:
        return 'gov_emergency.type_image'.tr;
    }
  }

  static String localizedMediaSize(String raw) {
    final trimmed = raw.trim();
    if (trimmed == 'Web Stream') return 'gov_emergency.web_stream'.tr;
    if (trimmed == 'Ready') return 'ready_label'.tr;
    final lower = trimmed.toLowerCase();
    if (lower.endsWith(' mb')) {
      final numPart = trimmed.substring(0, trimmed.length - 3).trim();
      return '$numPart ${'unit_mb'.tr}';
    }
    if (lower.endsWith(' kb')) {
      final numPart = trimmed.substring(0, trimmed.length - 3).trim();
      return '$numPart ${'unit_kb'.tr}';
    }
    if (lower.endsWith(' gb')) {
      final numPart = trimmed.substring(0, trimmed.length - 3).trim();
      return '$numPart ${'unit_gb'.tr}';
    }
    return trimmed;
  }

  static String localizedMediaName(dynamic rawName, String fallbackKey) {
    final s = rawName?.toString().trim() ?? '';
    if (s.isEmpty) return fallbackKey.tr;
    if (s == 'Advisory Creative') return 'gov_emergency.fallback_advisory_creative'.tr;
    if (s == 'Online Media') return 'gov_emergency.fallback_online_media'.tr;
    if (s == 'Motion Video Feed' || s == 'Motion Video Stream') return 'gov_emergency.fallback_motion_video'.tr;
    return s;
  }

  static String localizedEmergencyScope(EmergencyBroadcastModel b) {
    if (b.targetScope == 'all' || b.targetScope == 'all_screens') {
      return 'gov_emergency.entire_transit_network'.tr;
    }
    final area = b.targetArea?.trim() ?? '';
    if (area.isNotEmpty) {
      if (area == 'Entire Network') return 'gov_emergency.entire_network'.tr;
      if (area == 'Entire Transit Network') return 'gov_emergency.entire_transit_network'.tr;
      if (area == 'Geofence Zone') return 'gov_create.geofence_zone'.tr;
      return area;
    }
    return 'gov_emergency.selected_corridors'.tr;
  }

  static String localizedEmergencyTargetArea(EmergencyBroadcastModel b) {
    final area = b.targetArea?.trim() ?? '';
    if (area.isEmpty) {
      return b.targetScope == 'all'
          ? 'gov_emergency.all_operating_zones'.tr
          : 'gov_emergency.targeted_screens'.tr;
    }
    if (area == 'Entire Network') return 'gov_emergency.entire_network'.tr;
    if (area == 'Entire Transit Network') return 'gov_emergency.entire_transit_network'.tr;
    if (area == 'Geofence Zone') return 'gov_create.geofence_zone'.tr;
    return area;
  }

  static String localizedAuthority(EmergencyBroadcastModel b) {
    final raw = b.agencyName ?? b.authority;
    if (raw == null || raw.trim().isEmpty || raw.trim() == 'Government Authority') {
      return 'government'.tr;
    }
    return raw;
  }

  List<String> get availableCities {
    final set = <String>{};
    for (final r in allFleetRoutes) {
      if (r.city.isNotEmpty) {
        set.add(r.city.split(RegExp(r'[,/(&]')).first.trim());
      }
    }
    final sorted = set.toList()..sort();
    return ['All', ...sorted];
  }

  List<FleetRouteOptionModel> get filteredRoutes {
    return allFleetRoutes.where((r) {
      if (routeCityFilter.value != 'All' && !r.city.toLowerCase().contains(routeCityFilter.value.toLowerCase())) {
        return false;
      }
      final q = routeSearchQuery.value.toLowerCase();
      if (q.isNotEmpty) {
        return r.name.toLowerCase().contains(q) ||
            r.code.toLowerCase().contains(q) ||
            (r.fleetName ?? '').toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  int get totalSelectedRoutesCount => selectedTargets.length;
  int get totalSelectedVehiclesCount => selectedTargets.fold(0, (s, t) => s + (t['vehicleCount'] as int? ?? 0));
  int get totalSelectedScreensCount => selectedTargets.fold(0, (s, t) => s + (t['totalScreens'] as int? ?? 0));

  bool isRouteSelected(FleetRouteOptionModel route) {
    return selectedTargets.any((t) => t['routeKey'] == route.routeKey || t['routeId'] == route.id);
  }

  bool isVehicleSelected(FleetRouteOptionModel route, String vid) {
    final t = selectedTargets.firstWhereOrNull((x) => x['routeKey'] == route.routeKey || x['routeId'] == route.id);
    if (t == null) return false;
    final List vids = (t['vehicleIds'] as List?) ?? [];
    return vids.contains(vid);
  }

  void toggleRoute(FleetRouteOptionModel route) {
    final targets = List<Map<String, dynamic>>.from(selectedTargets);
    final idx = targets.indexWhere((t) => t['routeKey'] == route.routeKey || t['routeId'] == route.id);
    if (idx >= 0) {
      targets.removeAt(idx);
    } else {
      targets.add({
        'fleetName': route.fleetName,
        'organizationId': route.organizationId,
        'routeId': route.id,
        'routeName': route.name,
        'routeCode': route.code,
        'routeKey': route.routeKey,
        'city': route.city,
        'vehicleIds': route.vehicles.map((v) => v.id).toList(),
        'screensPerVehicle': route.screensPerVehicle,
        'totalScreens': route.totalScreens,
        'vehicleCount': route.vehicleCount,
      });
    }
    selectedTargets.assignAll(targets);
  }

  void toggleVehicle(FleetRouteOptionModel route, String vid) {
    final targets = List<Map<String, dynamic>>.from(selectedTargets);
    final idx = targets.indexWhere((t) => t['routeKey'] == route.routeKey || t['routeId'] == route.id);
    if (idx < 0) {
      targets.add({
        'fleetName': route.fleetName,
        'organizationId': route.organizationId,
        'routeId': route.id,
        'routeName': route.name,
        'routeCode': route.code,
        'routeKey': route.routeKey,
        'city': route.city,
        'vehicleIds': [vid],
        'screensPerVehicle': route.screensPerVehicle,
        'totalScreens': route.screensPerVehicle,
        'vehicleCount': 1,
      });
      selectedTargets.assignAll(targets);
      return;
    }

    final t = Map<String, dynamic>.from(targets[idx]);
    final ids = List<String>.from((t['vehicleIds'] as List?)?.map((e) => e.toString()) ?? []);
    if (ids.contains(vid)) {
      ids.remove(vid);
    } else {
      ids.add(vid);
    }
    t['vehicleIds'] = ids;
    t['vehicleCount'] = ids.length;
    t['totalScreens'] = ids.length * (route.screensPerVehicle);
    if (ids.isEmpty) {
      targets.removeAt(idx);
    } else {
      targets[idx] = t;
    }
    selectedTargets.assignAll(targets);
  }

  Future<void> loadFleetOptions() async {
    try {
      final res = await _govService.getFleetOptions();
      final routeMap = <String, FleetRouteOptionModel>{};

      List fleets = [];
      if (res.success && res.data != null) {
        if (res.data!['fleets'] is List) {
          fleets = res.data!['fleets'] as List;
        } else if (res.data!['data'] is List) {
          fleets = res.data!['data'] as List;
        }
      }

      for (var f in fleets) {
        if (f is Map && f['routes'] is List) {
          final fId = f['id']?.toString() ?? '';
          final fName = f['name']?.toString() ?? 'transit_fleet_label'.tr;
          final orgId = f['organization_id']?.toString() ?? f['organizationId']?.toString();
          final fCity = f['city']?.toString() ?? 'transit_network_fallback'.tr;

          for (var r in (f['routes'] as List)) {
            if (r is Map) {
              final rid = r['id']?.toString() ?? '';
              final key = 'route-$rid';
              final vList = <FleetVehicleOptionModel>[];
              if (r['vehicles'] is List) {
                for (var v in (r['vehicles'] as List)) {
                  if (v is Map) {
                    vList.add(FleetVehicleOptionModel(
                      id: v['id']?.toString() ?? '',
                      busNumber: v['bus_number']?.toString() ?? v['busNumber']?.toString() ?? '${'bus_short'.tr} ${v['id']}',
                      displaysCount: int.tryParse(v['displaysCount']?.toString() ?? '1') ?? 1,
                    ));
                  }
                }
              }
              final busCount = int.tryParse(r['vehicleCount']?.toString() ?? vList.length.toString()) ?? vList.length;
              final screensPerVehicle = vList.isNotEmpty ? vList[0].displaysCount : 1;
              final totalScreens = int.tryParse(r['totalScreens']?.toString() ?? '') ?? (busCount * screensPerVehicle);

              if (!routeMap.containsKey(rid)) {
                routeMap[rid] = FleetRouteOptionModel(
                  routeKey: key,
                  fleetId: fId,
                  fleetName: fName,
                  organizationId: orgId,
                  id: rid,
                  name: r['name']?.toString() ?? '${'route'.tr} $rid',
                  code: r['code']?.toString() ?? 'RT-$rid',
                  city: r['city']?.toString() ?? fCity,
                  vehicles: vList,
                  vehicleCount: busCount,
                  screensPerVehicle: screensPerVehicle,
                  totalScreens: totalScreens,
                );
              }
            }
          }
        }
      }

      // Fallback to tracking routes if empty
      if (routeMap.isEmpty) {
        final trackingRes = await _govService.getTrackingRoutes();
        if (trackingRes.success && trackingRes.data != null && trackingRes.data!.isNotEmpty) {
          for (var tr in trackingRes.data!) {
            final key = 'route-${tr.id}';
            routeMap[tr.id] = FleetRouteOptionModel(
              routeKey: key,
              fleetName: 'transit_fleet_label'.tr,
              id: tr.id,
              name: tr.name,
              code: tr.code ?? 'RT-${tr.id}',
              city: tr.city ?? 'transit_network_fallback'.tr,
              vehicles: [
                FleetVehicleOptionModel(id: 'v_${tr.id}_1', busNumber: '${'bus_short'.tr} MP-04-${tr.id}01', displaysCount: 2),
                FleetVehicleOptionModel(id: 'v_${tr.id}_2', busNumber: '${'bus_short'.tr} MP-04-${tr.id}02', displaysCount: 2),
              ],
              vehicleCount: 2,
              screensPerVehicle: 2,
              totalScreens: 4,
            );
          }
        }
      }

      // Defaults if still empty to ensure active previewable selection
      if (routeMap.isEmpty) {
        final defaults = [
          FleetRouteOptionModel(
            routeKey: 'route-101',
            id: '101',
            name: 'gov_emergency.fallback_route_101'.tr,
            code: 'RT-101',
            city: 'gov_city_bhopal'.tr,
            vehicles: [
              FleetVehicleOptionModel(id: 'b1', busNumber: '${'bus_short'.tr} MP-04-101A', displaysCount: 2),
              FleetVehicleOptionModel(id: 'b2', busNumber: '${'bus_short'.tr} MP-04-101B', displaysCount: 2),
              FleetVehicleOptionModel(id: 'b3', busNumber: '${'bus_short'.tr} MP-04-101C', displaysCount: 1),
            ],
            vehicleCount: 3,
            screensPerVehicle: 2,
            totalScreens: 5,
          ),
          FleetRouteOptionModel(
            routeKey: 'route-204',
            id: '204',
            name: 'gov_emergency.fallback_route_204'.tr,
            code: 'RT-204',
            city: 'gov_city_indore'.tr,
            vehicles: [
              FleetVehicleOptionModel(id: 'b4', busNumber: '${'bus_short'.tr} MP-09-204A', displaysCount: 2),
              FleetVehicleOptionModel(id: 'b5', busNumber: '${'bus_short'.tr} MP-09-204B', displaysCount: 2),
            ],
            vehicleCount: 2,
            screensPerVehicle: 2,
            totalScreens: 4,
          ),
          FleetRouteOptionModel(
            routeKey: 'route-305',
            id: '305',
            name: 'gov_emergency.fallback_route_305'.tr,
            code: 'RT-305',
            city: 'gov_city_bhopal'.tr,
            vehicles: [
              FleetVehicleOptionModel(id: 'b6', busNumber: '${'bus_short'.tr} MP-04-305A', displaysCount: 2),
              FleetVehicleOptionModel(id: 'b7', busNumber: '${'bus_short'.tr} MP-04-305B', displaysCount: 1),
            ],
            vehicleCount: 2,
            screensPerVehicle: 2,
            totalScreens: 3,
          ),
        ];
        for (var d in defaults) {
          routeMap[d.id] = d;
        }
      }

      allFleetRoutes.value = routeMap.values.toList();
    } catch (e) {
      debugPrint('Error loading fleet options: $e');
    }
  }

  Future<void> pickCreativeMedia(String format) async {
    try {
      if (format == 'Video') {
        final XFile? file = await _mediaPicker.pickVideo(source: ImageSource.gallery);
        if (file != null) {
          if (!HttpClientService.isSupportedVideoPath(file.path)) {
            Get.snackbar(
              'common.error'.tr,
              'unsupported_video_format'.tr,
              backgroundColor: const Color(0xFFEF4444),
              colorText: Colors.white,
            );
            return;
          }
          final int length = await file.length();
          final sizeMb = (length / (1024 * 1024)).toStringAsFixed(1);
          mediaItems.add(EmergencyMediaItem(
            id: 'emg_${DateTime.now().millisecondsSinceEpoch}',
            name: file.name,
            type: 'Video',
            localPath: file.path,
            previewUrl: file.path,
            size: '$sizeMb ${'unit_mb'.tr}',
            resolution: '1920x1080',
            durationSec: 15,
            displayDurationSec: 15,
          ));
          selectedPreviewIndex.value = mediaItems.length - 1;
        }
      } else if (format == 'PDF') {
        final List<PlatformFile> files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
        );
        if (files.isNotEmpty) {
          final picked = files.first;
          final path = picked.path;
          if (path == null || path.isEmpty) return;
          final int fileBytes = await File(path).length();
          final sizeMb = (fileBytes / (1024 * 1024)).toStringAsFixed(1);
          mediaItems.add(EmergencyMediaItem(
            id: 'emg_${DateTime.now().millisecondsSinceEpoch}',
            name: picked.name,
            type: 'PDF',
            localPath: path,
            previewUrl: path,
            size: '$sizeMb ${'unit_mb'.tr}',
            resolution: '1920x1080',
            durationSec: 15,
            displayDurationSec: 15,
          ));
          selectedPreviewIndex.value = mediaItems.length - 1;
        }
      } else if (format == 'All') {
        final List<PlatformFile> files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: [
            'jpg',
            'jpeg',
            'png',
            'webp',
            'gif',
            'mp4',
            'webm',
            'mov',
            'avi',
            'mkv',
            'pdf',
          ],
        );
        if (files.isNotEmpty) {
          for (final picked in files) {
            final path = picked.path;
            if (path == null || path.isEmpty) continue;
            final ext = HttpClientService.extractExtension(path.isNotEmpty ? path : picked.name);
            final String resolvedType;
            if (ext == 'pdf') {
              resolvedType = 'PDF';
            } else if (HttpClientService.allowedVideoExtensions.contains(ext)) {
              resolvedType = 'Video';
            } else {
              resolvedType = 'Image';
            }
            final int fileBytes = await File(path).length();
            final sizeMb = (fileBytes / (1024 * 1024)).toStringAsFixed(1);
            mediaItems.add(EmergencyMediaItem(
              id: 'emg_${DateTime.now().millisecondsSinceEpoch}_${mediaItems.length}',
              name: picked.name,
              type: resolvedType,
              localPath: path,
              previewUrl: path,
              size: '$sizeMb ${'unit_mb'.tr}',
              resolution: '1920x1080',
              durationSec: 15,
              displayDurationSec: 15,
            ));
          }
          if (mediaItems.isNotEmpty) {
            selectedPreviewIndex.value = mediaItems.length - 1;
          }
        }
      } else {
        final XFile? file = await _mediaPicker.pickImage(source: ImageSource.gallery);
        if (file != null) {
          final int length = await file.length();
          final sizeMb = (length / (1024 * 1024)).toStringAsFixed(1);
          mediaItems.add(EmergencyMediaItem(
            id: 'emg_${DateTime.now().millisecondsSinceEpoch}',
            name: file.name,
            type: 'Image',
            localPath: file.path,
            previewUrl: file.path,
            size: '$sizeMb ${'unit_mb'.tr}',
            resolution: '1920x1080',
            durationSec: 15,
            displayDurationSec: 15,
          ));
          selectedPreviewIndex.value = mediaItems.length - 1;
        }
      }
    } catch (e) {
      Get.snackbar('picker_error_title'.tr, 'could_not_pick_file_err'.trParams({'error': e.toString()}),
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  void addWebMediaUrl() {
    final raw = mediaUrlInputController.text.trim();
    if (raw.isEmpty) return;
    if (!raw.startsWith('http://') && !raw.startsWith('https://')) {
      Get.snackbar('invalid_url_title'.tr, 'gov_emergency.invalid_url'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return;
    }
    if (mediaItems.any((i) => i.url == raw)) {
      Get.snackbar('common.notice'.tr, 'gov_emergency.url_already_added'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return;
    }

    String type = 'URL';
    final lower = raw.toLowerCase();
    if (lower.endsWith('.mp4') || lower.endsWith('.webm') || lower.endsWith('.mov')) {
      type = 'Video';
    } else if (lower.endsWith('.pdf')) {
      type = 'PDF';
    } else if (lower.endsWith('.png') || lower.endsWith('.jpg') || lower.endsWith('.jpeg') || lower.endsWith('.webp')) {
      type = 'Image';
    }

    mediaItems.add(EmergencyMediaItem(
      id: 'emg_${DateTime.now().millisecondsSinceEpoch}',
      name: type == 'Video' ? 'gov_emergency.fallback_motion_video'.tr : raw.split('/').last.split('?').first.isNotEmpty ? raw.split('/').last.split('?').first : 'gov_emergency.fallback_online_media'.tr,
      type: type,
      url: raw,
      previewUrl: raw,
      size: 'gov_emergency.web_stream'.tr,
      resolution: 'gov_emergency.adaptive_resolution'.tr,
      durationSec: 15,
      displayDurationSec: 15,
    ));
    mediaUrlInputController.clear();
    selectedPreviewIndex.value = mediaItems.length - 1;
  }

  void removeCreativeItem(String id) {
    mediaItems.removeWhere((i) => i.id == id);
    if (selectedPreviewIndex.value >= mediaItems.length) {
      selectedPreviewIndex.value = mediaItems.isEmpty ? 0 : mediaItems.length - 1;
    }
  }

  void clearAllCreatives() {
    mediaItems.clear();
    selectedPreviewIndex.value = 0;
  }

  void updateCreativeDuration(String id, int sec) {
    final idx = mediaItems.indexWhere((i) => i.id == id);
    if (idx != -1) {
      final clamped = sec.clamp(1, 300);
      final item = mediaItems[idx];
      mediaItems[idx] = EmergencyMediaItem(
        id: item.id,
        name: item.name,
        type: item.type,
        localPath: item.localPath,
        url: item.url,
        previewUrl: item.previewUrl,
        size: item.size,
        resolution: item.resolution,
        durationSec: clamped,
        displayDurationSec: clamped,
      );
    }
  }

  // ==========================================
  // EMERGENCY BROADCAST CREATION & REVOCATION
  // ==========================================
  Future<void> broadcastEmergencyAlert() async {
    final headline = alertHeadlineController.text.trim();
    if (headline.isEmpty) {
      Get.snackbar('required_field'.tr, 'gov_emergency.err_headline_required'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white);
      return;
    }

    if (mediaItems.isEmpty) {
      Get.snackbar('required_field'.tr, 'gov_emergency.err_visual_required'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white);
      return;
    }

    if (!targetAllScreens.value) {
      if (emergencyGeofences.isEmpty) {
        Get.snackbar('required_field'.tr, 'gov_emergency.err_geofence_required'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white);
        return;
      }
      final invalid = emergencyGeofences.firstWhereOrNull((g) => !g.isValid);
      if (invalid != null) {
        Get.snackbar('required_field'.tr, 'gov_emergency.err_geofence_required'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white);
        return;
      }
    }

    isBroadcasting.value = true;
    try {
      // 1. Upload local files if any
      final uploadedMediaList = <Map<String, dynamic>>[];
      for (final item in mediaItems) {
        String uploadedUrl = item.url ?? '';
        final isHttp = uploadedUrl.startsWith('http://') || uploadedUrl.startsWith('https://');
        if (!isHttp && item.localPath != null && item.localPath!.isNotEmpty) {
          try {
            final isVideo = item.type.toLowerCase() == 'video';
            final upRes = isVideo
                ? await _govService.uploadVideoFile(item.localPath!, purpose: 'emergency')
                : await _govService.uploadCampaignMedia(item.localPath!, purpose: 'emergency');
            if (upRes.success && upRes.data != null) {
              final raw = upRes.data!['url']?.toString() ??
                  upRes.data!['file_url']?.toString() ??
                  upRes.data!['path']?.toString() ??
                  '';
              uploadedUrl = ApiConstants.resolveFileUrl(raw);
              item.url = uploadedUrl;
            } else {
              isBroadcasting.value = false;
              Get.snackbar(
                'upload_error_title'.tr,
                upRes.message ?? 'file_upload_failed'.tr,
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xFFEF4444),
                colorText: Colors.white,
              );
              return;
            }
          } catch (e) {
            isBroadcasting.value = false;
            Get.snackbar(
              'upload_error_title'.tr,
              e.toString(),
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: const Color(0xFFEF4444),
              colorText: Colors.white,
            );
            return;
          }
        } else if (uploadedUrl.isNotEmpty) {
          uploadedUrl = ApiConstants.resolveFileUrl(uploadedUrl);
        }

        if (!uploadedUrl.startsWith('http://') && !uploadedUrl.startsWith('https://')) {
          isBroadcasting.value = false;
          Get.snackbar(
            'error'.tr,
            'gov_emergency.invalid_url'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
          );
          return;
        }

        String mediaType = item.type.toLowerCase();
        if (mediaType != 'video' && mediaType != 'pdf') {
          mediaType = 'image';
        }

        uploadedMediaList.add({
          'name': item.name,
          'mediaType': mediaType,
          'mediaUrl': uploadedUrl,
          'displayDurationSec': item.displayDurationSec > 0 ? item.displayDurationSec : 15,
        });
      }

      int autoExpireMins = 360;
      if (autoExpireAlert.value.contains('2')) autoExpireMins = 120;
      if (autoExpireAlert.value.contains('12')) autoExpireMins = 720;
      if (autoExpireAlert.value.contains('24')) autoExpireMins = 1440;

      final payload = {
        'title': '$headline: ${'gov_emergency.transit_override_suffix'.tr}',
        'headline': headline,
        'message': headline,
        'bodyText': headline,
        'tickerText': null,
        'authority': officerDepartment,
        'severity': selectedSeverity.value.toLowerCase(),
        'targetScope': targetAllScreens.value ? 'all' : 'geofence',
        'targetArea': targetAllScreens.value
            ? 'Entire Transit Network'
            : (emergencyGeofences.isNotEmpty ? emergencyGeofences[0].label : 'Geofence Zone'),
        if (emergencyNumberController.text.trim().isNotEmpty)
          'emergencyNumber': emergencyNumberController.text.trim(),
        'pushNotification': sendPushNotification.value,
        'autoExpireMinutes': autoExpireMins,
        'geofences': targetAllScreens.value ? [] : emergencyGeofences.map((g) => g.toJson()).toList(),
        'media': uploadedMediaList,
        'mediaUrl': uploadedMediaList.isNotEmpty ? uploadedMediaList[0]['mediaUrl'] : null,
        'mediaType': uploadedMediaList.isNotEmpty ? uploadedMediaList[0]['mediaType'] : null,
      };

      final response = await _govService.createEmergencyBroadcast(payload);

      if (response.success) {
        alertHeadlineController.clear();
        emergencyNumberController.clear();
        mediaUrlInputController.clear();
        locationSearchController.clear();
        locationPredictions.clear();
        mediaItems.clear();
        selectedTargets.clear();
        emergencyGeofences.clear();
        emergencyTargetingPreview.value = null;
        targetAllScreens.value = true;

        // Pop Create Screen BEFORE showing snackbar so Get.back() closes the route, not the snackbar overlay.
        if (Get.key.currentState?.canPop() ?? false) {
          Get.back(closeOverlays: true);
        }

        Get.snackbar(
          'emergency_alert_broadcasted_title'.tr,
          'gov_emergency.broadcast_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );

        // Reload broadcasts
        final broadcastsRes = await _govService.getEmergencyBroadcasts();
        if (broadcastsRes.success && broadcastsRes.data != null) {
          emergencyBroadcasts.value = broadcastsRes.data!;
          final activeList = broadcastsRes.data!.where((b) => b.active && b.status != 'revoked').toList();
          activeAlert.value = activeList.isNotEmpty ? activeList.first : null;
        }
      } else {
        Get.snackbar(
          'broadcast_failed_title'.tr,
          response.message ?? 'failed_transmit_alert_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'alert_transmit_err_msg'.trParams({'error': e.toString()}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isBroadcasting.value = false;
    }
  }

  Future<void> pickMediaForAlert() async {
    await pickCreativeMedia('Image');
  }

  Future<void> revokeEmergencyAlert(String id) async {
    try {
      final res = await _govService.revokeEmergencyBroadcast(id);
      if (res.success) {
        Get.snackbar(
          'alert_revoked_title'.tr,
          'gov_emergency.revoke_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        // Refresh broadcasts
        final broadcastsRes = await _govService.getEmergencyBroadcasts();
        if (broadcastsRes.success && broadcastsRes.data != null) {
          emergencyBroadcasts.value = broadcastsRes.data!;
          final activeList = broadcastsRes.data!.where((b) => b.active && b.status != 'revoked').toList();
          activeAlert.value = activeList.isNotEmpty ? activeList.first : null;
        }
      } else {
        Get.snackbar('revoke_failed_title'.tr, res.message ?? 'failed_revoke_alert_msg'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('error'.tr, 'failed_revoke_alert_msg'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  Future<void> deleteEmergencyBroadcast(String id) async {
    try {
      final res = await _govService.deleteEmergencyBroadcast(id);
      if (res.success) {
        Get.snackbar(
          'deleted'.tr,
          'gov_emergency.delete_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        // Refresh broadcasts
        final broadcastsRes = await _govService.getEmergencyBroadcasts();
        if (broadcastsRes.success && broadcastsRes.data != null) {
          emergencyBroadcasts.value = broadcastsRes.data!;
          final activeList = broadcastsRes.data!.where((b) => b.active && b.status != 'revoked').toList();
          activeAlert.value = activeList.isNotEmpty ? activeList.first : null;
        }
      } else {
        Get.snackbar('delete_failed_title'.tr, res.message ?? 'failed_delete_broadcast_msg'.tr, backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('error'.tr, 'failed_delete_broadcast_err'.trParams({'error': e.toString()}), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  void createNewCampaign() {
    Get.toNamed(Routes.GOVERNMENT_CREATE_CAMPAIGN)?.then((_) => loadDashboardData(silent: true));
  }

  // ==========================================
  // GETTERS & DERIVED DATA
  // ==========================================
  String get officerName {
    final u = _authService.currentUser;
    return u?.name ?? 'government'.tr;
  }

  String get officerDepartment {
    final u = _authService.currentUser;
    return u?.organization?.name ?? 'state_transit_dept'.tr;
  }

  String get officerEmail {
    final u = _authService.currentUser;
    return u?.email ?? 'authority@gov.in';
  }

  void confirmLogout() => showAppLogoutConfirmDialog(logout);

  Future<void> logout() => performAppLogout();

  String get currentDateFormatted {
    final now = DateTime.now();
    return '${now.day} ${localizedMonth(now.month)}, ${now.year}';
  }

  String get currentDayName {
    return localizedWeekday(DateTime.now().weekday);
  }

  List<GovCampaignModel> get recentCampaigns {
    final nonDraft = campaigns.where((c) => (c.status ?? '').toLowerCase() != 'draft').toList();
    return nonDraft.take(5).toList();
  }

  int get kpiActiveCampaignsCount {
    if (analytics.value.hasKpi('activeCampaigns')) {
      return analytics.value.activeCampaigns;
    }
    return campaigns.where((c) {
      final s = (c.status ?? '').toLowerCase();
      return s == 'live' || s == 'active' || s == 'approved';
    }).length;
  }

  int get kpiScheduledCampaignsCount {
    if (analytics.value.hasKpi('pendingApprovals')) {
      return analytics.value.pendingApprovals;
    }
    return campaigns.where((c) {
      final s = (c.status ?? '').toLowerCase();
      return s == 'pending_approval' || s == 'scheduled' || s == 'draft';
    }).length;
  }

  int get kpiCompletedCampaignsCount {
    if (analytics.value.hasKpi('completedCampaigns')) {
      return analytics.value.completedCampaigns;
    }
    return campaigns.where((c) => (c.status ?? '').toLowerCase() == 'completed').length;
  }

  int get kpiVehiclesWithGpsCount => liveTracking.value.withGps;
  int get kpiBroadcastingVehiclesCount => liveTracking.value.broadcasting;
  int get kpiTotalVehiclesCount => liveTracking.value.total;

  int get kpiEmergencyAlertsCount {
    final active = emergencyBroadcasts.where((b) => b.active && (b.status ?? '') != 'revoked').length;
    if (active > 0) return active;
    if (analytics.value.emergencyBroadcasts > 0) return analytics.value.emergencyBroadcasts;
    return emergencyBroadcasts.length;
  }

  int get calculatedTotalQrScans {
    if (analytics.value.rawJson != null) return analytics.value.totalScans;
    int total = 0;
    for (final c in campaigns) {
      total += (c.qrScansCount ?? 0);
    }
    return total;
  }

  String get kpiLiveCoveragePercentage {
    if (liveTracking.value.total > 0) {
      final pct = ((liveTracking.value.broadcasting / liveTracking.value.total) * 100).round();
      return '$pct%';
    }
    return '${analytics.value.averageReach}%';
  }

  /// Generates Google Static Map URL from active live vehicles or default city center
  String get googleMapPreviewUrl {
    final vehiclesWithGps = liveTracking.value.vehicles.where((v) => v.lat != null && v.lng != null).toList();
    double centerLat = 23.2380;
    double centerLng = 77.4180;

    final markers = <Map<String, dynamic>>[];
    for (final v in vehiclesWithGps.take(10)) {
      markers.add({
        'lat': v.lat,
        'lng': v.lng,
        'color': v.screenStatus == 'Broadcasting' ? 'green' : 'red',
      });
    }

    if (vehiclesWithGps.isNotEmpty) {
      centerLat = vehiclesWithGps.first.lat!;
      centerLng = vehiclesWithGps.first.lng!;
    }

    return ApiConstants.buildGoogleStaticMapUrl(
      lat: centerLat,
      lng: centerLng,
      zoom: 12,
      markers: markers,
    );
  }

  // ==========================================
  // EMERGENCY BROADCASTS LIST & FILTER GETTERS
  // ==========================================
  Map<String, int> get emergencyCounts {
    final list = emergencyBroadcasts;
    int all = list.length;
    int active = 0;
    int pending = 0;
    int approved = 0;
    int revoked = 0;
    int expired = 0;

    for (final b in list) {
      final st = (b.status ?? '').toLowerCase();
      final isAct = b.active == true || st == 'active';
      if (isAct && st != 'revoked' && st != 'expired') {
        active++;
      } else if (st == 'pending_approval' || st == 'pending') {
        pending++;
      } else if (st == 'approved') {
        approved++;
      } else if (st == 'revoked') {
        revoked++;
      } else if (st == 'expired') {
        expired++;
      }
    }
    return {
      'all': all,
      'active': active,
      'pending': pending,
      'approved': approved,
      'revoked': revoked,
      'expired': expired,
      'inactive': revoked + expired,
    };
  }

  List<EmergencyBroadcastModel> get filteredEmergencyBroadcasts {
    final q = emergencySearchController.text.trim().toLowerCase();
    final tab = selectedEmergencyTab.value;
    final sev = selectedEmergencySeverity.value.toLowerCase();
    final scope = selectedEmergencyScope.value.toLowerCase();
    final sort = selectedEmergencySort.value;

    final filtered = emergencyBroadcasts.where((b) {
      final st = (b.status ?? '').toLowerCase();
      final isAct = b.active == true || st == 'active';

      // Tab filtering (Mirroring GovEmergencyListPage.jsx lines 138-142)
      if (tab == 'Active' && !(isAct && st != 'revoked' && st != 'expired')) return false;
      if (tab == 'Pending Approval' && !(st == 'pending_approval' || st == 'pending')) return false;
      if (tab == 'Approved' && !(st == 'approved' && !isAct)) return false;
      if (tab == 'Revoked' && st != 'revoked') return false;
      if (tab == 'Expired' && st != 'expired') return false;

      // Severity filtering
      if (sev != 'all') {
        if ((b.severity ?? '').toLowerCase() != sev) return false;
      }

      // Scope filtering
      if (scope != 'all') {
        final scp = (b.targetScope ?? '').toLowerCase();
        if (scope == 'all_screens' && (scp != 'all' && scp != 'all_screens')) return false;
        if (scope == 'partial' && (scp == 'all' || scp == 'all_screens')) return false;
      }

      // Keyword Search filtering
      if (q.isNotEmpty) {
        final headline = (b.headline ?? b.title ?? '').toLowerCase();
        final code = (b.code ?? b.id ?? '').toLowerCase();
        final msg = (b.message ?? b.bodyText ?? '').toLowerCase();
        final authority = (b.authority ?? '').toLowerCase();
        final area = (b.targetArea ?? '').toLowerCase();
        if (!headline.contains(q) &&
            !code.contains(q) &&
            !msg.contains(q) &&
            !authority.contains(q) &&
            !area.contains(q)) {
          return false;
        }
      }

      return true;
    }).toList();

    // Sorting (Mirroring GovEmergencyListPage.jsx lines 172-183)
    filtered.sort((a, b) {
      if (sort == 'oldest') {
        final dateA = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final dateB = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return dateA.compareTo(dateB);
      }
      if (sort == 'severity') {
        const rank = {'critical': 4, 'high': 3, 'medium': 2, 'low': 1};
        final rankA = rank[(a.severity ?? '').toLowerCase()] ?? 0;
        final rankB = rank[(b.severity ?? '').toLowerCase()] ?? 0;
        return rankB.compareTo(rankA);
      }
      // default newest
      final dateA = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final dateB = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return dateB.compareTo(dateA);
    });

    return filtered;
  }

  bool get hasActiveEmergencyFilters =>
      selectedEmergencyTab.value != 'All' ||
      emergencySearchController.text.trim().isNotEmpty ||
      selectedEmergencySeverity.value != 'all' ||
      selectedEmergencyScope.value != 'all' ||
      selectedEmergencySort.value != 'newest';

  void resetEmergencyFilters() {
    selectedEmergencyTab.value = 'All';
    emergencySearchController.clear();
    emergencySearchQuery.value = '';
    selectedEmergencySeverity.value = 'all';
    selectedEmergencyScope.value = 'all';
    selectedEmergencySort.value = 'newest';
  }

  // ==========================================
  // TRANSIT ANALYTICS STATE & GETTERS (Mirroring GovAnalyticsDashboardPage.jsx)
  // ==========================================
  final RxString analyticsMainTab = 'overview'.obs; // 'overview' | 'qr' | 'advertisements'
  final RxString analyticsDateRange = '7days'.obs; // '7days' | '30days' | 'month'
  final RxString analyticsCategory = 'all'.obs;
  final RxString analyticsViewMode = 'card'.obs; // 'card' | 'table'
  final RxBool isAnalyticsRefreshing = false.obs;
  final RxString selectedAnalyticsCampaign = 'all'.obs;
  final RxString selectedAnalyticsAd = 'all'.obs;
  final RxBool isExportingAnalyticsExcel = false.obs;

  Future<void> refreshTransitAnalytics() async {
    isAnalyticsRefreshing.value = true;
    try {
      await Future.wait([
        _govService.getAgencyAnalytics(
          dateRange: analyticsDateRange.value,
          category: analyticsCategory.value,
        ),
        _govService.getCampaigns(ownerType: 'government'),
        _govService.getEmergencyBroadcasts(),
        _govService.getLiveTracking(),
      ]).then((results) {
        if (results[0].success && results[0].data != null) {
          analytics.value = results[0].data as GovAnalyticsModel;
        }
        if (results[1].success && results[1].data != null) {
          campaigns.value = results[1].data as List<GovCampaignModel>;
        }
        if (results[2].success && results[2].data != null) {
          emergencyBroadcasts.value = results[2].data as List<EmergencyBroadcastModel>;
        }
        if (results[3].success && results[3].data != null) {
          liveTracking.value = results[3].data as LiveTrackingDataModel;
        }
      });
    } catch (_) {
    } finally {
      isAnalyticsRefreshing.value = false;
    }
  }

  Future<void> fetchAgencyAnalytics({String? range, String? cat}) async {
    final selectedRange = range ?? analyticsDateRange.value;
    final selectedCat = cat ?? analyticsCategory.value;
    try {
      final res = await _govService.getAgencyAnalytics(
        dateRange: selectedRange,
        category: selectedCat,
      );
      if (res.success && res.data != null) {
        analytics.value = res.data!;
      }
    } catch (_) {}
  }

  bool get _hasAnalyticsKpis => analytics.value.rawJson != null;

  int get analyticsTotalCampaigns => _hasAnalyticsKpis ? analytics.value.totalCampaigns : campaigns.length;
  int get analyticsActiveCampaigns => _hasAnalyticsKpis
      ? analytics.value.activeCampaigns
      : campaigns.where((c) => ['live', 'active'].contains((c.status ?? '').toLowerCase())).length;
  int get analyticsScheduledCampaigns => _hasAnalyticsKpis
      ? analytics.value.pendingApprovals
      : campaigns.where((c) => ['pending_approval', 'scheduled', 'draft'].contains((c.status ?? '').toLowerCase())).length;
  int get analyticsCompletedCampaigns => _hasAnalyticsKpis
      ? analytics.value.completedCampaigns
      : campaigns.where((c) => (c.status ?? '').toLowerCase() == 'completed').length;
  int get analyticsEmergencyAlerts => _hasAnalyticsKpis ? analytics.value.emergencyBroadcasts : emergencyBroadcasts.length;
  int get analyticsTotalImpressions => _hasAnalyticsKpis
      ? analytics.value.totalImpressions
      : campaigns.fold(0, (acc, c) => acc + (c.impressions ?? 0));
  int get analyticsTotalScans => calculatedTotalQrScans;
  int get analyticsUniqueScans => _hasAnalyticsKpis ? analytics.value.uniqueScans : analyticsTotalScans;
  int get analyticsNetworkReachPct => _hasAnalyticsKpis
      ? analytics.value.networkReachPct
      : (liveTracking.value.total > 0
          ? ((liveTracking.value.broadcasting / liveTracking.value.total) * 100).round()
          : 0);
  int get analyticsActiveVehiclesCount => _hasAnalyticsKpis
      ? analytics.value.activeVehiclesCount
      : liveTracking.value.broadcasting;
  int get analyticsTotalVehiclesCount => _hasAnalyticsKpis
      ? analytics.value.totalVehiclesCount
      : liveTracking.value.total;

  List<String> get analyticsAvailableCategories {
    if (analytics.value.availableCategories.isNotEmpty) {
      return ['all', ...analytics.value.availableCategories];
    }
    final set = <String>{};
    for (final c in campaigns) {
      if (c.category != null && c.category!.trim().isNotEmpty) {
        set.add(c.category!.trim());
      }
    }
    return ['all', ...set.toList()..sort()];
  }

  List<Map<String, dynamic>> get analyticsDaysTrend {
    final today = DateTime.now();
    int count = 7;
    if (analyticsDateRange.value == '30days') count = 30;
    if (analyticsDateRange.value == 'month') count = today.day;
    if (count < 1) count = 1;

    // Use API telemetry if available
    if (analytics.value.daysTrend.isNotEmpty) {
      final list = <Map<String, dynamic>>[];
      for (final item in analytics.value.daysTrend) {
        if (item is Map) {
          list.add(Map<String, dynamic>.from(item));
        }
      }
      if (list.isNotEmpty) return list;
    }

    final list = <Map<String, dynamic>>[];

    for (int i = count - 1; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      final dayLabel = '${d.day} ${localizedMonth(d.month)}';
      list.add({
        'day': dayLabel,
        'date': '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
        'count': 0, // Real 0 telemetry (matches Admin panel GovAnalyticsDashboardPage.jsx line 99)
      });
    }
    return list;
  }

  int get analyticsMaxDayCount {
    final trend = analyticsDaysTrend;
    int maxVal = 1;
    for (final d in trend) {
      final c = int.tryParse(d['count']?.toString() ?? '0') ?? 0;
      if (c > maxVal) maxVal = c;
    }
    return maxVal;
  }

  int get analyticsTotalPlaysInWindow {
    final trend = analyticsDaysTrend;
    return trend.fold(0, (acc, d) => acc + (int.tryParse(d['count']?.toString() ?? '0') ?? 0));
  }

  /// Top Performing Campaigns (Exact match with Admin panel GovAnalyticsDashboardPage.jsx lines 114-150)
  List<Map<String, dynamic>> get analyticsTopCampaigns {
    final numFmt = NumberFormat('#,##,###');
    final apiTop = analytics.value.topCampaigns;

    if (apiTop.isNotEmpty) {
      final result = <Map<String, dynamic>>[];
      for (int i = 0; i < apiTop.length; i++) {
        final raw = apiTop[i];
        if (raw is! Map) continue;
        final c = Map<String, dynamic>.from(raw);
        final completionPct = c['completionPct'];
        final busesCount = int.tryParse(c['busesCount']?.toString() ?? '0') ?? 0;
        final delivered = int.tryParse(
              c['impressions']?.toString() ?? c['impressions_delivered']?.toString() ?? '0',
            ) ??
            0;

        String reachStr;
        if (completionPct != null) {
          reachStr = '$completionPct%';
        } else if (busesCount > 0) {
          reachStr = 'gov_analytics.n_buses'.trParams({'count': '$busesCount'});
        } else {
          reachStr = '—';
        }

        final campId = c['id']?.toString() ?? '${i + 1}';
        result.add({
          'id': campId,
          'rank': int.tryParse(c['rank']?.toString() ?? '') ?? (i + 1),
          'name': c['name']?.toString() ??
              c['title']?.toString() ??
              'gov_analytics.campaign_v0'.trParams({'v0': campId}),
          'category': GovCampaignModel.localizeCategory(
            c['category']?.toString(),
            fallbackKey: 'gov_analytics.cat_psa',
          ),
          'status': (c['status']?.toString() ?? 'draft').toLowerCase(),
          'reach': reachStr,
          'impressions': numFmt.format(delivered),
          'busesCount': busesCount,
        });
      }
      if (result.isNotEmpty) return result;
    }

    // Fallback when analytics.topCampaigns is empty (matches GovAnalyticsDashboardPage.jsx lines 131-149)
    final list = List<GovCampaignModel>.from(campaigns);
    if (analyticsCategory.value != 'all') {
      list.retainWhere((c) => (c.category ?? '').toLowerCase() == analyticsCategory.value.toLowerCase());
    }

    final top = list.take(5).toList();
    final result = <Map<String, dynamic>>[];

    for (int i = 0; i < top.length; i++) {
      final c = top[i];
      final targetImp = (c.targetImpressions != null && c.targetImpressions! > 0)
          ? c.targetImpressions!.toDouble()
          : (c.budget ?? 0.0);
      final delivered = c.impressions ?? 0;
      final int? completion = targetImp > 0
          ? ((delivered / targetImp) * 100).round().clamp(0, 100)
          : null;

      int buses = 0;
      if (c.targets != null) {
        for (final t in c.targets!) {
          final vc = int.tryParse(t['vehicles_count']?.toString() ?? '');
          if (vc != null) {
            buses += vc;
          } else if (t['vehicle_ids'] is List) {
            buses += (t['vehicle_ids'] as List).length;
          } else {
            buses += 1;
          }
        }
      }

      String reachStr;
      if (completion != null) {
        reachStr = '$completion%';
      } else if (buses > 0) {
        reachStr = 'gov_analytics.n_buses'.trParams({'count': '$buses'});
      } else {
        reachStr = '—';
      }

      result.add({
        'id': c.id ?? 'camp_$i',
        'rank': i + 1,
        'name': c.displayName,
        'category': GovCampaignModel.localizeCategory(
          c.category,
          fallbackKey: 'gov_analytics.cat_general_psa',
        ),
        'status': (c.status ?? 'draft').toLowerCase(),
        'reach': reachStr,
        'impressions': numFmt.format(delivered),
        'busesCount': buses,
      });
    }
    return result;
  }

  /// Real QR Scans by Public Campaign (Only campaigns with actual scans > 0)
  /// Matches Admin panel GovAnalyticsDashboardPage.jsx lines 152-171
  List<Map<String, dynamic>> get analyticsQrByCampaign {
    final total = analyticsTotalScans;
    final colors = [
      const Color(0xFF3B82F6),
      const Color(0xFFEF4444),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFF8B5CF6),
    ];

    final result = <Map<String, dynamic>>[];
    final apiTop = analytics.value.topCampaigns;

    if (apiTop.isNotEmpty) {
      for (int i = 0; i < apiTop.length; i++) {
        final raw = apiTop[i];
        if (raw is! Map) continue;
        final c = Map<String, dynamic>.from(raw);
        final sc = int.tryParse(
              c['qrScans']?.toString() ??
                  c['qr_scans_count']?.toString() ??
                  c['qr_scans']?.toString() ??
                  '0',
            ) ??
            0;
        if (sc <= 0) continue;
        final pct = total > 0 ? ((sc / total) * 100).round().clamp(0, 100) : 0;
        final campId = c['id']?.toString() ?? 'c_$i';
        result.add({
          'id': campId,
          'name': c['name']?.toString() ??
              c['title']?.toString() ??
              'gov_analytics.campaign_v0'.trParams({'v0': campId}),
          'scans': sc,
          'scansFormatted': NumberFormat('#,##,###').format(sc),
          'pct': pct,
          'color': colors[i % colors.length],
        });
      }
      return result;
    }

    final sorted = List<GovCampaignModel>.from(campaigns)
      ..sort((a, b) => (b.qrScansCount ?? b.clicks ?? 0).compareTo(a.qrScansCount ?? a.clicks ?? 0));

    final activeScans = sorted.where((c) => (c.qrScansCount ?? c.clicks ?? 0) > 0).toList();

    for (int i = 0; i < activeScans.length; i++) {
      final c = activeScans[i];
      final sc = c.qrScansCount ?? c.clicks ?? 0;
      final pct = total > 0 ? ((sc / total) * 100).round().clamp(0, 100) : 0;
      result.add({
        'id': c.id ?? 'c_$i',
        'name': c.displayName,
        'scans': sc,
        'scansFormatted': NumberFormat('#,##,###').format(sc),
        'pct': pct,
        'color': colors[i % colors.length],
      });
    }

    return result;
  }

  /// Real QR Device Type Breakdown from DB telemetry
  /// Matches Admin panel GovAnalyticsDashboardPage.jsx lines 173-198
  Map<String, Map<String, dynamic>> get analyticsQrDeviceStats {
    final breakdown = analytics.value.qrDeviceBreakdown;
    final mobile = int.tryParse(breakdown['mobile']?.toString() ?? '0') ?? 0;
    final tablet = int.tryParse(breakdown['tablet']?.toString() ?? '0') ?? 0;
    final web = int.tryParse(breakdown['web']?.toString() ?? '0') ?? 0;
    final sum = (mobile + tablet + web > 0) ? (mobile + tablet + web) : analyticsTotalScans;

    if (sum == 0) {
      return {
        'mobile': {'count': 0, 'pct': 0},
        'tablet': {'count': 0, 'pct': 0},
        'web': {'count': 0, 'pct': 0},
      };
    }

    final mobilePct = ((mobile / sum) * 100).round();
    final tabletPct = ((tablet / sum) * 100).round();
    final webPct = (100 - mobilePct - tabletPct).clamp(0, 100);

    return {
      'mobile': {
        'count': mobile,
        'pct': mobilePct,
      },
      'tablet': {
        'count': tablet,
        'pct': tabletPct,
      },
      'web': {
        'count': web,
        'pct': webPct,
      },
    };
  }

  int get analyticsAvgScansPerDay {
    int days = 7;
    if (analyticsDateRange.value == '30days') days = 30;
    if (analyticsDateRange.value == 'month') days = DateTime.now().day;
    if (days < 1) days = 1;
    return (analyticsTotalScans / days).round();
  }

  String get analyticsOverallScanRate {
    if (analyticsTotalImpressions > 0 && analyticsTotalScans > 0) {
      final rate = (analyticsTotalScans / analyticsTotalImpressions) * 100;
      return '${rate.toStringAsFixed(2)}%';
    }
    return '0.00%';
  }

  // ==========================================
  // ADVERTISEMENT PERFORMANCE TAB & EXCEL EXPORT
  // ==========================================

  void setAnalyticsCampaign(String value) {
    if (selectedAnalyticsCampaign.value != value) {
      selectedAnalyticsCampaign.value = value;
      selectedAnalyticsAd.value = 'all';
    }
  }

  GovAdAnalyticsData get adAnalyticsData =>
      analytics.value.adAnalytics ?? const GovAdAnalyticsData();

  List<Map<String, String>> get analyticsAdCampaignOptions {
    final seen = <String>{};
    final out = <Map<String, String>>[];
    for (final c in campaigns) {
      final cid = (c.id ?? '').trim();
      if (cid.isNotEmpty && seen.add(cid)) {
        out.add({'id': cid, 'name': c.displayName});
      }
    }
    return out;
  }

  String campaignNameById(String campaignId) {
    for (final c in campaigns) {
      if ((c.id ?? '').trim() == campaignId.trim()) {
        return c.displayName;
      }
    }
    return campaignId.isEmpty ? '—' : campaignId;
  }

  List<GovAdPerformanceItem> get matchingAdAnalytics {
    final items = adAnalyticsData.advertisements;
    final cid = selectedAnalyticsCampaign.value;
    if (cid == 'all') return items;
    return items.where((a) => a.campaignId == cid).toList();
  }

  List<GovAdPerformanceItem> get visibleAdAnalytics {
    final aid = selectedAnalyticsAd.value;
    if (aid == 'all') return matchingAdAnalytics;
    return matchingAdAnalytics.where((a) => a.id == aid).toList();
  }

  ({int ratingScans, int advertisementScans, int leads}) get activeAdScanScope {
    final cid = selectedAnalyticsCampaign.value;
    final aid = selectedAnalyticsAd.value;
    final data = adAnalyticsData;

    GovAdCampaignScanItem? findCampScan(String campaignId) {
      for (final c in data.campaigns) {
        if (c.campaignId == campaignId) return c;
      }
      return null;
    }

    if (aid != 'all') {
      final adScans = visibleAdAnalytics.fold<int>(0, (s, a) => s + a.scans);
      final adLeads = visibleAdAnalytics.fold<int>(0, (s, a) => s + a.leads);
      final rating = cid != 'all' ? (findCampScan(cid)?.ratingScans ?? 0) : 0;
      return (ratingScans: rating, advertisementScans: adScans, leads: adLeads);
    }

    if (cid != 'all') {
      final match = findCampScan(cid);
      final sumAds = matchingAdAnalytics.fold<int>(0, (s, a) => s + a.scans);
      final sumLeads = matchingAdAnalytics.fold<int>(0, (s, a) => s + a.leads);
      return (
        ratingScans: match?.ratingScans ?? 0,
        advertisementScans: match?.advertisementScans ?? sumAds,
        leads: match?.leads ?? sumLeads,
      );
    }

    final totalAdLeads = data.campaigns.isNotEmpty
        ? data.campaigns.fold<int>(0, (s, c) => s + c.leads)
        : data.advertisements.fold<int>(0, (s, a) => s + a.leads);
    final totalAdScans = data.advertisementScans > 0
        ? data.advertisementScans
        : data.advertisements.fold<int>(0, (s, a) => s + a.scans);

    return (
      ratingScans: data.ratingScans,
      advertisementScans: totalAdScans,
      leads: totalAdLeads,
    );
  }

  Future<void> exportAnalyticsExcel() async {
    if (isExportingAnalyticsExcel.value) return;
    isExportingAnalyticsExcel.value = true;
    try {
      final cid = analyticsMainTab.value == 'advertisements'
          ? selectedAnalyticsCampaign.value
          : 'all';
      final res = await _govService.generateAndDownloadGovernmentExcelReport(
        campaignId: cid,
        category: analyticsCategory.value,
        filePrefix: 'Government_Transit_Analytics',
      );
      if (res.success && res.filePath != null) {
        _showExcelDownloadCompleteSheet(
          savedPath: res.filePath!,
          fileName: res.fileName ?? 'Government_Transit_Analytics.xlsx',
        );
      } else {
        Get.snackbar(
          'gov_reports.export_failed'.tr,
          res.errorMessage ?? 'gov_reports.excel_failed'.tr,
          backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.9),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'gov_reports.export_failed'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } finally {
      isExportingAnalyticsExcel.value = false;
    }
  }

  void _showExcelDownloadCompleteSheet({
    required String savedPath,
    required String fileName,
  }) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1.2)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                child: const Icon(Icons.check_rounded, color: Color(0xFF10B981), size: 28),
              ),
              const SizedBox(height: 14),
              Text(
                'gov_reports.download_complete'.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'gov_reports.file_saved_downloads'.tr,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      savedPath,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.cardBorder),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        'gov_reports.done'.tr,
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Get.back();
                        final uri = Uri.file(savedPath);
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'gov_reports.open_file'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  void onClose() {
    _locationSearchDebounce?.cancel();
    locationSearchController.dispose();
    latitudeInputController.dispose();
    longitudeInputController.dispose();
    radiusInputController.dispose();
    // campaignSearchController.dispose();
    alertHeadlineController.dispose();
    alertMessageController.dispose();
    emergencyNumberController.dispose();
    // emergencySearchController.dispose();
    super.onClose();
  }
}
