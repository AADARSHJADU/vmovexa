import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

List<String> _parseStringList(dynamic raw) {
  if (raw == null) return const [];
  if (raw is List) return raw.map((e) => e.toString()).toList();
  if (raw is String && raw.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.map((e) => e.toString()).toList();
    } catch (_) {
      return raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
  }
  return const [];
}

List<int> _parseIntList(dynamic raw) {
  if (raw == null) return const [];
  if (raw is List) {
    return raw.map((e) => int.tryParse(e.toString()) ?? 0).where((e) => e > 0).toList();
  }
  if (raw is String && raw.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => int.tryParse(e.toString()) ?? 0).where((e) => e > 0).toList();
      }
    } catch (_) {
      return raw.split(',').map((e) => int.tryParse(e.trim()) ?? 0).where((e) => e > 0).toList();
    }
  }
  return const [];
}

/// Represents a media asset inside a campaign payload
class CampaignMediaAsset {
  final dynamic id;
  final String? name;
  final String? clientReference;
  final String? campaignAdId;
  final String? screenPosition;
  final String? fileUrl;
  final String? mediaType;
  final String? resolution;
  final int? durationSec;
  final String? fileSize;
  final String? checksum;
  final int? sequenceOrder;
  final int? displayDurationSec;
  final bool isEnabled;

  CampaignMediaAsset({
    this.id,
    this.name,
    this.clientReference,
    this.campaignAdId,
    this.screenPosition,
    this.fileUrl,
    this.mediaType,
    this.resolution,
    this.durationSec,
    this.fileSize,
    this.checksum,
    this.sequenceOrder,
    this.displayDurationSec,
    this.isEnabled = true,
  });

  factory CampaignMediaAsset.fromJson(Map<String, dynamic> json) {
    final en = json['isEnabled'] ?? json['is_enabled'];
    final bool parsedEnabled = en == true || en == 1 || en == '1' || en == 'true' || en == null;
    final rawUrl = json['fileUrl'] ??
        json['file_url'] ??
        json['mediaUrl'] ??
        json['media_url'] ??
        json['url'] ??
        json['filePath'] ??
        json['file_path'] ??
        json['previewUrl'];

    return CampaignMediaAsset(
      id: json['id'],
      name: json['name']?.toString(),
      clientReference: (json['clientReference'] ?? json['client_reference'])?.toString(),
      campaignAdId: (json['campaignAdId'] ?? json['campaign_ad_id'])?.toString(),
      screenPosition: (json['screenPosition'] ?? json['screen_position'])?.toString(),
      fileUrl: rawUrl?.toString(),
      mediaType: (json['mediaType'] ?? json['media_type'] ?? json['type'])?.toString(),
      resolution: json['resolution']?.toString(),
      durationSec: int.tryParse(json['durationSec']?.toString() ?? json['duration_sec']?.toString() ?? ''),
      fileSize: (json['fileSize'] ?? json['file_size'] ?? json['size'])?.toString(),
      checksum: json['checksum']?.toString(),
      sequenceOrder: int.tryParse(json['sequenceOrder']?.toString() ?? json['sequence_order']?.toString() ?? ''),
      displayDurationSec: int.tryParse(json['displayDurationSec']?.toString() ?? json['display_duration_sec']?.toString() ?? ''),
      isEnabled: parsedEnabled,
    );
  }

  String get displayName {
    if (name != null && name!.trim().isNotEmpty) return name!.trim();
    final url = fileUrl ?? '';
    if (url.isNotEmpty) {
      final seg = url.split('/').last.split('?').first;
      if (seg.isNotEmpty) return seg;
    }
    return 'creative_fallback_name'.tr;
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (clientReference != null) 'clientReference': clientReference,
      if (campaignAdId != null) 'campaignAdId': campaignAdId,
      if (screenPosition != null) 'screenPosition': screenPosition,
      if (fileUrl != null) 'fileUrl': fileUrl,
      if (mediaType != null) 'mediaType': mediaType,
      if (resolution != null) 'resolution': resolution,
      if (durationSec != null) 'durationSec': durationSec,
      if (fileSize != null) 'fileSize': fileSize,
      if (checksum != null) 'checksum': checksum,
      if (sequenceOrder != null) 'sequenceOrder': sequenceOrder,
      if (displayDurationSec != null) 'displayDurationSec': displayDurationSec,
      'isEnabled': isEnabled,
    };
  }
}

/// Independent Screen Advertisement Configuration (Option C / Multi-Screen)
class CampaignAdConfigModel {
  final String id;
  final String clientReference;
  final String name;
  final int sequenceOrder;
  final String screenPosition;
  final List<String> screenPositions;
  final List<CampaignMediaAsset> media;
  final List<CampaignGeofenceModel> geofences;
  final String scheduleType; // 'slot' | 'shift'
  final String? operationalShift;
  final bool endsNextDay;
  final String startDate;
  final String endDate;
  final List<String> activeDays;
  final String startTime;
  final String endTime;
  final int displayDurationSec;
  final String priority;
  final int rotationWeight;
  final String fallbackBehavior;
  final String availabilityStatus;
  final String availabilityMessage;
  final bool availabilityConflict;
  final bool isEnabled;
  final bool isLegacy;

  CampaignAdConfigModel({
    required this.id,
    required this.clientReference,
    required this.name,
    this.sequenceOrder = 1,
    this.screenPosition = 'rear',
    this.screenPositions = const ['rear'],
    this.media = const [],
    this.geofences = const [],
    this.scheduleType = 'slot',
    this.operationalShift,
    this.endsNextDay = false,
    this.startDate = '',
    this.endDate = '',
    this.activeDays = const [],
    this.startTime = '08:00',
    this.endTime = '22:00',
    this.displayDurationSec = 15,
    this.priority = 'normal',
    this.rotationWeight = 1,
    this.fallbackBehavior = 'pause',
    this.availabilityStatus = 'unknown',
    this.availabilityMessage = 'Availability is checked again before dispatch.',
    this.availabilityConflict = false,
    this.isEnabled = true,
    this.isLegacy = false,
  });

  static String _normScreen(dynamic val) {
    return (val ?? 'rear')
        .toString()
        .toLowerCase()
        .replaceAll('_side', '')
        .replaceAll('_screen', '')
        .replaceAll(' screen', '')
        .trim();
  }

  static String _shiftForUi(String? val, String startTime, String endTime) {
    if (val == 'regular_day' && startTime == '00:00' && endTime == '23:59') {
      return 'all_day';
    }
    const map = {
      'morning_peak': 'morning',
      'evening_peak': 'evening',
      'night_shuttle': 'night',
      'regular_day': 'full_transit',
      'all_day': 'all_day',
    };
    return map[val] ?? val ?? 'morning';
  }

  String get shiftDisplayLabel {
    switch (operationalShift) {
      case 'morning':
        return 'morning_shift'.tr;
      case 'evening':
        return 'evening_shift'.tr;
      case 'night':
        return 'night_shift'.tr;
      case 'full_transit':
        return 'shift_full_transit'.tr;
      case 'all_day':
        return 'shift_all_day_24h'.tr;
      default:
        return operationalShift ?? 'shift_fallback_label'.tr;
    }
  }

  String get screensDisplayLabel {
    final list = screenPositions.isNotEmpty ? screenPositions : [screenPosition];
    final joined = list.map((p) {
      switch (p) {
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
          return p;
      }
    }).join(', ');
    return '$joined ${'screen_word_suffix'.tr}';
  }

  String get screensNamesLabel {
    final list = screenPositions.isNotEmpty ? screenPositions : [screenPosition];
    return list.map((p) {
      switch (p) {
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
          return p;
      }
    }).join(', ');
  }

  String get scheduleSummaryText {
    final suffix = endsNextDay ? ' (${'plus_one_day_suffix'.tr})' : '';
    final hasWindow = startTime.isNotEmpty || endTime.isNotEmpty;
    final windowText = '${startTime.isNotEmpty ? startTime : '-'}–${endTime.isNotEmpty ? endTime : '-'}';
    if (scheduleType == 'shift') {
      return hasWindow ? '$shiftDisplayLabel · $windowText$suffix' : shiftDisplayLabel;
    }
    return hasWindow ? '${'exact_slot_label'.tr} · $windowText' : 'exact_slot_label'.tr;
  }

