import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/api_response_model.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/data/services/advertiser_service.dart';
import 'package:vmovexa/app/data/services/http_client_service.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import '../models/advertiser_ad_config.dart';

class CreateCampaignController extends GetxController {
  // Delivery Mode: 'geofence' (default for new campaigns, matches Admin Panel) or 'inventory' (edit legacy campaigns)
  final RxString deliveryMode = 'geofence'.obs;
  final RxList<CampaignGeofenceModel> geofences = <CampaignGeofenceModel>[].obs;

  // Screen Booking Mode & Independent Advertisements (Step 2)
  final RxString slotType = 'shared'.obs; // 'shared' | 'exclusive'
  final RxList<AdvertiserAdConfig> adConfigs = <AdvertiserAdConfig>[
    AdvertiserAdConfig(
      id: 'ad_1',
      initialName: 'advertisement_numbered'.trParams({'num': '1'}),
    ),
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
        initialName: 'advertisement_numbered'.trParams({'num': '$idx'}),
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
    ad.availabilityMessage.value = 'checking_availability_msg'.tr;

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
        final res = await _service.checkTargetingAvailability(payload);
        if (!res.success || res.data == null) {
          ad.availabilityStatus.value = 'error';
          ad.availabilityMessage.value = res.message ?? 'could_not_check_availability'.tr;
          return;
        }
        if (res.data!.conflict) {
          ad.availabilityStatus.value = 'conflict';
          ad.availabilityMessage.value = res.data!.message.isNotEmpty
              ? res.data!.message
              : 'screen_conflict_msg'.trParams({
                  'pos': AdvertiserAdConfig.localizedScreenPosition(position),
                });
          return;
        }
      }

