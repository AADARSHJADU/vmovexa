import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/data/services/advertiser_service.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/data/services/government_service.dart';
import 'package:vmovexa/app/data/services/http_client_service.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';
import 'package:vmovexa/app/modules/roles/government/utils/gov_palette.dart';
import '../../../advertiser/create_campaign/models/advertiser_ad_config.dart';

class GovCreateCampaignController extends GetxController {
  final GovernmentService _govService = GovernmentService.to;
  final ImagePicker _picker = ImagePicker();

  // Screen Booking Mode & Independent Advertisements (Step 2)
  final RxString slotType = 'shared'.obs; // 'shared' | 'exclusive'
  final RxList<AdvertiserAdConfig> adConfigs = <AdvertiserAdConfig>[
    AdvertiserAdConfig(id: 'ad_1', initialName: 'advertisement_num'.trParams({'num': '1'})),
  ].obs;

  int get totalConfiguredScreensCount =>
      adConfigs.fold(0, (sum, ad) => sum + ad.selectedScreens.length);
  int get totalGeoZonesCount =>
      adConfigs.fold(0, (sum, ad) => sum + ad.geofences.length);
  int get totalConfiguredMediaCount =>
      adConfigs.fold(0, (sum, ad) => sum + ad.creativeItems.length);

  void _syncCreativeItemsFromPrimaryAd() {
    if (adConfigs.isNotEmpty) {
      creativeItems.assignAll(adConfigs.first.creativeItems);
    } else {
      creativeItems.clear();
    }
  }

  void addAdvertisement() {
    final idx = adConfigs.length + 1;
    adConfigs.add(
      AdvertiserAdConfig(
        id: 'ad_${DateTime.now().millisecondsSinceEpoch}_$idx',
        initialName: 'advertisement_num'.trParams({'num': '$idx'}),
      ),
    );
  }

  void removeAdvertisement(int index) {
    if (adConfigs.length <= 1 || index < 0 || index >= adConfigs.length) return;
    adConfigs[index].dispose();
    adConfigs.removeAt(index);
    _syncCreativeItemsFromPrimaryAd();
  }

  void toggleAdScreen(int adIndex, String screen) {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    final screens = adConfigs[adIndex].selectedScreens;
    if (screens.contains(screen)) {
      screens.remove(screen);
    } else {
      screens.add(screen);
    }
    checkAdAvailability(adIndex);
  }

  Future<void> checkAdAvailability(int adIndex) async {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    final ad = adConfigs[adIndex];
    if (ad.selectedScreens.isEmpty ||
        ad.geofences.isEmpty ||
        ad.selectedDays.isEmpty ||
        ad.geofences.any((g) => !g.isValid) ||
        (ad.scheduleType.value == 'slot' && ad.slotStart.value.compareTo(ad.slotEnd.value) >= 0)) {
      ad.availabilityStatus.value = 'incomplete';
      ad.availabilityMessage.value = 'ad_availability_incomplete_msg'.tr;
      return;
    }

    ad.availabilityStatus.value = 'checking';
    ad.availabilityMessage.value = 'ad_availability_checking_msg'.tr;

    try {
      final startStr = DateFormat('yyyy-MM-dd').format(ad.startDate.value);
      final endStr = DateFormat('yyyy-MM-dd').format(ad.endDate.value);
      final geofencesJson = ad.geofences.map((g) => g.toJson()).toList();
      final daysList = ad.selectedDays.toList();

      for (final position in ad.selectedScreens) {
        final payload = <String, dynamic>{
          if (isEditMode.value && editingCampaignId.value.isNotEmpty)
            'campaign_id': editingCampaignId.value,
          'geofences': geofencesJson,
          'start_date': startStr,
          'end_date': endStr,
          'active_days': daysList,
          'broadcast_start_time': ad.effectiveStart,
          'broadcast_end_time': ad.effectiveEnd,
          'screen_position': position,
          'schedule_type': ad.scheduleType.value,
          if (ad.scheduleType.value == 'shift') 'operational_shift': ad.shift.value,
          'ends_next_day': ad.endsNextDay,
          'slot_type': slotType.value,
        };
        final res = await _govService.checkTargetingAvailability(payload);
        if (!res.success || res.data == null) {
          ad.availabilityStatus.value = 'error';
          ad.availabilityMessage.value = res.message ?? 'ad_availability_error_msg'.tr;
          return;
        }
        if (res.data!.conflict) {
          ad.availabilityStatus.value = 'conflict';
          ad.availabilityMessage.value = res.data!.message.isNotEmpty
              ? res.data!.message
              : 'ad_availability_conflict_msg'.trParams({'position': localizedScreenPosition(position)});
          return;
        }
      }

      ad.availabilityStatus.value = 'available';
      ad.availabilityMessage.value = 'ad_availability_available_msg'.tr;
    } catch (e) {
      ad.availabilityStatus.value = 'error';
      ad.availabilityMessage.value = 'ad_availability_unavailable_msg'.tr;
    }
  }

  void recheckAllAdsAvailability() {
    for (int i = 0; i < adConfigs.length; i++) {
      checkAdAvailability(i);
    }
  }

  void updateAdScheduleType(int adIndex, String mode) {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    adConfigs[adIndex].scheduleType.value = mode == 'shift' ? 'shift' : 'slot';
    _syncPrimaryAdToCampaign(adIndex);
    checkAdAvailability(adIndex);
  }

  void updateAdShift(int adIndex, String shiftVal) {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    adConfigs[adIndex].shift.value = shiftVal;
    _syncPrimaryAdToCampaign(adIndex);
    checkAdAvailability(adIndex);
  }