  factory CampaignAdConfigModel.fromRaw(
    Map<String, dynamic> raw, {
    required List<CampaignMediaAsset> campaignMedia,
    required int index,
    required Map<String, dynamic> campaignJson,
  }) {
    final bool isLegacyFlag = raw['isLegacy'] == true;
    final campaignId = (campaignJson['id'] ?? campaignJson['code'] ?? 'campaign').toString();
    final clientRef = (raw['client_reference'] ??
            raw['clientReference'] ??
            raw['id'] ??
            'legacy-$campaignId-${index + 1}')
        .toString();
    final mediaRef = (raw['media_client_reference'] ??
            raw['mediaClientReference'] ??
            clientRef)
        .toString();

    final List<CampaignMediaAsset> nestedMedia = [];
    dynamic rawNestedMedia = raw['media'];
    if (rawNestedMedia is String && rawNestedMedia.trim().isNotEmpty) {
      try {
        rawNestedMedia = jsonDecode(rawNestedMedia);
      } catch (_) {}
    }
    if (rawNestedMedia is List) {
      for (final m in rawNestedMedia) {
        if (m is Map) {
          nestedMedia.add(CampaignMediaAsset.fromJson(Map<String, dynamic>.from(m)));
        }
      }
    }

    List<CampaignMediaAsset> associatedMedia = nestedMedia.isNotEmpty
        ? nestedMedia
        : campaignMedia.where((item) {
            final matchAdId = raw['id'] != null &&
                item.campaignAdId != null &&
                item.campaignAdId == raw['id'].toString();
            final matchRef = item.clientReference != null && item.clientReference == mediaRef;
            return matchAdId || matchRef;
          }).toList();

    if (isLegacyFlag && associatedMedia.isEmpty && campaignMedia.isNotEmpty && index < campaignMedia.length) {
      associatedMedia = [campaignMedia[index]];
    }
    associatedMedia.sort((a, b) => (a.sequenceOrder ?? 0).compareTo(b.sequenceOrder ?? 0));

    final rawStartTime = (raw['broadcast_start_time'] ??
            raw['slotStart'] ??
            (isLegacyFlag ? (campaignJson['broadcast_start_time'] ?? campaignJson['broadcastStartTime'] ?? '08:00') : ''))
        .toString();
    final rawEndTime = (raw['broadcast_end_time'] ??
            raw['slotEnd'] ??
            (isLegacyFlag ? (campaignJson['broadcast_end_time'] ?? campaignJson['broadcastEndTime'] ?? '22:00') : ''))
        .toString();
    final startTime = rawStartTime.length >= 5 ? rawStartTime.substring(0, 5) : rawStartTime;
    final endTime = rawEndTime.length >= 5 ? rawEndTime.substring(0, 5) : rawEndTime;

    final rawPos = _normScreen(raw['screen_position'] ?? raw['screenPosition'] ?? (isLegacyFlag ? campaignJson['placement'] : null) ?? 'rear');
    final cleanPos = ['front', 'left', 'right', 'rear', 'emergency'].contains(rawPos) ? rawPos : 'rear';

    final List<String> parsedPositions = [];
    dynamic rawPosList = raw['screen_positions'] ?? raw['screenPositions'];
    if (rawPosList is String && rawPosList.trim().isNotEmpty) {
      try {
        rawPosList = jsonDecode(rawPosList);
      } catch (_) {}
    }
    if (rawPosList is List) {
      for (final p in rawPosList) {
        final norm = _normScreen(p);
        if (norm.isNotEmpty && !parsedPositions.contains(norm)) parsedPositions.add(norm);
      }
    }
    if (parsedPositions.isEmpty) parsedPositions.add(cleanPos);

    final List<CampaignGeofenceModel> parsedGeofences = [];
    dynamic rawFences = isLegacyFlag ? (raw['geofences'] ?? campaignJson['geofences']) : raw['geofences'];
    if (rawFences is String && rawFences.trim().isNotEmpty) {
      try {
        rawFences = jsonDecode(rawFences);
      } catch (_) {}
    }
    if (rawFences is List) {
      for (final g in rawFences) {
        if (g is Map) {
          parsedGeofences.add(CampaignGeofenceModel.fromJson(Map<String, dynamic>.from(g)));
        }
      }
    }

    dynamic rawDays = isLegacyFlag
        ? (raw['active_days'] ?? raw['selectedDays'] ?? campaignJson['active_days'] ?? campaignJson['activeDays'])
        : (raw['active_days'] ?? raw['selectedDays']);
    if (rawDays is String && rawDays.trim().isNotEmpty) {
      try {
        rawDays = jsonDecode(rawDays);
      } catch (_) {}
    }
    final List<String> parsedDays = [];
    if (rawDays is List) {
      for (final d in rawDays) {
        if (d != null && d.toString().trim().isNotEmpty) parsedDays.add(d.toString().trim());
      }
    }

    final rawStartDt = (raw['start_date'] ??
            raw['starts_on'] ??
            raw['startDate'] ??
            (isLegacyFlag ? (campaignJson['start_date'] ?? campaignJson['startDate']) : null) ??
            '')
        .toString();
    final rawEndDt = (raw['end_date'] ??
            raw['ends_on'] ??
            raw['endDate'] ??
            (isLegacyFlag ? (campaignJson['end_date'] ?? campaignJson['endDate']) : null) ??
            '')
        .toString();

    final avail = raw['availability'] is Map ? Map<String, dynamic>.from(raw['availability'] as Map) : null;
    final rawShift = (raw['operational_shift'] ?? raw['shift'])?.toString();
    final schedType = (raw['schedule_type'] ?? raw['scheduleMode'] ?? 'slot').toString();
    final rawEn = raw['is_enabled'] ?? raw['isEnabled'];
    final bool parsedEnabled = rawEn == null ? true : (rawEn == true || rawEn == 1 || rawEn == '1' || rawEn == 'true');
    final bool computedEndsNextDay = (raw['ends_next_day'] ?? raw['endsNextDay']) == true ||
        (startTime.isNotEmpty && endTime.isNotEmpty && endTime.compareTo(startTime) <= 0);

    return CampaignAdConfigModel(
      id: (raw['id'] ?? clientRef).toString(),
      clientReference: clientRef,
      name: (raw['name']?.toString().trim().isNotEmpty == true)
          ? raw['name'].toString().trim()
          : (associatedMedia.isNotEmpty
              ? associatedMedia.first.displayName
              : 'advertisement_numbered'.trParams({'num': '${index + 1}'})),
      sequenceOrder: int.tryParse((raw['sequence_order'] ?? raw['sequenceOrder'] ?? index + 1).toString()) ?? (index + 1),
      screenPosition: cleanPos,
      screenPositions: parsedPositions,
      media: associatedMedia,
      geofences: parsedGeofences,
      scheduleType: schedType,
      operationalShift: schedType == 'shift' ? _shiftForUi(rawShift, startTime, endTime) : rawShift,
      endsNextDay: computedEndsNextDay,
      startDate: rawStartDt.length >= 10 ? rawStartDt.substring(0, 10) : rawStartDt,
      endDate: rawEndDt.length >= 10 ? rawEndDt.substring(0, 10) : rawEndDt,
      activeDays: parsedDays,
      startTime: startTime,
      endTime: endTime,
      displayDurationSec: int.tryParse((raw['display_duration_sec'] ?? raw['displayDurationSec'] ?? (associatedMedia.isNotEmpty ? associatedMedia.first.displayDurationSec : null) ?? 15).toString()) ?? 15,
      priority: (raw['priority'] ?? 'normal').toString(),
      rotationWeight: int.tryParse((raw['rotation_weight'] ?? raw['rotationWeight'] ?? 1).toString()) ?? 1,
      fallbackBehavior: (raw['fallback_behavior'] ?? raw['fallbackBehavior'] ?? 'pause').toString(),
      availabilityStatus: (avail?['status'] ?? raw['availability_status'] ?? 'unknown').toString(),
      availabilityMessage: (avail?['message'] ?? raw['availability_message'] ?? 'ad_availability_dispatch_msg'.tr).toString(),
      availabilityConflict: (avail?['conflict'] ?? raw['availability_conflict']) == true,
      isEnabled: parsedEnabled,
      isLegacy: isLegacyFlag,
    );
  }

  /// Parses independent advertisement configurations (with optional legacy campaign fallback).
  static List<CampaignAdConfigModel> parseListFromCampaignJson(
    Map<String, dynamic> json, {
    List<CampaignMediaAsset>? mediaAssets,
    List<CampaignGeofenceModel>? campaignGeofences,
    bool includeLegacyFallback = false,
  }) {
    final List<CampaignMediaAsset> resolvedMedia = mediaAssets ?? [];
    if (mediaAssets == null) {
      dynamic rawMedia = json['media'] ?? json['media_assets'] ?? json['creatives'];
      if (rawMedia is String && rawMedia.trim().isNotEmpty) {
        try {
          rawMedia = jsonDecode(rawMedia);
        } catch (_) {}
      }
      if (rawMedia is List) {
        for (final m in rawMedia) {
          if (m is Map) {
            resolvedMedia.add(CampaignMediaAsset.fromJson(Map<String, dynamic>.from(m)));
          }
        }
      }
    }

    final List<CampaignGeofenceModel> resolvedGeofences = campaignGeofences ?? [];
    if (campaignGeofences == null) {
      dynamic rawGeo = json['geofences'];
      if (rawGeo is String && rawGeo.trim().isNotEmpty) {
        try {
          rawGeo = jsonDecode(rawGeo);
        } catch (_) {}
      }
      if (rawGeo is List) {
        for (final g in rawGeo) {
          if (g is Map) {
            resolvedGeofences.add(CampaignGeofenceModel.fromJson(Map<String, dynamic>.from(g)));
          }
        }
      }
    }

    dynamic rawConfigs = json['advertisementConfigurations'] ??
        json['advertisement_configurations'] ??
        json['advertisements'];
    if (rawConfigs is String && rawConfigs.trim().isNotEmpty) {
      try {
        rawConfigs = jsonDecode(rawConfigs);
      } catch (_) {}
    }

    final List<CampaignAdConfigModel> result = [];
    if (rawConfigs is List && rawConfigs.isNotEmpty) {
      for (int i = 0; i < rawConfigs.length; i++) {
        final item = rawConfigs[i];
        if (item is Map) {
          result.add(
            CampaignAdConfigModel.fromRaw(
              Map<String, dynamic>.from(item),
              campaignMedia: resolvedMedia,
              index: i,
              campaignJson: json,
            ),
          );
        }
      }
      result.sort((a, b) => a.sequenceOrder.compareTo(b.sequenceOrder));
      return result;
    }

    final fallbackMediaUrl = (json['mediaUrl'] ?? json['media_url'] ?? json['videoUrl'] ?? json['video_url'])?.toString();
    final effectiveMedia = List<CampaignMediaAsset>.from(resolvedMedia);
    if (effectiveMedia.isEmpty && fallbackMediaUrl != null && fallbackMediaUrl.trim().isNotEmpty) {
      effectiveMedia.add(
        CampaignMediaAsset(
          fileUrl: fallbackMediaUrl.trim(),
          mediaType: (json['mediaType'] ?? json['media_type'] ?? json['contentType'] ?? json['content_type'] ?? 'image').toString(),
          displayDurationSec: int.tryParse((json['durationPerPlaySec'] ?? json['duration_per_play_sec'] ?? 15).toString()),
        ),
      );
    }

    if (!includeLegacyFallback ||
        (effectiveMedia.isEmpty && json['placement'] == null && resolvedGeofences.isEmpty)) {
      return const [];
    }

    final legacyId = 'legacy-${json['id'] ?? json['code'] ?? 'campaign'}';
    return [
      CampaignAdConfigModel.fromRaw(
        {
          'id': legacyId,
          'client_reference': legacyId,
          'name': json['title'] ?? json['name'] ?? 'legacy_campaign_content'.tr,
          'screen_position': json['placement'],
          'geofences': json['geofences'],
          'active_days': json['active_days'] ?? json['activeDays'],
          'isLegacy': true,
        },
        campaignMedia: effectiveMedia,
        index: 0,
        campaignJson: json,
      ),
    ];
  }
}

/// Represents a slot scheduling specification for a campaign
class CampaignSlotConfig {
  final int? routeId;
  final int? vehicleId;
  final int? screenId;
  final String? startDate;
  final String? endDate;
  final String? startTime;
  final String? endTime;
  final List<String> activeDays;

  CampaignSlotConfig({
    this.routeId,
    this.vehicleId,
    this.screenId,
    this.startDate,
    this.endDate,
    this.startTime,
    this.endTime,
    this.activeDays = const [],
  });

  factory CampaignSlotConfig.fromJson(Map<String, dynamic> json) {
    return CampaignSlotConfig(
      routeId: int.tryParse(json['routeId']?.toString() ?? json['route_id']?.toString() ?? ''),
      vehicleId: int.tryParse(json['vehicleId']?.toString() ?? json['vehicle_id']?.toString() ?? ''),
      screenId: int.tryParse(json['screenId']?.toString() ?? json['screen_id']?.toString() ?? ''),
      startDate: json['startDate']?.toString() ?? json['start_date']?.toString(),
      endDate: json['endDate']?.toString() ?? json['end_date']?.toString(),
      startTime: json['startTime']?.toString() ?? json['start_time']?.toString(),
      endTime: json['endTime']?.toString() ?? json['end_time']?.toString(),
      activeDays: _parseStringList(json['activeDays'] ?? json['active_days']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (routeId != null) 'routeId': routeId,
      if (vehicleId != null) 'vehicleId': vehicleId,
      if (screenId != null) 'screenId': screenId,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (startTime != null) 'startTime': startTime,
      if (endTime != null) 'endTime': endTime,
      if (activeDays.isNotEmpty) 'activeDays': activeDays,
    };
  }
}

/// Represents target fleet/screens for a campaign
class CampaignTarget {
  final int? organizationId;
  final String? fleetName;
  final int? fleetId;
  final String? city;
  final String? displayType;
  final int screensCount;
  final int vehiclesCount;
  final int screensPerVehicle;
  final int? routeId;
  final String? routeName;
  final String? routeCode;
  final List<int> vehicleIds;
  final List<int> screenIds;
  final List<dynamic> vehicles;
  final List<dynamic> screens;

