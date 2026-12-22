// lib/app/data/models/government_models.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/api_constants.dart';
import 'campaign_model.dart';

/// Represents a circular geofence boundary matching backend schema (100m to 50,000m)
class GovGeofenceModel {
  final String label;
  final String address;
  final double? latitude;
  final double? longitude;
  final int radiusM;

  const GovGeofenceModel({
    this.label = '',
    this.address = '',
    this.latitude,
    this.longitude,
    this.radiusM = 2000,
  });

  double get radiusKm => radiusM / 1000.0;

  bool get isValid =>
      latitude != null &&
      longitude != null &&
      latitude! >= -90 &&
      latitude! <= 90 &&
      longitude! >= -180 &&
      longitude! <= 180 &&
      radiusM >= 100 &&
      radiusM <= 50000;

  GovGeofenceModel copyWith({
    String? label,
    String? address,
    double? latitude,
    double? longitude,
    int? radiusM,
  }) {
    return GovGeofenceModel(
      label: label ?? this.label,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusM: radiusM ?? this.radiusM,
    );
  }

  factory GovGeofenceModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const GovGeofenceModel();
    return GovGeofenceModel(
      label: json['label']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      latitude: double.tryParse(json['latitude']?.toString() ?? json['lat']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? json['lng']?.toString() ?? ''),
      radiusM: int.tryParse(json['radius_m']?.toString() ?? json['radiusM']?.toString() ?? json['radius']?.toString() ?? '2000') ?? 2000,
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'address': address,
    'latitude': latitude,
    'longitude': longitude,
    'radius_m': radiusM,
  };
}

/// Real-time vehicle telematics matching /campaigns/targeting/preview & /locations
class TargetingVehicleModel {
  final dynamic vehicleId;
  final dynamic edgeDeviceId;
  final String busNumber;
  final bool supported;
  final String state; // 'inside', 'outside', 'gps_unavailable'
  final int distanceM;
  final double? lat;
  final double? lng;
  final String? recordedAt;

  TargetingVehicleModel({
    this.vehicleId,
    this.edgeDeviceId,
    this.busNumber = '',
    this.supported = true,
    this.state = 'inside',
    this.distanceM = 0,
    this.lat,
    this.lng,
    this.recordedAt,
  });

  factory TargetingVehicleModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return TargetingVehicleModel();
    return TargetingVehicleModel(
      vehicleId: json['vehicle_id'] ?? json['vehicleId'],
      edgeDeviceId: json['edge_device_id'] ?? json['edgeDeviceId'],
      busNumber: json['bus_number']?.toString() ?? json['busNumber']?.toString() ?? '',
      supported: json['supported'] == true,
      state: json['state']?.toString().toLowerCase() ?? 'inside',
      distanceM: int.tryParse(json['distance_m']?.toString() ?? json['distanceM']?.toString() ?? '0') ?? 0,
      lat: double.tryParse(json['lat']?.toString() ?? json['latitude']?.toString() ?? ''),
      lng: double.tryParse(json['lng']?.toString() ?? json['longitude']?.toString() ?? ''),
      recordedAt: json['recorded_at']?.toString() ?? json['recordedAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'vehicle_id': vehicleId,
    'edge_device_id': edgeDeviceId,
    'bus_number': busNumber,
    'supported': supported,
    'state': state,
    'distance_m': distanceM,
    'lat': lat,
    'lng': lng,
    'recorded_at': recordedAt,
  };
}

/// Response model for POST /campaigns/targeting/preview & /emergency-broadcasts/targeting/preview
class TargetingPreviewModel {
  final String deliveryMode;
  final int eligibleDevices;
  final int supportedDevices;
  final int insideVehicles;
  final int outsideVehicles;
  final List<TargetingVehicleModel> vehicles;
  final String? asOf;

  TargetingPreviewModel({
    this.deliveryMode = 'geofence',
    this.eligibleDevices = 0,
    this.supportedDevices = 0,
    this.insideVehicles = 0,
    this.outsideVehicles = 0,
    this.vehicles = const [],
    this.asOf,
  });

  factory TargetingPreviewModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return TargetingPreviewModel();
    final vList = <TargetingVehicleModel>[];
    if (json['vehicles'] is List) {
      for (final v in json['vehicles']) {
        if (v is Map) vList.add(TargetingVehicleModel.fromJson(Map<String, dynamic>.from(v)));
      }
    }
    return TargetingPreviewModel(
      deliveryMode: json['delivery_mode']?.toString() ?? 'geofence',
      eligibleDevices: int.tryParse(json['eligible_devices']?.toString() ?? json['eligibleDevices']?.toString() ?? '0') ?? 0,
      supportedDevices: int.tryParse(json['supported_devices']?.toString() ?? json['supportedDevices']?.toString() ?? '0') ?? 0,
      insideVehicles: int.tryParse(json['inside_vehicles']?.toString() ?? json['insideVehicles']?.toString() ?? '0') ?? 0,
      outsideVehicles: int.tryParse(json['outside_vehicles']?.toString() ?? json['outsideVehicles']?.toString() ?? '0') ?? 0,
      vehicles: vList,
      asOf: json['as_of']?.toString() ?? json['asOf']?.toString(),
    );
  }
}

/// Response model for POST /campaigns/targeting/availability
class TargetingAvailabilityModel {
  final bool conflict;
  final String message;

  TargetingAvailabilityModel({
    this.conflict = false,
    this.message = '',
  });

  factory TargetingAvailabilityModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return TargetingAvailabilityModel();
    return TargetingAvailabilityModel(
      conflict: json['conflict'] == true,
      message: json['message']?.toString() ??
          (json['conflict'] == true
              ? 'gov_campaign_details.conflict_detected'.tr
              : 'available'.tr),
    );
  }
}

/// Response model for GET /campaigns/:id/locations
class GovCampaignLocationsModel {
  final dynamic campaignId;
  final List<GovGeofenceModel> geofences;
  final List<TargetingVehicleModel> vehicles;
  final int insideCount;
  final int outsideCount;
  final int eligibleDevices;
  final int supportedDevices;
  final String? asOf;

  int get insideVehicles => insideCount;

  GovCampaignLocationsModel({
    this.campaignId,
    this.geofences = const [],
    this.vehicles = const [],
    this.insideCount = 0,
    this.outsideCount = 0,
    this.eligibleDevices = 0,
    this.supportedDevices = 0,
    this.asOf,
  });

  factory GovCampaignLocationsModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return GovCampaignLocationsModel();
    final fList = <GovGeofenceModel>[];
    if (json['geofences'] is List) {
      for (final f in json['geofences']) {
        if (f is Map) fList.add(GovGeofenceModel.fromJson(Map<String, dynamic>.from(f)));
      }
    }
    final vList = <TargetingVehicleModel>[];
    if (json['vehicles'] is List) {
      for (final v in json['vehicles']) {
        if (v is Map) vList.add(TargetingVehicleModel.fromJson(Map<String, dynamic>.from(v)));
      }
    }
    final inCount = int.tryParse(json['inside_count']?.toString() ?? json['insideCount']?.toString() ?? json['inside_vehicles']?.toString() ?? json['insideVehicles']?.toString() ?? '0') ?? 0;
    final outCount = int.tryParse(json['outside_count']?.toString() ?? json['outsideCount']?.toString() ?? json['outside_vehicles']?.toString() ?? json['outsideVehicles']?.toString() ?? '0') ?? 0;
    final eligDevices = int.tryParse(json['eligible_devices']?.toString() ?? json['eligibleDevices']?.toString() ?? '0') ?? 0;
    final suppDevices = int.tryParse(json['supported_devices']?.toString() ?? json['supportedDevices']?.toString() ?? '0') ?? 0;

    return GovCampaignLocationsModel(
      campaignId: json['campaign_id'] ?? json['campaignId'],
      geofences: fList,
      vehicles: vList,
      insideCount: inCount,
      outsideCount: outCount,
      eligibleDevices: eligDevices,
      supportedDevices: suppDevices,
      asOf: json['as_of']?.toString() ?? json['asOf']?.toString(),
    );
  }
}

/// Represents a Public / Government Campaign
class GovCampaignModel {
  final String? id;
  final String? code;
  final String? title;
  final String? name;
  final String? description;
  final String? ownerType;
  final String? deliveryMode; // 'geofence' or 'inventory'
  final List<GovGeofenceModel>? geofences;
  final Map<String, dynamic>? deliverySummary;
  final dynamic governmentAgencyId;
  final String? status; // 'live', 'active', 'pending_approval', 'scheduled', 'completed', 'rejected', 'paused'
  final String? priority; // 'low', 'normal', 'high', 'emergency'
  final List<String>? activeDays;
  final String? broadcastStartTime;
  final String? broadcastEndTime;
  final String? mediaUrl;
  final String? contentType; // 'image', 'video', 'pdf', 'youtube'
  final int? impressions;
  final int? targetImpressions;
  final int? reach;
  final int? clicks;
  final int? qrScansCount;
  final int? qrUniqueScanners;
  final String? qrScanRate;
  final String? qrCodeId;
  final String? qrRedirectUrl;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? createdAt;
  final List<Map<String, dynamic>>? targets;
  final String? category;
  final String? targetArea;
  final String? clientCompany;
  final String? brandName;
  final String? agencyName;
  final double? budget;
  final String? clientName;
  final String? clientPhone;
  final String? clientEmail;
  final String? paymentStatus;
  final String? paymentMode;
  final String? scheduleStatus;
  final String? qrCode;
  final dynamic paymentBreakdown;
  final String? slotType;
  final List<CampaignAdConfigModel> advertisementConfigurations;
  final Map<String, dynamic>? rawJson;

  GovCampaignModel({
    this.id,
    this.code,
    this.title,
    this.name,
    this.description,
    this.ownerType,
    this.deliveryMode,
    this.geofences,
    this.deliverySummary,
    this.governmentAgencyId,
    this.status,
    this.priority,
    this.activeDays,
    this.broadcastStartTime,
    this.broadcastEndTime,
    this.mediaUrl,
    this.contentType,
    this.impressions,
    this.targetImpressions,
    this.reach,
    this.clicks,
    this.qrScansCount,
    this.qrUniqueScanners,
    this.qrScanRate,
    this.qrCodeId,
    this.qrRedirectUrl,
    this.startDate,
    this.endDate,
    this.createdAt,
    this.targets,
    this.category,
    this.targetArea,
    this.clientCompany,
    this.brandName,
    this.agencyName,
    this.budget,
    this.clientName,
    this.clientPhone,
    this.clientEmail,
    this.paymentStatus,
    this.paymentMode,
    this.scheduleStatus,
    this.qrCode,
    this.paymentBreakdown,
    this.slotType,
    this.advertisementConfigurations = const [],
    this.rawJson,
  });

  factory GovCampaignModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return GovCampaignModel();