      ad.availabilityStatus.value = 'available';
      ad.availabilityMessage.value = 'all_screens_available_msg'.tr;
    } catch (e) {
      ad.availabilityStatus.value = 'error';
      ad.availabilityMessage.value = 'availability_service_unavail'.tr;
    }
  }

  void recheckAllAdsAvailability() {
    for (int i = 0; i < adConfigs.length; i++) {
      checkAdAvailability(i);
    }
  }

  void updateAdScheduleType(int adIndex, String mode) {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    final ad = adConfigs[adIndex];
    ad.scheduleType.value = mode == 'shift' ? 'shift' : 'slot';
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
    final picked = await showTimePicker(context: context, initialTime: initial);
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
    final picked = await showTimePicker(context: context, initialTime: initial);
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

  void addGeofenceToAd(
    int adIndex, {
    required String label,
    required String address,
    required double lat,
    required double lng,
    required int radiusM,
  }) {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    adConfigs[adIndex].geofences.add(
      GovGeofenceModel(
        label: label,
        address: address,
        latitude: lat,
        longitude: lng,
        radiusM: radiusM,
      ),
    );
  }

  void removeGeofenceFromAd(int adIndex, int geoIndex) {
    if (adIndex < 0 || adIndex >= adConfigs.length) return;
    final list = adConfigs[adIndex].geofences;
    if (geoIndex >= 0 && geoIndex < list.length) {
      list.removeAt(geoIndex);
    }
  }

  // Stepper State: 4 Steps matching Admin Panel
  final currentStep = 1.obs; // Step 1 to 4
  final int totalSteps = 4;
  List<String> get stepLabels => [
    'step_campaign_info'.tr,
    'ads_and_targeting_step'.tr,
    'step_budget_breakdown'.tr,
    'step_review_publish'.tr,
  ];

  final RxBool isSubmitting = false.obs;
  final RxBool isSubmitted = false.obs;
  final Rxn<CampaignModel> createdCampaign = Rxn<CampaignModel>();

  // Edit Mode state
  final RxBool isEditMode = false.obs;
  final RxString editingCampaignId = ''.obs;

  // Draft Persistence States matching Admin Panel
  final RxBool hasSavedDraft = false.obs;
  final RxString draftSavedAt = ''.obs;
  final Rx<Map<String, dynamic>?> draftInfo = Rx<Map<String, dynamic>?>(null);

  // ==========================================================
  // STEP 1: CAMPAIGN INFORMATION & CUSTOMER DETAILS
  // ==========================================================
  final nameController = TextEditingController();
  final brandNameController = TextEditingController();
  final descriptionController = TextEditingController();
  final RxString selectedCampaignType = 'Brand Awareness'.obs;
  final RxString selectedObjective = 'Increase Brand Awareness'.obs;
  final RxString selectedCategory = 'Retail'.obs;

  final List<String> campaignTypes = [
    'Brand Awareness',
    'Product Promotion',
    'Event',
    'Offer / Promotion',
  ];

  final List<String> objectives = [
    'Increase Brand Awareness',
    'Drive Sales',
    'Store Footfall',
    'Product Launch',
    'Lead Generation',
  ];

  final List<String> categories = [
    'Retail',
    'Technology',
    'Fashion',
    'Automotive',
    'FMCG / Grocery',
    'Real Estate',
    'Entertainment',
    'Healthcare',
    'Education',
  ];

  // Customer / Client Details (External client on whose behalf ad is created)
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
  // STEP 2: CREATIVE ASSETS & VIDEO URL
  // ==========================================================
  final RxString selectedCreativeType = 'All'.obs;
  final videoUrlController = TextEditingController();
  final RxString detectedYtId = ''.obs;
  final RxString ytThumbnailUrl = ''.obs;
  final RxList<CreativeItemModel> creativeItems = <CreativeItemModel>[].obs;
  final ImagePicker _picker = ImagePicker();

  // ==========================================================
  // STEP 3: TRANSIT INVENTORY (ROUTES, BUSES & SCREENS)
  // ==========================================================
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

  int get totalSelectedVehicles => selectedTargets.fold(0, (sum, t) => sum + (t.vehicleIds.isNotEmpty ? t.vehicleIds.length : t.vehicleCount));
  int get totalSelectedScreens => selectedTargets.fold(0, (sum, t) => sum + (t.totalScreens > 0 ? t.totalScreens : t.screenIds.length));

  // ==========================================================
  // STEP 4: SCHEDULE & BROADCAST AIRTIME
  // ==========================================================
  final RxInt selectedDurationPreset = 14.obs;
  final Rx<DateTime> startDate = Rx<DateTime>(DateTime.now());
  final Rx<TimeOfDay> startTime = Rx<TimeOfDay>(const TimeOfDay(hour: 8, minute: 0));
  final Rx<DateTime> endDate = Rx<DateTime>(DateTime.now().add(const Duration(days: 13)));
  final Rx<TimeOfDay> endTime = Rx<TimeOfDay>(const TimeOfDay(hour: 22, minute: 0));
  final RxString repeatFrequency = 'Daily'.obs;
  final RxList<String> selectedDays = <String>['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].obs;
  final RxString dailySlotStart = '08:00'.obs;
  final RxString dailySlotEnd = '22:00'.obs;
  final RxString selectedTimeSlotPreset = 'Prime Transit (08:00 - 22:00)'.obs;
  final RxString timezone = 'GMT +05:30 India Standard Time'.obs;
  final RxBool slotConflict = false.obs;
  final RxString slotConflictMessage = ''.obs;
  final RxString slotCheckError = ''.obs;
  final RxList<Map<String, dynamic>> bookedSlots = <Map<String, dynamic>>[].obs;
  final RxBool isCheckingSlot = false.obs;
  final RxBool slotAvailable = true.obs;

  final List<String> timeSlotPresets = [
    'Prime Transit (08:00 - 22:00)',
    'Full Day (06:00 - 23:00)',
    'Morning Rush (07:00 - 12:00)',
    'Evening Rush (16:00 - 22:00)',
    'Custom Time',
  ];

  int get durationDaysNumber {
    final s = DateTime(startDate.value.year, startDate.value.month, startDate.value.day);
    final e = DateTime(endDate.value.year, endDate.value.month, endDate.value.day);
    final diff = e.difference(s).inDays + 1;
    return diff > 0 ? diff : 1;
  }

  /// Exact count of active broadcast calendar days matching [selectedDays] across flight window.
  int get activeBroadcastDaysCount {
    final s = DateTime(startDate.value.year, startDate.value.month, startDate.value.day);
    final e = DateTime(endDate.value.year, endDate.value.month, endDate.value.day);
    if (e.isBefore(s)) return 1;
    final active = selectedDays.isNotEmpty
        ? selectedDays.toSet()
        : {'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'};
    const dayMap = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    int count = 0;
    var cur = s;
    int safety = 0;
    while (!cur.isAfter(e) && safety < 1000) {
      if (active.contains(dayMap[cur.weekday % 7])) {
        count++;
      }
      cur = cur.add(const Duration(days: 1));
      safety++;
    }
    return count > 0 ? count : 1;
  }

  int get weeklySelectedDaysCount => selectedDays.length;

  double get totalAirtimeHours => activeBroadcastDaysCount * dailyOperatingHours;

  String get formattedTotalAirtimeHours {
    final val = totalAirtimeHours;
    return val == val.roundToDouble() ? val.toInt().toString() : val.toStringAsFixed(1);
  }

  int get estimatedLoopsPerDay => (dailyOperatingHours * 30).round();

  String getLocalizedTimezone(String tz) {
    if (tz == 'GMT +05:30 India Standard Time') {
      return 'gmt_05_30_india_standard_time'.tr;
    }
    return tz;
  }

  double get dailyOperatingHours {
    try {
      final sParts = dailySlotStart.value.split(':').map(int.parse).toList();
      final eParts = dailySlotEnd.value.split(':').map(int.parse).toList();
      final sMins = sParts[0] * 60 + sParts[1];
      final eMins = eParts[0] * 60 + eParts[1];
      final diff = eMins - sMins;
      return diff > 0 ? (diff / 60.0) : 0.0;
    } catch (_) {
      return 14.0;
    }
  }

  String get formattedDailyOperatingHours {
    final h = dailyOperatingHours;
    return h == h.roundToDouble() ? h.toInt().toString() : h.toStringAsFixed(1);
  }

  // ==========================================================
  // STEP 5: BUDGET & DYNAMIC PAYMENT BREAKDOWN + QR IDENTITY
  // ==========================================================
  final RxString budgetType = 'Total Budget'.obs;
  final baseAmountController = TextEditingController(text: '0');
  final RxList<BreakdownItemModel> breakdownItems = <BreakdownItemModel>[].obs;
  final RxString qrCodeId = ''.obs;
  final qrRedirectUrlController = TextEditingController();

  double get baseAmountNum {
    final text = baseAmountController.text.replaceAll(',', '').trim();
    return double.tryParse(text) ?? 0.0;
  }

  double get totalCharges {
    return breakdownItems.where((it) => it.type == 'charge').fold(0.0, (sum, it) => sum + it.amount);
  }

  double get totalTaxes {
    return breakdownItems.where((it) => it.type == 'tax').fold(0.0, (sum, it) => sum + it.amount);
  }

  double get totalDiscounts {
    return breakdownItems.where((it) => it.type == 'discount').fold(0.0, (sum, it) => sum + it.amount);
  }

  double get finalTotalAmount {
    final total = baseAmountNum + totalCharges + totalTaxes - totalDiscounts;
    return total > 0 ? total : 0.0;
  }

  double get subtotalNet => baseAmountNum + totalCharges - totalDiscounts;

  String get trackingGatewayUrl {
    final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/+$'), '');
    return '$base/qr/${Uri.encodeComponent(qrCodeId.value)}';
  }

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

  AdvertiserService get _service => AdvertiserService.to;
  Timer? _slotDebounceTimer;
  int _slotRequestSeq = 0;

  @override
  void onInit() {
    super.onInit();
    generateQrCode();
    _syncPrimaryAdToCampaign(0);

    videoUrlController.addListener(() {
      _handleVideoUrlChanged(videoUrlController.text.trim());
    });

    ever(routeSearchQuery, (_) => filterRoutes());
    ever(selectedCityFilter, (_) => filterRoutes());
    ever(deliveryMode, (mode) {
      if (mode == 'inventory' && allTransitRoutes.isEmpty) {
        fetchFleetOptions();
      }
      _scheduleAvailabilityCheck();
    });
    ever(geofences, (_) => _scheduleAvailabilityCheck());
    ever(selectedTargets, (_) => _scheduleAvailabilityCheck());
    ever(startDate, (_) => _scheduleAvailabilityCheck());
    ever(endDate, (_) => _scheduleAvailabilityCheck());
    ever(dailySlotStart, (_) => _scheduleAvailabilityCheck());
    ever(dailySlotEnd, (_) => _scheduleAvailabilityCheck());
    ever(selectedDays, (_) => _scheduleAvailabilityCheck());

    final dynamic arg = Get.arguments;
    if (arg is CampaignModel) {
      initForEdit(arg);
    } else if (arg is Map && (arg['campaign'] is CampaignModel || arg['isEdit'] == true)) {
      if (arg['campaign'] is CampaignModel) {
        initForEdit(arg['campaign'] as CampaignModel);
      }
    }

    if (deliveryMode.value == 'inventory' && allTransitRoutes.isEmpty) {
      fetchFleetOptions();
    }

    if (!isEditMode.value) {
      checkSavedDraft();
    }
  }

  void _scheduleAvailabilityCheck() {
    _slotDebounceTimer?.cancel();
    _slotRequestSeq++;
    if (deliveryMode.value != 'geofence' && selectedTargets.where((t) => t.routeId > 0).isEmpty) {
      slotConflict.value = false;
      slotConflictMessage.value = '';
      slotAvailable.value = true;
      isCheckingSlot.value = false;
      return;
    }
    if (deliveryMode.value == 'geofence' && (geofences.isEmpty || !geofences.every((g) => g.isValid))) {
      slotConflict.value = false;
      slotConflictMessage.value = '';
      slotAvailable.value = true;
      isCheckingSlot.value = false;
      return;
    }
    _slotDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      checkSlotAvailability(isManual: false);
    });
  }

  void initForEdit(CampaignModel c) {
    isEditMode.value = true;
    editingCampaignId.value = c.id;
    hasSavedDraft.value = false;
    draftSavedAt.value = '';
    draftInfo.value = null;

    deliveryMode.value = c.deliveryMode.isNotEmpty ? c.deliveryMode : 'inventory';
    geofences.assignAll(c.geofences);

    // Step 1: Info & Client Details
    nameController.text = c.displayTitle;
    brandNameController.text = c.brandName ?? '';
    descriptionController.text = c.description ?? '';
    final resolvedType = c.campaignType ?? c.type;
    if (resolvedType != null && campaignTypes.contains(resolvedType)) {
      selectedCampaignType.value = resolvedType;
    }
    if (c.objective != null && objectives.contains(c.objective)) {
      selectedObjective.value = c.objective!;
    }
    if (c.category != null && categories.contains(c.category)) {
      selectedCategory.value = c.category!;
    }
    clientNameController.text = c.clientName ?? '';
    clientCompanyController.text = c.clientCompany ?? '';
    clientPhoneController.text = c.clientPhone ?? '';
    clientEmailController.text = c.clientEmail ?? '';
    clientAddressController.text = c.clientAddress ?? '';
    clientCityController.text = c.clientCity ?? '';
    clientStateController.text = c.clientState ?? '';
    clientPincodeController.text = c.clientPincode ?? '';
    if (c.clientLatitude != null) clientLatitude.value = c.clientLatitude;
    if (c.clientLongitude != null) clientLongitude.value = c.clientLongitude;

    // Step 2: Creative Assets
    creativeItems.clear();
    for (int i = 0; i < c.media.length; i++) {
      final m = c.media[i];
      final rawMt = (m.mediaType ?? '').toLowerCase();
      final itemType = rawMt.contains('video')
          ? 'Video'
          : (rawMt == 'pdf' ? 'PDF' : (rawMt == 'url' ? 'URL' : 'Image'));
      creativeItems.add(
        CreativeItemModel(
          id: 'media_${i + 1}',
          name: m.fileUrl?.split('/').last ?? 'creative_asset_num'.trParams({'num': '${i + 1}'}),
          previewUrl: m.fileUrl,
          videoUrl: itemType == 'URL' ? m.fileUrl : null,
          type: itemType,
          resolution: m.resolution ?? '1920x1080',
          durationSec: m.displayDurationSec ?? m.durationSec ?? 15,
          size: m.fileSize ?? 'attached_status_label'.tr,
          checksum: m.checksum,
        ),
      );
    }
    if (c.videoUrl != null && c.videoUrl!.isNotEmpty) {
      videoUrlController.text = c.videoUrl!;
      _handleVideoUrlChanged(c.videoUrl!);
    } else if (creativeItems.isEmpty && c.mediaUrl != null && c.mediaUrl!.isNotEmpty) {
      final rawMt = (c.mediaType ?? '').toLowerCase();
      creativeItems.add(
        CreativeItemModel(
          id: 'media_1',
          name: c.mediaUrl!.split('/').last,
          previewUrl: c.mediaUrl,
          type: rawMt.contains('video') ? 'Video' : (rawMt == 'pdf' ? 'PDF' : 'Image'),
          resolution: '1920x1080',
          durationSec: 15,
          size: '2.0 MB',
        ),
      );
    }

    // Step 3: Targets
    selectedTargets.clear();
    for (final t in c.targets) {
      selectedTargets.add(
        SelectedTargetModel(
          fleetId: t.fleetId ?? 1,
          fleetName: t.fleetName ?? 'city_transit_fallback'.tr,
          organizationId: t.organizationId,
          routeId: t.routeId ?? 1,
          routeName: t.routeName ?? t.fleetName ?? 'target_route_fallback'.tr,
          routeCode: t.routeCode ?? 'RT-${t.routeId ?? 1}',
          city: t.city ?? 'all'.tr,
          vehicleCount: t.vehiclesCount > 0 ? t.vehiclesCount : t.vehicleIds.length,
          totalScreens: t.screensCount > 0 ? t.screensCount : t.screenIds.length,
          screensPerVehicle: t.screensPerVehicle,
          vehicleIds: t.vehicleIds,
          screenIds: t.screenIds,
        ),
      );
    }

    // Step 4: Schedule
    if (c.startDate != null) {
      final d = DateTime.tryParse(c.startDate!);
      if (d != null) startDate.value = d;
    }
    if (c.endDate != null) {
      final d = DateTime.tryParse(c.endDate!);
      if (d != null) endDate.value = d;
    }
    if (c.frequency != null && c.frequency!.isNotEmpty) {
      repeatFrequency.value = c.frequency!;
    }
    if (c.timezone != null && c.timezone!.isNotEmpty) {
      timezone.value = c.timezone!;
    }
    final bStart = c.broadcastStartTime ?? c.slot?.startTime;
    final bEnd = c.broadcastEndTime ?? c.slot?.endTime;
    if (bStart != null && bStart.length >= 5) {
      dailySlotStart.value = bStart.substring(0, 5);
      final p = dailySlotStart.value.split(':');
      if (p.length == 2) {
        startTime.value = TimeOfDay(
          hour: int.tryParse(p[0]) ?? 8,
          minute: int.tryParse(p[1]) ?? 0,
        );
      }
    }
    if (bEnd != null && bEnd.length >= 5) {
      dailySlotEnd.value = bEnd.substring(0, 5);
      final p = dailySlotEnd.value.split(':');
      if (p.length == 2) {
        endTime.value = TimeOfDay(
          hour: int.tryParse(p[0]) ?? 22,
          minute: int.tryParse(p[1]) ?? 0,
        );
      }
    }
    final aDays = c.activeDays.isNotEmpty ? c.activeDays : (c.slot?.activeDays ?? const []);
    if (aDays.isNotEmpty) {
      selectedDays.assignAll(aDays);
    }

    // Step 5: Budget & Breakdown
    final pb = c.paymentBreakdown;
    if (pb != null && pb['baseAmount'] != null) {
      baseAmountController.text = pb['baseAmount'].toString();
    } else if (c.rawBudget != null) {
      baseAmountController.text = c.rawBudget!.toStringAsFixed(0);
    }

    if (pb != null && pb['items'] is List) {
      breakdownItems.clear();
      for (final it in pb['items']) {
        if (it is Map) {
          breakdownItems.add(
            BreakdownItemModel(
              id: it['id']?.toString() ?? 'item_${DateTime.now().millisecondsSinceEpoch}',
              key: it['key']?.toString() ?? 'CUSTOM',
              label: it['label']?.toString() ?? 'fee_label'.tr,
              type: it['type']?.toString() ?? 'charge',
              amount: double.tryParse(it['amount']?.toString() ?? '0') ?? 0.0,
            ),
          );
        }
      }
    }

    if (c.qrCode != null && c.qrCode!.trim().isNotEmpty) {
      qrCodeId.value = c.qrCode!.trim();
    } else if (c.promoCode != null && c.promoCode!.trim().isNotEmpty) {
      qrCodeId.value = c.promoCode!.trim();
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
      final fallbackAd = AdvertiserAdConfig(id: 'ad_1', initialName: nameController.text.trim().isNotEmpty ? nameController.text.trim() : 'Advertisement 1');
      fallbackAd.creativeItems.assignAll(creativeItems);
      fallbackAd.geofences.assignAll(
        geofences.map(
          (g) => GovGeofenceModel(
            label: g.label,
            address: g.address,
            latitude: g.latitude,
            longitude: g.longitude,
            radiusM: g.radiusM,
          ),
        ),
      );
      fallbackAd.startDate.value = startDate.value;
      fallbackAd.endDate.value = endDate.value;
      fallbackAd.slotStart.value = dailySlotStart.value;
      fallbackAd.slotEnd.value = dailySlotEnd.value;
      fallbackAd.selectedDays.assignAll(selectedDays);
      adConfigs.assignAll([fallbackAd]);
    }
    _syncCreativeItemsFromPrimaryAd();
    _syncPrimaryAdToCampaign(0);
    recheckAllAdsAvailability();
  }

  @override
  void onClose() {
    _slotDebounceTimer?.cancel();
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
    final targetList = (adIndex >= 0 && adIndex < adConfigs.length)
        ? adConfigs[adIndex].creativeItems
        : creativeItems;
    try {
      if (type == 'PDF') {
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
              id: 'media_${DateTime.now().millisecondsSinceEpoch}',
              name: picked.name,
              type: 'PDF',
              size: '$sizeMb MB',
              resolution: '1920x1080',
              durationSec: 15,
              localPath: path,
            ),
          );
          _syncCreativeItemsFromPrimaryAd();
        }
      } else if (type == 'Video') {
        final XFile? file = await _picker.pickVideo(source: ImageSource.gallery);
        if (file != null) {
          if (!HttpClientService.isSupportedVideoPath(file.path)) {
            Get.snackbar(
              'error_title'.tr,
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
              size: '$sizeMb MB',
              resolution: '1920x1080',
              durationSec: 15,
              localPath: file.path,
            ),
          );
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
              size: '$sizeMb MB',
              resolution: '1920x1080',
              durationSec: 15,
              localPath: file.path,
            ),
          );
          _syncCreativeItemsFromPrimaryAd();
        }
      }
    } catch (e) {
      Get.snackbar('picker_error_title'.tr, '${'gallery_access_error'.tr}: $e',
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
    final targetList = ad?.creativeItems ?? creativeItems;
    final alreadyAdded = targetList.any(
      (it) => (it.videoUrl ?? it.previewUrl ?? '').trim() == url,
    );
    if (alreadyAdded) {
      ctrl.clear();
      ad?.detectedYtId.value = '';
      ad?.ytThumbnailUrl.value = '';
      return;
    }
    final ytId = ad?.detectedYtId.value ?? detectedYtId.value;
    final thumb = ad?.ytThumbnailUrl.value ?? ytThumbnailUrl.value;

    targetList.add(
      CreativeItemModel(
        id: 'url_${DateTime.now().millisecondsSinceEpoch}',
        name: ytId.isNotEmpty
            ? 'youtube_stream_id_title'.trParams({'id': ytId})
            : 'online_video_stream_title'.tr,
        type: 'URL',
        size: 'cloud_stream_label'.tr,
        resolution: '1080p',
        durationSec: 15,
        videoUrl: url,
        previewUrl: thumb.isNotEmpty ? thumb : url,
      ),
    );
    _syncCreativeItemsFromPrimaryAd();
    ctrl.clear();
    if (ad != null) {
      ad.detectedYtId.value = '';
      ad.ytThumbnailUrl.value = '';
    } else {
      detectedYtId.value = '';
      ytThumbnailUrl.value = '';
    }
  }

  void removeCreativeItem(String id, {int adIndex = 0}) {
    if (adIndex >= 0 && adIndex < adConfigs.length) {
      adConfigs[adIndex].creativeItems.removeWhere((it) => it.id == id);
      _syncCreativeItemsFromPrimaryAd();
    } else {
      creativeItems.removeWhere((it) => it.id == id);
    }
  }

  // ==========================================================
  // STEP 3 ACTIONS (ROUTES & SCREENS INVENTORY)
  // ==========================================================
  Future<void> fetchFleetOptions() async {
    isLoadingFleets.value = true;
    try {
      final res = await _service.getFleetOptions();
      if (res.success && res.data != null && res.data!.isNotEmpty) {
        availableFleets.assignAll(res.data!);
        _buildAllTransitRoutes(res.data!);
      }
    } catch (e) {
      debugPrint('Error fetching fleet options: $e');
    } finally {
      isLoadingFleets.value = false;
    }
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
        // Synthesize route if only fleet level is given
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
      // Create new target with only this bus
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
  // STEP 4 ACTIONS (SCHEDULE)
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

  Future<void> selectStartTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: startTime.value,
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
      selectedDays.assignAll(['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']);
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
      } else {
        Get.snackbar('status_warning_badge'.tr, 'at_least_one_active_day_msg'.tr,
            backgroundColor: const Color(0xFFF59E0B), colorText: Colors.white);
        return;
      }
    } else {
      selectedDays.add(day);
    }

    const weekdays = {'Mon', 'Tue', 'Wed', 'Thu', 'Fri'};
    const weekends = {'Sat', 'Sun'};
    final selectedSet = selectedDays.toSet();
    if (selectedSet.length == 7) {
      repeatFrequency.value = 'Daily';
    } else if (selectedSet.length == 5 && selectedSet.containsAll(weekdays)) {
      repeatFrequency.value = 'Weekdays';
    } else if (selectedSet.length == 2 && selectedSet.containsAll(weekends)) {
      repeatFrequency.value = 'Weekends';
    } else {
      repeatFrequency.value = 'Custom';
    }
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
    } else if (preset.startsWith('Morning Rush') || preset.contains('07:00 - 12:00') || preset.contains('08:00 - 12:00')) {
      dailySlotStart.value = '07:00';
      dailySlotEnd.value = '12:00';
      startTime.value = const TimeOfDay(hour: 7, minute: 0);
      endTime.value = const TimeOfDay(hour: 12, minute: 0);
    } else if (preset.startsWith('Evening Rush') || preset.contains('16:00 - 22:00') || preset.contains('16:00 - 21:00')) {
      dailySlotStart.value = '16:00';
      dailySlotEnd.value = '22:00';
      startTime.value = const TimeOfDay(hour: 16, minute: 0);
      endTime.value = const TimeOfDay(hour: 22, minute: 0);
    } else if (preset == 'Custom Time' || preset == 'Custom Operating Hours') {
      selectedTimeSlotPreset.value = 'Custom Time';
    }
  }

  String getCampaignTypeLabel(String type) {
    switch (type) {
      case 'Brand Awareness':
        return 'type_brand_awareness'.tr;
      case 'Product Promotion':
        return 'type_product_promotion'.tr;
      case 'Event':
        return 'type_event'.tr;
      case 'Offer / Promotion':
        return 'type_offer_promotion'.tr;
      default:
        return type;
    }
  }

  String getObjectiveLabel(String obj) {
    switch (obj) {
      case 'Increase Brand Awareness':
        return 'obj_increase_awareness'.tr;
      case 'Drive Sales':
        return 'obj_drive_sales'.tr;
      case 'Store Footfall':
        return 'obj_store_footfall'.tr;
      case 'Product Launch':
        return 'obj_product_launch'.tr;
      case 'Lead Generation':
        return 'obj_lead_gen'.tr;
      default:
        return obj;
    }
  }

  String getCategoryLabel(String cat) {
    switch (cat) {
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
      default:
        return cat;
    }
  }

  String getSchedulePresetLabel(String preset) {
    switch (preset) {
      case 'Daily':
        return 'preset_daily'.tr;
      case 'Weekdays':
        return 'preset_weekdays'.tr;
      case 'Weekends':
        return 'preset_weekends'.tr;
      case 'Custom':
        return 'preset_custom'.tr;
      default:
        return preset;
    }
  }

  String getDayLabel(String day) {
    switch (day) {
      case 'Mon':
        return 'day_mon'.tr;
      case 'Tue':
        return 'day_tue'.tr;
      case 'Wed':
        return 'day_wed'.tr;
      case 'Thu':
        return 'day_thu'.tr;
      case 'Fri':
        return 'day_fri'.tr;
      case 'Sat':
        return 'day_sat'.tr;
      case 'Sun':
        return 'day_sun'.tr;
      default:
        return day;
    }
  }

  String getTimeSlotPresetTitle(String title) {
    switch (title) {
      case 'Prime Transit':
        return 'slot_prime_transit'.tr;
      case 'Full Day':
        return 'slot_full_day'.tr;
      case 'Morning Rush':
        return 'slot_morning_rush'.tr;
      case 'Evening Rush':
        return 'slot_evening_rush'.tr;
      default:
        return title;
    }
  }

  Future<void> checkSlotAvailability({bool isManual = true}) async {
    final reqSeq = ++_slotRequestSeq;
    final startStr = DateFormat('yyyy-MM-dd').format(startDate.value);
    final endStr = DateFormat('yyyy-MM-dd').format(endDate.value);
    slotCheckError.value = '';

    if (deliveryMode.value == 'geofence') {
      if (geofences.isEmpty || !geofences.every((g) => g.isValid)) {
        slotAvailable.value = true;
        slotConflict.value = false;
        slotConflictMessage.value = '';
        bookedSlots.clear();
        if (isManual) {
          Get.snackbar(
            'required_label'.tr,
            'geofence_invalid'.tr,
            backgroundColor: const Color(0xFFF59E0B),
            colorText: Colors.white,
          );
        }
        return;
      }

      isCheckingSlot.value = true;
      try {
        final payload = <String, dynamic>{
          if (isEditMode.value && editingCampaignId.value.isNotEmpty)
            'campaign_id': int.tryParse(editingCampaignId.value) ?? editingCampaignId.value,
          'geofences': geofences.map((g) => g.toJson()).toList(),
          'start_date': startStr,
          'end_date': endStr,
          'active_days': selectedDays.toList(),
          'broadcast_start_time': dailySlotStart.value,
          'broadcast_end_time': dailySlotEnd.value,
        };
        final res = await _service.checkTargetingAvailability(payload);
        if (reqSeq != _slotRequestSeq) return;
        if (res.success && res.data != null) {
          final data = res.data!;
          slotConflict.value = data.conflict;
          slotAvailable.value = !data.conflict;
          slotConflictMessage.value = data.message;
          bookedSlots.assignAll(data.booked);
          if (isManual) {
            Get.snackbar(
              'slot_availability_title'.tr,
              data.message.isNotEmpty
                  ? data.message
                  : (data.conflict ? 'slot_conflict_err'.tr : 'slot_available_success'.tr),
              backgroundColor: data.conflict ? const Color(0xFFEF4444) : const Color(0xFF10B981),
              colorText: Colors.white,
            );
          }
        } else {
          slotConflict.value = false;
          slotAvailable.value = true;
          slotConflictMessage.value = '';
          bookedSlots.clear();
          slotCheckError.value = res.message ?? 'slot_check_failed_err'.tr;
          if (isManual) {
            Get.snackbar(
              'error_title'.tr,
              slotCheckError.value,
              backgroundColor: const Color(0xFFEF4444),
              colorText: Colors.white,
            );
          }
        }
      } catch (_) {
        if (reqSeq != _slotRequestSeq) return;
        slotCheckError.value = 'slot_check_failed_err'.tr;
        if (isManual) {
          Get.snackbar(
            'error_title'.tr,
            slotCheckError.value,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
          );
        }
      } finally {
        if (reqSeq == _slotRequestSeq) {
          isCheckingSlot.value = false;
        }
      }
      return;
    }

    // Inventory mode: GET /campaigns/slots/availability per unique route
    final seenRids = <int>{};
    final routeTargets = <SelectedTargetModel>[];
    for (final t in selectedTargets) {
      if (t.routeId > 0 && seenRids.add(t.routeId)) {
        routeTargets.add(t);
      }
    }
    if (routeTargets.isEmpty) {
      slotAvailable.value = true;
      slotConflict.value = false;
      slotConflictMessage.value = '';
      bookedSlots.clear();
      if (isManual) {
        Get.snackbar(
          'required_label'.tr,
          'select_transit_route_msg'.tr,
          backgroundColor: const Color(0xFFF59E0B),
          colorText: Colors.white,
        );
      }
      return;
    }

    final start = dailySlotStart.value.isNotEmpty ? dailySlotStart.value : '08:00';
    final end = dailySlotEnd.value.isNotEmpty ? dailySlotEnd.value : '22:00';
    isCheckingSlot.value = true;
    try {
      final results = await Future.wait(
        routeTargets.map((t) async {
          final params = <String, dynamic>{
            'routeId': t.routeId,
            'startDate': startStr,
            'endDate': endStr,
            'startTime': start,
            'endTime': end,
            'activeDays': selectedDays.join(','),
            if (t.vehicleIds.isNotEmpty) 'vehicleIds': t.vehicleIds.join(','),
            if (t.screenIds.isNotEmpty) 'screenIds': t.screenIds.join(','),
            if (isEditMode.value && editingCampaignId.value.isNotEmpty)
              'excludeCampaignId': editingCampaignId.value,
          };
          final res = await _service.getSlotAvailability(params);
          return {'target': t, 'res': res};
        }),
      );
      if (reqSeq != _slotRequestSeq) return;

      final conflictingRoutes = <String>[];
      final allBooked = <Map<String, dynamic>>[];
      for (final entry in results) {
        final target = entry['target'] as SelectedTargetModel;
        final res = entry['res'] as ApiResponseModel<SlotAvailabilityModel>;
        if (!res.success || res.data == null) {
          slotCheckError.value = res.message ?? 'slot_check_failed_err'.tr;
          continue;
        }
        final booked = res.data!.booked;
        allBooked.addAll(booked);
        final conflictingSlots = booked.where((b) {
          if (isEditMode.value &&
              editingCampaignId.value.isNotEmpty &&
              b['campaignId']?.toString() == editingCampaignId.value) {
            return false;
          }
          final bsRaw = b['startTime']?.toString() ?? '';
          final beRaw = b['endTime']?.toString() ?? '';
          final bs = bsRaw.length >= 5 ? bsRaw.substring(0, 5) : bsRaw;
          final be = beRaw.length >= 5 ? beRaw.substring(0, 5) : beRaw;
          if (bs.isEmpty || be.isEmpty) return true;
          return start.compareTo(be) < 0 && bs.compareTo(end) < 0;
        }).toList();

        final hasConflict = res.data!.conflict || conflictingSlots.isNotEmpty;
        if (hasConflict) {
          conflictingRoutes.add(target.routeName);
        }
      }

      bookedSlots.assignAll(allBooked);
      final hasConflict = conflictingRoutes.isNotEmpty;
      slotConflict.value = hasConflict;
      slotAvailable.value = !hasConflict;
      slotConflictMessage.value = hasConflict
          ? '${'slot_conflict_routes_prefix'.tr}: ${conflictingRoutes.join(', ')}'
          : 'slot_available_success'.tr;

      if (isManual) {
        Get.snackbar(
          'slot_availability_title'.tr,
          slotConflictMessage.value,
          backgroundColor: hasConflict ? const Color(0xFFEF4444) : const Color(0xFF10B981),
          colorText: Colors.white,
        );
      }
    } catch (_) {
      if (reqSeq != _slotRequestSeq) return;
      slotCheckError.value = 'slot_check_failed_err'.tr;
      if (isManual) {
        Get.snackbar(
          'error_title'.tr,
          slotCheckError.value,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } finally {
      if (reqSeq == _slotRequestSeq) {
        isCheckingSlot.value = false;
      }
    }
  }

  // ==========================================================
  // STEP 5 ACTIONS (BUDGET BREAKDOWN & QR IDENTITY)
  // ==========================================================
  void generateQrCode() {
    final randomHex = (100000 + Random().nextInt(900000)).toString();
    qrCodeId.value = 'VMX-QR-$randomHex';
  }

  void addBreakdownItem() {
    final id = 'item_${DateTime.now().millisecondsSinceEpoch}';
    breakdownItems.add(
      BreakdownItemModel(
        id: id,
        key: 'FEE_BASE_PLAN',
        label: 'fee_base_license_label'.tr,
        type: 'charge',
        amount: 0.0,
      ),
    );
  }

  void removeBreakdownItem(String id) {
    breakdownItems.removeWhere((it) => it.id == id);
    amountControllers.remove(id)?.dispose();
  }

  void _syncAmountController(String id, double amount) {
    final formatted = amount <= 0
        ? ''
        : (amount == amount.roundToDouble() ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2));
    if (amountControllers.containsKey(id)) {
      amountControllers[id]!.text = formatted;
    }
  }

  void applyAutoCgst() {
    final base = baseAmountNum;
    final amount = (base * 0.09).roundToDouble();
    final existing = breakdownItems.firstWhereOrNull((it) => it.key == 'GST_CGST');
    if (existing != null) {
      existing.amount = amount;
      _syncAmountController(existing.id, amount);
      breakdownItems.refresh();
    } else {
      breakdownItems.add(
        BreakdownItemModel(
          id: 'item_${DateTime.now().millisecondsSinceEpoch}_cgst',
          key: 'GST_CGST',
          label: 'cgst_rate'.tr,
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
      _syncAmountController(existing.id, amount);
      breakdownItems.refresh();
    } else {
      breakdownItems.add(
        BreakdownItemModel(
          id: 'item_${DateTime.now().millisecondsSinceEpoch}_igst',
          key: 'GST_IGST',
          label: 'igst_rate'.tr,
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
  final Map<String, TextEditingController> amountControllers =
  <String, TextEditingController>{};

  TextEditingController getAmountController(item) {
    final String key = item.id.toString();

    return amountControllers.putIfAbsent(
      key,
      () {
        final num amt = item.amount as num;
        final text = amt > 0
            ? (amt == amt.roundToDouble() ? amt.toStringAsFixed(0) : amt.toStringAsFixed(2))
            : '';
        return TextEditingController(text: text);
      },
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
      _syncAmountController(id, taxVal);
      breakdownItems.refresh();
    }
  }

  void selectBreakdownPreset(String id, String key) {
    final idx = breakdownItems.indexWhere((it) => it.id == id);
    if (idx < 0) return;

    String label = 'fee_custom_line_item'.tr;
    String type = 'charge';
    double amount = breakdownItems[idx].amount;
    final base = baseAmountNum;

    switch (key) {
      case 'GST_CGST':
        label = 'cgst_rate'.tr;
        type = 'tax';
        amount = base > 0 ? (base * 0.09).roundToDouble() : amount;
        break;
      case 'GST_SGST':
        label = 'sgst_rate'.tr;
        type = 'tax';
        amount = base > 0 ? (base * 0.09).roundToDouble() : amount;
        break;
      case 'GST_IGST':
        label = 'igst_rate'.tr;
        type = 'tax';
        amount = base > 0 ? (base * 0.18).roundToDouble() : amount;
        break;
      case 'GST_CESS':
        label = 'gst_cess_rate'.tr;
        type = 'tax';
        break;
      case 'FEE_BASE_PLAN':
        label = 'fee_base_license_label'.tr;
        type = 'charge';
        break;
      case 'FEE_AIRTIME_BROADCAST':
        label = 'fee_airtime_playback'.tr;
        type = 'charge';
        break;
      case 'FEE_HARDWARE_RENTAL':
        label = 'fee_hardware_rental'.tr;
        type = 'charge';
        break;
      case 'FEE_CREATIVE_DESIGN':
        label = 'fee_creative_review'.tr;
        type = 'charge';
        break;
      case 'FEE_ONBOARDING_SETUP':
        label = 'fee_setup_deployment'.tr;
        type = 'charge';
        break;
      case 'DISCOUNT_VOLUME':
        label = 'discount_volume_fleet'.tr;
        type = 'discount';
        break;
      case 'DISCOUNT_PROMO':
        label = 'discount_promotional'.tr;
        type = 'discount';
        break;
      default:
        label = 'fee_custom_line_item'.tr;
        type = 'charge';
    }

    final item = breakdownItems[idx];
    item.key = key;
    item.label = label;
    item.type = type;
    item.amount = amount;
    _syncAmountController(id, amount);
    breakdownItems.refresh();
  }

  Future<void> shareQrCode() async {
    final trackingUrl = trackingGatewayUrl;
    await Clipboard.setData(ClipboardData(text: trackingUrl));
    final landing = qrRedirectUrlController.text.trim();
    final landingLine = landing.isNotEmpty ? '\n${'landing_target_line'.trParams({'url': landing})}' : '';
    final text = 'qr_share_details_msg'.trParams({
      'qr': qrCodeId.value,
      'gateway': trackingUrl,
      'landing': landingLine,
    });
    Get.snackbar(
      'qr_link_copied_msg'.tr,
      text,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
    );
  }

  Future<void> downloadQrCode() async {
    try {
      final qrUrl = Uri.parse(
        'https://api.qrserver.com/v1/create-qr-code/?size=512x512&format=png&data=${Uri.encodeComponent(trackingGatewayUrl)}',
      );
      final response = await http.get(qrUrl).timeout(const Duration(seconds: 20));
      if (response.statusCode < 200 || response.statusCode >= 300 || response.bodyBytes.isEmpty) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final rawTitle = nameController.text.trim();
      final safeName = (rawTitle.isNotEmpty ? rawTitle : 'campaign')
          .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final fileName = '${safeName}_QR.png';

      Directory saveDir;
      if (Platform.isAndroid) {
        final downloadDir = Directory('/storage/emulated/0/Download');
        saveDir = (await downloadDir.exists()) ? downloadDir : Directory.systemTemp;
      } else {
        saveDir = Directory.systemTemp;
      }

      final file = File('${saveDir.path}/$fileName');
      await file.writeAsBytes(response.bodyBytes, flush: true);

      Get.snackbar(
        'download_qr_btn'.tr,
        'saved_to_prefix'.trParams({'path': file.path}),
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'download_failed_title'.tr,
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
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
    if (brandNameController.text.trim().isEmpty) {
      Get.snackbar('required_label'.tr, 'enter_brand_name_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (clientNameController.text.trim().isEmpty) {
      Get.snackbar('required_label'.tr, 'enter_client_contact_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (clientPhoneController.text.trim().isEmpty) {
      Get.snackbar('required_label'.tr, 'enter_customer_mobile_msg'.tr,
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
      Get.snackbar('required_label'.tr, 'valid_email_required'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (clientAddressController.text.trim().isEmpty) {
      Get.snackbar('required_label'.tr, 'street_address_required'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (clientCityController.text.trim().isEmpty) {
      Get.snackbar('required_label'.tr, 'err_city_req'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    return true;
  }

  bool validateStep2() {
    // If URL tab is active and user typed a URL but forgot to click Add
    if (selectedCreativeType.value == 'URL' && videoUrlController.text.trim().isNotEmpty) {
      addVideoUrlToCreatives();
    }
    if (creativeItems.isEmpty) {
      Get.snackbar('required_label'.tr, 'attach_creative_or_url_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (deliveryMode.value == 'geofence' &&
        (creativeItems.any((item) => item.type == 'URL') || videoUrlController.text.trim().isNotEmpty)) {
      Get.snackbar('required_label'.tr, 'geofence_upload_required'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    return true;
  }

  bool validateStep3() {
    if (deliveryMode.value == 'geofence') {
      if (geofences.isEmpty || !geofences.every((g) => g.isValid)) {
        Get.snackbar('required_label'.tr, 'geofence_invalid'.tr,
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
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
    final sDay = DateTime(startDate.value.year, startDate.value.month, startDate.value.day);
    final eDay = DateTime(endDate.value.year, endDate.value.month, endDate.value.day);
    if (eDay.isBefore(sDay)) {
      Get.snackbar('required_label'.tr, 'end_date_before_start_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }

    final now = DateTime.now();
    final startAt = DateTime(
      sDay.year,
      sDay.month,
      sDay.day,
      startTime.value.hour,
      startTime.value.minute,
    );
    final endAt = DateTime(
      eDay.year,
      eDay.month,
      eDay.day,
      endTime.value.hour,
      endTime.value.minute,
    );
    if (startAt.isBefore(now.subtract(const Duration(minutes: 1)))) {
      Get.snackbar('required_label'.tr, 'broadcast_start_past_err'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (!endAt.isAfter(now)) {
      Get.snackbar('required_label'.tr, 'broadcast_end_past_err'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (!endAt.isAfter(startAt)) {
      Get.snackbar('required_label'.tr, 'broadcast_end_after_start_err'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (selectedDays.isEmpty) {
      Get.snackbar('required_label'.tr, 'select_broadcast_day_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (dailySlotStart.value.compareTo(dailySlotEnd.value) >= 0) {
      Get.snackbar('required_label'.tr, 'end_time_must_be_later_msg'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    if (slotConflict.value) {
      Get.snackbar(
        'slot_availability_title'.tr,
        slotConflictMessage.value.isNotEmpty ? slotConflictMessage.value : 'slot_conflict_err'.tr,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
      return false;
    }
    return true;
  }

  bool validateStep5() {
    if (finalTotalAmount <= 0) {
      Get.snackbar('required_label'.tr, 'total_budget_positive_err'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    return true;
  }

  // ==========================================================
  // STEPPER NAVIGATION
  // ==========================================================
  bool validateStep2Ads() {
    if (adConfigs.isEmpty) {
      Get.snackbar('required_label'.tr, 'err_add_one_ad'.tr,
          backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
      return false;
    }
    for (int i = 0; i < adConfigs.length; i++) {
      final ad = adConfigs[i];
      final adName = ad.nameController.text.trim();
      if (adName.isEmpty) {
        Get.snackbar('required_label'.tr, 'err_enter_ad_name'.trParams({'num': '${i + 1}'}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.selectedCreativeType.value == 'URL' && ad.youtubeUrlController.text.trim().isNotEmpty) {
        addVideoUrlToCreatives(adIndex: i);
      }
      if (ad.creativeItems.isEmpty) {
        Get.snackbar('required_label'.tr, 'err_attach_creative'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (deliveryMode.value == 'geofence' &&
          (ad.creativeItems.any((item) => item.type == 'URL') || ad.youtubeUrlController.text.trim().isNotEmpty)) {
        Get.snackbar('required_label'.tr, 'geofence_upload_required'.tr,
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.selectedScreens.isEmpty) {
        Get.snackbar('required_label'.tr, 'err_select_screen'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.geofences.isEmpty) {
        Get.snackbar('required_label'.tr, 'err_add_geofence'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.geofences.any((g) => !g.isValid)) {
        Get.snackbar('required_label'.tr, 'err_valid_geofence'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.selectedDays.isEmpty) {
        Get.snackbar('required_label'.tr, 'err_select_active_day'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.endDate.value.isBefore(ad.startDate.value)) {
        Get.snackbar('required_label'.tr, 'err_end_before_start'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.scheduleType.value == 'slot' && ad.slotStart.value.compareTo(ad.slotEnd.value) >= 0) {
        Get.snackbar('required_label'.tr, 'err_slot_end_after_start'.trParams({'name': adName}),
            backgroundColor: const Color(0xFFEF4444), colorText: Colors.white);
        return false;
      }
      if (ad.rotationWeight.value < 1 || ad.rotationWeight.value > 10) {
        Get.snackbar('required_label'.tr, 'err_rotation_weight'.trParams({'name': adName}),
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

  Future<void> closeWizard() async {
    final hasInput = nameController.text.trim().isNotEmpty ||
        brandNameController.text.trim().isNotEmpty ||
        clientNameController.text.trim().isNotEmpty ||
        clientAddressController.text.trim().isNotEmpty ||
        selectedTargets.isNotEmpty ||
        geofences.isNotEmpty;
    if (hasInput && !isEditMode.value && !isSubmitted.value) {
      await saveDraft(silent: true);
    }
    Get.back();
  }

  /// Split inventory targets per fleet_id matching Admin Panel buildFleetScopedCampaignTargets
  List<Map<String, dynamic>> _buildFleetScopedTargets() {
    final List<Map<String, dynamic>> result = [];
    for (final target in selectedTargets) {
      if (target.vehicleIds.isEmpty || availableFleets.isEmpty) {
        result.add(target.toJson());
        continue;
      }

      final Map<String, Map<String, dynamic>> groups = {};
      for (final vId in target.vehicleIds) {
        FleetOptionModel? ownerFleet;
        TransitVehicleModel? matchedVehicle;
        for (final f in availableFleets) {
          for (final r in f.routes) {
            if (r.id == target.routeId) {
              final mv = r.vehicles.firstWhereOrNull((v) => v.id == vId);
              if (mv != null) {
                ownerFleet = f;
                matchedVehicle = mv;
                break;
              }
            }
          }
          if (ownerFleet != null) break;
        }

        final fId = ownerFleet?.id ?? target.fleetId;
        final fName = ownerFleet?.name ?? target.fleetName;
        final orgId = ownerFleet?.organizationId ?? target.organizationId;
        final gKey = fId > 0 ? '$fId' : 'unscoped';

        groups.putIfAbsent(gKey, () => {
          'fleetId': fId,
          'fleetName': fName,
          'organizationId': orgId,
          'vehicleIds': <int>[],
          'screenIds': <int>[],
          'screensCount': 0,
        });

        final grp = groups[gKey]!;
        (grp['vehicleIds'] as List<int>).add(vId);
        final vScreens = matchedVehicle?.screens ?? const <TransitScreenModel>[];
        final perBusCount = (matchedVehicle?.displaysCount ?? 0) > 0
            ? matchedVehicle!.displaysCount
            : target.screensPerVehicle;
        grp['screensCount'] = (grp['screensCount'] as int) + perBusCount;
        for (final scr in vScreens) {
          if (target.screenIds.contains(scr.id)) {
            (grp['screenIds'] as List<int>).add(scr.id);
          }
        }
      }

      for (final grp in groups.values) {
        final sIds = grp['screenIds'] as List<int>;
        final vIds = grp['vehicleIds'] as List<int>;
        result.add({
          if (grp['organizationId'] != null) 'organizationId': grp['organizationId'],
          'fleet_name': grp['fleetName'],
          if ((grp['fleetId'] as int) > 0) 'fleet_id': grp['fleetId'],
          'route_id': target.routeId,
          'vehicle_ids': vIds,
          'screen_ids': sIds,
          'screens_per_vehicle': target.screensPerVehicle,
          'screens_count': sIds.isNotEmpty ? sIds.length : (grp['screensCount'] as int),
          'vehicles_count': vIds.length,
          'city': target.city,
        });
      }
    }
    return result;
  }

  // ==========================================================
  // STEP 6: FINAL SUBMIT & API PAYLOAD CREATION
  // ==========================================================
  Future<List<Map<String, dynamic>>> _uploadItemsForAd(List<CreativeItemModel> items) async {
    final List<Map<String, dynamic>> uploaded = [];
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final dur = item.durationSec.clamp(1, 300);
      if (item.localPath != null && item.localPath!.isNotEmpty) {
        final isVideo = item.type == 'Video';
        final res = isVideo
            ? await _service.uploadVideoFile(item.localPath!)
            : await _service.uploadCreativeFile(item.localPath!);
        if (!res.success || res.data == null) {
          throw Exception(res.message ?? 'file_upload_failed'.tr);
        }
        final fileUrl = res.data!['fileUrl'] ?? res.data!['url'] ?? res.data!['file_url'];
        if (fileUrl == null || fileUrl.toString().trim().isEmpty) {
          throw Exception('file_upload_failed'.tr);
        }
        uploaded.add({
          'file_url': fileUrl.toString(),
          'media_type': isVideo ? 'video' : (item.type == 'PDF' ? 'pdf' : 'image'),
          'resolution': item.resolution,
          'duration_sec': dur,
          'file_size': item.size,
          if (res.data!['checksum'] != null) 'checksum': res.data!['checksum'],
          'sequence_order': i + 1,
          'display_duration_sec': dur,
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
      // 1. Upload local files per advertisement (video -> /uploads/video, image/pdf -> /uploads)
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

      // 2. Build target / geofence payloads
      final isGeo = deliveryMode.value == 'geofence';
      final List<Map<String, dynamic>> targetsPayload = isGeo ? <Map<String, dynamic>>[] : _buildFleetScopedTargets();

      // 3. Build payment breakdown payload (matching Web CreateCampaignPage.jsx)
      double cgst = 0;
      double sgst = 0;
      double igst = 0;
      double cess = 0;
      for (final it in breakdownItems) {
        if (it.key == 'GST_CGST') {
          cgst += it.amount;
        } else if (it.key == 'GST_SGST') {
          sgst += it.amount;
        } else if (it.key == 'GST_IGST') {
          igst += it.amount;
        } else if (it.key == 'GST_CESS') {
          cess += it.amount;
        }
      }
      final itemizedWithBase = <Map<String, dynamic>>[
        if (baseAmountNum > 0)
          {
            'id': 'base_airtime',
            'key': 'FEE_AIRTIME_BROADCAST',
            'label': 'fee_airtime_playback'.tr,
            'type': 'charge',
            'amount': baseAmountNum,
          },
        ...breakdownItems.map((it) => it.toJson()),
      ];
      final breakdownPayload = {
        'currency': 'INR',
        'baseAmount': baseAmountNum,
        'charges': totalCharges,
        'taxes': totalTaxes,
        'discounts': totalDiscounts,
        'subtotal': subtotalNet,
        'taxableAmount': subtotalNet,
        'cgst': cgst,
        'sgst': sgst,
        'igst': igst,
        'cess': cess,
        'gstAmount': totalTaxes,
        'totalAmount': finalTotalAmount,
        'finalTotal': finalTotalAmount,
        'items': itemizedWithBase,
      };

      // 4. Build slots payload for inventory route collision prevention
      final slotsPayload = isGeo
          ? null
          : targetsPayload.where((rt) => rt['route_id'] != null).expand((rt) {
              final base = {
                'routeId': rt['route_id'],
                'startDate': DateFormat('yyyy-MM-dd').format(startDate.value),
                'endDate': DateFormat('yyyy-MM-dd').format(endDate.value),
                'startTime': dailySlotStart.value,
                'endTime': dailySlotEnd.value,
                'activeDays': selectedDays.toList(),
              };
              final sIds = rt['screen_ids'] as List? ?? const [];
              final vIds = rt['vehicle_ids'] as List? ?? const [];
              if (sIds.isNotEmpty) {
                return sIds.map((sid) => {...base, 'screenId': sid});
              }
              if (vIds.isNotEmpty) {
                return vIds.map((vid) => {...base, 'vehicleId': vid});
              }
              return [base];
            }).toList();

      final startStr = DateFormat('yyyy-MM-dd').format(startDate.value);
      final endStr = DateFormat('yyyy-MM-dd').format(endDate.value);

      final allGeofences = adConfigs
          .expand((ad) => ad.geofences.map((g) => g.toJson()))
          .toList();

      final payload = <String, dynamic>{
        'delivery_mode': deliveryMode.value,
        if (isGeo) 'geofences': allGeofences,
        'title': nameController.text.trim(),
        if (brandNameController.text.trim().isNotEmpty) 'brand_name': brandNameController.text.trim(),
        'campaign_type': selectedCampaignType.value,
        'owner_type': 'advertiser',
        'type': 'commercial_ad',
        'description': descriptionController.text.trim(),
        'objective': selectedObjective.value,
        'category': selectedCategory.value,
        'client_name': clientNameController.text.trim(),
        'client_company': clientCompanyController.text.trim(),
        'client_phone': clientPhoneController.text.trim(),
        'client_email': clientEmailController.text.trim(),
        'client_address': clientAddressController.text.trim(),
        'client_city': clientCityController.text.trim(),
        'client_state': clientStateController.text.trim(),
        'client_pincode': clientPincodeController.text.trim(),
        'client_latitude': clientLatitude.value,
        'client_longitude': clientLongitude.value,
        'targeting_mode': 'Geofence',
        'placement': advertisementConfigurations.isNotEmpty
            ? advertisementConfigurations.first['screen_position']
            : 'Rear Screen',
        'slot_type': slotType.value,
        'slotType': slotType.value,
        'advertisement_configurations': advertisementConfigurations,
        'advertisements': advertisementConfigurations,
        'timezone': timezone.value,
        'start_date': startStr,
        'startDate': startStr,
        'end_date': endStr,
        'endDate': endStr,
        'duration_days': durationDaysNumber,
        'durationDays': durationDaysNumber,
        'budget': finalTotalAmount,
        'budget_type': budgetType.value,
        'payment_breakdown': breakdownPayload,
        'paymentBreakdown': breakdownPayload,
        'qr_code': qrCodeId.value,
        'qr_redirect_url': qrRedirectUrlController.text.trim(),
        if (mediaUrl != null) 'media_url': mediaUrl,
        'media_type': mediaType,
        'media': scopedMedia.isNotEmpty ? scopedMedia : uploadedMedia,
        'media_assets': scopedMedia.isNotEmpty ? scopedMedia : uploadedMedia,
        'frequency': repeatFrequency.value,
        'active_days': selectedDays.toList(),
        'activeDays': selectedDays.toList(),
        'broadcast_start_time': dailySlotStart.value,
        'broadcastStartTime': dailySlotStart.value,
        'broadcast_end_time': dailySlotEnd.value,
        'broadcastEndTime': dailySlotEnd.value,
        'targets': targetsPayload,
        if (slotsPayload != null && slotsPayload.isNotEmpty) 'slots': slotsPayload,
      };

      if (isEditMode.value && editingCampaignId.value.isNotEmpty) {
        final res = await _service.updateCampaign(editingCampaignId.value, payload);
        if (res.success) {
          createdCampaign.value = res.data;
          await StorageService.to.clearCampaignDraft();
          hasSavedDraft.value = false;
          draftSavedAt.value = '';
          draftInfo.value = null;
          Get.back(result: res.data ?? true);
          Get.snackbar('success'.tr, 'campaign_updated_success'.tr,
              backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
        } else {
          final isConflict = res.statusCode == 409;
          final errMsg = _formatApiError(res, 'campaign_update_failed'.tr);
          if (isConflict) {
            slotConflict.value = true;
            slotAvailable.value = false;
            slotConflictMessage.value = errMsg;
          }
          Get.snackbar(
            isConflict ? 'slot_conflict_detected'.tr : 'update_failed'.tr,
            errMsg,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
        }
      } else {
        final res = await _service.createCampaign(payload);
        if (res.success) {
          createdCampaign.value = res.data;
          isSubmitted.value = true;
          await StorageService.to.clearCampaignDraft();
          hasSavedDraft.value = false;
          draftSavedAt.value = '';
          draftInfo.value = null;
        } else {
          final isConflict = res.statusCode == 409;
          final errMsg = _formatApiError(res, 'campaign_create_failed'.tr);
          if (isConflict) {
            slotConflict.value = true;
            slotAvailable.value = false;
            slotConflictMessage.value = errMsg;
          }
          Get.snackbar(
            isConflict ? 'slot_conflict_detected'.tr : 'ticket_failed_title'.tr,
            errMsg,
            backgroundColor: const Color(0xFFEF4444),
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
        }
      }
    } catch (e) {
      Get.snackbar('error_title'.tr, '${'error_unexpected'.tr}: $e',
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
  // DRAFT PERSISTENCE (SAVE / RESTORE / DISCARD)
  // ==========================================================
  void checkSavedDraft() {
    if (isEditMode.value) return;
    try {
      final draft = StorageService.to.getCampaignDraft();
      if (draft != null) {
        hasSavedDraft.value = true;
        final savedAtRaw = draft['savedAt'] as String?;
        String formattedTime = draft['savedTimeFormatted'] as String? ?? '';
        if (formattedTime.isEmpty && savedAtRaw != null) {
          try {
            final dt = DateTime.parse(savedAtRaw);
            formattedTime = DateFormat('hh:mm a').format(dt);
          } catch (_) {}
        }
        draftSavedAt.value = formattedTime;
        draftInfo.value = {
          'name': (draft['name'] != null && draft['name'].toString().trim().isNotEmpty)
              ? draft['name'].toString().trim()
              : 'step_campaign_info'.tr,
          'savedTime': formattedTime,
          'step': draft['savedStep'] ?? 1,
        };
      } else {
        hasSavedDraft.value = false;
        draftSavedAt.value = '';
        draftInfo.value = null;
      }
    } catch (_) {
      hasSavedDraft.value = false;
    }
  }

  Future<void> saveDraft({bool silent = false}) async {
    if (isSubmitting.value) return;
    try {
      final now = DateTime.now();
      final timeStr = DateFormat('hh:mm a').format(now);

      final draftPayload = <String, dynamic>{
        // Step 1: Info & Client Details
        'name': nameController.text.trim(),
        'brandName': brandNameController.text.trim(),
        'description': descriptionController.text.trim(),
        'selectedCampaignType': selectedCampaignType.value,
        'selectedObjective': selectedObjective.value,
        'selectedCategory': selectedCategory.value,
        'clientName': clientNameController.text.trim(),
        'clientCompany': clientCompanyController.text.trim(),
        'clientPhone': clientPhoneController.text.trim(),
        'clientEmail': clientEmailController.text.trim(),
        'clientSearch': clientSearchController.text.trim(),
        'clientAddress': clientAddressController.text.trim(),
        'clientCity': clientCityController.text.trim(),
        'clientState': clientStateController.text.trim(),
        'clientPincode': clientPincodeController.text.trim(),
        'clientCountry': clientCountry.value,
        'clientLatitude': clientLatitude.value,
        'clientLongitude': clientLongitude.value,
        'clientPlaceId': clientPlaceId.value,

        // Step 2: Creative Assets
        'selectedCreativeType': selectedCreativeType.value,
        'videoUrl': videoUrlController.text.trim(),
        'creativeItems': creativeItems.map((c) => {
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

        // Step 3: Delivery Mode & Geofence / Transit Inventory
        'deliveryMode': deliveryMode.value,
        'geofences': geofences.map((g) => g.toJson()).toList(),
        'selectedTargets': selectedTargets.map((t) => {
          'fleetId': t.fleetId,
          'fleetName': t.fleetName,
          'organizationId': t.organizationId,
          'routeId': t.routeId,
          'routeName': t.routeName,
          'routeCode': t.routeCode,
          'city': t.city,
          'vehicleIds': t.vehicleIds,
          'screenIds': t.screenIds,
          'vehicleCount': t.vehicleCount,
          'totalScreens': t.totalScreens,
          'screensPerVehicle': t.screensPerVehicle,
        }).toList(),

        // Step 4: Schedule
        'selectedDurationPreset': selectedDurationPreset.value,
        'startDate': startDate.value.toIso8601String(),
        'startTimeHour': startTime.value.hour,
        'startTimeMinute': startTime.value.minute,
        'endDate': endDate.value.toIso8601String(),
        'endTimeHour': endTime.value.hour,
        'endTimeMinute': endTime.value.minute,
        'repeatFrequency': repeatFrequency.value,
        'selectedDays': selectedDays.toList(),
        'dailySlotStart': dailySlotStart.value,
        'dailySlotEnd': dailySlotEnd.value,
        'selectedTimeSlotPreset': selectedTimeSlotPreset.value,
        'timezone': timezone.value,

        // Step 5: Budget & QR Code
        'budgetType': budgetType.value,
        'baseAirtimeAmount': baseAmountController.text.trim(),
        'breakdownItems': breakdownItems.map((b) => {
          'id': b.id,
          'key': b.key,
          'label': b.label,
          'type': b.type,
          'amount': b.amount,
        }).toList(),
        'qrCodeId': qrCodeId.value,
        'qrRedirectUrl': qrRedirectUrlController.text.trim(),

        // Meta
        'savedStep': currentStep.value,
        'savedAt': now.toIso8601String(),
        'savedTimeFormatted': timeStr,
      };

      await StorageService.to.saveCampaignDraft(draftPayload);

      hasSavedDraft.value = true;
      draftSavedAt.value = timeStr;
      final campaignTitle = nameController.text.trim().isNotEmpty
          ? nameController.text.trim()
          : 'step_campaign_info'.tr;
      draftInfo.value = {
        'name': campaignTitle,
        'savedTime': timeStr,
        'step': currentStep.value,
      };

      if (!silent) {
        Get.snackbar(
          'saved_badge'.tr,
          'draft_saved_success'.trParams({
            'name': campaignTitle,
            'step': currentStep.value.toString(),
            'total': totalSteps.toString(),
          }),
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      Get.snackbar(
        'alert_title'.tr,
        'failed_to_save_draft'.tr,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  void restoreDraft() {
    if (isSubmitting.value) return;
    try {
      final draft = StorageService.to.getCampaignDraft();
      if (draft == null) {
        Get.snackbar(
          'alert_title'.tr,
          'no_saved_draft_found'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
        return;
      }

      // Step 1: Info & Client Details
      if (draft['name'] != null) nameController.text = draft['name'].toString();
      if (draft['brandName'] != null) brandNameController.text = draft['brandName'].toString();
      if (draft['description'] != null) descriptionController.text = draft['description'].toString();
      if (draft['selectedCampaignType'] != null && campaignTypes.contains(draft['selectedCampaignType'])) {
        selectedCampaignType.value = draft['selectedCampaignType'].toString();
      }
      if (draft['selectedObjective'] != null && objectives.contains(draft['selectedObjective'])) {
        selectedObjective.value = draft['selectedObjective'].toString();
      }
      if (draft['selectedCategory'] != null && categories.contains(draft['selectedCategory'])) {
        selectedCategory.value = draft['selectedCategory'].toString();
      }
      if (draft['clientName'] != null) clientNameController.text = draft['clientName'].toString();
      if (draft['clientCompany'] != null) clientCompanyController.text = draft['clientCompany'].toString();
      if (draft['clientPhone'] != null) clientPhoneController.text = draft['clientPhone'].toString();
      if (draft['clientEmail'] != null) clientEmailController.text = draft['clientEmail'].toString();
      if (draft['clientSearch'] != null) clientSearchController.text = draft['clientSearch'].toString();
      if (draft['clientAddress'] != null) clientAddressController.text = draft['clientAddress'].toString();
      if (draft['clientCity'] != null) clientCityController.text = draft['clientCity'].toString();
      if (draft['clientState'] != null) clientStateController.text = draft['clientState'].toString();
      if (draft['clientPincode'] != null) clientPincodeController.text = draft['clientPincode'].toString();
      if (draft['clientCountry'] != null) clientCountry.value = draft['clientCountry'].toString();
      if (draft['clientLatitude'] != null) clientLatitude.value = (draft['clientLatitude'] as num).toDouble();
      if (draft['clientLongitude'] != null) clientLongitude.value = (draft['clientLongitude'] as num).toDouble();
      if (draft['clientPlaceId'] != null) clientPlaceId.value = draft['clientPlaceId'].toString();

      // Step 2: Creative Assets
      if (draft['selectedCreativeType'] != null) {
        selectedCreativeType.value = draft['selectedCreativeType'].toString();
      }
      if (draft['videoUrl'] != null) {
        videoUrlController.text = draft['videoUrl'].toString();
        _handleVideoUrlChanged(videoUrlController.text.trim());
      }
      if (draft['creativeItems'] is List) {
        creativeItems.clear();
        for (final c in draft['creativeItems'] as List) {
          if (c is Map) {
            creativeItems.add(
              CreativeItemModel(
                id: c['id']?.toString() ?? 'restored_${DateTime.now().millisecondsSinceEpoch}',
                name: c['name']?.toString() ?? 'creative_asset'.tr,
                type: c['type']?.toString() ?? 'Video',
                size: c['size']?.toString() ?? '0 MB',
                resolution: c['resolution']?.toString() ?? '1920x1080',
                durationSec: (c['durationSec'] as num?)?.toInt() ?? 15,
                localPath: c['localPath']?.toString(),
                videoUrl: c['videoUrl']?.toString(),
                previewUrl: c['previewUrl']?.toString(),
              ),
            );
          }
        }
      }

      // Step 3: Delivery Mode, Geofences & Transit Inventory
      if (draft['geofences'] is List) {
        geofences.assignAll(
          (draft['geofences'] as List)
              .whereType<Map>()
              .map((g) => CampaignGeofenceModel.fromJson(Map<String, dynamic>.from(g))),
        );
      } else if (draft['geofence'] is Map) {
        geofences.assignAll([
          CampaignGeofenceModel.fromJson(Map<String, dynamic>.from(draft['geofence'] as Map)),
        ]);
      }

      if (draft['selectedTargets'] is List) {
        selectedTargets.clear();
        for (final t in draft['selectedTargets'] as List) {
          if (t is Map) {
            selectedTargets.add(
              SelectedTargetModel(
                fleetId: (t['fleetId'] as num?)?.toInt() ?? (t['fleet_id'] as num?)?.toInt() ?? 0,
                fleetName: t['fleetName']?.toString() ?? t['fleet_name']?.toString() ?? '',
                organizationId: (t['organizationId'] as num?)?.toInt(),
                routeId: (t['routeId'] as num?)?.toInt() ?? (t['route_id'] as num?)?.toInt() ?? 0,
                routeName: t['routeName']?.toString() ?? t['route_name']?.toString() ?? '',
                routeCode: t['routeCode']?.toString() ?? t['route_code']?.toString() ?? '',
                city: t['city']?.toString() ?? 'transit_network_fallback'.tr,
                vehicleIds: (t['vehicleIds'] as List?)?.map((e) => (e as num).toInt()).toList() ??
                    (t['vehicle_ids'] as List?)?.map((e) => (e as num).toInt()).toList() ?? [],
                screenIds: (t['screenIds'] as List?)?.map((e) => (e as num).toInt()).toList() ??
                    (t['screen_ids'] as List?)?.map((e) => (e as num).toInt()).toList() ?? [],
                vehicleCount: (t['vehicleCount'] as num?)?.toInt() ?? (t['vehicles_count'] as num?)?.toInt() ?? 0,
                totalScreens: (t['totalScreens'] as num?)?.toInt() ?? (t['screens_count'] as num?)?.toInt() ?? 0,
                screensPerVehicle: (t['screensPerVehicle'] as num?)?.toInt() ?? (t['screens_per_vehicle'] as num?)?.toInt() ?? 1,
              ),
            );
          }
        }
      }
      deliveryMode.value = draft['deliveryMode']?.toString() ??
          (selectedTargets.isNotEmpty ? 'inventory' : 'geofence');

      // Step 4: Schedule
      if (draft['selectedDurationPreset'] != null) {
        selectedDurationPreset.value = (draft['selectedDurationPreset'] as num).toInt();
      }
      if (draft['startDate'] != null) {
        try {
          startDate.value = DateTime.parse(draft['startDate'].toString());
        } catch (_) {}
      }
      if (draft['endDate'] != null) {
        try {
          endDate.value = DateTime.parse(draft['endDate'].toString());
        } catch (_) {}
      }
      if (draft['startTimeHour'] != null && draft['startTimeMinute'] != null) {
        startTime.value = TimeOfDay(
          hour: (draft['startTimeHour'] as num).toInt(),
          minute: (draft['startTimeMinute'] as num).toInt(),
        );
      }
      if (draft['endTimeHour'] != null && draft['endTimeMinute'] != null) {
        endTime.value = TimeOfDay(
          hour: (draft['endTimeHour'] as num).toInt(),
          minute: (draft['endTimeMinute'] as num).toInt(),
        );
      }
      if (draft['repeatFrequency'] != null) {
        repeatFrequency.value = draft['repeatFrequency'].toString();
      }
      if (draft['selectedDays'] is List) {
        selectedDays.assignAll((draft['selectedDays'] as List).map((e) => e.toString()));
      }
      if (draft['dailySlotStart'] != null) {
        dailySlotStart.value = draft['dailySlotStart'].toString();
      }
      if (draft['dailySlotEnd'] != null) {
        dailySlotEnd.value = draft['dailySlotEnd'].toString();
      }
      if (draft['selectedTimeSlotPreset'] != null) {
        selectedTimeSlotPreset.value = draft['selectedTimeSlotPreset'].toString();
      }
      if (draft['timezone'] != null) {
        timezone.value = draft['timezone'].toString();
      }

      // Step 5: Budget & QR Code
      if (draft['budgetType'] != null) {
        budgetType.value = draft['budgetType'].toString();
      }
      if (draft['baseAirtimeAmount'] != null) {
        baseAmountController.text = draft['baseAirtimeAmount'].toString();
      }
      if (draft['breakdownItems'] is List) {
        breakdownItems.clear();
        for (final b in draft['breakdownItems'] as List) {
          if (b is Map) {
            breakdownItems.add(
              BreakdownItemModel(
                id: b['id']?.toString() ?? 'item_${DateTime.now().millisecondsSinceEpoch}',
                key: b['key']?.toString() ?? 'CUSTOM',
                label: b['label']?.toString() ?? b['description']?.toString() ?? '',
                type: b['type']?.toString() ?? 'charge',
                amount: (b['amount'] as num?)?.toDouble() ?? 0.0,
              ),
            );
          }
        }
      }
      if (draft['qrCodeId'] != null && draft['qrCodeId'].toString().isNotEmpty) {
        qrCodeId.value = draft['qrCodeId'].toString();
      }
      if (draft['qrRedirectUrl'] != null) {
        qrRedirectUrlController.text = draft['qrRedirectUrl'].toString();
      }

      // Jump to saved step
      final savedStep = (draft['savedStep'] as num?)?.toInt() ?? 1;
      if (savedStep >= 1 && savedStep <= totalSteps) {
        currentStep.value = savedStep;
      }

      final campaignTitle = nameController.text.trim().isNotEmpty
          ? nameController.text.trim()
          : 'step_campaign_info'.tr;

      Get.snackbar(
        'restore_draft_btn'.tr,
        'draft_restored_success'.trParams({
          'name': campaignTitle,
          'step': currentStep.value.toString(),
        }),
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.snackbar(
        'alert_title'.tr,
        'failed_to_restore_draft'.tr,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  Future<void> discardDraft() async {
    if (isSubmitting.value) return;
    try {
      await StorageService.to.clearCampaignDraft();
      hasSavedDraft.value = false;
      draftSavedAt.value = '';
      draftInfo.value = null;

      Get.snackbar(
        'discard_btn'.tr,
        'saved_draft_discarded'.tr,
        backgroundColor: const Color(0xFF6B7280),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 2),
      );
    } catch (_) {
      Get.snackbar(
        'alert_title'.tr,
        'failed_to_save_draft'.tr,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }

  void resetForm() {
    currentStep.value = 1;
    isSubmitted.value = false;
    createdCampaign.value = null;
    nameController.clear();
    brandNameController.clear();
    descriptionController.clear();
    clientNameController.clear();
    clientCompanyController.clear();
    clientPhoneController.clear();
    clientEmailController.clear();
    clientSearchController.clear();
    clientAddressController.clear();
    clientCityController.clear();
    clientStateController.clear();
    clientPincodeController.clear();
    clientLatitude.value = null;
    clientLongitude.value = null;
    creativeItems.clear();
    videoUrlController.clear();
    selectedTargets.clear();
    geofences.clear();
    deliveryMode.value = 'geofence';
    slotConflict.value = false;
    slotAvailable.value = true;
    slotConflictMessage.value = '';
    slotCheckError.value = '';
    bookedSlots.clear();
    baseAmountController.text = '0';
    breakdownItems.clear();
    generateQrCode();
    checkSavedDraft();
  }
}