  CampaignTarget({
    this.organizationId,
    this.fleetName,
    this.fleetId,
    this.city,
    this.displayType,
    this.screensCount = 0,
    this.vehiclesCount = 0,
    this.screensPerVehicle = 1,
    this.routeId,
    this.routeName,
    this.routeCode,
    this.vehicleIds = const [],
    this.screenIds = const [],
    this.vehicles = const [],
    this.screens = const [],
  });

  factory CampaignTarget.fromJson(Map<String, dynamic> json) {
    final routeObj = json['route'] is Map ? Map<String, dynamic>.from(json['route']) : null;
    return CampaignTarget(
      organizationId: int.tryParse(json['organizationId']?.toString() ?? json['organization_id']?.toString() ?? ''),
      fleetName: json['fleetName']?.toString() ?? json['fleet_name']?.toString(),
      fleetId: int.tryParse(json['fleetId']?.toString() ?? json['fleet_id']?.toString() ?? ''),
      city: json['city']?.toString() ?? routeObj?['start_point']?.toString(),
      displayType: json['displayType']?.toString() ?? json['display_type']?.toString(),
      screensCount: int.tryParse(json['screensCount']?.toString() ?? json['screens_count']?.toString() ?? '0') ?? 0,
      vehiclesCount: int.tryParse(json['vehiclesCount']?.toString() ?? json['vehicles_count']?.toString() ?? '0') ?? 0,
      screensPerVehicle: int.tryParse(json['screensPerVehicle']?.toString() ?? json['screens_per_vehicle']?.toString() ?? '1') ?? 1,
      routeId: int.tryParse(json['routeId']?.toString() ?? json['route_id']?.toString() ?? ''),
      routeName: json['routeName']?.toString() ?? json['route_name']?.toString() ?? routeObj?['name']?.toString(),
      routeCode: json['routeCode']?.toString() ?? json['route_code']?.toString() ?? routeObj?['code']?.toString(),
      vehicleIds: _parseIntList(json['vehicleIds'] ?? json['vehicle_ids']),
      screenIds: _parseIntList(json['screenIds'] ?? json['screen_ids']),
      vehicles: json['vehicles'] is List ? List<dynamic>.from(json['vehicles']) : const [],
      screens: json['screens'] is List ? List<dynamic>.from(json['screens']) : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (organizationId != null) 'organizationId': organizationId,
      if (fleetName != null) 'fleet_name': fleetName,
      if (fleetId != null) 'fleet_id': fleetId,
      if (city != null) 'city': city,
      if (displayType != null) 'displayType': displayType,
      'screens_count': screensCount,
      'vehicles_count': vehiclesCount,
      'screens_per_vehicle': screensPerVehicle,
      if (routeId != null) 'route_id': routeId,
      if (vehicleIds.isNotEmpty) 'vehicle_ids': vehicleIds,
      if (screenIds.isNotEmpty) 'screen_ids': screenIds,
    };
  }
}

/// Circular geofence location target for `delivery_mode: "geofence"`
class CampaignGeofenceModel {
  final String label;
  final String address;
  final double? latitude;
  final double? longitude;
  final int radiusM;

  CampaignGeofenceModel({
    this.label = '',
    this.address = '',
    this.latitude,
    this.longitude,
    this.radiusM = 2000,
  });

  bool get isValid {
    if (latitude == null || longitude == null) return false;
    if (!latitude!.isFinite || !longitude!.isFinite) return false;
    if (latitude!.abs() > 90 || longitude!.abs() > 180) return false;
    return radiusM >= 100 && radiusM <= 50000;
  }

  double get radiusKm => radiusM / 1000.0;

  CampaignGeofenceModel copyWith({
    String? label,
    String? address,
    double? latitude,
    bool clearLat = false,
    double? longitude,
    bool clearLng = false,
    int? radiusM,
  }) {
    return CampaignGeofenceModel(
      label: label ?? this.label,
      address: address ?? this.address,
      latitude: clearLat ? null : (latitude ?? this.latitude),
      longitude: clearLng ? null : (longitude ?? this.longitude),
      radiusM: radiusM ?? this.radiusM,
    );
  }

  factory CampaignGeofenceModel.fromJson(Map<String, dynamic> json) {
    return CampaignGeofenceModel(
      label: json['label']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      latitude: double.tryParse((json['latitude'] ?? json['lat'])?.toString() ?? ''),
      longitude: double.tryParse((json['longitude'] ?? json['lng'])?.toString() ?? ''),
      radiusM: int.tryParse((json['radius_m'] ?? json['radiusM'])?.toString() ?? '2000') ?? 2000,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'radius_m': radiusM,
    };
  }
}

/// Delivery readiness & playback summary returned for geofence campaigns
class GeofenceDeliverySummaryModel {
  final int readyDevices;
  final int insideVehicles;
  final int playingDevices;
  final int reportedDevices;
  final int dispatchedDevices;
  final String? asOf;

  GeofenceDeliverySummaryModel({
    this.readyDevices = 0,
    this.insideVehicles = 0,
    this.playingDevices = 0,
    this.reportedDevices = 0,
    this.dispatchedDevices = 0,
    this.asOf,
  });

  factory GeofenceDeliverySummaryModel.fromJson(Map<String, dynamic> json) {
    return GeofenceDeliverySummaryModel(
      readyDevices: int.tryParse(json['ready_devices']?.toString() ?? json['readyDevices']?.toString() ?? '0') ?? 0,
      insideVehicles: int.tryParse(json['inside_vehicles']?.toString() ?? json['insideVehicles']?.toString() ?? '0') ?? 0,
      playingDevices: int.tryParse(json['playing_devices']?.toString() ?? json['playingDevices']?.toString() ?? '0') ?? 0,
      reportedDevices: int.tryParse(json['reported_devices']?.toString() ?? json['reportedDevices']?.toString() ?? '0') ?? 0,
      dispatchedDevices: int.tryParse(json['dispatched_devices']?.toString() ?? json['dispatchedDevices']?.toString() ?? '0') ?? 0,
      asOf: json['as_of']?.toString() ?? json['asOf']?.toString(),
    );
  }
}

/// Live vehicle proximity & state from `targeting/preview` or `campaigns/:id/locations`
class CampaignLocationVehicleModel {
  final int vehicleId;
  final int edgeDeviceId;
  final String busNumber;
  final bool supported;
  final String state; // inside | outside | gps_unavailable
  final double? distanceM;
  final double? lat;
  final double? lng;
  final String? recordedAt;

  CampaignLocationVehicleModel({
    this.vehicleId = 0,
    this.edgeDeviceId = 0,
    this.busNumber = '',
    this.supported = true,
    this.state = 'outside',
    this.distanceM,
    this.lat,
    this.lng,
    this.recordedAt,
  });

  bool get isFreshGps {
    if (lat == null || lng == null || recordedAt == null || recordedAt!.isEmpty) return false;
    final dt = DateTime.tryParse(recordedAt!);
    if (dt == null) return false;
    return DateTime.now().difference(dt).inSeconds.abs() <= 15;
  }

  factory CampaignLocationVehicleModel.fromJson(Map<String, dynamic> json) {
    return CampaignLocationVehicleModel(
      vehicleId: int.tryParse((json['vehicle_id'] ?? json['vehicleId'])?.toString() ?? '0') ?? 0,
      edgeDeviceId: int.tryParse((json['edge_device_id'] ?? json['edgeDeviceId'])?.toString() ?? '0') ?? 0,
      busNumber: (json['bus_number'] ?? json['busNumber'] ?? '').toString(),
      supported: json['supported'] != false,
      state: (json['state'] ?? 'outside').toString(),
      distanceM: double.tryParse((json['distance_m'] ?? json['distanceM'])?.toString() ?? ''),
      lat: double.tryParse((json['lat'] ?? json['latitude'])?.toString() ?? ''),
      lng: double.tryParse((json['lng'] ?? json['longitude'])?.toString() ?? ''),
      recordedAt: (json['recorded_at'] ?? json['recordedAt'])?.toString(),
    );
  }
}

class CampaignLocationCoverageModel {
  final int eligibleDevices;
  final int supportedDevices;
  final int insideVehicles;
  final List<CampaignLocationVehicleModel> vehicles;
  final String? asOf;

  CampaignLocationCoverageModel({
    this.eligibleDevices = 0,
    this.supportedDevices = 0,
    this.insideVehicles = 0,
    this.vehicles = const [],
    this.asOf,
  });

  factory CampaignLocationCoverageModel.fromJson(Map<String, dynamic> json) {
    final vList = json['vehicles'] is List
        ? (json['vehicles'] as List)
            .whereType<Map>()
            .map((e) => CampaignLocationVehicleModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <CampaignLocationVehicleModel>[];

    return CampaignLocationCoverageModel(
      eligibleDevices: int.tryParse((json['eligible_devices'] ?? json['eligibleDevices'])?.toString() ?? '0') ?? 0,
      supportedDevices: int.tryParse((json['supported_devices'] ?? json['supportedDevices'])?.toString() ?? '0') ?? 0,
      insideVehicles: int.tryParse((json['inside_vehicles'] ?? json['insideVehicles'])?.toString() ?? '0') ?? 0,
      vehicles: vList,
      asOf: (json['as_of'] ?? json['asOf'])?.toString(),
    );
  }
}

class GeofenceAvailabilityModel {
  final bool conflict;
  final String message;
  final List<Map<String, dynamic>> booked;

  GeofenceAvailabilityModel({
    this.conflict = false,
    this.message = '',
    this.booked = const [],
  });

