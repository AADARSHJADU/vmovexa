import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/models/government_models.dart';

class OperationalShiftDef {
  final String value;
  final String label;
  final String start;
  final String end;
  final bool endsNextDay;

  const OperationalShiftDef({
    required this.value,
    required this.label,
    required this.start,
    required this.end,
    this.endsNextDay = false,
  });

  String get displayLabel => '$label ($start–$end)';

  String get localizedLabel {
    switch (value) {
      case 'full_transit':
        return 'shift_full_transit'.tr;
      case 'morning':
        return 'morning_shift'.tr;
      case 'evening':
        return 'evening_shift'.tr;
      case 'night':
        return 'night_shift'.tr;
      case 'all_day':
        return 'shift_all_day_24h'.tr;
      default:
        return label;
    }
  }

  String get localizedDisplayLabel =>
      value == 'all_day' ? localizedLabel : '$localizedLabel ($start–$end)';
}

class AdvertiserAdConfig {
  static const List<String> allDays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  static String localizedDay(String day) {
    switch (day) {
      case 'Sun':
        return 'day_sun'.tr;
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
      default:
        return day;
    }
  }

  static String localizedScreenPosition(String pos) {
    switch (pos.trim().toLowerCase()) {
      case 'front':
        return 'screen_pos_front'.tr;
      case 'left':
        return 'screen_pos_left'.tr;
      case 'right':
        return 'screen_pos_right'.tr;
      case 'rear':
        return 'screen_pos_rear'.tr;
      case 'emergency':
        return 'screen_pos_emergency'.tr;
      default:
        return pos.toUpperCase();
    }
  }

  static String localizedPriority(String priority) {
    switch (priority.trim().toLowerCase()) {
      case 'low':
        return 'priority_low_short'.tr;
      case 'high':
        return 'priority_high_short'.tr;
      case 'normal':
      default:
        return 'priority_normal_short'.tr;
    }
  }

  static const List<OperationalShiftDef> operationalShifts = [
    OperationalShiftDef(value: 'full_transit', label: 'Full Transit', start: '05:00', end: '23:30'),
    OperationalShiftDef(value: 'morning', label: 'Morning Shift', start: '06:00', end: '14:00'),
    OperationalShiftDef(value: 'evening', label: 'Evening Shift', start: '14:00', end: '22:00'),
    OperationalShiftDef(value: 'night', label: 'Night Shift', start: '22:00', end: '06:00', endsNextDay: true),
    OperationalShiftDef(value: 'all_day', label: 'All day (00:00–23:59)', start: '00:00', end: '23:59'),
  ];

  final String id;
  final TextEditingController nameController;
  final TextEditingController radiusController;
  final TextEditingController latController;
  final TextEditingController lngController;
  final TextEditingController rotationWeightController;
  final TextEditingController youtubeUrlController;

  final RxList<String> selectedScreens = <String>[].obs;
  final RxList<Map<String, dynamic>> mediaItems = <Map<String, dynamic>>[].obs;
  final RxList<CreativeItemModel> creativeItems = <CreativeItemModel>[].obs;
  final RxString selectedCreativeType = 'All'.obs;
  final RxInt selectedPreviewIndex = 0.obs;
  final RxString detectedYtId = ''.obs;
  final RxString ytThumbnailUrl = ''.obs;
  final RxList<GovGeofenceModel> geofences = <GovGeofenceModel>[].obs;

  final RxBool isLoadingPreview = false.obs;
  final RxInt eligibleVehicles = 0.obs;
  final RxInt eligibleScreens = 0.obs;