    List<String>? days;
    if (json['active_days'] is List) {
      days = (json['active_days'] as List).map((e) => e.toString()).toList();
    } else if (json['activeDays'] is List) {
      days = (json['activeDays'] as List).map((e) => e.toString()).toList();
    }

    List<Map<String, dynamic>>? targetsList;
    if (json['targets'] is List) {
      targetsList = (json['targets'] as List)
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    }

    List<GovGeofenceModel>? geofenceList;
    if (json['geofences'] is List) {
      geofenceList = (json['geofences'] as List)
          .whereType<Map>()
          .map((m) => GovGeofenceModel.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } else if (json['geofence'] is Map) {
      geofenceList = [GovGeofenceModel.fromJson(Map<String, dynamic>.from(json['geofence']))];
    }

    final deliveryMode = json['delivery_mode']?.toString() ??
        json['deliveryMode']?.toString() ??
        ((geofenceList != null && geofenceList.isNotEmpty) ? 'geofence' : 'inventory');

    DateTime? parseDate(dynamic d) {
      if (d == null) return null;
      try {
        return DateTime.parse(d.toString());
      } catch (_) {
        return null;
      }
    }

    // Try media url from creative/media array or direct field
    String? media = json['media_url']?.toString() ??
        json['mediaUrl']?.toString() ??
        json['creative_url']?.toString() ??
        json['video_url']?.toString() ??
        json['videoUrl']?.toString();

    if ((media == null || media.isEmpty) && json['media'] is List && (json['media'] as List).isNotEmpty) {
      final firstMedia = (json['media'] as List).first;
      if (firstMedia is Map) {
        media = firstMedia['file_url']?.toString() ?? firstMedia['url']?.toString();
      }
    }

    // Parse budget from payment_breakdown or budget field
    double? parsedBudget = double.tryParse(json['budget']?.toString() ?? '');
    final pb = json['payment_breakdown'];
    if (pb != null) {
      if (pb is Map && pb['totalAmount'] != null) {
        parsedBudget = double.tryParse(pb['totalAmount'].toString()) ?? parsedBudget;
      }
    }

    // Payment status mapping (aligned strictly with admin panel BillingPaymentsPage.jsx)
    final rawPs = (json['payment_status'] ?? '').toString().toLowerCase().trim();
    final bool isPaymentPaid = rawPs == 'paid' || rawPs == 'cleared';
    String? payStatus;
    if (isPaymentPaid) {
      if (json['payment'] is Map) {
        final p = json['payment'] as Map;
        if (p['payment_mode'] == 'offline') {
          payStatus = 'Treasury Paid';
        } else if (p['payment_mode'] == 'online') {
          payStatus = 'Online Paid';
        }
      }
      payStatus ??= 'Gov Cleared';
    } else {
      payStatus = 'Pending Sanction';
    }

    // QR Code
    String? qrStr;
    if (json['qrCodes'] is List && (json['qrCodes'] as List).isNotEmpty) {
      final first = (json['qrCodes'] as List).first;
      if (first is Map) qrStr = first['code']?.toString();
    } else if (json['qr_code'] != null) {
      qrStr = json['qr_code']?.toString();
    }

    // Parse top-level media assets for Option C advertisement linking & legacy fallback
    final List<CampaignMediaAsset> mediaAssets = [];
    final rawMedia = json['media'] ?? json['media_assets'];
    if (rawMedia is List) {
      for (final item in rawMedia) {
        if (item is Map) {
          mediaAssets.add(CampaignMediaAsset.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final adConfigs = _parseAdConfigurations(json, mediaAssets, geofenceList ?? const []);

    return GovCampaignModel(
      id: json['id']?.toString(),
      code: json['code']?.toString() ??
          json['campaign_code']?.toString() ??
          json['campaignCode']?.toString() ??
          json['po_reference']?.toString() ??
          json['id']?.toString(),
      title: json['title']?.toString() ?? json['name']?.toString(),
      name: json['name']?.toString() ?? json['title']?.toString(),
      description: json['description']?.toString(),
      ownerType: json['owner_type']?.toString() ?? json['ownerType']?.toString() ?? 'government',
      status: json['status']?.toString().toLowerCase(),
      priority: json['priority']?.toString(),
      activeDays: days,
      broadcastStartTime: json['broadcast_start_time']?.toString() ?? json['broadcastStartTime']?.toString(),
      broadcastEndTime: json['broadcast_end_time']?.toString() ?? json['broadcastEndTime']?.toString(),
      mediaUrl: media,
      contentType: json['content_type']?.toString() ?? json['contentType']?.toString() ?? json['media_type']?.toString(),
      impressions: int.tryParse(json['impressions_delivered']?.toString() ?? json['impressions']?.toString() ?? '0'),
      targetImpressions: int.tryParse(json['target_impressions']?.toString() ?? json['targetImpressions']?.toString() ?? '0'),
      reach: int.tryParse(json['reach']?.toString() ?? '0'),
      clicks: int.tryParse(json['clicks']?.toString() ?? '0'),
      qrScansCount: int.tryParse(json['qr_scans_count']?.toString() ??
          json['qr_scans']?.toString() ??
          json['qrScans']?.toString() ??
          (json['qrCodes'] is List && (json['qrCodes'] as List).isNotEmpty
              ? json['qrCodes'][0]['scan_count']?.toString()
              : null) ??
          '0'),
      qrUniqueScanners: int.tryParse(
        (json['uniqueScans'] ?? json['unique_scans'] ?? json['qr_unique_scanners'])?.toString() ?? '',
      ),
      qrScanRate: json['qr_scan_rate']?.toString(),
      qrCodeId: json['qr_code_id']?.toString() ?? json['qr_code']?.toString(),
      qrRedirectUrl: json['qr_redirect_url']?.toString() ?? json['landing_page_url']?.toString(),
      startDate: parseDate(json['start_date'] ?? json['startDate']),
      endDate: parseDate(json['end_date'] ?? json['endDate']),
      createdAt: parseDate(json['created_at'] ?? json['createdAt']),
      targets: targetsList,
      category: json['category']?.toString() ?? 'Public Awareness',
      targetArea: json['target_area']?.toString() ?? json['targetArea']?.toString(),
      clientCompany: json['client_company']?.toString() ?? json['clientCompany']?.toString(),
      brandName: json['brand_name']?.toString() ?? json['brandName']?.toString(),
      agencyName: json['agency'] is Map ? json['agency']['name']?.toString() : json['agency_name']?.toString(),
      budget: parsedBudget,
      clientName: json['client_name']?.toString() ?? (json['agency'] is Map ? json['agency']['contact_name']?.toString() : null),
      clientPhone: json['client_phone']?.toString(),
      clientEmail: json['client_email']?.toString(),
      paymentStatus: payStatus,
      paymentMode: json['payment'] is Map ? json['payment']['payment_mode']?.toString() : null,
      scheduleStatus: json['schedule_status']?.toString(),
      deliveryMode: deliveryMode,
      geofences: geofenceList,
      deliverySummary: json['delivery_summary'] is Map
          ? Map<String, dynamic>.from(json['delivery_summary'])
          : (json['deliverySummary'] is Map ? Map<String, dynamic>.from(json['deliverySummary']) : null),
      governmentAgencyId: json['government_agency_id'] ?? json['governmentAgencyId'],
      qrCode: qrStr,
      paymentBreakdown: pb,
      slotType: json['slot_type']?.toString() ?? json['slotType']?.toString(),
      advertisementConfigurations: adConfigs,
      rawJson: json,
    );
  }

  static List<CampaignAdConfigModel> _parseAdConfigurations(
    Map<String, dynamic> json,
    List<CampaignMediaAsset> mediaAssets,
    List<GovGeofenceModel> campaignGeofences,
  ) {
    return CampaignAdConfigModel.parseListFromCampaignJson(
      json,
      mediaAssets: mediaAssets,
      includeLegacyFallback: false,
    );
  }

  bool get isGeofence => (deliveryMode ?? '').toLowerCase() == 'geofence';

  String get displayCode => (code != null && code!.isNotEmpty) ? code! : (id != null && id!.isNotEmpty ? 'CMP-$id' : 'CMP');

  bool get isPaid {
    final ps = (paymentStatus ?? '').toLowerCase().trim();
    final rawPs = (rawJson?['payment_status'] ?? '').toString().toLowerCase().trim();
    if (ps == 'unpaid' || rawPs == 'unpaid' || ps == 'pending' || rawPs == 'pending') {
      return false;
    }
    return ps == 'paid' ||
        ps == 'gov cleared' ||
        ps == 'treasury paid' ||
        ps == 'online paid' ||
        ps == 'cleared' ||
        rawPs == 'paid' ||
        rawPs == 'cleared';
  }

  String get departmentOrClient {
    if (clientCompany != null && clientCompany!.isNotEmpty) return clientCompany!;
    if (brandName != null && brandName!.isNotEmpty) return brandName!;
    if (agencyName != null && agencyName!.isNotEmpty) return agencyName!;
    if (category != null && category!.isNotEmpty) return localizedCategory;
    return 'dept_safety'.tr;
  }

  String get displayCategory => (category != null && category!.isNotEmpty) ? category! : 'PSA';

  /// Localizes raw campaign category strings across dashboard, analytics, details, and reports.
  static String localizeCategory(String? rawCategory, {String fallbackKey = 'psa_badge'}) {
    final raw = (rawCategory ?? '').trim();
    if (raw.isEmpty) return fallbackKey.tr;
    switch (raw.toLowerCase()) {
      case 'public awareness':
        return 'type_public_awareness'.tr;
      case 'policy promotion':
        return 'type_policy_promotion'.tr;
      case 'tourism':
        return 'type_tourism'.tr;
      case 'election campaign':
        return 'type_election_campaign'.tr;
      case 'emergency announcement':
        return 'type_emergency_announcement'.tr;
      case 'civic & public welfare':
        return 'cat_civic_welfare'.tr;
      case 'healthcare & sanitation':
        return 'cat_health_sanitation'.tr;
      case 'traffic & road safety':
        return 'cat_traffic_safety'.tr;
      case 'tourism & culture':
        return 'cat_tourism_culture'.tr;
      case 'elections & democracy':
        return 'cat_elections'.tr;
      case 'education & skill development':
        return 'cat_education_skills'.tr;
      case 'environment & green energy':
        return 'cat_environment'.tr;
      case 'disaster & weather alert':
        return 'cat_disaster_weather_alert'.tr;
      case 'retail':
        return 'cat_retail'.tr;
      case 'technology':
        return 'cat_technology'.tr;
      case 'fashion':
        return 'cat_fashion'.tr;
      case 'automotive':
        return 'cat_automotive'.tr;
      case 'fmcg / grocery':
        return 'cat_fmcg_grocery'.tr;
      case 'real estate':
        return 'cat_real_estate'.tr;
      case 'entertainment':
        return 'cat_entertainment'.tr;
      case 'healthcare':
        return 'cat_healthcare'.tr;
      case 'education':
        return 'cat_education'.tr;
      case 'finance / bfsi':
        return 'cat_finance_bfsi'.tr;
      case 'government / psu':
        return 'cat_government_psu'.tr;
      case 'hospitality / tourism':
        return 'cat_hospitality_tourism'.tr;
      case 'e-commerce':
        return 'cat_ecommerce'.tr;
      case 'telecommunications':
        return 'cat_telecom'.tr;
      case 'media & entertainment':
        return 'cat_media_entertainment'.tr;
      case 'public awareness / social':
        return 'cat_public_awareness_social'.tr;
      case 'public psa':
        return 'gov_reports.public_psa'.tr;
      case 'psa':
        return 'psa_badge'.tr;
      default:
        return raw;
    }
  }

  String get localizedCategory => localizeCategory(category);

  int get totalScreens {
    if (targets != null && targets!.isNotEmpty) {
      int total = 0;
      for (final t in targets!) {
        total += int.tryParse(t['screens_count']?.toString() ?? t['screensCount']?.toString() ?? '0') ?? 0;
      }
      if (total > 0) return total;
    }
    if (advertisementConfigurations.isNotEmpty) {
      final positions = <String>{};
      for (final ad in advertisementConfigurations) {
        if (ad.screenPositions.isNotEmpty) {
          positions.addAll(ad.screenPositions);
        } else if (ad.screenPosition.isNotEmpty) {
          positions.add(ad.screenPosition);
        }
      }
      if (positions.isNotEmpty) return positions.length;
    }
    return reach != null && reach! > 0 ? reach! : 1;
  }

  List<GovGeofenceModel> get effectiveGeofences {
    if (geofences != null && geofences!.isNotEmpty) return geofences!;
    final collected = <GovGeofenceModel>[];
    final seen = <String>{};
    for (final ad in advertisementConfigurations) {
      for (final g in ad.geofences) {
        final key = '${g.latitude?.toStringAsFixed(4)}_${g.longitude?.toStringAsFixed(4)}_${g.radiusM}';
        if (seen.add(key)) {
          collected.add(
            GovGeofenceModel(
              label: g.label,
              address: g.address,
              latitude: g.latitude,
              longitude: g.longitude,
              radiusM: g.radiusM,
            ),
          );
        }
      }
    }
    return collected;
  }

  int get totalBuses {
    if (targets != null && targets!.isNotEmpty) {
      int total = 0;
      for (final t in targets!) {
        int count = int.tryParse(t['vehicles_count']?.toString() ?? t['vehiclesCount']?.toString() ?? '0') ?? 0;
        if (count == 0 && t['vehicle_ids'] is List) {
          count = (t['vehicle_ids'] as List).length;
        }
        total += (count > 0 ? count : 1);
      }
      if (total > 0) return total;
    }
    return 1;
  }

  String? get timeDisplay {
    if (broadcastStartTime != null && broadcastEndTime != null && broadcastStartTime!.isNotEmpty && broadcastEndTime!.isNotEmpty) {
      final start = broadcastStartTime!.length >= 5 ? broadcastStartTime!.substring(0, 5) : broadcastStartTime!;
      final end = broadcastEndTime!.length >= 5 ? broadcastEndTime!.substring(0, 5) : broadcastEndTime!;
      return '$start – $end ${'gov_campaign_details.ist'.tr}';
    }
    return null;
  }

  String? get youtubeThumbnail {
    final url = mediaUrl ?? '';
    if (url.contains('youtube.com') || url.contains('youtu.be')) {
      final regExp = RegExp(r'(?:youtu\.be\/|youtube\.com\/(?:embed\/|v\/|watch\?v=|watch\?.+&v=))([\w-]{11})');
      final match = regExp.firstMatch(url);
      if (match != null && match.groupCount >= 1) {
        final ytId = match.group(1);
        return 'https://img.youtube.com/vi/$ytId/hqdefault.jpg';
      }
    }
    return null;
  }

  String get thumbnailOrMedia {
    final yt = youtubeThumbnail;
    if (yt != null) return yt;
    if (resolvedMediaUrl.isNotEmpty) return resolvedMediaUrl;
    return '';
  }

  String get displayName => (title != null && title!.isNotEmpty)
      ? title!
      : (name != null && name!.isNotEmpty)
          ? name!
          : 'gov_campaign_details.public_campaign_fallback'
              .trParams({'id': (code ?? id ?? '').trim()})
              .trim();

  String get displayDates {
    if (startDate != null && endDate != null) {
      final s = '${startDate!.day} ${_monthName(startDate!.month)} ${startDate!.year}';
      final e = '${endDate!.day} ${_monthName(endDate!.month)} ${endDate!.year}';
      return '$s – $e';
    }
    return 'gov_campaign_details.active_corridors'.tr;
  }

  static String _monthName(int month) {
    const m = [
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
    if (month >= 1 && month <= 12) return m[month - 1].tr;
    return '';
  }

  String get displayLocations {
    if (targetArea != null && targetArea!.isNotEmpty) return targetArea!;
    if (targets != null && targets!.isNotEmpty) {
      final cities = targets!
          .map((t) => t['city_name']?.toString() ?? t['city']?.toString() ?? t['fleet_name']?.toString())
          .where((e) => e != null && e.isNotEmpty)
          .toSet()
          .join(', ');
      if (cities.isNotEmpty) return cities;
    }
    return 'gov_campaign_details.all_transit_corridors'.tr;
  }

  int get displayCoverage {
    if (impressions != null && impressions! > 0) {
      return (impressions! % 40) + 60; // 60% - 99% range
    }
    return 75;
  }

  Color get themeColor {
    final s = (status ?? '').toLowerCase();
    if (s == 'live' || s == 'active') return const Color(0xFF10B981);
    if (s == 'pending_approval' || s == 'scheduled') return const Color(0xFF8B5CF6);
    if (s == 'emergency' || (priority ?? '').toLowerCase() == 'emergency') return const Color(0xFFEF4444);
    if (s == 'completed') return const Color(0xFF64748B);
    return const Color(0xFF3B82F6);
  }

  Color get statusColor => themeColor;

  String get resolvedMediaUrl => ApiConstants.resolveFileUrl(mediaUrl);

  // Compatibility getters for view widgets
  String get type => (priority == 'emergency' || status == 'emergency') ? 'Emergency' : 'Public Information';
  String get localizedType => (priority == 'emergency' || status == 'emergency')
      ? 'emergency'.tr
      : 'gov_campaign_details.public_information'.tr;
  String get dates => displayDates;
  String get locations => displayLocations;
  int get coverage => displayCoverage;
  String get imagePath => resolvedMediaUrl.isNotEmpty
      ? resolvedMediaUrl
      : 'https://images.unsplash.com/photo-1547683905-f686c993aae5?q=80&w=200';

  String get mappedStatus {
    final s = (status ?? '').toLowerCase();
    if (s == 'live' || s == 'running') return 'Running';
    if (s == 'paused') return 'Paused';
    if (s == 'pending_approval' || s == 'under review') return 'Under Review';
    if (s == 'approved') {
      return (scheduleStatus == 'outside_window') ? 'Scheduled' : 'Approved';
    }
    if (s == 'scheduled') return 'Scheduled';
    if (s == 'rejected') return 'Rejected';
    if (s == 'completed') return 'Completed';
    return 'Draft';
  }

  String get localizedStatus {
    switch (mappedStatus) {
      case 'Running':
        return 'status_running'.tr;
      case 'Paused':
        return 'status_paused'.tr;
      case 'Under Review':
        return 'status_under_review'.tr;
      case 'Approved':
        return 'status_approved'.tr;
      case 'Scheduled':
        return 'status_scheduled'.tr;
      case 'Rejected':
        return 'status_rejected'.tr;
      case 'Completed':
        return 'status_completed'.tr;
      case 'Draft':
      default:
        return 'status_draft'.tr;
    }
  }

  String get localizedPaymentStatus {
    switch (paymentStatus) {
      case 'Treasury Paid':
        return 'gov_payment_treasury_paid'.tr;
      case 'Online Paid':
        return 'gov_payment_online_paid'.tr;
      case 'Gov Cleared':
        return 'gov_payment_gov_cleared'.tr;
      default:
        return 'gov_payment_pending_sanction'.tr;
    }
  }

  double get totalAmount => budget ?? 0.0;

  int get citiesCount {
    if (targets != null && targets!.isNotEmpty) {
      final cities = targets!
          .map((t) => t['city_name']?.toString() ?? t['city']?.toString())
          .where((e) => e != null && e.isNotEmpty)
          .toSet();
      return cities.isNotEmpty ? cities.length : 1;
    }
    return 1;
  }

  String get fleetOperatorName {
    if (targets != null && targets!.isNotEmpty) {
      for (final t in targets!) {
        final f = t['fleet_name']?.toString() ?? t['operator_name']?.toString() ?? t['agency_name']?.toString();
        if (f != null && f.isNotEmpty) return f;
      }
    }
    return 'transit_fleet_label'.tr;
  }

  String get primaryMediaType {
    final c = (contentType ?? '').toLowerCase();
    if (c.contains('video') || (mediaUrl != null && (mediaUrl!.endsWith('.mp4') || mediaUrl!.contains('youtube')))) return 'video';
    if (c.contains('pdf') || (mediaUrl != null && mediaUrl!.endsWith('.pdf'))) return 'pdf';
    if (c.contains('url') || c.contains('link') || c.contains('youtube')) return 'url';
    return 'image';
  }

  // --- Admin Panel Detailed Fields & Getters ---
  String get campaignCode => (code != null && code!.isNotEmpty) ? code! : (id != null && id!.isNotEmpty ? 'CMP-$id' : 'CMP');

  String get campaignType => (rawJson?['campaign_type']?.toString() ?? rawJson?['type']?.toString() ?? 'Commercial DOOH');

  String get localizedCampaignType {
    final raw = campaignType.trim();
    switch (raw.toLowerCase()) {
      case 'public awareness':
        return 'type_public_awareness'.tr;
      case 'policy promotion':
        return 'type_policy_promotion'.tr;
      case 'tourism':
        return 'type_tourism'.tr;
      case 'election campaign':
        return 'type_election_campaign'.tr;
      case 'brand awareness':
        return 'type_brand_awareness'.tr;
      case 'product promotion':
        return 'type_product_promotion'.tr;
      case 'event':
        return 'type_event'.tr;
      case 'offer / promotion':
        return 'type_offer_promotion'.tr;
      case 'emergency announcement':
        return 'gov_campaign_details.type_emergency_announcement'.tr;
      case 'commercial dooh':
        return 'commercial_dooh_fallback'.tr;
      default:
        return raw;
    }
  }

  String get strategicObjective => (rawJson?['objective']?.toString() ?? rawJson?['strategic_objective']?.toString() ?? 'Brand Awareness & High Reach');

  String get localizedStrategicObjective {
    final raw = strategicObjective.trim();
    switch (raw.toLowerCase()) {
      case 'citizen awareness':
        return 'obj_citizen_awareness'.tr;
      case 'public safety & welfare':
        return 'obj_public_safety'.tr;
      case 'policy & scheme dissemination':
        return 'obj_policy_dissemination'.tr;
      case 'tourism & cultural promotion':
        return 'obj_tourism_promotion'.tr;
      case 'electoral participation':
        return 'obj_electoral_participation'.tr;
      case 'increase brand awareness':
        return 'objective_brand_awareness'.tr;
      case 'drive sales':
        return 'objective_drive_sales'.tr;
      case 'store footfall':
        return 'objective_store_footfall'.tr;
      case 'product launch':
        return 'objective_product_launch'.tr;
      case 'lead generation':
        return 'objective_lead_generation'.tr;
      case 'brand awareness':
        return 'brand_awareness_obj'.tr;
      case 'brand awareness & high reach':
        return 'gov_campaign_details.obj_brand_awareness_high_reach'.tr;
      default:
        return raw;
    }
  }

  String get submittedOnDisplay {
    if (createdAt != null) {
      return '${createdAt!.day} ${_monthName(createdAt!.month)} ${createdAt!.year}, ${createdAt!.hour.toString().padLeft(2, '0')}:${createdAt!.minute.toString().padLeft(2, '0')}';
    }
    final c = rawJson?['created_at'] ?? rawJson?['createdAt'];
    if (c != null) return c.toString();
    return '–';
  }

  String? get verifiedOnDisplay {
    final v = rawJson?['verified_at'] ?? rawJson?['verifiedAt'];
    if (v == null) return null;
    try {
      final dt = DateTime.parse(v.toString());
      return '${dt.day} ${_monthName(dt.month)} ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return v.toString();
    }
  }

  String? get approvedOnDisplay {
    final a = rawJson?['approved_at'] ?? rawJson?['approvedAt'];
    if (a == null) return null;
    try {
      final dt = DateTime.parse(a.toString());
      return '${dt.day} ${_monthName(dt.month)} ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return a.toString();
    }
  }

  String get submittedByUser {
    if (rawJson != null) {
      final cr = rawJson!['creator'];
      if (cr is Map && cr['name'] != null) return cr['name'].toString();
      if (cr is Map && cr['email'] != null) return cr['email'].toString();
      final adv = rawJson!['advertiser'];
      if (adv is Map && adv['user'] is Map) {
        final u = adv['user'] as Map;
        if (u['name'] != null) return u['name'].toString();
        if (u['email'] != null) return u['email'].toString();
      }
      final cbu = rawJson!['created_by_user'];
      if (cbu is Map && cbu['email'] != null) return cbu['email'].toString();
    }
    return 'operations_staff_fallback'.tr;
  }

  String get clientCity => rawJson?['client_city']?.toString() ?? '';
  String get clientState => rawJson?['client_state']?.toString() ?? '';
  String get clientPincode => rawJson?['client_pincode']?.toString() ?? '';
  String get clientAddress => rawJson?['client_address']?.toString() ?? '';
  double? get clientLatitude => double.tryParse(rawJson?['client_latitude']?.toString() ?? '');
  double? get clientLongitude => double.tryParse(rawJson?['client_longitude']?.toString() ?? '');

  List<Map<String, dynamic>> get mediaList {
    final list = <Map<String, dynamic>>[];
    dynamic raw = rawJson?['media'] ?? rawJson?['media_assets'];
    if (raw is List && raw.isNotEmpty) {
      for (int i = 0; i < raw.length; i++) {
        final m = raw[i];
        if (m is Map) {
          final url = (m['file_url'] ??
                  m['fileUrl'] ??
                  m['media_url'] ??
                  m['mediaUrl'] ??
                  m['url'] ??
                  m['file_path'] ??
                  m['filePath'] ??
                  '')
              .toString()
              .trim();
          if (url.isEmpty) continue;
          final rawType = (m['media_type'] ?? m['mediaType'] ?? 'image').toString().toLowerCase();
          final isVideo = rawType == 'video' || url.endsWith('.mp4') || url.endsWith('.mov') || url.endsWith('.webm');
          final isPdf = rawType == 'pdf' || url.endsWith('.pdf');
          final isUrl = rawType == 'url' || url.contains('youtube.com') || url.contains('youtu.be');
          final type = isVideo ? 'Video' : (isPdf ? 'PDF' : (isUrl ? 'URL' : 'Image'));

          String? ytId;
          if (isUrl) {
            final regExp = RegExp(r'(?:youtu\.be\/|youtube\.com\/(?:embed\/|v\/|watch\?v=|watch\?.+&v=))([\w-]{11})');
            final match = regExp.firstMatch(url);
            if (match != null && match.groupCount >= 1) ytId = match.group(1);
          }

          final sizeBytes = int.tryParse(m['file_size']?.toString() ?? '');
          final sizeStr = sizeBytes != null
              ? '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} ${'unit_mb'.tr}'
              : (m['fileSize']?.toString() ?? 'standard_size_label'.tr);

          list.add({
            'id': m['id'] ?? i,
            'type': type,
            'url': ApiConstants.resolveFileUrl(url),
            'rawUrl': url,
            'name': url.split('/').isNotEmpty ? url.split('/').last : '${'asset_fallback_prefix'.tr} #${i + 1}',
            'size': sizeStr,
            'resolution': m['resolution']?.toString() ?? '1920 × 1080',
            'duration': isVideo
                ? '${m['duration_sec'] ?? 15} ${'sec_abbr'.tr}'
                : (isPdf ? 'static_pdf_label'.tr : 'static_image_label'.tr),
            'durationSec': int.tryParse(m['duration_sec']?.toString() ?? '') ?? 15,
            'ytId': ytId,
            'thumb': ytId != null ? 'https://img.youtube.com/vi/$ytId/hqdefault.jpg' : (type == 'Image' ? ApiConstants.resolveFileUrl(url) : ''),
          });
        }
      }
    }

    if (list.isEmpty && advertisementConfigurations.isNotEmpty) {
      final seenUrls = <String>{};
      int idx = 0;
      for (final ad in advertisementConfigurations) {
        for (final m in ad.media) {
          final url = (m.fileUrl ?? '').trim();
          if (url.isEmpty || !seenUrls.add(url)) continue;
          final rawType = (m.mediaType ?? 'image').toLowerCase();
          final isVideo = rawType == 'video' || url.endsWith('.mp4') || url.endsWith('.mov') || url.endsWith('.webm');
          final isPdf = rawType == 'pdf' || url.endsWith('.pdf');
          final isUrl = rawType == 'url' || url.contains('youtube.com') || url.contains('youtu.be');
          final type = isVideo ? 'Video' : (isPdf ? 'PDF' : (isUrl ? 'URL' : 'Image'));
          String? ytId;
          if (isUrl) {
            final regExp = RegExp(r'(?:youtu\.be\/|youtube\.com\/(?:embed\/|v\/|watch\?v=|watch\?.+&v=))([\w-]{11})');
            final match = regExp.firstMatch(url);
            if (match != null && match.groupCount >= 1) ytId = match.group(1);
          }
          list.add({
            'id': m.id ?? idx,
            'type': type,
            'url': ApiConstants.resolveFileUrl(url),
            'rawUrl': url,
            'name': m.displayName,
            'size': m.fileSize ?? 'standard_size_label'.tr,
            'resolution': m.resolution ?? '1920 × 1080',
            'duration': isVideo
                ? '${m.durationSec ?? 15} ${'sec_abbr'.tr}'
                : (isPdf ? 'static_pdf_label'.tr : 'static_image_label'.tr),
            'durationSec': m.durationSec ?? 15,
            'ytId': ytId,
            'thumb': ytId != null ? 'https://img.youtube.com/vi/$ytId/hqdefault.jpg' : (type == 'Image' ? ApiConstants.resolveFileUrl(url) : ''),
          });
          idx++;
        }
      }
    }

    if (list.isEmpty && (mediaUrl != null && mediaUrl!.isNotEmpty)) {
      final url = mediaUrl!;
      final rawType = (contentType ?? 'image').toLowerCase();
      final isVideo = rawType == 'video' || url.endsWith('.mp4') || url.endsWith('.mov');
      final isPdf = rawType == 'pdf' || url.endsWith('.pdf');
      final isUrl = rawType == 'url' || url.contains('youtube.com') || url.contains('youtu.be');
      final type = isVideo ? 'Video' : (isPdf ? 'PDF' : (isUrl ? 'URL' : 'Image'));

      String? ytId;
      if (isUrl) {
        final regExp = RegExp(r'(?:youtu\.be\/|youtube\.com\/(?:embed\/|v\/|watch\?v=|watch\?.+&v=))([\w-]{11})');
        final match = regExp.firstMatch(url);
        if (match != null && match.groupCount >= 1) ytId = match.group(1);
      }

      list.add({
        'id': 0,
        'type': type,
        'url': ApiConstants.resolveFileUrl(url),
        'rawUrl': url,
        'name': url.split('/').isNotEmpty ? url.split('/').last : '${'asset_fallback_prefix'.tr} #1',
        'size': 'standard_size_label'.tr,
        'resolution': '1920 × 1080',
        'duration': isVideo
            ? '15 ${'sec_abbr'.tr}'
            : (isPdf ? 'static_pdf_label'.tr : 'static_image_label'.tr),
        'durationSec': 15,
        'ytId': ytId,
        'thumb': ytId != null ? 'https://img.youtube.com/vi/$ytId/hqdefault.jpg' : (type == 'Image' ? ApiConstants.resolveFileUrl(url) : ''),
      });
    }

    return list;
  }

  /// Assets not linked to any advertisement inside [advertisementConfigurations].
  List<Map<String, dynamic>> get unlinkedMediaList {
    final all = mediaList;
    if (advertisementConfigurations.isEmpty) return all;

    final linkedUrls = <String>{};
    for (final ad in advertisementConfigurations) {
      for (final m in ad.media) {
        final raw = (m.fileUrl ?? '').trim();
        if (raw.isNotEmpty) {
          linkedUrls.add(raw);
          final resolved = ApiConstants.resolveFileUrl(raw);
          if (resolved.isNotEmpty) linkedUrls.add(resolved);
        }
      }
    }

    return all.where((item) {
      final rawUrl = (item['rawUrl'] ?? '').toString().trim();
      final url = (item['url'] ?? '').toString().trim();
      return !linkedUrls.contains(rawUrl) && !linkedUrls.contains(url);
    }).toList();
  }

  int get durationDays {
    final d = int.tryParse(rawJson?['duration_days']?.toString() ?? '');
    if (d != null && d > 0) return d;
    if (startDate != null && endDate != null) {
      final diff = endDate!.difference(startDate!).inDays + 1;
      if (diff > 0) return diff;
    }
    return 14;
  }

  String get slotStartTime {
    if (broadcastStartTime != null && broadcastStartTime!.isNotEmpty) {
      return broadcastStartTime!.length >= 5 ? broadcastStartTime!.substring(0, 5) : broadcastStartTime!;
    }
    return '08:00';
  }

  String get slotEndTime {
    if (broadcastEndTime != null && broadcastEndTime!.isNotEmpty) {
      return broadcastEndTime!.length >= 5 ? broadcastEndTime!.substring(0, 5) : broadcastEndTime!;
    }
    return '22:00';
  }

  int get startMinutes {
    final parts = slotStartTime.split(':');
    final h = int.tryParse(parts.isNotEmpty ? parts[0] : '8') ?? 8;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return h * 60 + m;
  }

  int get endMinutes {
    final parts = slotEndTime.split(':');
    final h = int.tryParse(parts.isNotEmpty ? parts[0] : '22') ?? 22;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return h * 60 + m;
  }

  int get diffMinutes {
    final diff = endMinutes - startMinutes;
    return diff > 0 ? diff : 60;
  }

  double get dailyOperatingHoursNum => double.parse((diffMinutes / 60.0).toStringAsFixed(2));

  String get dailyOperatingHoursDisplay {
    if (diffMinutes < 60) {
      return '${(diffMinutes / 60.0).toStringAsFixed(1)} Hours / Day ($diffMinutes Mins)';
    } else if (diffMinutes % 60 == 0) {
      return '${diffMinutes ~/ 60} Hours / Day';
    } else {
      return '${(diffMinutes / 60.0).toStringAsFixed(1)} Hours / Day (${diffMinutes ~/ 60}h ${diffMinutes % 60}m)';
    }
  }

  String get localizedDailyOperatingHoursDisplay {
    if (diffMinutes < 60) {
      return '${(diffMinutes / 60.0).toStringAsFixed(1)} ${'hours_per_day_short'.tr} ($diffMinutes ${'gov_campaign_details.mins_unit'.tr})';
    } else if (diffMinutes % 60 == 0) {
      return '${diffMinutes ~/ 60} ${'hours_per_day_short'.tr}';
    } else {
      return '${(diffMinutes / 60.0).toStringAsFixed(1)} ${'hours_per_day_short'.tr} (${diffMinutes ~/ 60}${'gov_campaign_details.hr_short'.tr} ${diffMinutes % 60}${'gov_campaign_details.min_short'.tr})';
    }
  }

  List<String> get selectedDaysList {
    if (activeDays != null && activeDays!.isNotEmpty) return activeDays!;
    return const ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  }

  static String localizeDay(String day) {
    switch (day.trim().toLowerCase()) {
      case 'mon':
      case 'monday':
        return 'day_mon'.tr;
      case 'tue':
      case 'tuesday':
        return 'day_tue'.tr;
      case 'wed':
      case 'wednesday':
        return 'day_wed'.tr;
      case 'thu':
      case 'thursday':
        return 'day_thu'.tr;
      case 'fri':
      case 'friday':
        return 'day_fri'.tr;
      case 'sat':
      case 'saturday':
        return 'day_sat'.tr;
      case 'sun':
      case 'sunday':
        return 'day_sun'.tr;
      default:
        return day;
    }
  }

  List<String> get localizedDays => selectedDaysList.map(localizeDay).toList();

  int get activeBroadcastDaysCount {
    if (startDate != null && endDate != null) {
      const dayMap = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      int count = 0;
      DateTime cur = startDate!;
      while (!cur.isAfter(endDate!)) {
        final dayStr = dayMap[cur.weekday - 1];
        if (selectedDaysList.contains(dayStr)) count++;
        cur = cur.add(const Duration(days: 1));
      }
      if (count > 0) return count;
    }
    return durationDays;
  }

  double get totalAirtimeHours => double.parse((activeBroadcastDaysCount * dailyOperatingHoursNum).toStringAsFixed(1));

  String get repeatFrequency {
    final f = rawJson?['frequency']?.toString();
    if (f != null && f.isNotEmpty) return f;
    if (selectedDaysList.length == 7) return 'Daily';
    if (selectedDaysList.length == 2 && selectedDaysList.contains('Sat') && selectedDaysList.contains('Sun')) return 'Weekends';
    return 'Custom';
  }

  String get localizedRepeatFrequency {
    switch (repeatFrequency.trim().toLowerCase()) {
      case 'daily':
        return 'preset_daily'.tr;
      case 'weekdays':
        return 'preset_weekdays'.tr;
      case 'weekends':
        return 'preset_weekends'.tr;
      case 'custom':
        return 'preset_custom'.tr;
      default:
        return repeatFrequency;
    }
  }

  String get timezoneDisplay => rawJson?['timezone']?.toString() ?? 'gmt_05_30_india_standard_time'.tr;

  Map<String, dynamic>? get _pbMap {
    if (paymentBreakdown is Map) return Map<String, dynamic>.from(paymentBreakdown as Map);
    if (rawJson?['payment_breakdown'] is Map) return Map<String, dynamic>.from(rawJson!['payment_breakdown'] as Map);
    return null;
  }

  double get baseBudget {
    final pb = _pbMap;
    if (pb != null && pb['baseAmount'] != null) {
      return double.tryParse(pb['baseAmount'].toString()) ?? (budget ?? 0.0);
    }
    return budget ?? 0.0;
  }

  double get subtotalAmount {
    final pb = _pbMap;
    if (pb != null && pb['subtotal'] != null) {
      return double.tryParse(pb['subtotal'].toString()) ?? baseBudget;
    }
    return baseBudget;
  }

  double get gstAmount {
    final pb = _pbMap;
    if (pb != null && pb['gstAmount'] != null) {
      return double.tryParse(pb['gstAmount'].toString()) ?? 0.0;
    }
    return 0.0;
  }

  List<Map<String, dynamic>> get breakdownItems {
    final pb = _pbMap;
    if (pb != null && pb['items'] is List && (pb['items'] as List).isNotEmpty) {
      return (pb['items'] as List).whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
    }
    return [
      {
        'key': 'base_amount',
        'label': 'base_airtime_broadcast_fee'.tr,
        'amount': baseBudget,
        'type': 'base',
      }
    ];
  }

  int get estimatedCommuters => totalScreens * 1200;

  Map<String, dynamic>? get paymentMap {
    if (rawJson?['payment'] is Map) return Map<String, dynamic>.from(rawJson!['payment'] as Map);
    return null;
  }

  String get offlineMethod => paymentMap?['offline_method']?.toString() ?? 'manual_instrument'.tr;

  String get localizedOfflineMethod {
    final raw = paymentMap?['offline_method']?.toString().trim();
    if (raw == null || raw.isEmpty) return 'manual_instrument'.tr;
    switch (raw.toLowerCase()) {
      case 'cheque':
        return 'payment_inst_cheque_label'.tr;
      case 'dd':
      case 'demand_draft':
      case 'demand draft':
        return 'payment_inst_dd_label'.tr;
      case 'neft':
        return 'payment_inst_neft_label'.tr;
      case 'rtgs':
        return 'payment_inst_rtgs_label'.tr;
      case 'imps':
        return 'payment_inst_imps_label'.tr;
      case 'upi':
      case 'upi / qr':
        return 'payment_inst_upi_label'.tr;
      case 'bank_transfer':
      case 'bank transfer':
        return 'payment_inst_bank_transfer_label'.tr;
      case 'cash':
        return 'payment_inst_cash_label'.tr;
      case 'treasury':
      case 'sanction':
      case 'sanction / treasury':
        return 'payment_inst_treasury_label'.tr;
      default:
        return raw;
    }
  }

  String get paymentReference => paymentMap?['reference_number']?.toString() ?? paymentMap?['cheque_number']?.toString() ?? paymentMap?['utr_number']?.toString() ?? 'not_available_short'.tr;
  String? get paymentBankName => paymentMap?['bank_name']?.toString();
  String? get paymentChequeDateDisplay {
    final cd = paymentMap?['cheque_date'];
    if (cd == null) return null;
    try {
      final dt = DateTime.parse(cd.toString());
      return '${dt.day} ${_monthName(dt.month)} ${dt.year}';
    } catch (_) {
      return cd.toString();
    }
  }

  String? get paymentSettledOnDisplay {
    final p = paymentMap?['paid_at'] ?? paymentMap?['collected_at'];
    if (p == null) return null;
    try {
      final dt = DateTime.parse(p.toString());
      return '${dt.day} ${_monthName(dt.month)} ${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return p.toString();
    }
  }

  String? get paymentCollectorName {
    final col = paymentMap?['collector'];
    if (col is Map && col['name'] != null) return col['name'].toString();
    return null;
  }

  double? get paymentRecordedAmount {
    if (paymentMap?['amount'] != null) return double.tryParse(paymentMap!['amount'].toString());
    return null;
  }

  String? get paymentTransactionId => paymentMap?['transaction_id']?.toString();
  String? get paymentVerifiedByName => paymentMap?['verified_by_name']?.toString();
  String? get paymentRemarks => paymentMap?['remarks']?.toString();
  String? get paymentProofUrl {
    final p = paymentMap?['proof_url']?.toString();
    if (p != null && p.isNotEmpty) return ApiConstants.resolveFileUrl(p);
    return null;
  }

  bool get isPaymentSettled {
    final rawPs = (rawJson?['payment_status'] ?? '').toString().toLowerCase().trim();
    final ps = (paymentStatus ?? '').toLowerCase().trim();
    return rawPs == 'paid' ||
        rawPs == 'cleared' ||
        ps == 'paid' ||
        ps == 'gov cleared' ||
        ps == 'treasury paid' ||
        ps == 'online paid' ||
        ps == 'cleared';
  }
  bool get isLiveBroadcast => (status?.toLowerCase() == 'live' || status?.toLowerCase() == 'running');
  bool get isPausedBroadcast => (status?.toLowerCase() == 'paused');
  bool get isApprovedStatus => (status?.toLowerCase() == 'approved' || isLiveBroadcast || isPausedBroadcast || isPaymentSettled);
  bool get isPaymentPending => (status?.toLowerCase() == 'approved') && !isPaymentSettled;

  String get publicCheckoutUrl {
    final cid = id ?? code ?? '';
    final token = rawJson?['payment_token']?.toString() ?? cid;
    return 'https://vmovexa.com/campaigns/$cid/pay?token=$token';
  }

  String get trackingGatewayUrl {
    final q = qrCodeId ?? qrCode ?? 'VMX-QR-$displayCode';
    return 'https://vmovexa.com/track/qr/$q';
  }
}

/// Represents an Emergency Broadcast
class EmergencyBroadcastModel {
  final String? id;
  final String? code;
  final String? title;
  final String? headline;
  final String? message;
  final String? bodyText;
  final String? tickerText;
  final String? authority;
  final String? emergencyNumber;
  final String? severity; // 'critical', 'high', 'medium', 'low'
  final String? targetScope; // 'all', 'geofence', 'partial'
  final String? targetArea;
  final bool sirenSound;
  final bool audioChime;
  final bool pushNotification;
  final int? autoExpireMinutes;
  final String? mediaUrl;
  final String? mediaType;
  final List<Map<String, dynamic>>? media;
  final String? status; // 'pending_approval', 'approved', 'rejected', 'revoked'
  final bool active;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final DateTime? approvedAt;
  final DateTime? revokedAt;
  final String? rejectionReason;
  final String? agencyName;
  final String? agencyDepartment;
  final String? creatorName;
  final String? creatorEmail;
  final String? approverName;
  final List<Map<String, dynamic>>? targets;
  final List<GovGeofenceModel>? geofences;
  final Map<String, dynamic>? rawJson;

  EmergencyBroadcastModel({
    this.id,
    this.code,
    this.title,
    this.headline,
    this.message,
    this.bodyText,
    this.tickerText,
    this.authority,
    this.emergencyNumber,
    this.severity,
    this.targetScope,
    this.targetArea,
    this.sirenSound = true,
    this.audioChime = true,
    this.pushNotification = true,
    this.autoExpireMinutes,
    this.mediaUrl,
    this.mediaType,
    this.media,
    this.status,
    this.active = true,
    this.createdAt,
    this.expiresAt,
    this.approvedAt,
    this.revokedAt,
    this.rejectionReason,
    this.agencyName,
    this.agencyDepartment,
    this.creatorName,
    this.creatorEmail,
    this.approverName,
    this.targets,
    this.geofences,
    this.rawJson,
  });

  factory EmergencyBroadcastModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return EmergencyBroadcastModel();

    DateTime? parseDate(dynamic d) {
      if (d == null) return null;
      try {
        return DateTime.parse(d.toString());
      } catch (_) {
        return null;
      }
    }

    List<Map<String, dynamic>>? targetsList;
    if (json['targets'] is List) {
      targetsList = (json['targets'] as List)
          .whereType<Map>()
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
    }

    List<GovGeofenceModel>? geofencesList;
    if (json['geofences'] is List) {
      geofencesList = (json['geofences'] as List)
          .whereType<Map>()
          .map((m) => GovGeofenceModel.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }

    List<Map<String, dynamic>>? mediaList;
    final rawMedia = json['media'];
    if (rawMedia is List) {
      mediaList = rawMedia.whereType<Map>().map((m) {
        final map = Map<String, dynamic>.from(m);
        final rawUrl = map['mediaUrl'] ?? map['media_url'] ?? map['url'] ?? '';
        return {
          'name': (map['name'] ?? 'gov_emergency.creative_asset'.tr).toString(),
          'mediaUrl': ApiConstants.resolveFileUrl(rawUrl.toString()),
          'mediaType': (map['mediaType'] ?? map['media_type'] ?? 'image').toString().toLowerCase(),
          'displayDurationSec': int.tryParse(map['displayDurationSec']?.toString() ?? map['durationSec']?.toString() ?? '15') ?? 15,
        };
      }).toList();
    }

    final rawStatus = (json['status']?.toString() ?? 'approved').toLowerCase();
    final isRevoked = rawStatus == 'revoked';
    final isActive = json['active'] == true || (!isRevoked && rawStatus == 'approved');
    final rawId = json['id']?.toString();

    final agencyMap = json['agency'] is Map ? Map<String, dynamic>.from(json['agency']) : null;
    final creatorMap = json['creator'] is Map ? Map<String, dynamic>.from(json['creator']) : null;
    final approverMap = json['approver'] is Map ? Map<String, dynamic>.from(json['approver']) : null;

    final authorityStr = json['authority']?.toString() ?? 'Government Authority';
    final parsedAgencyName = agencyMap?['agency_name']?.toString() ?? agencyMap?['name']?.toString() ?? authorityStr;
    final parsedAgencyDept = agencyMap?['department']?.toString() ?? 'Civil Defense & Transit Oversight';

    return EmergencyBroadcastModel(
      id: rawId,
      code: json['code']?.toString() ?? (rawId != null && rawId.isNotEmpty ? (rawId.startsWith('EMG-') ? rawId : 'EMG-$rawId') : 'EMG-101'),
      title: json['title']?.toString() ?? json['headline']?.toString() ?? 'gov_emergency.title_fallback'.tr,
      headline: json['headline']?.toString() ?? json['title']?.toString(),
      message: json['message']?.toString() ?? json['bodyText']?.toString() ?? json['body_text']?.toString() ?? '',
      bodyText: json['bodyText']?.toString() ?? json['body_text']?.toString() ?? json['message']?.toString(),
      tickerText: json['tickerText']?.toString() ?? json['ticker_text']?.toString(),
      authority: authorityStr,
      emergencyNumber: json['emergencyNumber']?.toString() ?? json['emergency_number']?.toString() ?? json['helpline']?.toString(),
      severity: json['severity']?.toString() ?? 'critical',
      targetScope: json['targetScope']?.toString() ?? json['target_scope']?.toString() ?? 'all',
      targetArea: json['targetArea']?.toString() ?? json['target_area']?.toString() ?? 'Entire Network',
      sirenSound: json['sirenSound'] == true || json['siren_sound'] == true,
      audioChime: json['audioChime'] == true || json['audio_chime'] == true || json['audio_chime_enabled'] == true,
      pushNotification: json['pushNotification'] == true || json['push_notification'] == true,
      autoExpireMinutes: int.tryParse(json['autoExpireMinutes']?.toString() ?? json['auto_expire_minutes']?.toString() ?? '360'),
      mediaUrl: json['mediaUrl']?.toString() ?? json['media_url']?.toString(),
      mediaType: json['mediaType']?.toString() ?? json['media_type']?.toString(),
      media: mediaList,
      status: rawStatus,
      active: isActive,
      createdAt: parseDate(json['created_at'] ?? json['createdAt']),
      expiresAt: parseDate(json['expires_at'] ?? json['expiresAt']),
      approvedAt: parseDate(json['approved_at'] ?? json['approvedAt']),
      revokedAt: parseDate(json['revoked_at'] ?? json['revokedAt']),
      rejectionReason: json['rejection_reason']?.toString() ?? json['rejectionReason']?.toString(),
      agencyName: parsedAgencyName,
      agencyDepartment: parsedAgencyDept,
      creatorName: creatorMap?['name']?.toString(),
      creatorEmail: creatorMap?['email']?.toString(),
      approverName: approverMap?['name']?.toString(),
      targets: targetsList,
      geofences: geofencesList,
      rawJson: json,
    );
  }

  bool get isGeofence => (targetScope ?? '').toLowerCase() == 'geofence';

  Color get severityColor {
    final s = (severity ?? '').toLowerCase();
    if (s == 'critical') return const Color(0xFFEF4444);
    if (s == 'high') return const Color(0xFFF97316);
    if (s == 'medium') return const Color(0xFFF59E0B);
    return const Color(0xFF3B82F6);
  }

  String get displaySeverity => (severity ?? 'Critical').toUpperCase();

  bool get isRevocable => status != 'revoked' && status != 'expired';

  String get resolvedMediaUrl => ApiConstants.resolveFileUrl(mediaUrl);

  List<Map<String, dynamic>> get allMediaItems {
    if (media != null && media!.isNotEmpty) {
      return media!.map((m) {
        final rawUrl = (m['mediaUrl'] ?? m['media_url'] ?? m['url'] ?? '').toString().trim();
        final resolved = rawUrl.isNotEmpty ? ApiConstants.resolveFileUrl(rawUrl) : '';
        final rawType = (m['mediaType'] ?? m['media_type'] ?? m['type'] ?? 'image').toString().toLowerCase();
        return {
          ...m,
          if (resolved.isNotEmpty) 'mediaUrl': resolved,
          'mediaType': rawType,
        };
      }).toList();
    }
    if (mediaUrl != null && mediaUrl!.isNotEmpty) {
      return [
        {
          'name': 'Advisory Creative',
          'mediaUrl': resolvedMediaUrl,
          'mediaType': (mediaType ?? 'image').toLowerCase(),
          'displayDurationSec': 15,
        }
      ];
    }
    return [];
  }

  String get displayCode => (code != null && code!.isNotEmpty) ? code! : ((id != null && id!.isNotEmpty) ? (id!.startsWith('EMG-') ? id! : 'EMG-$id') : 'EMG-101');

  String get displayHeadline => (headline != null && headline!.trim().isNotEmpty) ? headline!.trim() : (title ?? 'gov_emergency.headline_fallback'.tr);

  String get displayScope => (targetScope == 'all' || targetScope == 'all_screens') ? 'Entire Transit Network' : (targetArea != null && targetArea!.isNotEmpty ? targetArea! : 'Selected Corridors');

  String get displayDuration => autoExpireMinutes != null ? '${(autoExpireMinutes! / 60).round()} Hours' : '6 Hours';

  String get localizedDuration {
    final hours = autoExpireMinutes != null ? (autoExpireMinutes! / 60).round() : 6;
    return '$hours ${'hours_unit'.tr}';
  }

  int get affectedBusesCount => (targets != null && targets!.isNotEmpty) ? targets!.length : ((targetScope == 'all' || targetScope == 'all_screens') ? 248 : (geofences != null && geofences!.isNotEmpty ? geofences!.length * 15 : 12));

  bool get isLiveOverride => (active == true || (status ?? '').toLowerCase() == 'active') && (status ?? '').toLowerCase() != 'revoked' && (status ?? '').toLowerCase() != 'expired';

  bool get isPendingApproval => (status ?? '').toLowerCase() == 'pending_approval' || (status ?? '').toLowerCase() == 'pending';

  bool get isApproved => (status ?? '').toLowerCase() == 'approved';

  bool get isRevoked => (status ?? '').toLowerCase() == 'revoked';

  bool get isExpired => (status ?? '').toLowerCase() == 'expired';

  bool get canDelete => !isLiveOverride && !isApproved;

  bool get canEdit => isPendingApproval && !isLiveOverride && !isApproved;
}

/// Represents per-location impression breakdown inside `adAnalytics.advertisements[].locations`
class GovAdLocationModel {
  final String name;
  final int impressions;

  const GovAdLocationModel({
    required this.name,
    this.impressions = 0,
  });

  factory GovAdLocationModel.fromJson(Map<String, dynamic> json) {
    final nameStr = (json['name'] ?? json['label'] ?? json['location'] ?? '').toString().trim();
    final imp = int.tryParse((json['impressions'] ?? 0).toString()) ?? 0;
    return GovAdLocationModel(name: nameStr, impressions: imp);
  }
}

/// Represents per-advertisement metrics inside `adAnalytics.advertisements`
class GovAdPerformanceItem {
  final String id;
  final String campaignId;
  final String name;
  final int impressions;
  final int scans;
  final int leads;
  final List<GovAdLocationModel> locations;

  const GovAdPerformanceItem({
    required this.id,
    required this.campaignId,
    required this.name,
    this.impressions = 0,
    this.scans = 0,
    this.leads = 0,
    this.locations = const [],
  });

  factory GovAdPerformanceItem.fromJson(Map<String, dynamic> json) {
    int parseI(dynamic v) => v is int ? v : (int.tryParse(v?.toString() ?? '') ?? 0);
    final rawLocs = json['locations'] is List ? json['locations'] as List : const [];
    return GovAdPerformanceItem(
      id: (json['id'] ?? json['advertisementId'] ?? '').toString(),
      campaignId: (json['campaignId'] ?? json['campaign_id'] ?? '').toString(),
      name: (json['name'] ?? json['advertisementName'] ?? '').toString().trim(),
      impressions: parseI(json['impressions']),
      scans: parseI(json['scans'] ?? json['qrScans']),
      leads: parseI(json['leads']),
      locations: rawLocs
          .whereType<Map>()
          .map((e) => GovAdLocationModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

/// Represents per-campaign scan & lead rollup inside `adAnalytics.campaigns`
class GovAdCampaignScanItem {
  final String campaignId;
  final int ratingScans;
  final int advertisementScans;
  final int leads;

  const GovAdCampaignScanItem({
    required this.campaignId,
    this.ratingScans = 0,
    this.advertisementScans = 0,
    this.leads = 0,
  });

  factory GovAdCampaignScanItem.fromJson(Map<String, dynamic> json) {
    int parseI(dynamic v) => v is int ? v : (int.tryParse(v?.toString() ?? '') ?? 0);
    return GovAdCampaignScanItem(
      campaignId: (json['campaignId'] ?? json['campaign_id'] ?? json['id'] ?? '').toString(),
      ratingScans: parseI(json['ratingScans'] ?? json['rating_scans']),
      advertisementScans: parseI(json['advertisementScans'] ?? json['advertisement_scans']),
      leads: parseI(json['leads']),
    );
  }
}

/// Represents `adAnalytics` section returned by GET /api/v1/government/analytics
class GovAdAnalyticsData {
  final int ratingScans;
  final int advertisementScans;
  final List<GovAdCampaignScanItem> campaigns;
  final List<GovAdPerformanceItem> advertisements;

  const GovAdAnalyticsData({
    this.ratingScans = 0,
    this.advertisementScans = 0,
    this.campaigns = const [],
    this.advertisements = const [],
  });

  factory GovAdAnalyticsData.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const GovAdAnalyticsData();
    int parseI(dynamic v) => v is int ? v : (int.tryParse(v?.toString() ?? '') ?? 0);
    final rawCamps = json['campaigns'] is List ? json['campaigns'] as List : const [];
    final rawAds = json['advertisements'] is List ? json['advertisements'] as List : const [];
    return GovAdAnalyticsData(
      ratingScans: parseI(json['ratingScans'] ?? json['rating_scans']),
      advertisementScans: parseI(json['advertisementScans'] ?? json['advertisement_scans']),
      campaigns: rawCamps
          .whereType<Map>()
          .map((e) => GovAdCampaignScanItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      advertisements: rawAds
          .whereType<Map>()
          .map((e) => GovAdPerformanceItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

/// Represents Government Agency Analytics KPI summary
class GovAnalyticsModel {
  final int totalCampaigns;
  final int activeCampaigns;
  final int pendingApprovals;
  final int completedCampaigns;
  final int emergencyBroadcasts;
  final int totalImpressions;
  final int totalScans;
  final int uniqueScans;
  final int totalVehicles;
  final int monitoredBuses;
  final int networkReachPct;
  final int activeVehiclesCount;
  final int totalVehiclesCount;
  final int averageReach;
  final List<String> availableCategories;
  final Map<String, dynamic> qrDeviceBreakdown;
  final List<dynamic> topCampaigns;
  final List<dynamic> daysTrend;
  final GovAdAnalyticsData? adAnalytics;
  final Map<String, dynamic>? rawJson;

  GovAnalyticsModel({
    this.totalCampaigns = 0,
    this.activeCampaigns = 0,
    this.pendingApprovals = 0,
    this.completedCampaigns = 0,
    this.emergencyBroadcasts = 0,
    this.totalImpressions = 0,
    this.totalScans = 0,
    this.uniqueScans = 0,
    this.totalVehicles = 0,
    this.monitoredBuses = 0,
    this.networkReachPct = 0,
    this.activeVehiclesCount = 0,
    this.totalVehiclesCount = 0,
    this.averageReach = 0,
    this.availableCategories = const [],
    this.qrDeviceBreakdown = const {},
    this.topCampaigns = const [],
    this.daysTrend = const [],
    this.adAnalytics,
    this.rawJson,
  });

  Map<String, dynamic>? get _kpisMap {
    if (rawJson == null) return null;
    final k = rawJson!['kpis'];
    if (k is Map) return Map<String, dynamic>.from(k);
    return rawJson;
  }

  bool hasKpi(String key) => _kpisMap != null && _kpisMap![key] != null;

  factory GovAnalyticsModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return GovAnalyticsModel();

    final kpis = json['kpis'] is Map ? Map<String, dynamic>.from(json['kpis']) : json;
    final deviceMap = json['qrDeviceBreakdown'] is Map ? Map<String, dynamic>.from(json['qrDeviceBreakdown']) : <String, dynamic>{};
    final topList = json['topCampaigns'] is List ? List<dynamic>.from(json['topCampaigns']) : <dynamic>[];
    final trendList = json['daysTrend'] is List ? List<dynamic>.from(json['daysTrend']) : <dynamic>[];
    final catList = json['availableCategories'] is List
        ? (json['availableCategories'] as List).map((e) => e.toString()).where((e) => e.trim().isNotEmpty).toList()
        : <String>[];
    final adAnalyticsMap = json['adAnalytics'] is Map
        ? GovAdAnalyticsData.fromJson(Map<String, dynamic>.from(json['adAnalytics'] as Map))
        : null;

    int? parseI(dynamic v) => v == null ? null : int.tryParse(v.toString());

    final parsedActiveVeh = parseI(kpis['activeVehiclesCount'] ?? kpis['monitoredBuses']) ?? 0;
    final parsedTotalVeh = parseI(kpis['totalVehiclesCount'] ?? kpis['totalVehicles'] ?? kpis['monitoredBuses']) ?? 0;
    final parsedNetReach = parseI(kpis['networkReachPct'] ?? kpis['averageReach']) ?? 0;

    return GovAnalyticsModel(
      totalCampaigns: parseI(kpis['totalCampaigns']) ?? 0,
      activeCampaigns: parseI(kpis['activeCampaigns']) ?? 0,
      pendingApprovals: parseI(kpis['pendingApprovals']) ?? 0,
      completedCampaigns: parseI(kpis['completedCampaigns']) ?? 0,
      emergencyBroadcasts: parseI(kpis['emergencyBroadcasts']) ?? 0,
      totalImpressions: parseI(kpis['totalImpressions']) ?? 0,
      totalScans: parseI(kpis['totalScans']) ?? 0,
      uniqueScans: parseI(kpis['uniqueScans']) ?? 0,
      totalVehicles: parsedTotalVeh,
      monitoredBuses: parsedActiveVeh,
      networkReachPct: parsedNetReach,
      activeVehiclesCount: parsedActiveVeh,
      totalVehiclesCount: parsedTotalVeh,
      averageReach: parsedNetReach,
      availableCategories: catList,
      qrDeviceBreakdown: deviceMap,
      topCampaigns: topList,
      daysTrend: trendList,
      adAnalytics: adAnalyticsMap,
      rawJson: json,
    );
  }
}

/// Represents Live Transit Tracking Vehicle
class LiveTrackingVehicle {
  final String id;
  final int? vehicleId;
  final String? registrationNumber;
  final String? vehicleNumber;
  final double? lat;
  final double? lng;
  final double? speed;
  final double speedKmh;
  final String speedText;
  final String screenStatus; // 'Broadcasting', 'Standby', 'Offline'
  final String? routeId;
  final String? routeName;
  final String? driverName;
  final String? campaign;
  final String signal;
  final String? battery;
  final String? hub;
  final bool hasGps;
  final String? lastUpdated;
  final String? lastTelemetryAt;

  LiveTrackingVehicle({
    required this.id,
    this.vehicleId,
    this.registrationNumber,
    this.vehicleNumber,
    this.lat,
    this.lng,
    this.speed,
    this.speedKmh = 0,
    this.speedText = '',
    this.screenStatus = 'Broadcasting',
    this.routeId,
    this.routeName,
    this.driverName,
    this.campaign,
    this.signal = 'no_fix',
    this.battery,
    this.hub,
    this.hasGps = false,
    this.lastUpdated,
    this.lastTelemetryAt,
  });

  factory LiveTrackingVehicle.fromJson(Map<String, dynamic>? json) {
    if (json == null) return LiveTrackingVehicle(id: '');

    double? parseD(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      final str = v.toString().trim();
      final direct = double.tryParse(str);
      if (direct != null) return direct;
      final match = RegExp(r'-?\d+(?:\.\d+)?').firstMatch(str);
      return match != null ? double.tryParse(match.group(0)!) : null;
    }

    int? parseI(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString());
    }

    final parsedLat = parseD(json['lat'] ?? json['latitude']);
    final parsedLng = parseD(json['lng'] ?? json['longitude']);
    final parsedSpeedKmh = parseD(json['speedKmh'] ?? json['speed_kmh'] ?? json['speed']) ?? 0.0;
    final rawSpeedStr = json['speed']?.toString().trim();
    final resolvedSpeedText = (rawSpeedStr != null && rawSpeedStr.isNotEmpty && rawSpeedStr.contains('km'))
        ? rawSpeedStr.replaceAll(RegExp(r'km\s*/\s*h', caseSensitive: false), 'kmh_unit'.tr)
        : '${parsedSpeedKmh.round()} ${'kmh_unit'.tr}';

    final rawRoute = json['route'] ?? json['routeName'] ?? json['route_name'];
    final rawDriver = json['driver'] ?? json['driverName'] ?? json['driver_name'];
    final rawSignal = json['signal']?.toString() ?? json['gps_signal']?.toString() ?? '';
    final gpsAvailable = (json['hasGps'] == true || json['has_gps'] == true) ||
        (parsedLat != null && parsedLng != null && parsedLat.isFinite && parsedLng.isFinite);

    return LiveTrackingVehicle(
      id: json['id']?.toString() ?? json['vehicle_id']?.toString() ?? 'BUS',
      vehicleId: parseI(json['vehicleId'] ?? json['vehicle_id']),
      registrationNumber: json['registrationNumber']?.toString() ??
          json['registration_number']?.toString() ??
          json['registration']?.toString() ??
          json['vehicleNumber']?.toString() ??
          json['vehicleNo']?.toString() ??
          json['id']?.toString(),
      vehicleNumber: json['vehicleNumber']?.toString() ?? json['vehicleNo']?.toString(),
      lat: parsedLat,
      lng: parsedLng,
      speed: parsedSpeedKmh,
      speedKmh: parsedSpeedKmh,
      speedText: resolvedSpeedText,
      screenStatus: json['screenStatus']?.toString() ??
          json['screen_status']?.toString() ??
          json['status']?.toString() ??
          'Standby',
      routeId: json['routeId']?.toString() ?? json['route_id']?.toString(),
      routeName: (rawRoute != null && rawRoute.toString().trim().isNotEmpty)
          ? rawRoute.toString().trim()
          : 'gov_tracking.metro_transit_route'.tr,
      driverName: rawDriver?.toString(),
      campaign: json['campaign']?.toString(),
      signal: rawSignal.isNotEmpty ? rawSignal : (gpsAvailable ? 'good' : 'no_fix'),
      battery: json['battery']?.toString(),
      hub: json['hub']?.toString(),
      hasGps: gpsAvailable && parsedLat != null && parsedLng != null,
      lastUpdated: json['lastUpdated']?.toString() ?? json['updated_at']?.toString(),
      lastTelemetryAt: json['lastTelemetryAt']?.toString() ?? json['last_telemetry_at']?.toString(),
    );
  }

  Color get statusColor {
    if (screenStatus == 'Broadcasting') return const Color(0xFF10B981);
    if (screenStatus == 'Standby') return const Color(0xFFF59E0B);
    return const Color(0xFF64748B);
  }

  String get busNumber => registrationNumber ?? id;
  String get status => screenStatus;
  bool get isActive => screenStatus.toLowerCase() == 'broadcasting' || screenStatus.toLowerCase() == 'active';
  String get displaySpeed => speedText.isNotEmpty ? speedText : (speed != null ? '${speed!.toStringAsFixed(0)} ${'kmh_unit'.tr}' : '0 ${'kmh_unit'.tr}');
  String get displayDriver => (driverName != null && driverName!.trim().isNotEmpty) ? driverName!.trim() : '—';
  String get displayRoute => (routeName != null && routeName!.trim().isNotEmpty) ? routeName!.trim() : 'gov_tracking.metro_transit_corridor'.tr;
  bool matchesSearch(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [id, vehicleNumber, registrationNumber, routeName, driverName]
        .whereType<String>()
        .any((v) => v.toLowerCase().contains(q));
  }
}

/// Pagination metadata for Live Tracking Fleet List
class LiveTrackingPagination {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int pageSize;

  const LiveTrackingPagination({
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalItems = 0,
    this.pageSize = 6,
  });

  factory LiveTrackingPagination.fromJson(Map<String, dynamic>? json, {int fallbackCount = 0}) {
    if (json == null) {
      return LiveTrackingPagination(totalItems: fallbackCount);
    }
    return LiveTrackingPagination(
      currentPage: int.tryParse(json['currentPage']?.toString() ?? json['page']?.toString() ?? '1') ?? 1,
      totalPages: (int.tryParse(json['totalPages']?.toString() ?? '1') ?? 1).clamp(1, 99999),
      totalItems: int.tryParse(json['totalItems']?.toString() ?? json['total']?.toString() ?? '$fallbackCount') ?? fallbackCount,
      pageSize: int.tryParse(json['pageSize']?.toString() ?? json['limit']?.toString() ?? '6') ?? 6,
    );
  }
}

/// Represents Live Tracking Aggregate Data
class LiveTrackingDataModel {
  final List<LiveTrackingVehicle> vehicles;
  final List<LiveTrackingVehicle> vehicleOptions;
  final List<LiveTrackingVehicle> mapPins;
  final LiveTrackingPagination pagination;
  final int total;
  final int broadcasting;
  final int standby;
  final int offline;
  final int withGps;

  LiveTrackingDataModel({
    this.vehicles = const [],
    this.vehicleOptions = const [],
    this.mapPins = const [],
    this.pagination = const LiveTrackingPagination(),
    this.total = 0,
    this.broadcasting = 0,
    this.standby = 0,
    this.offline = 0,
    this.withGps = 0,
  });

  factory LiveTrackingDataModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return LiveTrackingDataModel();

    List<LiveTrackingVehicle> parseList(dynamic raw) {
      final list = <LiveTrackingVehicle>[];
      if (raw is List) {
        for (final item in raw) {
          if (item is Map) {
            list.add(LiveTrackingVehicle.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      }
      return list;
    }

    final vList = parseList(json['vehicles']);
    final optionsList = parseList(json['vehicleOptions'] ?? json['vehicle_options']);
    final pinsList = parseList(json['mapPins'] ?? json['map_pins']);

    final stats = json['stats'] is Map ? Map<String, dynamic>.from(json['stats']) : {};
    final pagMap = json['pagination'] is Map ? Map<String, dynamic>.from(json['pagination']) : null;

    return LiveTrackingDataModel(
      vehicles: vList,
      vehicleOptions: optionsList,
      mapPins: pinsList,
      pagination: LiveTrackingPagination.fromJson(pagMap, fallbackCount: vList.length),
      total: int.tryParse(stats['total']?.toString() ?? vList.length.toString()) ?? vList.length,
      broadcasting: int.tryParse(stats['broadcasting']?.toString() ?? '0') ?? vList.where((v) => v.screenStatus == 'Broadcasting').length,
      standby: int.tryParse(stats['standby']?.toString() ?? '0') ?? vList.where((v) => v.screenStatus == 'Standby').length,
      offline: int.tryParse(stats['offline']?.toString() ?? '0') ?? vList.where((v) => v.screenStatus == 'Offline').length,
      withGps: int.tryParse(stats['withGps']?.toString() ?? stats['with_gps']?.toString() ?? '0') ?? vList.where((v) => v.lat != null && v.lng != null).length,
    );
  }
}

/// Represents a Route for Tracking filter
class TrackingRouteModel {
  final String id;
  final String name;
  final String? code;
  final String? city;

  TrackingRouteModel({
    required this.id,
    required this.name,
    this.code,
    this.city,
  });

  factory TrackingRouteModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return TrackingRouteModel(id: '', name: '');
    return TrackingRouteModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['routeName']?.toString() ?? 'gov_tracking.col_route'.tr,
      code: json['code']?.toString(),
      city: json['city']?.toString(),
    );
  }
}

/// Represents an attached media asset in Emergency Broadcast
class EmergencyMediaItem {
  final String id;
  String name;
  String type; // 'Image', 'Video', 'PDF', 'URL'
  String? localPath;
  String? url;
  String? previewUrl;
  String size;
  String resolution;
  int durationSec;
  int displayDurationSec;

  EmergencyMediaItem({
    required this.id,
    required this.name,
    required this.type,
    this.localPath,
    this.url,
    this.previewUrl,
    this.size = '1.0 MB',
    this.resolution = '1920x1080',
    this.durationSec = 15,
    this.displayDurationSec = 15,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'mediaType': type.toLowerCase(),
    'mediaUrl': url ?? previewUrl ?? '',
    'displayDurationSec': displayDurationSec,
  };
}

/// Represents a Transit Route for targeting selection
class FleetRouteOptionModel {
  final String routeKey;
  final String? fleetId;
  final String? fleetName;
  final String? organizationId;
  final String id;
  final String name;
  final String code;
  final String city;
  final List<FleetVehicleOptionModel> vehicles;
  final int vehicleCount;
  final int screensPerVehicle;
  final int totalScreens;

  FleetRouteOptionModel({
    required this.routeKey,
    this.fleetId,
    this.fleetName,
    this.organizationId,
    required this.id,
    required this.name,
    required this.code,
    required this.city,
    required this.vehicles,
    required this.vehicleCount,
    required this.screensPerVehicle,
    required this.totalScreens,
  });
}

/// Represents an individual vehicle in a fleet route
class FleetVehicleOptionModel {
  final String id;
  final String busNumber;
  final int displaysCount;

  FleetVehicleOptionModel({
    required this.id,
    required this.busNumber,
    required this.displaysCount,
  });
}

/// Represents a campaign QR enquiry lead (GET /api/v1/campaigns/leads)
class GovLeadModel {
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

  const GovLeadModel({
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

  factory GovLeadModel.fromJson(Map<String, dynamic> json) {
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

    return GovLeadModel(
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

  GovLeadModel copyWith({bool? contacted}) {
    return GovLeadModel(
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
class GovLeadsPageResult {
  final List<GovLeadModel> leads;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final int scanCount;
  final int leadCount;

  const GovLeadsPageResult({
    required this.leads,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    this.scanCount = 0,
    this.leadCount = 0,
  });
}

/// Campaign option returned in `meta.campaigns` of GET /campaigns/leads/summary
class GovLeadCampaignOption {
  final String id;
  final String title;
  final String? code;

  const GovLeadCampaignOption({
    required this.id,
    required this.title,
    this.code,
  });

  factory GovLeadCampaignOption.fromJson(Map<String, dynamic> json) {
    final title = (json['title'] ?? json['name'] ?? json['code'] ?? '').toString().trim();
    final code = json['code']?.toString().trim();
    return GovLeadCampaignOption(
      id: (json['id'] ?? '').toString(),
      title: title.isEmpty ? '—' : title,
      code: (code == null || code.isEmpty) ? null : code,
    );
  }
}

/// Per-campaign/advertisement scan & enquiry summary row (GET /campaigns/leads/summary)
class GovLeadSummaryRow {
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

  const GovLeadSummaryRow({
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

  factory GovLeadSummaryRow.fromJson(Map<String, dynamic> json) {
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

    return GovLeadSummaryRow(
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
class GovLeadSummaryResult {
  final List<GovLeadSummaryRow> rows;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final int scanCount;
  final int leadCount;
  final List<GovLeadCampaignOption> campaigns;

  const GovLeadSummaryResult({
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
class GovLeadFollowupModel {
  final String id;
  final String method;
  final String outcome;
  final String notes;
  final String? userName;
  final String? contactedAtRaw;
  final DateTime? contactedAt;
  final String? nextFollowUpAtRaw;
  final DateTime? nextFollowUpAt;

  const GovLeadFollowupModel({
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

  factory GovLeadFollowupModel.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : null;
    final rawContacted = (json['contacted_at'] ?? json['contactedAt'])?.toString();
    final rawNext = (json['next_follow_up_at'] ?? json['nextFollowUpAt'])?.toString();
    final uName = (userObj?['name'] ?? json['user_name'] ?? json['userName'])?.toString().trim();

    return GovLeadFollowupModel(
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