  factory GeofenceAvailabilityModel.fromJson(Map<String, dynamic> json) {
    final bookedList = json['booked'] is List
        ? (json['booked'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : <Map<String, dynamic>>[];
    return GeofenceAvailabilityModel(
      conflict: json['conflict'] == true,
      message: (json['message'] ?? '').toString(),
      booked: bookedList,
    );
  }
}

/// Telemetry and engagement performance metrics
class CampaignStats {
  final int impressions;
  final int playbacks;
  final int qrScans;
  final int conversions;
  final int leads;
  final double conversionRate;
  final double spend;
  final double cpm;
  final double ctr;

  CampaignStats({
    this.impressions = 0,
    this.playbacks = 0,
    this.qrScans = 0,
    this.conversions = 0,
    this.leads = 0,
    this.conversionRate = 0.0,
    this.spend = 0.0,
    this.cpm = 0.0,
    this.ctr = 0.0,
  });

  factory CampaignStats.fromJson(Map<String, dynamic> json) {
    return CampaignStats(
      impressions: int.tryParse((json['impressions'] ?? json['impressions_delivered'])?.toString() ?? '0') ?? 0,
      playbacks: int.tryParse((json['playbacks'] ?? json['plays'] ?? json['screens_played'])?.toString() ?? '0') ?? 0,
      qrScans: int.tryParse((json['qrScans'] ?? json['qr_scans'] ?? json['scans'])?.toString() ?? '0') ?? 0,
      conversions: int.tryParse(json['conversions']?.toString() ?? '0') ?? 0,
      leads: int.tryParse(json['leads']?.toString() ?? '0') ?? 0,
      conversionRate: double.tryParse(json['conversionRate']?.toString() ?? json['conversion_rate']?.toString() ?? '0') ?? 0.0,
      spend: double.tryParse(json['spend']?.toString() ?? json['spent']?.toString() ?? '0') ?? 0.0,
      cpm: double.tryParse(json['cpm']?.toString() ?? '0') ?? 0.0,
      ctr: double.tryParse(json['ctr']?.toString() ?? '0') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'impressions': impressions,
      'playbacks': playbacks,
      'qrScans': qrScans,
      'conversions': conversions,
      'leads': leads,
      'conversionRate': conversionRate,
      'spend': spend,
      'cpm': cpm,
      'ctr': ctr,
    };
  }
}

/// Production Campaign Model strictly aligned with application_api_doc schemas
class CampaignModel {
  final String id;
  final String? code;
  final String? title;
  final String? name;
  final String? brandName;
  final String? clientName;
  final String? clientCompany;
  final String? clientEmail;
  final String? clientPhone;
  final String? clientCity;
  final String? clientState;
  final String? clientPincode;
  final String? clientAddress;
  final double? clientLatitude;
  final double? clientLongitude;
  final String? description;
  final String? targetAudience;
  final String ownerType;
  final int? advertiserId;
  final String? category;
  final String? type;
  final String? campaignType;
  final String? objective;
  final String? frequency;
  final String? timezone;
  final String? scheduleStatus;
  final String? nextRunAt;
  final bool autoScheduleEnabled;
  final String deliveryMode; // 'geofence' | 'inventory'
  final List<CampaignGeofenceModel> geofences;
  final GeofenceDeliverySummaryModel? deliverySummary;
  final String? slotType;
  final int? durationPerPlaySec;
  final int? durationDays;
  final double? rawBudget;
  final double? dailyBudget;
  final int? totalPlaysRequested;
  final String? startDate;
  final String? endDate;
  final String? broadcastStartTime;
  final String? broadcastEndTime;
  final List<String> activeDays;
  final String? priority;
  final String status;
  final bool isDraft;
  final String? mediaUrl;
  final String? videoUrl;
  final String? mediaType;
  final String? contentType;
  final List<CampaignMediaAsset> media;
  final List<CampaignAdConfigModel> advertisementConfigurations;
  final CampaignSlotConfig? slot;
  final List<CampaignTarget> targets;
  final String? qrCode;
  final String? qrRedirectUrl;
  final String? promoCode;
  final String? budgetType;
  final String paymentStatus;
  final String? paymentToken;
  final Map<String, dynamic>? payment;
  final bool manualPause;
  final Map<String, dynamic>? paymentBreakdown;
  final CampaignStats? stats;
  final String? createdAt;
  final String? updatedAt;
  final String? verifiedAt;
  final String? approvedAt;
  final String? rejectedAt;
  final String? rejectionReason;
  final String? submittedBy;

  CampaignModel({
    required this.id,
    this.code,
    this.title,
    this.name,
    this.brandName,
    this.clientName,
    this.clientCompany,
    this.clientEmail,
    this.clientPhone,
    this.clientCity,
    this.clientState,
    this.clientPincode,
    this.clientAddress,
    this.clientLatitude,
    this.clientLongitude,
    this.description,
    this.targetAudience,
    this.ownerType = 'advertiser',
    this.advertiserId,
    this.category,
    this.type,
    this.campaignType,
    this.objective,
    this.frequency,
    this.timezone,
    this.scheduleStatus,
    this.nextRunAt,
    this.autoScheduleEnabled = false,
    this.deliveryMode = 'inventory',
    this.geofences = const [],
    this.deliverySummary,
    this.slotType,
    this.durationPerPlaySec,
    this.durationDays,
    double? budget,
    double? rawBudget,
    this.dailyBudget,
    this.totalPlaysRequested,
    this.startDate,
    this.endDate,
    this.broadcastStartTime,
    this.broadcastEndTime,
    this.activeDays = const [],
    this.priority,
    this.status = 'draft',
    this.isDraft = false,
    this.mediaUrl,
    this.videoUrl,
    this.mediaType,
    this.contentType,
    this.media = const [],
    this.advertisementConfigurations = const [],
    this.slot,
    this.targets = const [],
    this.qrCode,
    this.qrRedirectUrl,
    this.promoCode,
    this.budgetType,
    this.paymentStatus = 'unpaid',
    this.paymentToken,
    this.payment,
    this.manualPause = false,
    this.paymentBreakdown,
    this.stats,
    this.createdAt,
    this.updatedAt,
    this.verifiedAt,
    this.approvedAt,
    this.rejectedAt,
    this.rejectionReason,
    this.submittedBy,
  }) : rawBudget = rawBudget ?? budget;

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    List<CampaignMediaAsset> mediaAssets = [];
    final rawMedia = json['media'] ?? json['media_assets'];
    if (rawMedia is List) {
      for (final m in rawMedia) {
        if (m is Map) {
          mediaAssets.add(CampaignMediaAsset.fromJson(Map<String, dynamic>.from(m)));
        }
      }
    }

    CampaignSlotConfig? slotConfig;
    final rawSlot = json['slot'];
    if (rawSlot is Map) {
      slotConfig = CampaignSlotConfig.fromJson(Map<String, dynamic>.from(rawSlot));
    }

    List<CampaignTarget> targetList = [];
    final rawTargets = json['targets'];
    if (rawTargets is List) {
      for (final t in rawTargets) {
        if (t is Map) {
          targetList.add(CampaignTarget.fromJson(Map<String, dynamic>.from(t)));
        }
      }
    }

    CampaignStats? campaignStats;
    final rawStats = json['analytics'] ?? json['stats'];
    if (rawStats is Map) {
      campaignStats = CampaignStats.fromJson(Map<String, dynamic>.from(rawStats));
    } else if (json['impressions'] != null || json['playbacks'] != null || json['impressions_delivered'] != null) {
      campaignStats = CampaignStats.fromJson(json);
    }

    Map<String, dynamic>? paymentBreakdown;
    final rawPb = json['paymentBreakdown'] ?? json['payment_breakdown'];
    if (rawPb is Map) {
      paymentBreakdown = Map<String, dynamic>.from(rawPb);
    } else if (rawPb is String && rawPb.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPb);
        if (decoded is Map) {
          paymentBreakdown = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    final draftVal = json['isDraft'] ?? json['is_draft'];
    final bool parsedDraft = draftVal == true || draftVal == 1 || draftVal == '1' || draftVal == 'true' || json['status'] == 'draft';

    final payStatusVal = json['payment_status'] ?? json['paymentStatus'];
    final manualPauseVal = json['manual_pause'] ?? json['manualPause'];
    final bool parsedManualPause = manualPauseVal == true || manualPauseVal == 1 || manualPauseVal == '1' || manualPauseVal == 'true';
    final autoSchedVal = json['auto_schedule_enabled'] ?? json['autoScheduled'];
    final bool parsedAutoSched = autoSchedVal == true || autoSchedVal == 1 || autoSchedVal == '1' || autoSchedVal == 'true';

    List<CampaignGeofenceModel> parsedGeofences = [];
    final rawGeofences = json['geofences'];
    if (rawGeofences is List) {
      for (final g in rawGeofences) {
        if (g is Map) {
          parsedGeofences.add(CampaignGeofenceModel.fromJson(Map<String, dynamic>.from(g)));
        }
      }
    } else if (rawGeofences is String && rawGeofences.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawGeofences);
        if (decoded is List) {
          for (final g in decoded) {
            if (g is Map) {
              parsedGeofences.add(CampaignGeofenceModel.fromJson(Map<String, dynamic>.from(g)));
            }
          }
        }
      } catch (_) {}
    }

    GeofenceDeliverySummaryModel? parsedDeliverySummary;
    final rawDeliverySummary = json['delivery_summary'] ?? json['deliverySummary'];
    if (rawDeliverySummary is Map) {
      parsedDeliverySummary = GeofenceDeliverySummaryModel.fromJson(Map<String, dynamic>.from(rawDeliverySummary));
    }

    Map<String, dynamic>? parsedPayment;
    if (json['payment'] is Map) {
      parsedPayment = Map<String, dynamic>.from(json['payment'] as Map);
    }

    String? parsedQrCode = json['qrCode']?.toString() ?? json['qr_code']?.toString();
    String? parsedQrRedirect = json['qrRedirectUrl']?.toString() ?? json['qr_redirect_url']?.toString();
    if (json['qrCodes'] is List && (json['qrCodes'] as List).isNotEmpty) {
      final firstQr = (json['qrCodes'] as List).first;
      if (firstQr is Map) {
        parsedQrCode ??= firstQr['code']?.toString();
        parsedQrRedirect ??= firstQr['redirect_url']?.toString();
      }
    }

    final creator = json['creator'] is Map ? Map<String, dynamic>.from(json['creator'] as Map) : null;
    final advObj = json['advertiser'] is Map ? Map<String, dynamic>.from(json['advertiser'] as Map) : null;
    final advUser = advObj != null && advObj['user'] is Map ? Map<String, dynamic>.from(advObj['user'] as Map) : null;
    final createdByUser = json['created_by_user'] is Map ? Map<String, dynamic>.from(json['created_by_user'] as Map) : null;
    final parsedSubmittedBy = creator?['name']?.toString() ??
        creator?['email']?.toString() ??
        advUser?['email']?.toString() ??
        advUser?['name']?.toString() ??
        createdByUser?['email']?.toString();

    return CampaignModel(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString(),
      title: json['title']?.toString(),
      name: json['name']?.toString(),
      brandName: json['brandName']?.toString() ?? json['brand_name']?.toString(),
      clientName: json['clientName']?.toString() ?? json['client_name']?.toString(),
      clientCompany: json['clientCompany']?.toString() ?? json['client_company']?.toString(),
      clientEmail: json['clientEmail']?.toString() ?? json['client_email']?.toString(),
      clientPhone: json['clientPhone']?.toString() ?? json['client_phone']?.toString(),
      clientCity: json['clientCity']?.toString() ?? json['client_city']?.toString(),
      clientState: json['clientState']?.toString() ?? json['client_state']?.toString(),
      clientPincode: json['clientPincode']?.toString() ?? json['client_pincode']?.toString(),
      clientAddress: json['clientAddress']?.toString() ?? json['client_address']?.toString(),
      clientLatitude: double.tryParse(json['clientLatitude']?.toString() ?? json['client_latitude']?.toString() ?? ''),
      clientLongitude: double.tryParse(json['clientLongitude']?.toString() ?? json['client_longitude']?.toString() ?? ''),
      description: json['description']?.toString(),
      targetAudience: json['targetAudience']?.toString() ?? json['target_audience']?.toString(),
      ownerType: json['ownerType']?.toString() ?? json['owner_type']?.toString() ?? 'advertiser',
      advertiserId: int.tryParse(json['advertiserId']?.toString() ?? json['advertiser_id']?.toString() ?? ''),
      category: json['category']?.toString(),
      type: json['type']?.toString(),
      campaignType: json['campaignType']?.toString() ?? json['campaign_type']?.toString(),
      objective: json['objective']?.toString(),
      frequency: json['frequency']?.toString(),
      timezone: json['timezone']?.toString(),
      scheduleStatus: json['schedule_status']?.toString() ?? json['scheduleStatus']?.toString(),
      nextRunAt: json['next_run_at']?.toString() ?? json['nextRunAt']?.toString(),
      autoScheduleEnabled: parsedAutoSched,
      deliveryMode: json['delivery_mode']?.toString() ?? json['deliveryMode']?.toString() ?? 'inventory',
      geofences: parsedGeofences,
      deliverySummary: parsedDeliverySummary,
      slotType: json['slotType']?.toString() ?? json['slot_type']?.toString(),
      durationPerPlaySec: int.tryParse(json['durationPerPlaySec']?.toString() ?? json['duration_per_play_sec']?.toString() ?? ''),
      durationDays: int.tryParse(json['durationDays']?.toString() ?? json['duration_days']?.toString() ?? ''),
      rawBudget: double.tryParse(json['budget']?.toString() ?? ''),
      dailyBudget: double.tryParse(json['dailyBudget']?.toString() ?? json['daily_budget']?.toString() ?? ''),
      totalPlaysRequested: int.tryParse(json['totalPlaysRequested']?.toString() ?? json['total_plays_requested']?.toString() ?? ''),
      startDate: json['startDate']?.toString() ?? json['start_date']?.toString(),
      endDate: json['endDate']?.toString() ?? json['end_date']?.toString(),
      broadcastStartTime: json['broadcastStartTime']?.toString() ?? json['broadcast_start_time']?.toString(),
      broadcastEndTime: json['broadcastEndTime']?.toString() ?? json['broadcast_end_time']?.toString(),
      activeDays: _parseStringList(json['activeDays'] ?? json['active_days']),
      priority: json['priority']?.toString(),
      status: json['status']?.toString() ?? 'draft',
      isDraft: parsedDraft,
      mediaUrl: json['mediaUrl']?.toString() ?? json['media_url']?.toString(),
      videoUrl: json['videoUrl']?.toString() ?? json['video_url']?.toString(),
      mediaType: json['mediaType']?.toString() ?? json['media_type']?.toString(),
      contentType: json['contentType']?.toString() ?? json['content_type']?.toString(),
      media: mediaAssets,
      advertisementConfigurations: _parseAdConfigurations(json, mediaAssets, parsedGeofences),
      slot: slotConfig,
      targets: targetList,
      qrCode: parsedQrCode,
      qrRedirectUrl: parsedQrRedirect,
      promoCode: json['promoCode']?.toString() ?? json['promo_code']?.toString(),
      budgetType: json['budgetType']?.toString() ?? json['budget_type']?.toString(),
      paymentStatus: payStatusVal?.toString().toLowerCase() ?? 'unpaid',
      paymentToken: json['payment_token']?.toString() ?? json['paymentToken']?.toString(),
      payment: parsedPayment,
      manualPause: parsedManualPause,
      paymentBreakdown: paymentBreakdown,
      stats: campaignStats,
      createdAt: json['createdAt']?.toString() ?? json['created_at']?.toString(),
      updatedAt: json['updatedAt']?.toString() ?? json['updated_at']?.toString(),
      verifiedAt: json['verifiedAt']?.toString() ?? json['verified_at']?.toString(),
      approvedAt: json['approvedAt']?.toString() ?? json['approved_at']?.toString(),
      rejectedAt: json['rejectedAt']?.toString() ?? json['rejected_at']?.toString(),
      rejectionReason: json['rejectionReason']?.toString() ?? json['rejection_reason']?.toString(),
      submittedBy: parsedSubmittedBy,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (code != null) 'code': code,
      if (title != null) 'title': title,
      if (name != null) 'name': name,
      if (brandName != null) 'brandName': brandName,
      if (clientName != null) 'clientName': clientName,
      if (clientCompany != null) 'clientCompany': clientCompany,
      if (clientEmail != null) 'clientEmail': clientEmail,
      if (clientPhone != null) 'clientPhone': clientPhone,
      if (clientCity != null) 'clientCity': clientCity,
      if (clientState != null) 'clientState': clientState,
      if (clientPincode != null) 'clientPincode': clientPincode,
      if (clientAddress != null) 'clientAddress': clientAddress,
      if (clientLatitude != null) 'client_latitude': clientLatitude,
      if (clientLongitude != null) 'client_longitude': clientLongitude,
      if (description != null) 'description': description,
      if (targetAudience != null) 'targetAudience': targetAudience,
      'ownerType': ownerType,
      if (advertiserId != null) 'advertiserId': advertiserId,
      if (category != null) 'category': category,
      if (type != null) 'type': type,
      if (slotType != null) 'slotType': slotType,
      if (durationPerPlaySec != null) 'durationPerPlaySec': durationPerPlaySec,
      if (durationDays != null) 'durationDays': durationDays,
      if (rawBudget != null) 'budget': rawBudget,
      if (dailyBudget != null) 'dailyBudget': dailyBudget,
      if (totalPlaysRequested != null) 'totalPlaysRequested': totalPlaysRequested,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      if (priority != null) 'priority': priority,
      'status': status,
      'isDraft': isDraft,
      if (mediaUrl != null) 'mediaUrl': mediaUrl,
      if (videoUrl != null) 'videoUrl': videoUrl,
      if (mediaType != null) 'mediaType': mediaType,
      if (contentType != null) 'contentType': contentType,
      if (media.isNotEmpty) 'media': media.map((m) => m.toJson()).toList(),
      if (slot != null) 'slot': slot!.toJson(),
      if (targets.isNotEmpty) 'targets': targets.map((t) => t.toJson()).toList(),
      if (qrRedirectUrl != null) 'qrRedirectUrl': qrRedirectUrl,
      if (promoCode != null) 'promoCode': promoCode,
      if (budgetType != null) 'budgetType': budgetType,
      if (paymentBreakdown != null) 'paymentBreakdown': paymentBreakdown,
      if (stats != null) 'analytics': stats!.toJson(),
      if (createdAt != null) 'createdAt': createdAt,
      if (updatedAt != null) 'updatedAt': updatedAt,
    };
  }