  Future<void> pickAdStartTime(int adIndex, BuildContext context) async {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    final ad = adConfigs[adIndex];
    final parts = ad.slotStart.value.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.isNotEmpty ? parts[0] : '8') ?? 8,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) =>
          Theme(data: ctx.gov.pickerTheme(ctx), child: child!),
    );
    if (picked != null) {
      ad.slotStart.value =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      _syncPrimaryAdToCampaign(adIndex);
      checkAdAvailability(adIndex);
    }
  }

  Future<void> pickAdEndTime(int adIndex, BuildContext context) async {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    final ad = adConfigs[adIndex];
    final parts = ad.slotEnd.value.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.isNotEmpty ? parts[0] : '22') ?? 22,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) =>
          Theme(data: ctx.gov.pickerTheme(ctx), child: child!),
    );
    if (picked != null) {
      ad.slotEnd.value =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      _syncPrimaryAdToCampaign(adIndex);
      checkAdAvailability(adIndex);
    }
  }

  Future<void> pickAdStartDate(int adIndex, BuildContext context) async {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    final ad = adConfigs[adIndex];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: ad.startDate.value.isBefore(today) ? today : ad.startDate.value,
      firstDate: today,
      lastDate: DateTime(now.year + 2),
      builder: (ctx, child) =>
          Theme(data: ctx.gov.pickerTheme(ctx), child: child!),
    );
    if (picked != null) {
      ad.startDate.value = picked;
      if (ad.endDate.value.isBefore(picked)) {
        ad.endDate.value = picked;
      }
      _syncPrimaryAdToCampaign(adIndex);
      checkAdAvailability(adIndex);
    }
  }

  Future<void> pickAdEndDate(int adIndex, BuildContext context) async {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    final ad = adConfigs[adIndex];
    final minDate = ad.startDate.value;
    final picked = await showDatePicker(
      context: context,
      initialDate: ad.endDate.value.isBefore(minDate) ? minDate : ad.endDate.value,
      firstDate: minDate,
      lastDate: DateTime(DateTime.now().year + 2),
      builder: (ctx, child) =>
          Theme(data: ctx.gov.pickerTheme(ctx), child: child!),
    );
    if (picked != null) {
      ad.endDate.value = picked;
      _syncPrimaryAdToCampaign(adIndex);
      checkAdAvailability(adIndex);
    }
  }

  void toggleAdDay(int adIndex, String day) {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    final days = adConfigs[adIndex].selectedDays;
    if (days.contains(day)) {
      days.remove(day);
    } else {
      days.add(day);
    }
    _syncPrimaryAdToCampaign(adIndex);
    checkAdAvailability(adIndex);
  }

  void _syncPrimaryAdToCampaign(int adIndex) {
    if (adIndex != 0 || adConfigs.isEmpty) return;
    final ad = adConfigs.first;
    dailySlotStart.value = ad.effectiveStart;
    dailySlotEnd.value = ad.effectiveEnd;
    startDate.value = ad.startDate.value;
    endDate.value = ad.endDate.value;
    selectedDays.assignAll(ad.selectedDays);
  }

  // Stepper State: 4 Steps matching Admin Panel
  final currentStep = 1.obs; // Step 1 to 4
  final int totalSteps = 4;
  List<String> get stepLabels => [
    'step_campaign_info'.tr,
    'step_ads_targeting'.tr,
    'step_budget_breakdown'.tr,
    'step_review_publish'.tr,
  ];

  final RxBool isSubmitting = false.obs;
  final RxBool isSubmitted = false.obs;
  final Rxn<GovCampaignModel> createdCampaign = Rxn<GovCampaignModel>();

  // Edit Mode state
  final RxBool isEditMode = false.obs;
  final RxString editingCampaignId = ''.obs;

  // Draft Persistence States matching Admin Panel
  final RxBool hasSavedDraft = false.obs;
  final RxString draftSavedAt = ''.obs;
  final Rx<Map<String, dynamic>?> draftInfo = Rx<Map<String, dynamic>?>(null);

  // ==========================================================
  // STEP 1: CAMPAIGN INFORMATION & NODAL OFFICER DETAILS
  // ==========================================================
  final nameController = TextEditingController();
  final brandNameController = TextEditingController();
  final descriptionController = TextEditingController();
  final RxString selectedCampaignType = 'Public Awareness'.obs;
  final RxString selectedObjective = 'Citizen Awareness'.obs;
  final RxString selectedCategory = 'Civic & Public Welfare'.obs;

  final List<String> campaignTypes = [
    'Public Awareness',
    'Policy Promotion',
    'Tourism',
    'Election Campaign',
  ];

  final List<String> objectives = [
    'Citizen Awareness',
    'Public Safety & Welfare',
    'Policy & Scheme Dissemination',
    'Tourism & Cultural Promotion',
    'Electoral Participation',
  ];

  final List<String> categories = [
    'Civic & Public Welfare',
    'Healthcare & Sanitation',
    'Traffic & Road Safety',
    'Tourism & Culture',
    'Elections & Democracy',
    'Education & Skill Development',
    'Environment & Green Energy',
  ];

  // Sponsoring Authority & Nodal Officer Details
  final clientNameController = TextEditingController();
  final clientCompanyController = TextEditingController();
  final clientPhoneController = TextEditingController();
  final clientEmailController = TextEditingController();
  final clientSearchController = TextEditingController();
  final clientAddressController = TextEditingController();
  final clientCityController = TextEditingController();
  final clientStateController = TextEditingController();
  final clientPincodeController = TextEditingController();
  final RxString clientCountry = 'India'.obs;
  final RxnDouble clientLatitude = RxnDouble();
  final RxnDouble clientLongitude = RxnDouble();
  final RxString clientPlaceId = ''.obs;

  // ==========================================================
  // STEP 2: CREATIVE ASSETS & VIDEO STREAMING URL
  // ==========================================================
  final RxString selectedCreativeType = 'All'.obs;
  final videoUrlController = TextEditingController();
  final RxString detectedYtId = ''.obs;
  final RxString ytThumbnailUrl = ''.obs;
  final RxList<CreativeItemModel> creativeItems = <CreativeItemModel>[].obs;
  final RxInt selectedPreviewIndex = 0.obs;

  // ==========================================================
  // STEP 3: TRANSIT INVENTORY / GEOFENCE DELIVERY
  // ==========================================================
  final RxString deliveryMode = 'geofence'.obs; // 'geofence' | 'inventory'
  final RxList<GovGeofenceModel> geofences = <GovGeofenceModel>[].obs;
  final Rxn<TargetingPreviewModel> targetingPreview = Rxn<TargetingPreviewModel>();
  final RxBool isLoadingPreview = false.obs;

  final RxList<FleetOptionModel> availableFleets = <FleetOptionModel>[].obs;
  final RxBool isLoadingFleets = false.obs;
  final RxList<TransitRouteModel> allTransitRoutes = <TransitRouteModel>[].obs;
  final RxList<TransitRouteModel> filteredTransitRoutes = <TransitRouteModel>[].obs;
  final RxList<SelectedTargetModel> selectedTargets = <SelectedTargetModel>[].obs;
  final RxString routeSearchQuery = ''.obs;
  final RxString selectedCityFilter = 'All'.obs;
  final RxList<String> availableCities = <String>['All'].obs;
  final RxMap<int, bool> expandedRoutes = <int, bool>{}.obs;
  final RxMap<String, bool> expandedBuses = <String, bool>{}.obs;

  int get totalSelectedVehicles => deliveryMode.value == 'geofence'
      ? (targetingPreview.value?.insideVehicles ?? 0)
      : selectedTargets.fold(0, (sum, t) => sum + (t.vehicleIds.isNotEmpty ? t.vehicleIds.length : t.vehicleCount));
  int get totalSelectedScreens => deliveryMode.value == 'geofence'
      ? (targetingPreview.value?.supportedDevices ?? 0)
      : selectedTargets.fold(0, (sum, t) => sum + (t.totalScreens > 0 ? t.totalScreens : t.screenIds.length));

  // Geofence Interactive State & Controls matching Admin Panel
  final RxInt activeGeofenceIndex = 0.obs;
  final locationSearchController = TextEditingController();
  final RxList<GooglePlaceItemModel> locationPredictions = <GooglePlaceItemModel>[].obs;
  final RxBool isSearchingLocation = false.obs;
  final RxBool isCoordinatesExpanded = false.obs;
  final latitudeInputController = TextEditingController();
  final longitudeInputController = TextEditingController();
  final radiusInputController = TextEditingController();
  Timer? _locationSearchDebounce;

  GovGeofenceModel? get activeGeofence {
    if (geofences.isEmpty) return null;
    final idx = activeGeofenceIndex.value.clamp(0, geofences.length - 1);
    return geofences[idx];
  }

  void syncActiveGeofenceInputs() {
    final active = activeGeofence;
    if (active != null) {
      latitudeInputController.text = active.latitude != null ? active.latitude.toString() : '';
      longitudeInputController.text = active.longitude != null ? active.longitude.toString() : '';
      radiusInputController.text = (active.radiusM / 1000.0).toStringAsFixed(1);
    } else {
      latitudeInputController.clear();
      longitudeInputController.clear();
      radiusInputController.text = '2.0';
    }
  }

  void setActiveGeofence(int index) {
    if (index >= 0 && index < geofences.length) {
      activeGeofenceIndex.value = index;
      syncActiveGeofenceInputs();
    }
  }

  void addGeofence([GovGeofenceModel? fence]) {
    final newFence = fence ??
        GovGeofenceModel(
          label: '${'geofence_selected_location'.tr} ${geofences.length + 1}',
          address: '',
          latitude: 22.7196,
          longitude: 75.8577,
          radiusM: 2000,
        );
    geofences.add(newFence);
    activeGeofenceIndex.value = geofences.length - 1;
    syncActiveGeofenceInputs();
    locationSearchController.clear();
    locationPredictions.clear();
    fetchTargetingPreview();
  }

  void updateActiveGeofence(GovGeofenceModel updated) {
    if (geofences.isEmpty) {
      addGeofence(updated);
      return;
    }
    final idx = activeGeofenceIndex.value.clamp(0, geofences.length - 1);
    geofences[idx] = updated;
    syncActiveGeofenceInputs();
    fetchTargetingPreview();
  }

  void updateActiveRadiusKm(double km) {
    final current = activeGeofence;
    if (current == null) return;
    final meters = (km * 1000).round().clamp(100, 50000);
    updateActiveGeofence(current.copyWith(radiusM: meters));
  }

  void updateActiveCoordinates(double? lat, double? lng, {String? label, String? address}) {
    final current = activeGeofence;
    if (current == null) {
      addGeofence(GovGeofenceModel(
        label: label ?? 'geofence_selected_location'.tr,
        address: address ?? '',
        latitude: lat,
        longitude: lng,
        radiusM: 2000,
      ));
      return;
    }
    updateActiveGeofence(current.copyWith(
      label: label ?? current.label,
      address: address ?? current.address,
      latitude: lat,
      longitude: lng,
    ));
  }

  void selectMapCoordinates(double lat, double lng) {
    final current = activeGeofence;
    final double roundedLat = double.parse(lat.toStringAsFixed(7));
    final double roundedLng = double.parse(lng.toStringAsFixed(7));
    if (current == null) {
      addGeofence(GovGeofenceModel(
        label: 'geofence_selected_location'.tr,
        address: '',
        latitude: roundedLat,
        longitude: roundedLng,
        radiusM: 2000,
      ));
    } else {
      updateActiveGeofence(current.copyWith(
        label: current.label.isNotEmpty ? current.label : 'geofence_selected_location'.tr,
        latitude: roundedLat,
        longitude: roundedLng,
      ));
    }
  }

  void onLocationSearchChanged(String query) {
    _locationSearchDebounce?.cancel();
    if (query.trim().length < 3) {
      locationPredictions.clear();
      isSearchingLocation.value = false;
      return;
    }
    _locationSearchDebounce = Timer(const Duration(milliseconds: 400), () async {
      isSearchingLocation.value = true;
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

  void updateGeofence(int index, GovGeofenceModel updated) {
    if (index >= 0 && index < geofences.length) {
      geofences[index] = updated;
      if (index == activeGeofenceIndex.value) {
        syncActiveGeofenceInputs();
      }
      fetchTargetingPreview();
    }
  }

  void removeGeofence(int index) {
    if (index >= 0 && index < geofences.length) {
      geofences.removeAt(index);
      if (geofences.isEmpty) {
        addGeofence();
      } else {
        if (activeGeofenceIndex.value >= geofences.length) {
          activeGeofenceIndex.value = geofences.length - 1;
        }
        syncActiveGeofenceInputs();
      }
      fetchTargetingPreview();
    }
  }

  Future<void> fetchTargetingPreview() async {
    if (deliveryMode.value != 'geofence' || geofences.isEmpty) {
      targetingPreview.value = null;
      return;
    }
    final validFences = geofences.where((g) => g.isValid).toList();
    if (validFences.isEmpty) return;

    isLoadingPreview.value = true;
    try {
      final payload = <String, dynamic>{
        'delivery_mode': 'geofence',
        'geofences': validFences.map((g) => g.toJson()).toList(),
        if (isEditMode.value && editingCampaignId.value.isNotEmpty)
          'campaign_id': editingCampaignId.value,
      };
      final res = await _govService.previewTargeting(payload);
      if (res.success && res.data != null) {
        targetingPreview.value = res.data;
      }
    } catch (e) {
      debugPrint('[GovCreateCampaign] Error previewing targeting: $e');
    } finally {
      isLoadingPreview.value = false;
    }
  }

  // ==========================================================
  // STEP 4: SCHEDULE & BROADCAST AIRTIME
  // ==========================================================
  final RxInt selectedDurationPreset = 14.obs;
  final Rx<DateTime> startDate = Rx<DateTime>(DateTime.now());
  final Rx<TimeOfDay> startTime = Rx<TimeOfDay>(const TimeOfDay(hour: 8, minute: 0));
  final Rx<DateTime> endDate = Rx<DateTime>(DateTime.now().add(const Duration(days: 13)));
  final Rx<TimeOfDay> endTime = Rx<TimeOfDay>(const TimeOfDay(hour: 22, minute: 0));
  final RxString repeatFrequency = 'Daily'.obs;
  final RxList<String> selectedDays = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].obs;
  final RxString dailySlotStart = '08:00'.obs;
  final RxString dailySlotEnd = '22:00'.obs;
  final RxString selectedTimeSlotPreset = 'Prime Transit (08:00 - 22:00)'.obs;
  final RxString selectedPriority = 'Normal'.obs; // 'Normal', 'High', 'Emergency'
  final RxString timezone = 'IST (UTC+05:30)'.obs;
  final RxBool slotConflict = false.obs;
  final RxString slotConflictMessage = ''.obs;
  final RxBool isCheckingSlot = false.obs;
  final RxBool slotAvailable = true.obs;

  final List<String> timeSlotPresets = [
    'Prime Transit (08:00 - 22:00)',
    'Full Day (06:00 - 23:00)',
    'Morning Rush (07:00 - 12:00)',
    'Evening Rush (16:00 - 22:00)',
    'Custom Time',
  ];

  final List<String> priorityOptions = [
    'Normal',
    'High',
    'Emergency',
  ];

  int get durationDaysNumber {
    final diff = endDate.value.difference(startDate.value).inDays + 1;
    return diff > 0 ? diff : 1;
  }

  int get activeBroadcastDaysCount => selectedDays.length;

  double get dailyOperatingHours {
    try {
      final partsStart = dailySlotStart.value.split(':');
      final partsEnd = dailySlotEnd.value.split(':');
      final startMin = int.parse(partsStart[0]) * 60 + int.parse(partsStart[1]);
      final endMin = int.parse(partsEnd[0]) * 60 + int.parse(partsEnd[1]);
      final diffMin = endMin - startMin;
      return diffMin > 0 ? (diffMin / 60.0) : 14.0;
    } catch (_) {
      return 14.0;
    }
  }

  int get totalAirtimeHours => ((durationDaysNumber / 7.0) * selectedDays.length * dailyOperatingHours).round();

  int get estimatedLoopsPerDay => (dailyOperatingHours * 30).round();

  double get subtotalNet => baseAmountNum + totalCharges - totalDiscounts;

  // ==========================================================
  // STEP 5: BUDGET BREAKDOWN & CITIZEN QR IDENTITY
  // ==========================================================
  final baseAmountController = TextEditingController(text: '25000');
  final RxList<BreakdownItemModel> breakdownItems = <BreakdownItemModel>[].obs;
  final RxString budgetType = 'Daily'.obs;
  final RxBool enableQrCode = true.obs;
  final RxString qrCodeId = ''.obs;
  final qrRedirectUrlController = TextEditingController();

  double get baseAmountNum => double.tryParse(baseAmountController.text.trim()) ?? 0.0;

  double get totalCharges {
    return breakdownItems
        .where((it) => it.type == 'charge')
        .fold(0.0, (sum, it) => sum + it.amount);
  }

  double get totalTaxes {
    return breakdownItems
        .where((it) => it.type == 'tax')
        .fold(0.0, (sum, it) => sum + it.amount);
  }

  double get totalDiscounts {
    return breakdownItems
        .where((it) => it.type == 'discount')
        .fold(0.0, (sum, it) => sum + it.amount);
  }

  double get finalTotalAmount {
    final total = baseAmountNum + totalCharges + totalTaxes - totalDiscounts;
    return total > 0 ? total : 0.0;
  }

  String get trackingGatewayUrl => 'https://one.vmovexa.com/api/v1/qr/${qrCodeId.value}';

  void copyTrackingGatewayUrl() {
    Clipboard.setData(ClipboardData(text: trackingGatewayUrl));
    Get.snackbar(
      'tracking_gateway_url_label'.tr,
      'link_copied_msg'.tr,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void onInit() {
    super.onInit();
    _initDefaults();
    generateQrCode();
    _syncPrimaryAdToCampaign(0);
    fetchFleetOptions();

    videoUrlController.addListener(() {
      _handleVideoUrlChanged(videoUrlController.text.trim());
    });

    ever(routeSearchQuery, (_) => filterRoutes());
    ever(selectedCityFilter, (_) => filterRoutes());

    final slotWatchers = <RxInterface<Object?>>[
      deliveryMode,
      geofences,
      selectedTargets,
      startDate,
      endDate,
      selectedDays,
      dailySlotStart,
      dailySlotEnd,
    ];
    everAll(slotWatchers, (_) {
      slotAvailable.value = false;
      slotConflict.value = false;
      slotConflictMessage.value = '';
    });
    debounce<dynamic>(
      deliveryMode,
      (_) => checkSlotAvailability(isManual: false),
      time: const Duration(milliseconds: 500),
    );
    for (final rx in slotWatchers.skip(1)) {
      debounce<dynamic>(
        rx,
        (_) => checkSlotAvailability(isManual: false),
        time: const Duration(milliseconds: 500),
      );
    }

    final dynamic arg = Get.arguments;
    if (arg is GovCampaignModel) {
      initForEdit(arg);
    } else if (arg is Map) {
      if (arg['campaign'] is GovCampaignModel) {
        initForEdit(arg['campaign'] as GovCampaignModel);
      } else if (arg['type'] == 'Emergency') {
        selectedCampaignType.value = 'Emergency Announcement';
        selectedPriority.value = 'Emergency';
        selectedCategory.value = 'Disaster & Weather Alert';
        nameController.text = 'gov_emergency_default_name'.tr;
      }
    }

    if (!isEditMode.value) {
      checkSavedDraft();
    }
  }

  void _initDefaults() {
    if (geofences.isEmpty) {
      geofences.add(GovGeofenceModel(
        label: '${'geofence_selected_location'.tr} 1',
        address: 'gov_create.default_indore_mp'.tr,
        latitude: 22.7196,
        longitude: 75.8577,
        radiusM: 2000,
      ));
      syncActiveGeofenceInputs();
      fetchTargetingPreview();
    }
    if (breakdownItems.isEmpty) {
      breakdownItems.assignAll([
        BreakdownItemModel(
          id: 'item_airtime_std',
          key: 'FEE_AIRTIME_BROADCAST',
          label: 'item_airtime_fee'.tr,
          type: 'charge',
          amount: 2500.0,
        ),
        BreakdownItemModel(
          id: 'item_cgst_std',
          key: 'GST_CGST',
          label: 'item_cgst_9'.tr,
          type: 'tax',
          amount: 2250.0,
        ),
        BreakdownItemModel(
          id: 'item_sgst_std',
          key: 'GST_SGST',
          label: 'item_sgst_9'.tr,
          type: 'tax',
          amount: 2250.0,
        ),
      ]);
    }
  }

  void initForEdit(GovCampaignModel c) {
    isEditMode.value = true;
    editingCampaignId.value = c.id ?? '';
    hasSavedDraft.value = false;
    draftSavedAt.value = '';
    draftInfo.value = null;

    // Step 1: Info & Nodal Officer Details
    nameController.text = c.name ?? c.title ?? '';
    brandNameController.text = c.brandName ?? c.agencyName ?? '';
    descriptionController.text = c.description ?? '';
    if (c.category != null && categories.contains(c.category)) {
      selectedCategory.value = c.category!;
    }
    if (c.priority != null && c.priority!.isNotEmpty) {
      final p = c.priority!.toLowerCase();
      if (p.contains('emerg')) {
        selectedPriority.value = 'Emergency';
      } else if (p.contains('high')) {
        selectedPriority.value = 'High';
      } else {
        selectedPriority.value = 'Normal';
      }
    }

    clientNameController.text = c.clientName ?? '';
    clientCompanyController.text = c.clientCompany ?? c.brandName ?? c.agencyName ?? '';
    clientPhoneController.text = c.clientPhone ?? '';
    clientEmailController.text = c.clientEmail ?? '';
    clientAddressController.text = c.clientAddress;
    clientCityController.text = c.clientCity;
    clientStateController.text = c.clientState;
    clientPincodeController.text = c.clientPincode;
    if (c.clientLatitude != null) clientLatitude.value = c.clientLatitude;
    if (c.clientLongitude != null) clientLongitude.value = c.clientLongitude;
    final rawObjective = c.rawJson?['objective']?.toString();
    if (rawObjective != null && objectives.contains(rawObjective)) {
      selectedObjective.value = rawObjective;
    }
    final rawType = c.rawJson?['campaign_type']?.toString();
    if (rawType != null && campaignTypes.contains(rawType)) {
      selectedCampaignType.value = rawType;
    }

    // Step 2: Creative Assets
    creativeItems.clear();
    if (c.mediaUrl != null && c.mediaUrl!.isNotEmpty) {
      creativeItems.add(
        CreativeItemModel(
          id: 'media_1',
          name: c.mediaUrl!.split('/').last,
          previewUrl: c.mediaUrl,
          type: (c.contentType ?? '').toLowerCase().contains('video')
              ? 'Video'
              : ((c.contentType ?? '').toLowerCase() == 'pdf' ? 'PDF' : 'Image'),
          resolution: '1920x1080',
          durationSec: 15,
          size: '2.0 ${'unit_mb'.tr}',
        ),
      );
    }

    // Step 3: Delivery Mode & Geofences
    if (c.deliveryMode != null && c.deliveryMode!.isNotEmpty) {
      deliveryMode.value = c.deliveryMode!;
    }
    if (c.geofences != null && c.geofences!.isNotEmpty) {
      geofences.assignAll(c.geofences!);
      fetchTargetingPreview();
    }

    // Step 4: Schedule
    if (c.startDate != null) {
      startDate.value = c.startDate!;
    }
    if (c.endDate != null) {
      endDate.value = c.endDate!;
    }
    if (c.activeDays != null && c.activeDays!.isNotEmpty) {
      selectedDays.assignAll(c.activeDays!);
    }
    if (c.broadcastStartTime != null && c.broadcastStartTime!.isNotEmpty) {
      dailySlotStart.value = c.broadcastStartTime!;
    }
    if (c.broadcastEndTime != null && c.broadcastEndTime!.isNotEmpty) {
      dailySlotEnd.value = c.broadcastEndTime!;
    }

    // Step 5: Budget
    if (c.baseBudget > 0) {
      baseAmountController.text = c.baseBudget.toStringAsFixed(0);
    }
    if (c.qrCodeId != null && c.qrCodeId!.isNotEmpty) {
      qrCodeId.value = c.qrCodeId!;
    }
    if (c.qrRedirectUrl != null) {
      qrRedirectUrlController.text = c.qrRedirectUrl!;
    }

    // Hydrate Option C slot booking mode & independent advertisements
    if (c.slotType != null && c.slotType!.isNotEmpty) {
      slotType.value = c.slotType!.toLowerCase() == 'exclusive' ? 'exclusive' : 'shared';
    }
    for (final existing in adConfigs) {
      existing.dispose();
    }
    if (c.advertisementConfigurations.isNotEmpty) {
      adConfigs.assignAll(
        c.advertisementConfigurations.map(AdvertiserAdConfig.fromCampaignAdConfig),
      );
      if (adConfigs.isNotEmpty && adConfigs.first.creativeItems.isEmpty && creativeItems.isNotEmpty) {
        adConfigs.first.creativeItems.assignAll(creativeItems);
      }
    } else {
      final fallbackAd = AdvertiserAdConfig(
        id: 'ad_1',
        initialName: nameController.text.trim().isNotEmpty
            ? nameController.text.trim()
            : 'advertisement_num'.trParams({'num': '1'}),
      );
      fallbackAd.creativeItems.assignAll(creativeItems);
      fallbackAd.geofences.assignAll(geofences);
      fallbackAd.startDate.value = startDate.value;
      fallbackAd.endDate.value = endDate.value;
      fallbackAd.slotStart.value = dailySlotStart.value.length >= 5 ? dailySlotStart.value.substring(0, 5) : '08:00';
      fallbackAd.slotEnd.value = dailySlotEnd.value.length >= 5 ? dailySlotEnd.value.substring(0, 5) : '22:00';
      fallbackAd.selectedDays.assignAll(selectedDays);
      adConfigs.assignAll([fallbackAd]);
    }
    _syncCreativeItemsFromPrimaryAd();
    _syncPrimaryAdToCampaign(0);
    recheckAllAdsAvailability();
  }

  @override
  void onClose() {
    nameController.dispose();
    brandNameController.dispose();
    descriptionController.dispose();
    clientNameController.dispose();
    clientCompanyController.dispose();
    clientPhoneController.dispose();
    clientEmailController.dispose();
    clientSearchController.dispose();
    clientAddressController.dispose();
    clientCityController.dispose();
    clientStateController.dispose();
    clientPincodeController.dispose();
    videoUrlController.dispose();
    baseAmountController.dispose();
    qrRedirectUrlController.dispose();
    locationSearchController.dispose();
    latitudeInputController.dispose();
    longitudeInputController.dispose();
    radiusInputController.dispose();
    _locationSearchDebounce?.cancel();
    for (final textController in amountControllers.values) {
      textController.dispose();
    }
    amountControllers.clear();
    super.onClose();
  }

  // ==========================================================
  // STEP 1 ACTIONS
  // ==========================================================
  void updateClientLocation(double lat, double lng, String address, String city, String state, String pincode) {
    clientLatitude.value = lat;
    clientLongitude.value = lng;
    if (address.isNotEmpty) clientAddressController.text = address;
    if (city.isNotEmpty) clientCityController.text = city;
    if (state.isNotEmpty) clientStateController.text = state;
    if (pincode.isNotEmpty) clientPincodeController.text = pincode;
  }

  // ==========================================================
  // STEP 2 ACTIONS (CREATIVE)
  // ==========================================================
  void _handleVideoUrlChanged(String url) {
    if (url.isEmpty) {
      detectedYtId.value = '';
      ytThumbnailUrl.value = '';
      return;
    }
    final ytId = _extractYouTubeId(url);
    if (ytId != null && ytId.isNotEmpty) {
      detectedYtId.value = ytId;
      ytThumbnailUrl.value = 'https://img.youtube.com/vi/$ytId/hqdefault.jpg';
    } else {
      detectedYtId.value = '';
      ytThumbnailUrl.value = '';
    }
  }

  String? _extractYouTubeId(String url) {
    final regExp = RegExp(
      r'(?:https?:\/\/)?(?:www\.)?(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
      caseSensitive: false,
    );
    final match = regExp.firstMatch(url);
    return match?.group(1);
  }

  Future<void> pickMedia(String type, {int adIndex = 0}) async {
    final ad = (adIndex >= 0 && adIndex < adConfigs.length) ? adConfigs[adIndex] : null;
    final targetList = ad?.creativeItems ?? creativeItems;
    try {
      if (type == 'Video') {
        final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);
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
          targetList.add(
            CreativeItemModel(
              id: 'media_${DateTime.now().millisecondsSinceEpoch}',
              name: file.name,
              type: 'Video',
              size: '$sizeMb ${'unit_mb'.tr}',
              resolution: '1920x1080',
              durationSec: 15,
              localPath: file.path,
            ),
          );
          if (ad != null) ad.selectedPreviewIndex.value = targetList.length - 1;
          selectedPreviewIndex.value = creativeItems.isEmpty ? 0 : creativeItems.length - 1;
          _syncCreativeItemsFromPrimaryAd();
        }
      } else if (type == 'PDF') {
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
          targetList.add(
            CreativeItemModel(
              id: 'pdf_${DateTime.now().millisecondsSinceEpoch}',
              name: picked.name,
              type: 'PDF',
              size: '$sizeMb ${'unit_mb'.tr}',
              resolution: '1920x1080',
              durationSec: 15,
              localPath: path,
            ),
          );
          if (ad != null) ad.selectedPreviewIndex.value = targetList.length - 1;
          selectedPreviewIndex.value = creativeItems.isEmpty ? 0 : creativeItems.length - 1;
          _syncCreativeItemsFromPrimaryAd();
        }
      } else {
        final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
        if (file != null) {
          final int length = await file.length();
          final sizeMb = (length / (1024 * 1024)).toStringAsFixed(1);
          targetList.add(
            CreativeItemModel(
              id: 'media_${DateTime.now().millisecondsSinceEpoch}',
              name: file.name,
              type: 'Image',
              size: '$sizeMb ${'unit_mb'.tr}',
              resolution: '1920x1080',
              durationSec: 15,
              localPath: file.path,
            ),
          );
          if (ad != null) ad.selectedPreviewIndex.value = targetList.length - 1;
          selectedPreviewIndex.value = creativeItems.isEmpty ? 0 : creativeItems.length - 1;
          _syncCreativeItemsFromPrimaryAd();
        }
      }
    } catch (e) {
      Get.snackbar('picker_error_title'.tr, 'could_not_access_gallery_msg'.trParams({'error': e.toString()}),
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  void addVideoUrlToCreatives({int adIndex = 0}) {
    final ad = (adIndex >= 0 && adIndex < adConfigs.length) ? adConfigs[adIndex] : null;
    final ctrl = ad?.youtubeUrlController ?? videoUrlController;
    final url = ctrl.text.trim();
    if (url.isEmpty) {
      Get.snackbar('missing_url'.tr, 'enter_valid_streaming_url_msg'.tr,
          backgroundColor: const Color(0xFFF59E0B), colorText: Colors.white);
      return;
    }
    final ytId = ad?.detectedYtId.value ?? detectedYtId.value;
    final thumb = ad?.ytThumbnailUrl.value ?? ytThumbnailUrl.value;
    final targetList = ad?.creativeItems ?? creativeItems;

    targetList.add(
      CreativeItemModel(
        id: 'url_${DateTime.now().millisecondsSinceEpoch}',
        name: ytId.isNotEmpty
            ? 'youtube_stream_id_title'.trParams({'id': ytId})
            : 'online_video_stream_title'.tr,
        type: 'URL',
        size: 'cloud_stream_label'.tr,
        resolution: 'stream_1080p_label'.tr,
        durationSec: 15,
        videoUrl: url,
        previewUrl: thumb.isNotEmpty ? thumb : url,
      ),
    );
    if (ad != null) {
      ad.selectedPreviewIndex.value = targetList.length - 1;
      ad.detectedYtId.value = '';
      ad.ytThumbnailUrl.value = '';
    } else {
      selectedPreviewIndex.value = creativeItems.length - 1;
      detectedYtId.value = '';
      ytThumbnailUrl.value = '';
    }
    ctrl.clear();
    _syncCreativeItemsFromPrimaryAd();
  }

  void removeCreativeItem(String id, {int adIndex = 0}) {
    final ad = (adIndex >= 0 && adIndex < adConfigs.length) ? adConfigs[adIndex] : null;
    final targetList = ad?.creativeItems ?? creativeItems;
    targetList.removeWhere((it) => it.id == id);
    if (ad != null && ad.selectedPreviewIndex.value >= targetList.length) {
      ad.selectedPreviewIndex.value = targetList.isEmpty ? 0 : targetList.length - 1;
    } else if (selectedPreviewIndex.value >= creativeItems.length) {
      selectedPreviewIndex.value = creativeItems.isEmpty ? 0 : creativeItems.length - 1;
    }
    _syncCreativeItemsFromPrimaryAd();
  }

  void selectPreviewItem(int index, {int adIndex = 0}) {
    final ad = (adIndex >= 0 && adIndex < adConfigs.length) ? adConfigs[adIndex] : null;
    final targetList = ad?.creativeItems ?? creativeItems;
    if (index >= 0 && index < targetList.length) {
      if (ad != null) {
        ad.selectedPreviewIndex.value = index;
      } else {
        selectedPreviewIndex.value = index;
      }
    }
  }

  void updateCreativeDuration(String id, int duration, {int adIndex = 0}) {
    final ad = (adIndex >= 0 && adIndex < adConfigs.length) ? adConfigs[adIndex] : null;
    final targetList = ad?.creativeItems ?? creativeItems;
    final idx = targetList.indexWhere((it) => it.id == id);
    if (idx != -1) {
      final old = targetList[idx];
      targetList[idx] = CreativeItemModel(
        id: old.id,
        name: old.name,
        type: old.type,
        size: old.size,
        resolution: old.resolution,
        durationSec: duration,
        localPath: old.localPath,
        previewUrl: old.previewUrl,
        videoUrl: old.videoUrl,
        checksum: old.checksum,
      );
      _syncCreativeItemsFromPrimaryAd();
    }
  }

  // ==========================================================
  // STEP 3 ACTIONS (ROUTES & SCREENS INVENTORY)
  // ==========================================================
  Future<void> fetchFleetOptions() async {
    isLoadingFleets.value = true;
    try {
      if (Get.isRegistered<AdvertiserService>()) {
        final res = await AdvertiserService.to.getFleetOptions();
        if (res.success && res.data != null && res.data!.isNotEmpty) {
          availableFleets.assignAll(res.data!);
          _buildAllTransitRoutes(res.data!);
          return;
        }
      }

      final routesRes = await _govService.getTrackingRoutes();
      if (routesRes.success && routesRes.data != null && routesRes.data!.isNotEmpty) {
        final List<TransitRouteModel> synth = routesRes.data!.map((r) {
          final routeNum = int.tryParse(r.id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 101;
          final rCode = r.code ?? 'RT-$routeNum';
          final rName = r.name;
          final rCity = (r.city != null && r.city!.isNotEmpty) ? r.city! : 'city_bhopal'.tr;
          return TransitRouteModel(
            id: routeNum,
            code: rCode,
            name: rName,
            city: rCity,
            fleetId: 1,
            fleetName: '$rCity ${'urban_transit_suffix'.tr}',
            organizationId: 1,
            vehicleCount: 12,
            totalScreens: 24,
            screensPerVehicle: 2,
            vehicles: [
              TransitVehicleModel(
                id: routeNum * 10 + 1,
                busNumber: 'MP-04-TR-${routeNum % 100}',
                displaysCount: 2,
                screens: [
                  TransitScreenModel(id: routeNum * 100 + 1, code: 'SCR-F', type: 'front_overhead_screen'.tr, resolution: '1920x1080', status: 'active'),
                  TransitScreenModel(id: routeNum * 100 + 2, code: 'SCR-R', type: 'rear_cabin_display'.tr, resolution: '1920x1080', status: 'active'),
                ],
              ),
              TransitVehicleModel(
                id: routeNum * 10 + 2,
                busNumber: 'MP-04-TR-${(routeNum % 100) + 1}',
                displaysCount: 2,
                screens: [
                  TransitScreenModel(id: routeNum * 100 + 3, code: 'SCR-F', type: 'front_overhead_screen'.tr, resolution: '1920x1080', status: 'active'),
                  TransitScreenModel(id: routeNum * 100 + 4, code: 'SCR-R', type: 'passenger_display'.tr, resolution: '1920x1080', status: 'active'),
                ],
              ),
            ],
          );
        }).toList();

        allTransitRoutes.assignAll(synth);
        final Set<String> citySet = {'All'};
        for (final r in synth) {
          if (r.city.isNotEmpty) citySet.add(r.city);
        }
        availableCities.assignAll(citySet.toList());
        filterRoutes();
      } else {
        _populateFallbackRoutes();
      }
    } catch (e) {
      debugPrint('Error fetching fleet options: $e');
      _populateFallbackRoutes();
    } finally {
      isLoadingFleets.value = false;
    }
  }

  void _populateFallbackRoutes() {
    final fallback = [
      TransitRouteModel(
        id: 101,
        code: 'BRTS-01',
        name: 'brts_trunk_corridor_1'.tr,
        city: 'city_bhopal'.tr,
        fleetId: 1,
        fleetName: 'bhopal_city_transit'.tr,
        organizationId: 1,
        vehicleCount: 2,
        totalScreens: 4,
        screensPerVehicle: 2,
        vehicles: [
          TransitVehicleModel(
            id: 1011,
            busNumber: 'MP-04-BC-1011',
            displaysCount: 2,
            screens: [
              TransitScreenModel(id: 10111, code: 'SCR-1', type: 'front_passenger_display'.tr, resolution: '1920x1080', status: 'active'),
              TransitScreenModel(id: 10112, code: 'SCR-2', type: 'center_infotainment_display'.tr, resolution: '1920x1080', status: 'active'),
            ],
          ),
          TransitVehicleModel(
            id: 1012,
            busNumber: 'MP-04-BC-1012',
            displaysCount: 2,
            screens: [
              TransitScreenModel(id: 10121, code: 'SCR-1', type: 'front_passenger_display'.tr, resolution: '1920x1080', status: 'active'),
              TransitScreenModel(id: 10122, code: 'SCR-2', type: 'rear_passenger_display'.tr, resolution: '1920x1080', status: 'active'),
            ],
          ),
        ],
      ),
    ];

    allTransitRoutes.assignAll(fallback);
    availableCities.assignAll(['All', 'city_bhopal'.tr]);
    filterRoutes();
  }

  void _buildAllTransitRoutes(List<FleetOptionModel> fleets) {
    final List<TransitRouteModel> routes = [];
    final Set<String> citySet = {'All'};

    for (final fleet in fleets) {
      if (fleet.routes.isNotEmpty) {
        for (final r in fleet.routes) {
          routes.add(r);
          if (r.city.isNotEmpty && r.city != 'Transit Network') {
            citySet.add(r.city);
          }
        }
      } else {
        final synthRoute = TransitRouteModel(
          id: fleet.id,
          code: 'FLEET-${fleet.id}',
          name: '${fleet.name} ${'transit_network_fallback'.tr}',
          city: fleet.city ?? 'transit_network_fallback'.tr,
          fleetId: fleet.id,
          fleetName: fleet.name,
          organizationId: fleet.organizationId,
          vehicleCount: fleet.busCount,
          totalScreens: fleet.screensCount,
          screensPerVehicle: fleet.busCount > 0 ? (fleet.screensCount / fleet.busCount).round() : 1,
        );
        routes.add(synthRoute);
        if (fleet.city != null && fleet.city!.isNotEmpty) citySet.add(fleet.city!);
      }
    }

    allTransitRoutes.assignAll(routes);
    availableCities.assignAll(citySet.toList());
    filterRoutes();
  }

  void filterRoutes() {
    final q = routeSearchQuery.value.trim().toLowerCase();
    final city = selectedCityFilter.value;

    final filtered = allTransitRoutes.where((r) {
      final matchCity = (city == 'All' || r.city.toLowerCase() == city.toLowerCase());
      final matchQuery = q.isEmpty ||
          r.name.toLowerCase().contains(q) ||
          r.code.toLowerCase().contains(q) ||
          r.fleetName.toLowerCase().contains(q) ||
          r.city.toLowerCase().contains(q);
      return matchCity && matchQuery;
    }).toList();

    filteredTransitRoutes.assignAll(filtered);
  }

  bool isRouteSelected(int routeId) {
    return selectedTargets.any((t) => t.routeId == routeId);
  }

  SelectedTargetModel? getTargetForRoute(int routeId) {
    return selectedTargets.firstWhereOrNull((t) => t.routeId == routeId);
  }

  void toggleRoute(TransitRouteModel route) {
    final existingIndex = selectedTargets.indexWhere((t) => t.routeId == route.id);
    if (existingIndex >= 0) {
      selectedTargets.removeAt(existingIndex);
    } else {
      final vIds = route.vehicles.map((v) => v.id).toList();
      final sIds = route.vehicles.expand((v) => v.screens.map((s) => s.id)).toList();

      selectedTargets.add(
        SelectedTargetModel(
          fleetId: route.fleetId,
          fleetName: route.fleetName,
          organizationId: route.organizationId,
          routeId: route.id,
          routeName: route.name,
          routeCode: route.code,
          city: route.city,
          vehicleIds: vIds,
          screenIds: sIds,
          vehicleCount: route.vehicleCount,
          totalScreens: route.totalScreens,
          screensPerVehicle: route.screensPerVehicle,
        ),
      );
    }
    selectedTargets.refresh();
  }

  void toggleBus(TransitRouteModel route, TransitVehicleModel vehicle) {
    final target = getTargetForRoute(route.id);
    if (target == null) {
      final busScreens = vehicle.screens.map((s) => s.id).toList();
      selectedTargets.add(
        SelectedTargetModel(
          fleetId: route.fleetId,
          fleetName: route.fleetName,
          organizationId: route.organizationId,
          routeId: route.id,
          routeName: route.name,
          routeCode: route.code,
          city: route.city,
          vehicleIds: [vehicle.id],
          screenIds: busScreens,
          vehicleCount: 1,
          totalScreens: busScreens.isNotEmpty ? busScreens.length : vehicle.displaysCount,
          screensPerVehicle: vehicle.displaysCount,
        ),
      );
    } else {
      final vIds = List<int>.from(target.vehicleIds);
      final sIds = List<int>.from(target.screenIds);
      final isBusSelected = vIds.contains(vehicle.id);
      final busScreens = vehicle.screens.map((s) => s.id).toList();

      if (isBusSelected) {
        vIds.remove(vehicle.id);
        sIds.removeWhere((id) => busScreens.contains(id));
      } else {
        vIds.add(vehicle.id);
        sIds.addAll(busScreens);
      }

      if (vIds.isEmpty) {
        selectedTargets.removeWhere((t) => t.routeId == route.id);
      } else {
        final updatedTarget = target.copyWith(
          vehicleIds: vIds,
          screenIds: sIds,
          vehicleCount: vIds.length,
          totalScreens: sIds.isNotEmpty ? sIds.length : (vIds.length * route.screensPerVehicle),
        );
        final idx = selectedTargets.indexWhere((t) => t.routeId == route.id);
        selectedTargets[idx] = updatedTarget;
      }
    }
    selectedTargets.refresh();
  }

  void toggleScreen(TransitRouteModel route, TransitVehicleModel vehicle, TransitScreenModel screen) {
    final target = getTargetForRoute(route.id);
    if (target == null) {
      selectedTargets.add(
        SelectedTargetModel(
          fleetId: route.fleetId,
          fleetName: route.fleetName,
          organizationId: route.organizationId,
          routeId: route.id,
          routeName: route.name,
          routeCode: route.code,
          city: route.city,
          vehicleIds: [vehicle.id],
          screenIds: [screen.id],
          vehicleCount: 1,
          totalScreens: 1,
          screensPerVehicle: 1,
        ),
      );
    } else {
      final vIds = List<int>.from(target.vehicleIds);
      final sIds = List<int>.from(target.screenIds);
      final isScreenSelected = sIds.contains(screen.id);

      if (isScreenSelected) {
        sIds.remove(screen.id);
        final busScreenIds = vehicle.screens.map((s) => s.id).toSet();
        final hasOtherBusScreens = sIds.any((id) => busScreenIds.contains(id));
        if (!hasOtherBusScreens) {
          vIds.remove(vehicle.id);
        }
      } else {
        sIds.add(screen.id);
        if (!vIds.contains(vehicle.id)) {
          vIds.add(vehicle.id);
        }
      }

      if (sIds.isEmpty && vIds.isEmpty) {
        selectedTargets.removeWhere((t) => t.routeId == route.id);
      } else {
        final updated = target.copyWith(
          vehicleIds: vIds,
          screenIds: sIds,
          vehicleCount: vIds.length,
          totalScreens: sIds.length,
        );
        final idx = selectedTargets.indexWhere((t) => t.routeId == route.id);
        selectedTargets[idx] = updated;
      }
    }
    selectedTargets.refresh();
  }

  void selectAllRoutes() {
    for (final route in filteredTransitRoutes) {
      if (!isRouteSelected(route.id)) {
        final vIds = route.vehicles.map((v) => v.id).toList();
        final sIds = route.vehicles.expand((v) => v.screens.map((s) => s.id)).toList();

        selectedTargets.add(
          SelectedTargetModel(
            fleetId: route.fleetId,
            fleetName: route.fleetName,
            organizationId: route.organizationId,
            routeId: route.id,
            routeName: route.name,
            routeCode: route.code,
            city: route.city,
            vehicleIds: vIds,
            screenIds: sIds,
            vehicleCount: route.vehicleCount,
            totalScreens: route.totalScreens,
            screensPerVehicle: route.screensPerVehicle,
          ),
        );
      }
    }
    selectedTargets.refresh();
  }

  void clearAllRoutes() {
    selectedTargets.clear();
    selectedTargets.refresh();
  }

  void toggleRouteExpanded(int routeId) {
    final current = expandedRoutes[routeId] ?? false;
    expandedRoutes[routeId] = !current;
    expandedRoutes.refresh();
  }

  void toggleBusExpanded(String busKey) {
    final current = expandedBuses[busKey] ?? false;
    expandedBuses[busKey] = !current;
    expandedBuses.refresh();
  }

  // ==========================================================
  // STEP 4 ACTIONS (SCHEDULE & PRIORITY)
  // ==========================================================
  void setDurationPreset(int days) {
    selectedDurationPreset.value = days;
    endDate.value = startDate.value.add(Duration(days: days - 1));
  }

  void setStartDate(DateTime date) {
    startDate.value = date;
    endDate.value = date.add(Duration(days: selectedDurationPreset.value - 1));
  }

  void setEndDate(DateTime date) {
    if (date.isBefore(startDate.value)) {
      Get.snackbar('invalid_date'.tr, 'end_date_earlier_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return;
    }
    endDate.value = date;
    selectedDurationPreset.value = date.difference(startDate.value).inDays + 1;
  }

  Future<void> selectStartDatePicker(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate.value,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (ctx, child) =>
          Theme(data: ctx.gov.pickerTheme(ctx), child: child!),
    );
    if (picked != null) {
      setStartDate(picked);
    }
  }

  Future<void> selectEndDatePicker(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate.value,
      firstDate: startDate.value,
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (ctx, child) =>
          Theme(data: ctx.gov.pickerTheme(ctx), child: child!),
    );
    if (picked != null) {
      setEndDate(picked);
    }
  }

  Future<void> selectStartTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: startTime.value,
      builder: (ctx, child) =>
          Theme(data: ctx.gov.pickerTheme(ctx), child: child!),
    );
    if (picked != null) {
      startTime.value = picked;
      final h = picked.hour.toString().padLeft(2, '0');
      final m = picked.minute.toString().padLeft(2, '0');
      dailySlotStart.value = '$h:$m';
      selectedTimeSlotPreset.value = 'Custom Time';
    }
  }

  Future<void> selectEndTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: endTime.value,
      builder: (ctx, child) =>
          Theme(data: ctx.gov.pickerTheme(ctx), child: child!),
    );
    if (picked != null) {
      endTime.value = picked;
      final h = picked.hour.toString().padLeft(2, '0');
      final m = picked.minute.toString().padLeft(2, '0');
      dailySlotEnd.value = '$h:$m';
      selectedTimeSlotPreset.value = 'Custom Time';
    }
  }

  void setRepeatPreset(String preset) {
    repeatFrequency.value = preset;
    if (preset == 'Daily') {
      selectedDays.assignAll(['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']);
    } else if (preset == 'Weekdays') {
      selectedDays.assignAll(['Mon', 'Tue', 'Wed', 'Thu', 'Fri']);
    } else if (preset == 'Weekends') {
      selectedDays.assignAll(['Sat', 'Sun']);
    }
  }

  void toggleDay(String day) {
    if (selectedDays.contains(day)) {
      if (selectedDays.length > 1) {
        selectedDays.remove(day);
        repeatFrequency.value = 'Custom';
      } else {
        Get.snackbar('status_warning_badge'.tr, 'at_least_one_active_day_msg'.tr,
            backgroundColor: const Color(0xFFF59E0B), colorText: Colors.white);
      }
    } else {
      selectedDays.add(day);
      if (selectedDays.length == 7) {
        repeatFrequency.value = 'Daily';
      } else {
        repeatFrequency.value = 'Custom';
      }
    }
  }

  void handleTimeSlotPreset(String start, String end) {
    dailySlotStart.value = start;
    dailySlotEnd.value = end;
    try {
      final sParts = start.split(':');
      startTime.value = TimeOfDay(hour: int.parse(sParts[0]), minute: int.parse(sParts[1]));
      final eParts = end.split(':');
      endTime.value = TimeOfDay(hour: int.parse(eParts[0]), minute: int.parse(eParts[1]));
    } catch (_) {}
    selectedTimeSlotPreset.value = '$start - $end';
  }

  void setTimeSlotPreset(String preset) {
    selectedTimeSlotPreset.value = preset;
    if (preset.startsWith('Prime Transit') || preset.contains('08:00 - 22:00')) {
      dailySlotStart.value = '08:00';
      dailySlotEnd.value = '22:00';
      startTime.value = const TimeOfDay(hour: 8, minute: 0);
      endTime.value = const TimeOfDay(hour: 22, minute: 0);
    } else if (preset.startsWith('Full Day') || preset.contains('06:00 - 23:00')) {
      dailySlotStart.value = '06:00';
      dailySlotEnd.value = '23:00';
      startTime.value = const TimeOfDay(hour: 6, minute: 0);
      endTime.value = const TimeOfDay(hour: 23, minute: 0);
    } else if (preset.startsWith('Morning Rush') || preset.contains('07:00 - 12:00')) {
      dailySlotStart.value = '07:00';
      dailySlotEnd.value = '12:00';
      startTime.value = const TimeOfDay(hour: 7, minute: 0);
      endTime.value = const TimeOfDay(hour: 12, minute: 0);
    } else if (preset.startsWith('Evening Rush') || preset.contains('16:00 - 22:00')) {
      dailySlotStart.value = '16:00';
      dailySlotEnd.value = '22:00';
      startTime.value = const TimeOfDay(hour: 16, minute: 0);
      endTime.value = const TimeOfDay(hour: 22, minute: 0);
    } else if (preset == 'Custom Time') {
      selectedTimeSlotPreset.value = 'Custom Time';
    }
  }

  void setPriority(String priority) {
    selectedPriority.value = priority;
  }

  Future<void> checkSlotAvailability({bool isManual = true}) async {
    isCheckingSlot.value = true;
    try {
      if (deliveryMode.value == 'geofence') {
        final validFences = geofences.where((g) => g.isValid).toList();
        if (validFences.isEmpty) {
          isCheckingSlot.value = false;
          if (isManual) {
            Get.snackbar('required_label'.tr, 'configure_valid_geofences_msg'.tr);
          }
          return;
        }
        final payload = <String, dynamic>{
          'delivery_mode': 'geofence',
          'geofences': validFences.map((g) => g.toJson()).toList(),
          'start_date': DateFormat('yyyy-MM-dd').format(startDate.value),
          'end_date': DateFormat('yyyy-MM-dd').format(endDate.value),
          'broadcast_start_time': dailySlotStart.value,
          'broadcast_end_time': dailySlotEnd.value,
          'active_days': selectedDays.toList(),
          if (isEditMode.value && editingCampaignId.value.isNotEmpty)
            'campaign_id': editingCampaignId.value,
        };
        final res = await _govService.checkTargetingAvailability(payload);
        isCheckingSlot.value = false;
        if (res.data != null) {
          slotConflict.value = res.data!.conflict;
          slotConflictMessage.value = res.data!.message;
          slotAvailable.value = !res.data!.conflict;
          if (isManual) {
            if (res.data!.conflict) {
              Get.snackbar(
                'slot_conflict_detected'.tr,
                res.data!.message,
                backgroundColor: const Color(0xFFEF4444),
                colorText: Colors.white,
                duration: const Duration(seconds: 4),
              );
            } else {
              Get.snackbar(
                'slot_availability_title'.tr,
                res.data!.message.isNotEmpty ? res.data!.message : 'slot_available_success'.tr,
                backgroundColor: const Color(0xFF10B981),
                colorText: Colors.white,
              );
            }
          }
        } else {
          slotConflict.value = false;
          slotAvailable.value = true;
        }
      } else {
        final targetsWithRoutes = selectedTargets.where((t) => t.routeId > 0).toList();
        if (targetsWithRoutes.isEmpty) {
          isCheckingSlot.value = false;
          slotAvailable.value = false;
          slotConflict.value = false;
          if (isManual) {
            Get.snackbar(
              'required_label'.tr,
              'select_route_fleet_step_msg'.tr,
              backgroundColor: const Color(0xFFEF4444),
              colorText: Colors.white,
            );
          }
          return;
        }

        final uniqueRoutes = <int, dynamic>{};
        for (final t in targetsWithRoutes) {
          uniqueRoutes.putIfAbsent(t.routeId, () => t);
        }

        final startDateStr = DateFormat('yyyy-MM-dd').format(startDate.value);
        final endDateStr = DateFormat('yyyy-MM-dd').format(endDate.value);
        final startTime = dailySlotStart.value;
        final endTime = dailySlotEnd.value;

        final List<String> conflictingRouteNames = [];
        for (final t in uniqueRoutes.values) {
          final params = <String, dynamic>{
            'routeId': t.routeId.toString(),
            if (t.vehicleIds.isNotEmpty) 'vehicleIds': t.vehicleIds.join(','),
            if (t.screenIds.isNotEmpty) 'screenIds': t.screenIds.join(','),
            'activeDays': selectedDays.join(','),
            'startDate': startDateStr,
            'endDate': endDateStr,
            'startTime': startTime,
            'endTime': endTime,
            if (isEditMode.value && editingCampaignId.value.isNotEmpty)
              'excludeCampaignId': editingCampaignId.value,
          };

          final res = await _govService.getSlotAvailability(params);
          final data = res.data;
          bool hasConflict = data?.conflict ?? false;
          if (!hasConflict && data != null && data.booked.isNotEmpty) {
            hasConflict = data.booked.any((b) {
              if (isEditMode.value &&
                  editingCampaignId.value.isNotEmpty &&
                  b['campaignId']?.toString() == editingCampaignId.value) {
                return false;
              }
              final bsRaw = (b['startTime'] ?? b['start_time'] ?? '').toString();
              final beRaw = (b['endTime'] ?? b['end_time'] ?? '').toString();
              final bs = bsRaw.length >= 5 ? bsRaw.substring(0, 5) : bsRaw;
              final be = beRaw.length >= 5 ? beRaw.substring(0, 5) : beRaw;
              return startTime.compareTo(be) < 0 && bs.compareTo(endTime) < 0;
            });
          }
          if (hasConflict) {
            final name = t.routeName.toString().isNotEmpty
                ? t.routeName.toString()
                : 'route_hash_id'.trParams({'id': '${t.routeId}'});
            conflictingRouteNames.add(name);
          }
        }

        isCheckingSlot.value = false;
        if (conflictingRouteNames.isNotEmpty) {
          final msg = 'slot_already_booked_routes_msg'.trParams({
            'routes': conflictingRouteNames.join(', '),
          });
          slotConflict.value = true;
          slotConflictMessage.value = msg;
          slotAvailable.value = false;
          if (isManual) {
            Get.snackbar(
              'slot_conflict_detected'.tr,
              msg,
              backgroundColor: const Color(0xFFEF4444),
              colorText: Colors.white,
              duration: const Duration(seconds: 4),
            );
          }
        } else {
          slotConflict.value = false;
          slotConflictMessage.value = '';
          slotAvailable.value = true;
          if (isManual) {
            Get.snackbar(
              'slot_availability_title'.tr,
              'slot_available_success'.tr,
              backgroundColor: const Color(0xFF10B981),
              colorText: Colors.white,
            );
          }
        }
      }
    } catch (e) {
      isCheckingSlot.value = false;
      Get.snackbar('common.error'.tr, e.toString(), backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  // ==========================================================
  // STEP 5 ACTIONS (BUDGET BREAKDOWN & CITIZEN QR IDENTITY)
  // ==========================================================
  void generateQrCode() {
    final randomHex = (100000 + Random().nextInt(900000)).toString();
    qrCodeId.value = 'VMX-GOV-$randomHex';
  }

  void addBreakdownItem() {
    final id = 'item_${DateTime.now().millisecondsSinceEpoch}';
    breakdownItems.add(
      BreakdownItemModel(
        id: id,
        key: 'CUSTOM',
        label: 'item_custom_surcharge'.tr,
        type: 'charge',
        amount: 0.0,
      ),
    );
  }

  void removeBreakdownItem(String id) {
    breakdownItems.removeWhere((it) => it.id == id);
  }

  void applyAutoCgst() {
    final base = baseAmountNum;
    final amount = (base * 0.09).roundToDouble();
    final existing = breakdownItems.firstWhereOrNull((it) => it.key == 'GST_CGST');
    if (existing != null) {
      existing.amount = amount;
      breakdownItems.refresh();
    } else {
      breakdownItems.add(
        BreakdownItemModel(
          id: 'item_${DateTime.now().millisecondsSinceEpoch}_cgst',
          key: 'GST_CGST',
          label: 'item_cgst_9'.tr,
          type: 'tax',
          amount: amount,
        ),
      );
    }
  }

  void applyAutoIgst() {
    final base = baseAmountNum;
    final amount = (base * 0.18).roundToDouble();
    final existing = breakdownItems.firstWhereOrNull((it) => it.key == 'GST_IGST');
    if (existing != null) {
      existing.amount = amount;
      breakdownItems.refresh();
    } else {
      breakdownItems.add(
        BreakdownItemModel(
          id: 'item_${DateTime.now().millisecondsSinceEpoch}_igst',
          key: 'GST_IGST',
          label: 'item_igst_18'.tr,
          type: 'tax',
          amount: amount,
        ),
      );
    }
  }

  void updateBreakdownItemType(String id, String newType) {
    final it = breakdownItems.firstWhereOrNull((e) => e.id == id);
    if (it != null) {
      it.type = newType;
      breakdownItems.refresh();
    }
  }

  void updateBreakdownItemLabel(String id, String newLabel) {
    final it = breakdownItems.firstWhereOrNull((e) => e.id == id);
    if (it != null) {
      it.label = newLabel;
    }
  }

  final Map<String, TextEditingController> amountControllers = <String, TextEditingController>{};

  TextEditingController getAmountController(dynamic item) {
    final String key = item.id.toString();
    return amountControllers.putIfAbsent(
      key,
      () => TextEditingController(
        text: (item.amount as num) > 0 ? (item.amount as num).toStringAsFixed(0) : '',
      ),
    );
  }

  void updateBreakdownItemAmount(String id, double amount) {
    final it = breakdownItems.firstWhereOrNull((e) => e.id == id);
    if (it != null) {
      it.amount = amount;
      breakdownItems.refresh();
    }
  }

  void applyTaxPercentToItem(String id, double percent) {
    final base = baseAmountNum;
    final taxVal = (base * (percent / 100.0)).roundToDouble();
    final it = breakdownItems.firstWhereOrNull((e) => e.id == id);
    if (it != null) {
      it.amount = taxVal;
      it.type = 'tax';
      breakdownItems.refresh();
    }
  }

  void selectBreakdownPreset(String id, String key) {
    final idx = breakdownItems.indexWhere((it) => it.id == id);
    if (idx < 0) return;

    String label = 'fee_custom_line_item'.tr;
    String type = 'charge';
    double amount = 0.0;
    final base = baseAmountNum;

    switch (key) {
      case 'GST_CGST':
        label = 'item_cgst_9'.tr;
        type = 'tax';
        amount = (base * 0.09).roundToDouble();
        break;
      case 'GST_SGST':
        label = 'item_sgst_9'.tr;
        type = 'tax';
        amount = (base * 0.09).roundToDouble();
        break;
      case 'GST_IGST':
        label = 'item_igst_18'.tr;
        type = 'tax';
        amount = (base * 0.18).roundToDouble();
        break;
      case 'GST_CESS':
        label = 'item_gst_cess'.tr;
        type = 'tax';
        amount = 0.0;
        break;
      case 'FEE_AIRTIME_BROADCAST':
        label = 'item_airtime_fee'.tr;
        type = 'charge';
        amount = (base * 0.10).roundToDouble();
        break;
      case 'FEE_HARDWARE_RENTAL':
        label = 'item_hardware_rental'.tr;
        type = 'charge';
        amount = 5000.0;
        break;
      case 'FEE_CREATIVE_DESIGN':
        label = 'item_creative_design'.tr;
        type = 'charge';
        amount = 2500.0;
        break;
      case 'FEE_ONBOARDING_SETUP':
        label = 'item_onboarding_fee'.tr;
        type = 'charge';
        amount = 3500.0;
        break;
      case 'DISCOUNT_VOLUME':
        label = 'item_volume_discount'.tr;
        type = 'discount';
        amount = (base * 0.15).roundToDouble();
        break;
      case 'DISCOUNT_PROMO':
        label = 'item_promo_concession'.tr;
        type = 'discount';
        amount = (base * 0.10).roundToDouble();
        break;
      default:
        label = 'item_custom_fee'.tr;
        type = 'charge';
        amount = 0.0;
    }

    final item = breakdownItems[idx];
    item.key = key;
    item.label = label;
    item.type = type;
    item.amount = amount;
    if (amountControllers.containsKey(id)) {
      amountControllers[id]?.text = amount > 0 ? amount.toStringAsFixed(0) : '';
    }
    breakdownItems.refresh();
  }

  void shareQrCode() {
    final trackingUrl = trackingGatewayUrl;
    final landing = qrRedirectUrlController.text.trim();
    final text = 'gov_qr_share_details_msg'.trParams({
      'qr': qrCodeId.value,
      'gateway': trackingUrl,
      'landing': landing.isNotEmpty
          ? '\n${'gov_citizen_portal_prefix'.trParams({'url': landing})}'
          : '',
    });
    Get.snackbar(
      'share_qr_btn'.tr,
      text,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
    );
  }

  void downloadQrCode() {
    Get.snackbar(
      'download_qr_btn'.tr,
      'qr_code_saved_msg'.tr,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
    );
  }

  // ==========================================================
  // STEP VALIDATIONS
  // ==========================================================
  bool validateStep1() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar('required_label'.tr, 'enter_campaign_name_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (clientNameController.text.trim().isEmpty) {
      Get.snackbar('required_label'.tr, 'gov_nodal_officer_ph'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    final phone = clientPhoneController.text.trim();
    if (phone.isEmpty) {
      Get.snackbar('required_label'.tr, 'enter_customer_mobile_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
      Get.snackbar('required_label'.tr, 'driver_phone_valid'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    final email = clientEmailController.text.trim();
    if (email.isEmpty) {
      Get.snackbar('required_label'.tr, 'enter_customer_email_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (!GetUtils.isEmail(email)) {
      Get.snackbar('required_label'.tr, 'enter_valid_email'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (clientAddressController.text.trim().isEmpty ||
        clientCityController.text.trim().isEmpty ||
        clientStateController.text.trim().isEmpty) {
      Get.snackbar('required_label'.tr, 'enter_complete_dept_address_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    final pincode = clientPincodeController.text.trim();
    if (pincode.isEmpty || !RegExp(r'^[0-9]{6}$').hasMatch(pincode)) {
      Get.snackbar('required_label'.tr, 'enter_valid_pincode_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    return true;
  }

  bool validateStep2() {
    if (creativeItems.any((c) => c.type.toUpperCase() == 'URL') || videoUrlController.text.trim().isNotEmpty) {
      Get.snackbar(
        'error'.tr,
        'gov_streaming_not_supported_msg'.tr,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
      return false;
    }
    if (creativeItems.isEmpty) {
      Get.snackbar('required_label'.tr, 'attach_creative_or_url_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    return true;
  }

  bool validateStep3() {
    if (deliveryMode.value == 'geofence') {
      if (geofences.isEmpty) {
        Get.snackbar('required_label'.tr, 'geofence_invalid'.tr,
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      for (int i = 0; i < geofences.length; i++) {
        final g = geofences[i];
        if (!g.isValid) {
          Get.snackbar('required_label'.tr, 'geofence_loc_invalid_coords_msg'.trParams({'num': '${i + 1}'}),
              backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
          return false;
        }
      }
      return true;
    }
    if (selectedTargets.isEmpty) {
      Get.snackbar('required_label'.tr, 'select_transit_route_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (totalSelectedScreens <= 0) {
      Get.snackbar('required_label'.tr, 'routes_zero_screens_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    return true;
  }

  bool validateStep4() {
    if (endDate.value.isBefore(startDate.value)) {
      Get.snackbar('required_label'.tr, 'end_date_before_start_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (selectedDays.isEmpty) {
      Get.snackbar('required_label'.tr, 'at_least_one_active_day_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (dailySlotStart.value.compareTo(dailySlotEnd.value) >= 0) {
      Get.snackbar('required_label'.tr, 'end_time_must_be_later_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (slotConflict.value) {
      Get.snackbar('slot_conflict_detected'.tr, slotConflictMessage.value.isNotEmpty ? slotConflictMessage.value : 'choose_diff_area_schedule_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    return true;
  }

  bool validateStep5() {
    return true;
  }

  // ==========================================================
  // STEPPER NAVIGATION
  // ==========================================================
  bool validateStep2Ads() {
    if (adConfigs.isEmpty) {
      Get.snackbar('required_label'.tr, 'add_at_least_one_ad_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    for (int i = 0; i < adConfigs.length; i++) {
      final ad = adConfigs[i];
      final adName = ad.nameController.text.trim();
      if (adName.isEmpty) {
        Get.snackbar('required_label'.tr, 'enter_ad_name_num_msg'.trParams({'num': '${i + 1}'}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.creativeItems.any((c) => c.type.toUpperCase() == 'URL') ||
          ad.youtubeUrlController.text.trim().isNotEmpty) {
        Get.snackbar(
          'error'.tr,
          'gov_streaming_not_supported_msg'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
        return false;
      }
      if (ad.creativeItems.isEmpty) {
        Get.snackbar('required_label'.tr, 'attach_creative_for_ad_msg'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.selectedScreens.isEmpty) {
        Get.snackbar('required_label'.tr, 'select_screen_for_ad_msg'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.geofences.isEmpty) {
        Get.snackbar('required_label'.tr, 'add_geofence_for_ad_msg'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.geofences.any((g) => !g.isValid)) {
        Get.snackbar('required_label'.tr, 'valid_geofences_for_ad_msg'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.selectedDays.isEmpty) {
        Get.snackbar('required_label'.tr, 'select_day_for_ad_msg'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.endDate.value.isBefore(ad.startDate.value)) {
        Get.snackbar('required_label'.tr, 'end_date_after_start_ad_msg'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.scheduleType.value == 'slot' && ad.slotStart.value.compareTo(ad.slotEnd.value) >= 0) {
        Get.snackbar('required_label'.tr, 'slot_end_after_start_ad_msg'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.rotationWeight.value < 1 || ad.rotationWeight.value > 10) {
        Get.snackbar('required_label'.tr, 'rotation_weight_range_ad_msg'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.availabilityStatus.value == 'conflict') {
        Get.snackbar('slot_conflict_detected'.tr, ad.availabilityMessage.value,
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white, duration: const Duration(seconds: 4));
        return false;
      }
    }
    _syncPrimaryAdToCampaign(0);
    return true;
  }

  void nextStep() {
    if (isSubmitting.value) return;

    if (currentStep.value == 1 && !validateStep1()) return;
    if (currentStep.value == 2 && !validateStep2Ads()) return;
    if (currentStep.value == 3 && !validateStep5()) return;

    if (currentStep.value < totalSteps) {
      currentStep.value++;
    } else {
      submitCampaign();
    }
  }

  void previousStep() {
    if (currentStep.value > 1) {
      currentStep.value--;
    } else {
      Get.back();
    }
  }

  void goToStep(int step) {
    if (isSubmitting.value) return;
    if (step >= 1 && step <= totalSteps) {
      currentStep.value = step;
    }
  }

  void closeWizard() {
    Get.back();
  }

  // ==========================================================
  // STEP 6: FINAL SUBMIT FOR CLEARANCE
  // ==========================================================
  Future<List<Map<String, dynamic>>> _uploadItemsForAd(List<CreativeItemModel> items) async {
    final List<Map<String, dynamic>> uploaded = [];
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final dur = item.durationSec.clamp(1, 300);
      if (item.localPath != null && item.localPath!.isNotEmpty) {
        final isVideo = item.type == 'Video';
        final res = isVideo
            ? await _govService.uploadVideoFile(item.localPath!, purpose: 'campaign')
            : await _govService.uploadCampaignMedia(item.localPath!, purpose: 'campaign');
        if (!res.success || res.data == null) {
          throw Exception(res.message ?? 'file_upload_failed'.tr);
        }
        final fileUrl = res.data!['fileUrl'] ?? res.data!['url'] ?? res.data!['file_url'] ?? res.data!['filePath'];
        if (fileUrl == null || fileUrl.toString().trim().isEmpty) {
          throw Exception('file_upload_failed'.tr);
        }
        uploaded.add({
          'file_url': fileUrl.toString(),
          'media_type': isVideo ? 'video' : (item.type == 'PDF' ? 'pdf' : 'image'),
          'resolution': item.resolution,
          'duration_sec': dur,
          'display_duration_sec': dur,
          'file_size': item.size,
          if (res.data!['checksum'] != null) 'checksum': res.data!['checksum'],
          'sequence_order': i + 1,
          'is_enabled': true,
        });
      } else {
        uploaded.add(item.toJson(sequenceOrder: i + 1));
      }
    }
    return uploaded;
  }

  Future<void> submitCampaign() async {
    if (isSubmitting.value) return;
    if (!validateStep1() || !validateStep2Ads() || !validateStep5()) {
      return;
    }

    isSubmitting.value = true;
    try {
      final List<Map<String, dynamic>> uploadedMedia = [];
      final List<Map<String, dynamic>> advertisementConfigurations = [];
      final List<Map<String, dynamic>> scopedMedia = [];

      for (int adIdx = 0; adIdx < adConfigs.length; adIdx++) {
        final ad = adConfigs[adIdx];
        final adItems = ad.creativeItems.isNotEmpty
            ? ad.creativeItems
            : (adIdx == 0 ? creativeItems : <CreativeItemModel>[]);
        final uploadedForAd = await _uploadItemsForAd(adItems);
        uploadedMedia.addAll(uploadedForAd);

        final firstDur = uploadedForAd.isNotEmpty && uploadedForAd.first['duration_sec'] is int
            ? uploadedForAd.first['duration_sec'] as int
            : 15;
        advertisementConfigurations.add(
          ad.toConfigJson(
            sequenceOrder: adIdx + 1,
            displayDurationSec: firstDur,
          ),
        );

        final pos = ad.selectedScreens.isNotEmpty ? ad.selectedScreens.first : 'rear';
        for (int mIdx = 0; mIdx < uploadedForAd.length; mIdx++) {
          scopedMedia.add({
            ...uploadedForAd[mIdx],
            'client_reference': ad.id,
            'screen_position': pos,
            'sequence_order': mIdx + 1,
          });
        }
      }

      final primaryMedia = uploadedMedia.isNotEmpty ? uploadedMedia.first : null;
      final mediaUrl = primaryMedia?['file_url']?.toString();
      final mediaType = primaryMedia?['media_type']?.toString() ?? 'image';

      final targetsPayload = selectedTargets.map((t) => t.toJson()).toList();

      final breakdownPayload = {
        'baseAmount': baseAmountNum,
        'charges': totalCharges,
        'taxes': totalTaxes,
        'discounts': totalDiscounts,
        'finalTotal': finalTotalAmount,
        'items': breakdownItems.map((it) => it.toJson()).toList(),
      };

      final startDateStr = DateFormat('yyyy-MM-dd').format(startDate.value);
      final endDateStr = DateFormat('yyyy-MM-dd').format(endDate.value);
      final slotsPayload = selectedTargets
          .where((t) => t.routeId > 0)
          .expand((t) {
        final base = <String, dynamic>{
          'routeId': t.routeId,
          'startDate': startDateStr,
          'endDate': endDateStr,
          'startTime': dailySlotStart.value,
          'endTime': dailySlotEnd.value,
          'activeDays': selectedDays.toList(),
        };
        if (t.screenIds.isNotEmpty) {
          return t.screenIds.map((screenId) => {...base, 'screenId': screenId});
        }
        if (t.vehicleIds.isNotEmpty) {
          return t.vehicleIds.map((vehicleId) => {...base, 'vehicleId': vehicleId});
        }
        return [base];
      }).toList();

      final authorityName = brandNameController.text.trim().isNotEmpty
          ? brandNameController.text.trim()
          : (clientCompanyController.text.trim().isNotEmpty
              ? clientCompanyController.text.trim()
              : 'gov_dept_fallback'.tr);
      final dailyBudgetNum = budgetType.value == 'Daily'
          ? baseAmountNum
          : (durationDaysNumber > 0 ? finalTotalAmount / durationDaysNumber : finalTotalAmount);

      final allGeofences = adConfigs
          .expand((ad) => ad.geofences.map((g) => g.toJson()))
          .toList();

      final payload = {
        'title': nameController.text.trim(),
        'name': nameController.text.trim(),
        'brand_name': authorityName,
        'brandName': authorityName,
        'campaign_type': selectedCampaignType.value,
        'owner_type': 'government',
        'ownerType': 'government',
        'type': 'government_psa',
        'priority': selectedPriority.value.toLowerCase(),
        'description': descriptionController.text.trim(),
        'objective': selectedObjective.value,
        'category': selectedCategory.value,
        'client_name': clientNameController.text.trim(),
        'client_company': clientCompanyController.text.trim().isNotEmpty
            ? clientCompanyController.text.trim()
            : authorityName,
        'client_phone': clientPhoneController.text.trim(),
        'client_email': clientEmailController.text.trim(),
        'client_address': clientAddressController.text.trim(),
        'client_city': clientCityController.text.trim(),
        'client_state': clientStateController.text.trim(),
        'client_pincode': clientPincodeController.text.trim(),
        'client_latitude': clientLatitude.value,
        'client_longitude': clientLongitude.value,
        'delivery_mode': deliveryMode.value,
        if (deliveryMode.value == 'geofence')
          'geofences': allGeofences,
        'targeting_mode': 'Geofence',
        'placement': advertisementConfigurations.isNotEmpty
            ? advertisementConfigurations.first['screen_position']
            : 'Rear Screen',
        'slot_type': slotType.value,
        'slotType': slotType.value,
        'advertisement_configurations': advertisementConfigurations,
        'advertisements': advertisementConfigurations,
        'timezone': timezone.value,
        'start_date': startDateStr,
        'startDate': startDateStr,
        'end_date': endDateStr,
        'endDate': endDateStr,
        'duration_days': durationDaysNumber,
        'durationDays': durationDaysNumber,
        'budget': finalTotalAmount,
        'daily_budget': dailyBudgetNum,
        'dailyBudget': dailyBudgetNum,
        'budget_type': budgetType.value,
        'payment_breakdown': breakdownPayload,
        'paymentBreakdown': breakdownPayload,
        'qr_code': enableQrCode.value ? qrCodeId.value : null,
        'qr_redirect_url': enableQrCode.value ? qrRedirectUrlController.text.trim() : null,
        'media_url': mediaUrl,
        'media_type': mediaType,
        'media': scopedMedia.isNotEmpty ? scopedMedia : uploadedMedia,
        'media_assets': scopedMedia.isNotEmpty ? scopedMedia : uploadedMedia,
        'resolution': primaryMedia?['resolution'],
        'file_size': primaryMedia?['file_size'],
        'duration_per_play_sec': primaryMedia?['duration_sec'] ?? 15,
        'frequency': repeatFrequency.value,
        'active_days': selectedDays.toList(),
        'activeDays': selectedDays.toList(),
        'broadcast_start_time': dailySlotStart.value,
        'broadcastStartTime': dailySlotStart.value,
        'broadcast_end_time': dailySlotEnd.value,
        'broadcastEndTime': dailySlotEnd.value,
        if (deliveryMode.value != 'geofence') 'targets': targetsPayload,
        if (deliveryMode.value != 'geofence' && slotsPayload.isNotEmpty) 'slots': slotsPayload,
        'total_vehicles': totalSelectedVehicles,
        'total_screens': totalSelectedScreens,
      };

      if (isEditMode.value && editingCampaignId.value.isNotEmpty) {
        final res = await _govService.updateCampaign(editingCampaignId.value, payload);
        if (res.success) {
          isSubmitted.value = true;
          await StorageService.to.clearGovCampaignDraft();
          hasSavedDraft.value = false;
          draftSavedAt.value = '';
          draftInfo.value = null;
          Get.snackbar('success'.tr, 'broadcast_updated_msg'.tr,
              backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
        } else {
          final isConflict = res.statusCode == 409;
          final errMsg = _formatApiError(res, 'failed_update_broadcast_msg'.tr);
          if (isConflict) {
            slotConflict.value = true;
            slotAvailable.value = false;
            slotConflictMessage.value = errMsg;
          }
          Get.snackbar(
            isConflict ? 'slot_conflict_detected'.tr : 'update_failed_title'.tr,
            errMsg,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
        }
      } else {
        final res = await _govService.createCampaign(payload);
        if (res.success) {
          createdCampaign.value = res.data;
          isSubmitted.value = true;
          await StorageService.to.clearGovCampaignDraft();
          hasSavedDraft.value = false;
          draftSavedAt.value = '';
          draftInfo.value = null;
        } else {
          final isConflict = res.statusCode == 409;
          final errMsg = _formatApiError(res, 'failed_create_broadcast_msg'.tr);
          if (isConflict) {
            slotConflict.value = true;
            slotAvailable.value = false;
            slotConflictMessage.value = errMsg;
          }
          Get.snackbar(
            isConflict ? 'slot_conflict_detected'.tr : 'submission_failed_title'.tr,
            errMsg,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
        }
      }
    } catch (e) {
      Get.snackbar('error'.tr, 'submission_error_occurred'.trParams({'error': e.toString()}),
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    } finally {
      isSubmitting.value = false;
    }
  }

  String _formatApiError(dynamic res, String fallback) {
    final msg = res.message?.toString().trim() ?? '';
    final errors = res.errors;
    if (errors is List && errors.isNotEmpty) {
      final details = errors
          .map((e) => e is Map ? (e['message'] ?? e['msg'] ?? e.toString()).toString() : e.toString())
          .where((s) => s.trim().isNotEmpty)
          .join('\n');
      if (details.isNotEmpty) {
        return msg.isNotEmpty ? '$msg\n$details' : details;
      }
    }
    return msg.isNotEmpty ? msg : fallback;
  }

  // ==========================================================
  // DRAFT PERSISTENCE (GOVERNMENT)
  // ==========================================================
  Future<void> saveDraft() async {
    try {
      final nowFormatted = AdvertiserL10n.formatDateTime(DateTime.now(), includeYear: false);
      final draftData = {
        'savedAt': nowFormatted,
        'step': currentStep.value,
        'name': nameController.text.trim(),
        'brandName': brandNameController.text.trim(),
        'category': selectedCategory.value,
        'type': selectedCampaignType.value,
        'objective': selectedObjective.value,
        'priority': selectedPriority.value,
        'description': descriptionController.text.trim(),
        'clientName': clientNameController.text.trim(),
        'clientCompany': clientCompanyController.text.trim(),
        'clientPhone': clientPhoneController.text.trim(),
        'clientEmail': clientEmailController.text.trim(),
        'clientAddress': clientAddressController.text.trim(),
        'clientCity': clientCityController.text.trim(),
        'clientState': clientStateController.text.trim(),
        'clientPincode': clientPincodeController.text.trim(),
        'clientLatitude': clientLatitude.value,
        'clientLongitude': clientLongitude.value,
        'deliveryMode': deliveryMode.value,
        'geofences': geofences.map((g) => g.toJson()).toList(),
        'startDate': startDate.value.toIso8601String(),
        'endDate': endDate.value.toIso8601String(),
        'dailySlotStart': dailySlotStart.value,
        'dailySlotEnd': dailySlotEnd.value,
        'selectedDays': selectedDays.toList(),
        'baseAmount': baseAmountController.text,
        'enableQrCode': enableQrCode.value,
        'qrCodeId': qrCodeId.value,
        'qrRedirectUrl': qrRedirectUrlController.text.trim(),
        'creatives': creativeItems.map((c) => {
          'id': c.id,
          'name': c.name,
          'type': c.type,
          'size': c.size,
          'resolution': c.resolution,
          'durationSec': c.durationSec,
          'localPath': c.localPath,
          'videoUrl': c.videoUrl,
          'previewUrl': c.previewUrl,
        }).toList(),
      };

      await StorageService.to.saveGovCampaignDraft(draftData);
      hasSavedDraft.value = true;
      draftSavedAt.value = nowFormatted;
      draftInfo.value = {
        'name': nameController.text.trim().isNotEmpty
            ? nameController.text.trim()
            : 'public_welfare_broadcast_preview'.tr,
        'savedTime': nowFormatted,
        'step': currentStep.value,
      };

      Get.snackbar(
        'save_draft_btn'.tr,
        'draft_saved_success_msg'.tr,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar('draft_error_title'.tr, 'could_not_save_draft_err'.trParams({'error': e.toString()}),
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  void checkSavedDraft() {
    if (StorageService.to.hasGovCampaignDraft()) {
      final draft = StorageService.to.getGovCampaignDraft();
      if (draft != null) {
        hasSavedDraft.value = true;
        draftSavedAt.value = draft['savedAt']?.toString() ?? '';
        draftInfo.value = {
          'name': draft['name']?.toString().isNotEmpty == true
              ? draft['name']
              : 'public_welfare_broadcast_preview'.tr,
          'savedTime': draft['savedAt']?.toString() ?? '',
          'step': draft['step'] ?? 1,
        };
      }
    }
  }

  void restoreDraft() {
    final draft = StorageService.to.getGovCampaignDraft();
    if (draft == null) return;

    try {
      if (draft['name'] != null) nameController.text = draft['name'];
      if (draft['brandName'] != null) brandNameController.text = draft['brandName'];
      if (draft['category'] != null && categories.contains(draft['category'])) {
        selectedCategory.value = draft['category'];
      }
      if (draft['type'] != null && campaignTypes.contains(draft['type'])) {
        selectedCampaignType.value = draft['type'];
      }
      if (draft['objective'] != null && objectives.contains(draft['objective'])) {
        selectedObjective.value = draft['objective'];
      }
      if (draft['priority'] != null && priorityOptions.contains(draft['priority'])) {
        selectedPriority.value = draft['priority'];
      }
      if (draft['description'] != null) descriptionController.text = draft['description'];
      if (draft['clientName'] != null) clientNameController.text = draft['clientName'];
      if (draft['clientCompany'] != null) clientCompanyController.text = draft['clientCompany'];
      if (draft['clientPhone'] != null) clientPhoneController.text = draft['clientPhone'];
      if (draft['clientEmail'] != null) clientEmailController.text = draft['clientEmail'];
      if (draft['clientAddress'] != null) clientAddressController.text = draft['clientAddress'];
      if (draft['clientCity'] != null) clientCityController.text = draft['clientCity'];
      if (draft['clientState'] != null) clientStateController.text = draft['clientState'];
      if (draft['clientPincode'] != null) clientPincodeController.text = draft['clientPincode'];
      if (draft['clientLatitude'] != null) clientLatitude.value = (draft['clientLatitude'] as num).toDouble();
      if (draft['clientLongitude'] != null) clientLongitude.value = (draft['clientLongitude'] as num).toDouble();

      if (draft['deliveryMode'] != null) {
        deliveryMode.value = draft['deliveryMode'].toString();
      }
      if (draft['geofences'] is List) {
        geofences.clear();
        for (final g in draft['geofences']) {
          if (g is Map) geofences.add(GovGeofenceModel.fromJson(Map<String, dynamic>.from(g)));
        }
        fetchTargetingPreview();
      }

      if (draft['startDate'] != null) {
        final d = DateTime.tryParse(draft['startDate']);
        if (d != null) startDate.value = d;
      }
      if (draft['endDate'] != null) {
        final d = DateTime.tryParse(draft['endDate']);
        if (d != null) endDate.value = d;
      }
      if (draft['dailySlotStart'] != null) dailySlotStart.value = draft['dailySlotStart'];
      if (draft['dailySlotEnd'] != null) dailySlotEnd.value = draft['dailySlotEnd'];
      if (draft['selectedDays'] is List) {
        selectedDays.assignAll(List<String>.from(draft['selectedDays']));
      }

      if (draft['baseAmount'] != null) baseAmountController.text = draft['baseAmount'].toString();
      if (draft['enableQrCode'] != null) enableQrCode.value = draft['enableQrCode'] == true;
      if (draft['qrCodeId'] != null) qrCodeId.value = draft['qrCodeId'];
      if (draft['qrRedirectUrl'] != null) qrRedirectUrlController.text = draft['qrRedirectUrl'];

      if (draft['creatives'] is List) {
        creativeItems.clear();
        for (final it in draft['creatives']) {
          if (it is Map) {
            creativeItems.add(
              CreativeItemModel(
                id: it['id']?.toString() ?? 'media_${DateTime.now().millisecondsSinceEpoch}',
                name: it['name']?.toString() ?? 'asset_fallback_prefix'.tr,
                type: it['type']?.toString() ?? 'Image',
                size: it['size']?.toString() ?? '',
                resolution: it['resolution']?.toString() ?? '1920x1080',
                durationSec: it['durationSec'] is int ? it['durationSec'] : 15,
                localPath: it['localPath']?.toString(),
                videoUrl: it['videoUrl']?.toString(),
                previewUrl: it['previewUrl']?.toString(),
              ),
            );
          }
        }
      }

      if (draft['step'] != null) {
        final st = int.tryParse(draft['step'].toString()) ?? 1;
        currentStep.value = st.clamp(1, totalSteps);
      }

      Get.snackbar(
        'restore_draft_btn'.tr,
        'draft_restored_success_msg'.tr,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('restore_error_title'.tr, 'could_not_restore_draft_err'.trParams({'error': e.toString()}),
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
    }
  }

  Future<void> discardDraft() async {
    await StorageService.to.clearGovCampaignDraft();
    hasSavedDraft.value = false;
    draftSavedAt.value = '';
    draftInfo.value = null;
    Get.snackbar(
      'discard_btn'.tr,
      'draft_discarded_msg'.tr,
      backgroundColor: const Color(0xFF6B7280),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  String localizedScreenPosition(String pos) {
    switch (pos.toLowerCase()) {
      case 'left':
        return 'screen_pos_left'.tr;
      case 'right':
        return 'screen_pos_right'.tr;
      case 'front':
        return 'screen_pos_front'.tr;
      case 'rear':
        return 'screen_pos_rear'.tr;
      default:
        return pos.toUpperCase();
    }
  }

  String localizedAdPriority(String prio) {
    switch (prio.toLowerCase()) {
      case 'low':
        return 'low'.tr;
      case 'normal':
        return 'normal'.tr;
      case 'high':
        return 'high'.tr;
      default:
        return prio;
    }
  }

  String getDropdownItemLabel(String item) {
    switch (item) {
      // Government Campaign Types
      case 'Public Awareness':
        return 'type_public_awareness'.tr;
      case 'Policy Promotion':
        return 'type_policy_promotion'.tr;
      case 'Tourism':
        return 'type_tourism'.tr;
      case 'Election Campaign':
        return 'type_election_campaign'.tr;
      case 'Emergency Announcement':
        return 'type_emergency_announcement'.tr;

      // Government Objectives
      case 'Citizen Awareness':
        return 'obj_citizen_awareness'.tr;
      case 'Public Safety & Welfare':
        return 'obj_public_safety'.tr;
      case 'Policy & Scheme Dissemination':
        return 'obj_policy_dissemination'.tr;
      case 'Tourism & Cultural Promotion':
        return 'obj_tourism_promotion'.tr;
      case 'Electoral Participation':
        return 'obj_electoral_participation'.tr;

      // Government Categories
      case 'Civic & Public Welfare':
        return 'cat_civic_welfare'.tr;
      case 'Healthcare & Sanitation':
        return 'cat_health_sanitation'.tr;
      case 'Traffic & Road Safety':
        return 'cat_traffic_safety'.tr;
      case 'Tourism & Culture':
        return 'cat_tourism_culture'.tr;
      case 'Elections & Democracy':
        return 'cat_elections'.tr;
      case 'Education & Skill Development':
        return 'cat_education_skills'.tr;
      case 'Environment & Green Energy':
        return 'cat_environment'.tr;
      case 'Disaster & Weather Alert':
        return 'cat_disaster_weather_alert'.tr;

      // Fallback/Legacy
      case 'Increase Brand Awareness':
      case 'Brand Awareness':
        return 'type_brand_awareness'.tr;
      case 'Product Promotion':
        return 'type_product_promotion'.tr;
      case 'Event':
        return 'type_event'.tr;
      case 'Offer / Promotion':
        return 'type_offer_promotion'.tr;
      case 'Drive Sales':
        return 'objective_drive_sales'.tr;
      case 'Store Footfall':
        return 'objective_store_footfall'.tr;
      case 'Product Launch':
        return 'objective_product_launch'.tr;
      case 'Lead Generation':
        return 'objective_lead_generation'.tr;
      case 'Retail':
        return 'cat_retail'.tr;
      case 'Technology':
        return 'cat_technology'.tr;
      case 'Fashion':
        return 'cat_fashion'.tr;
      case 'Automotive':
        return 'cat_automotive'.tr;
      case 'FMCG / Grocery':
        return 'cat_fmcg_grocery'.tr;
      case 'Real Estate':
        return 'cat_real_estate'.tr;
      case 'Entertainment':
        return 'cat_entertainment'.tr;
      case 'Healthcare':
        return 'cat_healthcare'.tr;
      case 'Education':
        return 'cat_education'.tr;
      case 'Finance / BFSI':
        return 'cat_finance_bfsi'.tr;
      case 'Government / PSU':
        return 'cat_government_psu'.tr;
      case 'Hospitality / Tourism':
        return 'cat_hospitality_tourism'.tr;
      case 'E-Commerce':
        return 'cat_ecommerce'.tr;
      case 'Telecommunications':
        return 'cat_telecom'.tr;
      case 'Media & Entertainment':
        return 'cat_media_entertainment'.tr;
      case 'Public Awareness / Social':
        return 'cat_public_awareness_social'.tr;
      default:
        return item;
    }
  }
}