  // Schedule mode: 'slot' (Exact time slot) | 'shift' (Operational shift)
  final RxString scheduleType = 'slot'.obs;
  final RxString shift = 'morning'.obs;
  final RxString slotStart = '08:00'.obs;
  final RxString slotEnd = '22:00'.obs;
  final Rx<DateTime> startDate = DateTime.now().add(const Duration(days: 1)).obs;
  final Rx<DateTime> endDate = DateTime.now().add(const Duration(days: 14)).obs;
  final RxList<String> selectedDays = <String>['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].obs;

  final RxString priority = 'normal'.obs;
  final RxInt rotationWeight = 1.obs;
  final RxString fallbackBehavior = 'pause'.obs; // 'pause' | 'default'

  // Live availability status: 'incomplete' | 'checking' | 'available' | 'conflict' | 'error'
  final RxString availabilityStatus = 'incomplete'.obs;
  final RxString availabilityMessage = 'ad_availability_incomplete_msg'.tr.obs;

  AdvertiserAdConfig({
    required this.id,
    String initialName = '',
  })  : nameController = TextEditingController(text: initialName),
        radiusController = TextEditingController(text: '5'),
        latController = TextEditingController(),
        lngController = TextEditingController(),
        rotationWeightController = TextEditingController(text: '1'),
        youtubeUrlController = TextEditingController() {
    youtubeUrlController.addListener(_onYoutubeUrlChanged);
  }

  void _onYoutubeUrlChanged() {
    final url = youtubeUrlController.text.trim();
    if (url.isEmpty) {
      detectedYtId.value = '';
      ytThumbnailUrl.value = '';
      return;
    }
    final regExp = RegExp(
      r'(?:https?:\/\/)?(?:www\.)?(?:youtube\.com\/(?:[^\/\n\s]+\/\S+\/|(?:v|e(?:mbed)?|shorts)\/|\S*?[?&]v=)|youtu\.be\/)([a-zA-Z0-9_-]{11})',
      caseSensitive: false,
    );
    final ytId = regExp.firstMatch(url)?.group(1);
    if (ytId != null && ytId.isNotEmpty) {
      detectedYtId.value = ytId;
      ytThumbnailUrl.value = 'https://img.youtube.com/vi/$ytId/hqdefault.jpg';
    } else {
      detectedYtId.value = '';
      ytThumbnailUrl.value = '';
    }
  }

  /// Hydrate an editable [AdvertiserAdConfig] from a saved [CampaignAdConfigModel].
  factory AdvertiserAdConfig.fromCampaignAdConfig(CampaignAdConfigModel cfg) {
    final ad = AdvertiserAdConfig(
      id: cfg.clientReference.isNotEmpty ? cfg.clientReference : cfg.id,
      initialName: cfg.name,
    );
    final screens = cfg.screenPositions.isNotEmpty
        ? cfg.screenPositions
        : <String>[cfg.screenPosition];
    ad.selectedScreens.assignAll(
      screens.where((s) => ['front', 'left', 'right', 'rear'].contains(s)).toList(),
    );

    ad.geofences.assignAll(
      cfg.geofences.map(
        (g) => GovGeofenceModel(
          label: g.label,
          address: g.address,
          latitude: g.latitude,
          longitude: g.longitude,
          radiusM: g.radiusM,
        ),
      ),
    );

    ad.scheduleType.value = cfg.scheduleType == 'shift' ? 'shift' : 'slot';
    if (cfg.operationalShift != null && cfg.operationalShift!.isNotEmpty) {
      const shiftMap = {
        'morning_peak': 'morning',
        'evening_peak': 'evening',
        'night_shuttle': 'night',
        'regular_day': 'full_transit',
      };
      final mapped = shiftMap[cfg.operationalShift!] ?? cfg.operationalShift!;
      if (operationalShifts.any((s) => s.value == mapped)) {
        ad.shift.value = mapped;
      }
    }
    if (cfg.startTime.isNotEmpty) ad.slotStart.value = cfg.startTime;
    if (cfg.endTime.isNotEmpty) ad.slotEnd.value = cfg.endTime;

    final parsedStart = DateTime.tryParse(cfg.startDate);
    if (parsedStart != null) ad.startDate.value = parsedStart;
    final parsedEnd = DateTime.tryParse(cfg.endDate);
    if (parsedEnd != null) ad.endDate.value = parsedEnd;
    if (cfg.activeDays.isNotEmpty) ad.selectedDays.assignAll(cfg.activeDays);

    final prio = cfg.priority.toLowerCase();
    ad.priority.value = ['low', 'normal', 'high'].contains(prio) ? prio : 'normal';
    ad.rotationWeight.value = cfg.rotationWeight.clamp(1, 10);
    ad.rotationWeightController.text = ad.rotationWeight.value.toString();
    ad.fallbackBehavior.value = cfg.fallbackBehavior == 'default' ? 'default' : 'pause';

    for (int i = 0; i < cfg.media.length; i++) {
      final m = cfg.media[i];
      final rawUrl = (m.fileUrl ?? '').trim();
      if (rawUrl.isEmpty) continue;
      final rawMt = (m.mediaType ?? '').toLowerCase();
      final itemType = rawMt.contains('video')
          ? 'Video'
          : (rawMt == 'pdf' ? 'PDF' : (rawMt == 'url' ? 'URL' : 'Image'));
      ad.creativeItems.add(
        CreativeItemModel(
          id: 'media_${ad.id}_${i + 1}',
          name: m.displayName,
          previewUrl: rawUrl,
          videoUrl: itemType == 'URL' ? rawUrl : null,
          type: itemType,
          resolution: m.resolution ?? '1920x1080',
          durationSec: m.displayDurationSec ?? m.durationSec ?? cfg.displayDurationSec,
          size: m.fileSize ?? 'attached_status_label'.tr,
          checksum: m.checksum,
        ),
      );
    }
    return ad;
  }

  OperationalShiftDef get selectedShiftDef => operationalShifts.firstWhere(
        (s) => s.value == shift.value,
        orElse: () => operationalShifts[1],
      );

  String get effectiveStart => scheduleType.value == 'shift' ? selectedShiftDef.start : slotStart.value;
  String get effectiveEnd => scheduleType.value == 'shift' ? selectedShiftDef.end : slotEnd.value;
  bool get endsNextDay => scheduleType.value == 'shift' && selectedShiftDef.endsNextDay;

  String get effectiveAirtimeDisplay {
    final base = '$effectiveStart–$effectiveEnd';
    return endsNextDay ? '$base (+1 day)' : base;
  }

  String get localizedEffectiveAirtimeDisplay {
    final base = '$effectiveStart–$effectiveEnd';
    return endsNextDay ? '$base (${'plus_one_day_suffix'.tr})' : base;
  }

  void dispose() {
    youtubeUrlController.removeListener(_onYoutubeUrlChanged);
    nameController.dispose();
    radiusController.dispose();
    latController.dispose();
    lngController.dispose();
    rotationWeightController.dispose();
    youtubeUrlController.dispose();
  }

  Map<String, dynamic> toConfigJson({required int sequenceOrder, int displayDurationSec = 15}) {
    final startStr = DateFormat('yyyy-MM-dd').format(startDate.value);
    final endStr = DateFormat('yyyy-MM-dd').format(endDate.value);
    final primaryScreen = selectedScreens.isNotEmpty ? selectedScreens.first : 'rear';
    return {
      'client_reference': id,
      'media_client_reference': id,
      'name': nameController.text.trim(),
      'sequence_order': sequenceOrder,
      'screen_position': primaryScreen,
      'screen_positions': selectedScreens.toList(),
      'geofences': geofences.map((g) => g.toJson()).toList(),
      'schedule_type': scheduleType.value,
      if (scheduleType.value == 'shift') 'operational_shift': shift.value,
      'ends_next_day': endsNextDay,
      'starts_on': startStr,
      'ends_on': endStr,
      'start_date': startStr,
      'end_date': endStr,
      'active_days': selectedDays.toList(),
      'broadcast_start_time': effectiveStart,
      'broadcast_end_time': effectiveEnd,
      'display_duration_sec': displayDurationSec,
      'priority': priority.value,
      'rotation_weight': rotationWeight.value.clamp(1, 10),
      'fallback_behavior': fallbackBehavior.value,
      'is_enabled': true,
    };
  }
}