  // ==========================================================
  // Display & UI Getters (fully backwards-compatible)
  // ==========================================================

  String get displayTitle {
    if (title != null && title!.trim().isNotEmpty) return title!.trim();
    if (name != null && name!.trim().isNotEmpty) return name!.trim();
    return 'campaign_numbered'.trParams({'id': id});
  }

  String get displayCode {
    if (code != null && code!.isNotEmpty) return code!;
    if (id.isNotEmpty) return id.startsWith('CMP-') ? id : '#$id';
    return 'campaign_code_fallback'.tr;
  }

  String get displayClient {
    if (brandName != null && brandName!.trim().isNotEmpty) return brandName!.trim();
    if (clientCompany != null && clientCompany!.trim().isNotEmpty) return clientCompany!.trim();
    if (clientName != null && clientName!.trim().isNotEmpty) return clientName!.trim();
    return 'commercial_advertiser'.tr;
  }

  String get dateRangeText {
    if (startDate == null && endDate == null) return 'flexible_schedule_label'.tr;
    final s = startDate?.split('T').first ?? '';
    final e = endDate?.split('T').first ?? '';
    if (s.isNotEmpty && e.isNotEmpty) return '$s - $e';
    return s.isNotEmpty
        ? 'from_date_prefix'.trParams({'date': s})
        : 'until_date_prefix'.trParams({'date': e});
  }

  String get formattedBudget {
    if (rawBudget == null) return '—';
    if (rawBudget! >= 100000) return '₹ ${(rawBudget! / 100000).toStringAsFixed(2)}${'unit_lakh_abbr'.tr}';
    return '₹ ${NumberFormat('#,##,##0.##', 'en_IN').format(rawBudget!)}';
  }

  // Compatibility aliases
  String get client => displayClient;
  String get dates => dateRangeText;
  String get budget => formattedBudget;
  double? get numericBudget => rawBudget;
  int get screens => screensCount;
  String get impressions => impressionsCount;
  String get imagePath => thumbnailUrl;
  Color get themeColor => statusColor;

  bool get isGeofence => deliveryMode.toLowerCase() == 'geofence';

  double get effectiveTotalBudget {
    if (paymentBreakdown != null && paymentBreakdown!['totalAmount'] != null) {
      final t = double.tryParse(paymentBreakdown!['totalAmount'].toString());
      if (t != null) return t;
    }
    return rawBudget ?? 0.0;
  }

  double get effectiveBaseBudget {
    if (paymentBreakdown != null && paymentBreakdown!['baseAmount'] != null) {
      final b = double.tryParse(paymentBreakdown!['baseAmount'].toString());
      if (b != null) return b;
    }
    return rawBudget ?? 0.0;
  }

  String formatInrAmount(num amount) {
    return '₹ ${NumberFormat('#,##,##0.##', 'en_IN').format(amount)}';
  }

  static List<CampaignAdConfigModel> _parseAdConfigurations(
    Map<String, dynamic> json,
    List<CampaignMediaAsset> mediaAssets,
    List<CampaignGeofenceModel> campaignGeofences,
  ) {
    return CampaignAdConfigModel.parseListFromCampaignJson(
      json,
      mediaAssets: mediaAssets,
      campaignGeofences: campaignGeofences,
    );
  }

  String get formattedTotalPayable => formatInrAmount(effectiveTotalBudget);

  int get vehiclesCount {
    if (isGeofence) return 0;
    int count = 0;
    for (final t in targets) {
      count += t.vehiclesCount > 0 ? t.vehiclesCount : t.vehicleIds.length;
    }
    return count;
  }

  String get dailySlotStartStr {
    final raw = broadcastStartTime ?? slot?.startTime;
    if (raw != null && raw.trim().length >= 5) return raw.trim().substring(0, 5);
    return '08:00';
  }

  String get dailySlotEndStr {
    final raw = broadcastEndTime ?? slot?.endTime;
    if (raw != null && raw.trim().length >= 5) return raw.trim().substring(0, 5);
    return '22:00';
  }

  int _parseMins(String hhmm) {
    final parts = hhmm.split(':');
    final h = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 0) : 0;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return h * 60 + m;
  }

  int get startMinutes => _parseMins(dailySlotStartStr);

  int get diffMinutes {
    final diff = _parseMins(dailySlotEndStr) - startMinutes;
    return diff > 0 ? diff : 60;
  }

  double get dailyOperatingHours => double.parse((diffMinutes / 60.0).toStringAsFixed(2));

  String get formattedDailyOperatingHours {
    final h = diffMinutes / 60.0;
    return diffMinutes % 60 == 0 ? '${diffMinutes ~/ 60}' : h.toStringAsFixed(1);
  }

  int get actualDurationDays {
    if (durationDays != null && durationDays! > 0) return durationDays!;
    if (startDate != null && endDate != null) {
      final s = DateTime.tryParse(startDate!.split('T').first);
      final e = DateTime.tryParse(endDate!.split('T').first);
      if (s != null && e != null) {
        final diff = e.difference(s).inDays + 1;
        if (diff > 0) return diff;
      }
    }
    return 14;
  }

  List<String> get effectiveActiveDays {
    if (activeDays.isNotEmpty) return activeDays;
    if (slot != null && slot!.activeDays.isNotEmpty) return slot!.activeDays;
    return const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  }

  int get activeBroadcastDaysCount {
    final sStr = startDate?.split('T').first ?? '';
    final eStr = endDate?.split('T').first ?? '';
    final s = DateTime.tryParse(sStr);
    final e = DateTime.tryParse(eStr);
    if (s == null || e == null || e.isBefore(s)) return actualDurationDays;
    final selected = effectiveActiveDays.toSet();
    const dayMap = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    int count = 0;
    var cur = DateTime(s.year, s.month, s.day);
    final end = DateTime(e.year, e.month, e.day);
    int safety = 0;
    while (!cur.isAfter(end) && safety < 1000) {
      if (selected.contains(dayMap[cur.weekday % 7])) count++;
      cur = cur.add(const Duration(days: 1));
      safety++;
    }
    return count > 0 ? count : actualDurationDays;
  }

  double get totalAirtimeHours =>
      double.parse((activeBroadcastDaysCount * dailyOperatingHours).toStringAsFixed(1));

  String get formattedTotalAirtimeHours {
    final v = totalAirtimeHours;
    return v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
  }

  String get effectiveRepeatLabel {
    if (frequency != null && frequency!.trim().isNotEmpty) return frequency!;
    final days = effectiveActiveDays;
    if (days.length == 7) return 'Daily';
    if (days.length == 2 && days.contains('Sat') && days.contains('Sun')) return 'Weekends';
    if (days.length == 5 && !days.contains('Sat') && !days.contains('Sun')) return 'Weekdays';
    return 'Custom';
  }

  int get screensCount {
    if (isGeofence) return 0;
    if (targets.isNotEmpty) {
      int count = 0;
      for (final t in targets) {
        count += t.screensCount;
      }
      return count;
    }
    return 0;
  }

  String get impressionsCount {
    final imp = stats?.impressions ?? 0;
    if (imp >= 1000000) return '${(imp / 1000000).toStringAsFixed(1)}${'unit_m_abbr'.tr}';
    if (imp >= 1000) return '${(imp / 1000).toStringAsFixed(1)}${'unit_k_abbr'.tr}';
    return imp.toString();
  }

  Color get statusColor {
    final s = status.toLowerCase();
    switch (s) {
      case 'live':
      case 'running':
      case 'active':
        return const Color(0xFF10B981); // Emerald Green
      case 'approved':
      case 'verified':
        return const Color(0xFF14B8A6); // Teal
      case 'scheduled':
        return const Color(0xFF3B82F6); // Blue
      case 'pending':
      case 'pending_approval':
      case 'under review':
        return const Color(0xFFF59E0B); // Amber
      case 'paused':
        return const Color(0xFFF97316); // Orange
      case 'completed':
        return const Color(0xFF64748B); // Slate
      case 'rejected':
      case 'suspended':
        return const Color(0xFFEF4444); // Rose / Red
      case 'draft':
      default:
        return const Color(0xFF94A3B8); // Slate Grey
    }
  }

  String get statusLabel {
    final s = status.toLowerCase();
    switch (s) {
      case 'live':
      case 'running':
      case 'active':
        return 'status_running'.tr;
      case 'pending':
      case 'pending_approval':
      case 'under review':
        return 'status_under_review'.tr;
      case 'approved':
      case 'verified':
        return 'status_approved'.tr;
      case 'scheduled':
        return 'status_scheduled'.tr;
      case 'paused':
        return 'status_paused'.tr;
      case 'completed':
        return 'status_completed'.tr;
      case 'rejected':
      case 'suspended':
        return 'status_rejected'.tr;
      case 'draft':
      default:
        return 'status_draft'.tr;
    }
  }

  bool get isLive => status.toLowerCase() == 'live' || status.toUpperCase() == 'RUNNING';
  bool get isPaused => status.toLowerCase() == 'paused' || status.toUpperCase() == 'PAUSED';
  bool get isPending => status.toLowerCase() == 'pending_approval' || status.toLowerCase() == 'pending';
  bool get isApproved => status.toLowerCase() == 'approved';
  bool get isScheduledStatus =>
      status.toLowerCase() == 'scheduled' ||
      (isApproved && (scheduleStatus ?? '').toLowerCase() == 'outside_window');
  bool get isCompleted => status.toLowerCase() == 'completed';
  bool get isDraftStatus => status.toLowerCase() == 'draft' || isDraft;
  bool get isRejected => status.toLowerCase() == 'rejected';
  bool get isPaid => paymentStatus.toLowerCase() == 'paid';

  /// Returns stage bucket according to Lifecycle Engine
  String get stageOf {
    final s = status.toLowerCase();
    if (s == 'approved' && isPaid) return 'paid';
    return s;
  }

  bool get canStart => isPaused || (isApproved && isPaid);
  bool get canPause => isLive;
  bool get canEnd => isLive || isPaused;
  bool get canSubmit => isDraftStatus || isRejected;
  bool get canDelete => isDraftStatus || isPending || isRejected;
  bool get canSharePaymentLink => isApproved && !isPaid;

  String get thumbnailUrl {
    if (mediaUrl != null && mediaUrl!.isNotEmpty) return mediaUrl!;
    if (media.isNotEmpty && media.first.fileUrl != null) return media.first.fileUrl!;
    return '';
  }
}

/// Backward compatibility typedef
typedef AdvertiserCampaign = CampaignModel;

/// Available Fleet Option Model for step 3 in campaign creator
class FleetOptionModel {
  final int id;
  final String name;
  final String? city;
  final int? organizationId;
  final int busCount;
  final int screensCount;
  final int routesCount;
  final List<TransitRouteModel> routes;

  FleetOptionModel({
    required this.id,
    required this.name,
    this.city,
    this.organizationId,
    this.busCount = 0,
    this.screensCount = 0,
    this.routesCount = 0,
    this.routes = const [],
  });

  factory FleetOptionModel.fromJson(Map<String, dynamic> json) {
    List<TransitRouteModel> routesList = [];
    if (json['routes'] is List) {
      routesList = (json['routes'] as List)
          .whereType<Map>()
          .map((r) => TransitRouteModel.fromJson(
                Map<String, dynamic>.from(r),
                fleetId: json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '0') ?? 0),
                fleetName: json['name']?.toString() ?? 'fleet_fallback_name'.tr,
                organizationId: json['organization_id'] ?? json['organizationId'],
              ))
          .toList();
    }

    return FleetOptionModel(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '0') ?? 0),
      name: json['name'] ?? json['fleet_name'] ?? 'fleet_numbered'.trParams({'id': '${json['id']}'}),
      city: json['city'] ?? json['cities'] ?? json['location'],
      organizationId: json['organization_id'] ?? json['organizationId'],
      busCount: json['busCount'] ?? json['bus_count'] ?? json['vehiclesCount'] ?? json['vehicles_count'] ?? 0,
      screensCount: json['screensCount'] ?? json['screens_count'] ?? 0,
      routesCount: json['routesCount'] ?? json['routes_count'] ?? routesList.length,
      routes: routesList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (city != null) 'city': city,
      if (organizationId != null) 'organization_id': organizationId,
      'busCount': busCount,
      'screensCount': screensCount,
      'routesCount': routesCount,
      'routes': routes.map((r) => r.toJson()).toList(),
    };
  }
}

/// Transit Route Model
class TransitRouteModel {
  final int id;
  final String code;
  final String name;
  final String startPoint;
  final String endPoint;
  final String city;
  final int fleetId;
  final String fleetName;
  final int? organizationId;
  final int vehicleCount;
  final int totalScreens;
  final int screensPerVehicle;
  final List<TransitVehicleModel> vehicles;

  TransitRouteModel({
    required this.id,
    required this.code,
    required this.name,
    this.startPoint = '',
    this.endPoint = '',
    this.city = 'Transit Network',
    this.fleetId = 0,
    this.fleetName = '',
    this.organizationId,
    this.vehicleCount = 0,
    this.totalScreens = 0,
    this.screensPerVehicle = 1,
    this.vehicles = const [],
  });

  factory TransitRouteModel.fromJson(Map<String, dynamic> json, {int fleetId = 0, String fleetName = '', int? organizationId}) {
    List<TransitVehicleModel> vList = [];
    if (json['vehicles'] is List) {
      vList = (json['vehicles'] as List)
          .whereType<Map>()
          .map((v) => TransitVehicleModel.fromJson(Map<String, dynamic>.from(v)))
          .toList();
    }

    final int rId = json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '0') ?? 0);
    final int bCount = vList.isNotEmpty ? vList.length : (json['vehicleCount'] ?? json['vehicle_count'] ?? 0);
    final int sCount = vList.isNotEmpty
        ? vList.fold(0, (sum, v) => sum + (v.screens.isNotEmpty ? v.screens.length : v.displaysCount))
        : (json['totalScreens'] ?? json['total_screens'] ?? (bCount * (json['screensPerVehicle'] ?? 1)));

    return TransitRouteModel(
      id: rId,
      code: json['code']?.toString() ?? 'RTE-$rId',
      name: json['name']?.toString() ?? 'route_numbered'.trParams({'id': '$rId'}),
      startPoint: json['startPoint'] ?? json['start_point'] ?? '',
      endPoint: json['endPoint'] ?? json['end_point'] ?? '',
      city: json['city'] ?? json['start_city'] ?? 'transit_network_fallback'.tr,
      fleetId: fleetId != 0 ? fleetId : (json['fleetId'] ?? json['fleet_id'] ?? 0),
      fleetName: fleetName.isNotEmpty ? fleetName : (json['fleetName'] ?? json['fleet_name'] ?? 'transit_fallback'.tr),
      organizationId: organizationId ?? json['organizationId'] ?? json['organization_id'],
      vehicleCount: bCount,
      totalScreens: sCount,
      screensPerVehicle: bCount > 0 ? (sCount / bCount).round() : (json['screensPerVehicle'] ?? 1),
      vehicles: vList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'start_point': startPoint,
      'end_point': endPoint,
      'city': city,
      'fleet_id': fleetId,
      'fleet_name': fleetName,
      if (organizationId != null) 'organization_id': organizationId,
      'vehicle_count': vehicleCount,
      'total_screens': totalScreens,
      'screens_per_vehicle': screensPerVehicle,
      'vehicles': vehicles.map((v) => v.toJson()).toList(),
    };
  }
}

/// Transit Vehicle Model
class TransitVehicleModel {
  final int id;
  final String busNumber;
  final int displaysCount;
  final List<TransitScreenModel> screens;

  TransitVehicleModel({
    required this.id,
    required this.busNumber,
    this.displaysCount = 1,
    this.screens = const [],
  });

  factory TransitVehicleModel.fromJson(Map<String, dynamic> json) {
    List<TransitScreenModel> sList = [];
    if (json['screens'] is List) {
      sList = (json['screens'] as List)
          .whereType<Map>()
          .map((s) => TransitScreenModel.fromJson(Map<String, dynamic>.from(s)))
          .toList();
    }
    return TransitVehicleModel(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '0') ?? 0),
      busNumber: json['busNumber'] ?? json['bus_number'] ?? json['registration_number'] ?? 'bus_numbered'.trParams({'id': '${json['id']}'}),
      displaysCount: json['displaysCount'] ?? json['displays_count'] ?? sList.length,
      screens: sList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bus_number': busNumber,
      'displays_count': displaysCount,
      'screens': screens.map((s) => s.toJson()).toList(),
    };
  }
}

/// Transit Screen Model
class TransitScreenModel {
  final int id;
  final String code;
  final String type;
  final String resolution;
  final String status;

  TransitScreenModel({
    required this.id,
    required this.code,
    this.type = 'Passenger Display',
    this.resolution = '1920x1080',
    this.status = 'active',
  });

  factory TransitScreenModel.fromJson(Map<String, dynamic> json) {
    return TransitScreenModel(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '0') ?? 0),
      code: json['code']?.toString() ?? 'SCR-${json['id']}',
      type: json['type'] ?? json['display_type'] ?? 'passenger_display_fallback'.tr,
      resolution: json['resolution'] ?? '1920x1080',
      status: json['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'type': type,
      'resolution': resolution,
      'status': status,
    };
  }
}

/// Selected Transit Target for Campaign Creator (Route + Vehicle + Screen Level)
class SelectedTargetModel {
  final int fleetId;
  final String fleetName;
  final int? organizationId;
  final int routeId;
  final String routeName;
  final String routeCode;
  final String city;
  final List<int> vehicleIds;
  final List<int> screenIds;
  final int vehicleCount;
  final int totalScreens;
  final int screensPerVehicle;

  SelectedTargetModel({
    required this.fleetId,
    required this.fleetName,
    this.organizationId,
    required this.routeId,
    required this.routeName,
    required this.routeCode,
    this.city = 'Transit Network',
    this.vehicleIds = const [],
    this.screenIds = const [],
    this.vehicleCount = 0,
    this.totalScreens = 0,
    this.screensPerVehicle = 1,
  });

  SelectedTargetModel copyWith({
    List<int>? vehicleIds,
    List<int>? screenIds,
    int? vehicleCount,
    int? totalScreens,
  }) {
    return SelectedTargetModel(
      fleetId: fleetId,
      fleetName: fleetName,
      organizationId: organizationId,
      routeId: routeId,
      routeName: routeName,
      routeCode: routeCode,
      city: city,
      vehicleIds: vehicleIds ?? this.vehicleIds,
      screenIds: screenIds ?? this.screenIds,
      vehicleCount: vehicleCount ?? this.vehicleCount,
      totalScreens: totalScreens ?? this.totalScreens,
      screensPerVehicle: screensPerVehicle,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (organizationId != null) 'organizationId': organizationId,
      'fleet_name': fleetName,
      'fleet_id': fleetId,
      'route_id': routeId,
      'vehicle_ids': vehicleIds,
      'screen_ids': screenIds,
      'screens_per_vehicle': screensPerVehicle,
      'screens_count': totalScreens,
      'vehicles_count': vehicleCount,
      'city': city,
    };
  }
}

/// Dynamic Payment Breakdown Line Item Model
class BreakdownItemModel {
  final String id;
  String key; // e.g. 'GST_CGST', 'FEE_AIRTIME_BROADCAST', 'DISCOUNT_VOLUME', 'CUSTOM'
  String label;
  String type; // 'charge', 'discount', 'tax'
  double amount;

  BreakdownItemModel({
    required this.id,
    this.key = 'CUSTOM',
    required this.label,
    this.type = 'charge',
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'key': key,
      'label': label,
      'type': type,
      'amount': amount,
    };
  }
}

/// Creative Asset Model
class CreativeItemModel {
  final String id;
  final String name;
  final String type; // 'Video', 'Image', 'PDF', 'URL'
  final String size;
  final String resolution;
  final int durationSec;
  final String? localPath;
  final String? videoUrl;
  final String? previewUrl;
  final String? checksum;

  CreativeItemModel({
    required this.id,
    required this.name,
    this.type = 'Video',
    this.size = '',
    this.resolution = '1920x1080',
    this.durationSec = 15,
    this.localPath,
    this.videoUrl,
    this.previewUrl,
    this.checksum,
  });

  Map<String, dynamic> toJson({int? sequenceOrder}) {
    final seq = sequenceOrder ?? 1;
    final dur = durationSec.clamp(1, 300);
    return {
      'file_url': videoUrl ?? previewUrl ?? localPath ?? '',
      'media_type': type == 'Video'
          ? 'video'
          : (type == 'PDF' ? 'pdf' : (type == 'URL' ? 'url' : 'image')),
      'resolution': resolution,
      'duration_sec': dur,
      'file_size': size,
      'display_duration_sec': dur,
      'sequence_order': seq,
      if (checksum != null && checksum!.isNotEmpty) 'checksum': checksum,
      'is_enabled': true,
    };
  }
}

/// Slot Availability check result model (aligned with GET /campaigns/slots/availability)
class SlotAvailabilityModel {
  final bool conflict;
  final bool available;
  final int bookedCount;
  final int conflictCount;
  final int availableScreens;
  final int totalScreens;
  final List<Map<String, dynamic>> booked;
  final String? message;

  SlotAvailabilityModel({
    this.conflict = false,
    this.available = true,
    this.bookedCount = 0,
    this.conflictCount = 0,
    this.availableScreens = 0,
    this.totalScreens = 0,
    this.booked = const [],
    this.message,
  });

  factory SlotAvailabilityModel.fromJson(Map<String, dynamic> json) {
    final bookedList = json['booked'] is List
        ? (json['booked'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : <Map<String, dynamic>>[];
    final parsedBookedCount = int.tryParse((json['bookedCount'] ?? json['booked_count'])?.toString() ?? '') ?? bookedList.length;
    final parsedConflictCount = int.tryParse((json['conflictCount'] ?? json['conflict_count'])?.toString() ?? '') ?? 0;
    final hasConflict = json['conflict'] == true ||
        (json['available'] == false) ||
        parsedConflictCount > 0;

    return SlotAvailabilityModel(
      conflict: hasConflict,
      available: !hasConflict,
      bookedCount: parsedBookedCount,
      conflictCount: parsedConflictCount > 0 ? parsedConflictCount : (hasConflict ? parsedBookedCount : 0),
      availableScreens: int.tryParse((json['availableScreens'] ?? json['available_screens'])?.toString() ?? '0') ?? 0,
      totalScreens: int.tryParse((json['totalScreens'] ?? json['total_screens'])?.toString() ?? '0') ?? 0,
      booked: bookedList,
      message: json['message']?.toString(),
    );
  }
}

/// Campaign Review Model (from QR scans / public feedback)
class CampaignReviewModel {
  final String id;
  final String? campaignId;
  final double rating;
  final String? comment;
  final String? customerName;
  final String? scannedAt;

  CampaignReviewModel({
    required this.id,
    this.campaignId,
    this.rating = 5.0,
    this.comment,
    this.customerName,
    this.scannedAt,
  });

  factory CampaignReviewModel.fromJson(Map<String, dynamic> json) {
    return CampaignReviewModel(
      id: json['id']?.toString() ?? '',
      campaignId: json['campaignId']?.toString() ?? json['campaign_id']?.toString(),
      rating: double.tryParse(json['rating']?.toString() ?? '5.0') ?? 5.0,
      comment: json['comment'] ?? json['review'],
      customerName: json['customerName'] ?? json['customer_name'] ?? json['user_name'] ?? 'viewer_fallback_name'.tr,
      scannedAt: json['scannedAt'] ?? json['scanned_at'] ?? json['createdAt'],
    );
  }
}

/// Comprehensive reviews data structure matching Admin Panel
class CampaignReviewsData {
  final int count;
  final double driverAvg;
  final double busAvg;
  final double serviceAvg;
  final List<CampaignReviewItem> reviews;

  CampaignReviewsData({
    this.count = 0,
    this.driverAvg = 0.0,
    this.busAvg = 0.0,
    this.serviceAvg = 0.0,
    this.reviews = const [],
  });

  factory CampaignReviewsData.fromJson(Map<String, dynamic> json) {
    final avgs = json['averages'] is Map ? Map<String, dynamic>.from(json['averages']) : <String, dynamic>{};
    final list = json['reviews'] is List
        ? (json['reviews'] as List)
            .whereType<Map>()
            .map((r) => CampaignReviewItem.fromJson(Map<String, dynamic>.from(r)))
            .toList()
        : <CampaignReviewItem>[];

    return CampaignReviewsData(
      count: int.tryParse(json['count']?.toString() ?? '0') ?? list.length,
      driverAvg: double.tryParse(avgs['driver']?.toString() ?? '0') ?? 0.0,
      busAvg: double.tryParse(avgs['bus']?.toString() ?? '0') ?? 0.0,
      serviceAvg: double.tryParse(avgs['service']?.toString() ?? '0') ?? 0.0,
      reviews: list,
    );
  }
}

class CampaignReviewItem {
  final String id;
  final String? campaignId;
  final double driverRating;
  final double busRating;
  final double serviceRating;
  final String? comment;
  final String? createdAt;
  final String? busNumber;
  final String? vehicleId;
  final String? edgeBoxId;
  final String? edgeDeviceId;
  final String? driverName;
  final String? driverId;

  CampaignReviewItem({
    required this.id,
    this.campaignId,
    this.driverRating = 5.0,
    this.busRating = 5.0,
    this.serviceRating = 5.0,
    this.comment,
    this.createdAt,
    this.busNumber,
    this.vehicleId,
    this.edgeBoxId,
    this.edgeDeviceId,
    this.driverName,
    this.driverId,
  });

  factory CampaignReviewItem.fromJson(Map<String, dynamic> json) {
    return CampaignReviewItem(
      id: json['id']?.toString() ?? '',
      campaignId: json['campaignId']?.toString() ?? json['campaign_id']?.toString(),
      driverRating: double.tryParse(json['driverRating']?.toString() ?? json['driver_rating']?.toString() ?? '5.0') ?? 5.0,
      busRating: double.tryParse(json['busRating']?.toString() ?? json['bus_rating']?.toString() ?? '5.0') ?? 5.0,
      serviceRating: double.tryParse(json['serviceRating']?.toString() ?? json['service_rating']?.toString() ?? '5.0') ?? 5.0,
      comment: json['comment']?.toString(),
      createdAt: json['createdAt']?.toString() ?? json['created_at']?.toString(),
      busNumber: json['busNumber']?.toString() ?? json['bus_number']?.toString(),
      vehicleId: json['vehicleId']?.toString() ?? json['vehicle_id']?.toString(),
      edgeBoxId: json['edgeBoxId']?.toString() ?? json['edge_box_id']?.toString(),
      edgeDeviceId: json['edgeDeviceId']?.toString() ?? json['edge_device_id']?.toString(),
      driverName: json['driverName']?.toString() ?? json['driver_name']?.toString(),
      driverId: json['driverId']?.toString() ?? json['driver_id']?.toString(),
    );
  }
}

/// Represents a campaign QR enquiry lead (GET /api/v1/campaigns/leads)
class CampaignLeadModel {
  final String id;
  final String? campaignId;
  final String? advertisementId;
  final String? advertisementName;
  final String name;
  final String phone;
  final String? email;
  final String? message;
  final bool contacted;
  final String? createdAtRaw;
  final DateTime? createdAt;
  final String? campaignTitle;
  final String? campaignCode;

  const CampaignLeadModel({
    required this.id,
    this.campaignId,
    this.advertisementId,
    this.advertisementName,
    required this.name,
    required this.phone,
    this.email,
    this.message,
    this.contacted = false,
    this.createdAtRaw,
    this.createdAt,
    this.campaignTitle,
    this.campaignCode,
  });

  factory CampaignLeadModel.fromJson(Map<String, dynamic> json) {
    final campaignMap = json['campaign'] is Map
        ? Map<String, dynamic>.from(json['campaign'] as Map)
        : null;
    final rawCreated = (json['created_at'] ?? json['createdAt'])?.toString();
    final parsedCreated = rawCreated != null && rawCreated.isNotEmpty
        ? DateTime.tryParse(rawCreated)
        : null;

    String? optStr(dynamic v) {
      if (v == null) return null;
      final s = v.toString().trim();
      return s.isEmpty ? null : s;
    }

    bool parseBool(dynamic v) {
      if (v is bool) return v;
      if (v is num) return v != 0;
      if (v is String) {
        final s = v.trim().toLowerCase();
        return s == 'true' || s == '1';
      }
      return false;
    }

    return CampaignLeadModel(
      id: (json['id'] ?? '').toString(),
      campaignId: optStr(json['campaign_id'] ?? json['campaignId'] ?? campaignMap?['id']),
      advertisementId: optStr(json['advertisement_id'] ?? json['advertisementId']),
      advertisementName: optStr(json['advertisement_name'] ?? json['advertisementName']),
      name: optStr(json['name']) ?? '',
      phone: optStr(json['phone']) ?? '',
      email: optStr(json['email']),
      message: optStr(json['message']),
      contacted: parseBool(json['contacted']),
      createdAtRaw: rawCreated,
      createdAt: parsedCreated,
      campaignTitle: optStr(campaignMap?['title'] ?? json['campaign_title'] ?? json['campaignTitle']),
      campaignCode: optStr(campaignMap?['code'] ?? json['campaign_code'] ?? json['campaignCode']),
    );
  }

  CampaignLeadModel copyWith({bool? contacted}) {
    return CampaignLeadModel(
      id: id,
      campaignId: campaignId,
      advertisementId: advertisementId,
      advertisementName: advertisementName,
      name: name,
      phone: phone,
      email: email,
      message: message,
      contacted: contacted ?? this.contacted,
      createdAtRaw: createdAtRaw,
      createdAt: createdAt,
      campaignTitle: campaignTitle,
      campaignCode: campaignCode,
    );
  }
}

/// Paginated response wrapper for campaign leads
class CampaignLeadsPageResult {
  final List<CampaignLeadModel> leads;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final int scanCount;
  final int leadCount;

  const CampaignLeadsPageResult({
    required this.leads,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    this.scanCount = 0,
    this.leadCount = 0,
  });
}

/// Campaign dropdown option returned in `meta.campaigns` of GET /campaigns/leads/summary
class CampaignLeadCampaignOption {
  final String id;
  final String title;
  final String? code;

  const CampaignLeadCampaignOption({
    required this.id,
    required this.title,
    this.code,
  });

  factory CampaignLeadCampaignOption.fromJson(Map<String, dynamic> json) {
    final title = (json['title'] ?? json['name'] ?? json['code'] ?? '').toString().trim();
    final code = json['code']?.toString().trim();
    return CampaignLeadCampaignOption(
      id: (json['id'] ?? '').toString(),
      title: title.isEmpty ? '—' : title,
      code: (code == null || code.isEmpty) ? null : code,
    );
  }
}

/// Per-campaign/advertisement scan & enquiry summary row (GET /campaigns/leads/summary)
class CampaignLeadSummaryRow {
  final String campaignId;
  final String campaignTitle;
  final String? campaignCode;
  final String advertisementId;
  final String advertisementName;
  final int scanCount;
  final int campaignScanCount;
  final int leadCount;
  final String? lastScanAtRaw;
  final DateTime? lastScanAt;

  const CampaignLeadSummaryRow({
    required this.campaignId,
    required this.campaignTitle,
    this.campaignCode,
    required this.advertisementId,
    required this.advertisementName,
    required this.scanCount,
    required this.campaignScanCount,
    required this.leadCount,
    this.lastScanAtRaw,
    this.lastScanAt,
  });

  factory CampaignLeadSummaryRow.fromJson(Map<String, dynamic> json) {
    String extractLabel(dynamic v) {
      if (v == null) return '';
      if (v is String || v is num) return v.toString().trim();
      if (v is Map) {
        return (v['title'] ?? v['name'] ?? v['code'] ?? '').toString().trim();
      }
      return v.toString().trim();
    }

    int parseInt(dynamic v, [int fallback = 0]) =>
        v is int ? v : (int.tryParse(v?.toString() ?? '') ?? fallback);

    final campaignObj = json['campaign'] is Map
        ? Map<String, dynamic>.from(json['campaign'] as Map)
        : null;
    final adObj = json['advertisement'] is Map
        ? Map<String, dynamic>.from(json['advertisement'] as Map)
        : null;

    final cTitle = extractLabel(json['campaign'] ?? json['campaignTitle'] ?? json['campaign_title']);
    final aTitle = extractLabel(json['advertisement'] ?? json['advertisementName'] ?? json['advertisement_name']);
    final cCode = (json['campaignCode'] ?? json['campaign_code'] ?? campaignObj?['code'])?.toString().trim();
    final rawLastScan = (json['lastScanAt'] ?? json['last_scan_at'])?.toString();

    return CampaignLeadSummaryRow(
      campaignId: (json['campaignId'] ?? json['campaign_id'] ?? campaignObj?['id'] ?? '').toString(),
      campaignTitle: cTitle.isEmpty ? '—' : cTitle,
      campaignCode: (cCode == null || cCode.isEmpty) ? null : cCode,
      advertisementId: (json['advertisementId'] ?? json['advertisement_id'] ?? adObj?['id'] ?? '').toString(),
      advertisementName: aTitle.isEmpty ? '—' : aTitle,
      scanCount: parseInt(json['scanCount'] ?? json['scan_count']),
      campaignScanCount: parseInt(json['campaignScanCount'] ?? json['campaign_scan_count'] ?? json['scanCount'] ?? json['scan_count']),
      leadCount: parseInt(json['leadCount'] ?? json['lead_count']),
      lastScanAtRaw: rawLastScan,
      lastScanAt: (rawLastScan != null && rawLastScan.isNotEmpty) ? DateTime.tryParse(rawLastScan) : null,
    );
  }
}

/// Paginated response wrapper for GET /campaigns/leads/summary
class CampaignLeadSummaryResult {
  final List<CampaignLeadSummaryRow> rows;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final int scanCount;
  final int leadCount;
  final List<CampaignLeadCampaignOption> campaigns;

  const CampaignLeadSummaryResult({
    required this.rows,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    this.scanCount = 0,
    this.leadCount = 0,
    this.campaigns = const [],
  });
}

/// Contact follow-up history entry (GET /campaigns/leads/:leadId/followups)
class CampaignLeadFollowupModel {
  final String id;
  final String method;
  final String outcome;
  final String notes;
  final String? userName;
  final String? contactedAtRaw;
  final DateTime? contactedAt;
  final String? nextFollowUpAtRaw;
  final DateTime? nextFollowUpAt;

  const CampaignLeadFollowupModel({
    required this.id,
    required this.method,
    required this.outcome,
    required this.notes,
    this.userName,
    this.contactedAtRaw,
    this.contactedAt,
    this.nextFollowUpAtRaw,
    this.nextFollowUpAt,
  });

  factory CampaignLeadFollowupModel.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : null;
    final rawContacted = (json['contacted_at'] ?? json['contactedAt'])?.toString();
    final rawNext = (json['next_follow_up_at'] ?? json['nextFollowUpAt'])?.toString();
    final uName = (userObj?['name'] ?? json['user_name'] ?? json['userName'])?.toString().trim();

    return CampaignLeadFollowupModel(
      id: (json['id'] ?? '').toString(),
      method: (json['method'] ?? 'other').toString().trim().toLowerCase(),
      outcome: (json['outcome'] ?? 'connected').toString().trim().toLowerCase(),
      notes: (json['notes'] ?? '').toString(),
      userName: (uName == null || uName.isEmpty) ? null : uName,
      contactedAtRaw: rawContacted,
      contactedAt: (rawContacted != null && rawContacted.isNotEmpty) ? DateTime.tryParse(rawContacted) : null,
      nextFollowUpAtRaw: rawNext,
      nextFollowUpAt: (rawNext != null && rawNext.isNotEmpty) ? DateTime.tryParse(rawNext) : null,
    );
  }
}

