// lib/app/data/services/government_service.dart
import 'dart:io';
import 'package:get/get.dart';
import '../constants/api_constants.dart';
import '../models/api_response_model.dart';
import '../models/campaign_model.dart' show SlotAvailabilityModel;
import '../models/government_models.dart';
import '../models/notification_model.dart';
import 'http_client_service.dart';

class GovernmentService extends GetxService {
  static GovernmentService get to => Get.find<GovernmentService>();

  HttpClientService get _http => HttpClientService.to;

  /// GET /api/v1/notifications
  Future<ApiResponseModel<List<AppNotificationModel>>> getNotifications({
    int page = 1,
    int limit = 50,
  }) async {
    return _http.get<List<AppNotificationModel>>(
      ApiConstants.notifications,
      queryParams: {'page': page, 'limit': limit},
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => AppNotificationModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && (data['rows'] is List || data['items'] is List || data['notifications'] is List)) {
          final list = (data['rows'] ?? data['items'] ?? data['notifications']) as List;
          return list
              .whereType<Map>()
              .map((item) => AppNotificationModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
        return <AppNotificationModel>[];
      },
    );
  }

  /// 1. GET /api/v1/government/analytics — Agency Analytics & KPIs
  Future<ApiResponseModel<GovAnalyticsModel>> getAgencyAnalytics({
    String? dateRange,
    String? category,
  }) async {
    final query = <String, dynamic>{};
    if (dateRange != null && dateRange.isNotEmpty) query['dateRange'] = dateRange;
    if (category != null && category.isNotEmpty && category != 'all') query['category'] = category;

    return _http.get<GovAnalyticsModel>(
      ApiConstants.governmentAnalytics,
      queryParams: query.isNotEmpty ? query : null,
      requiresAuth: true,
      create: (data) {
        if (data is Map) {
          return GovAnalyticsModel.fromJson(Map<String, dynamic>.from(data));
        }
        return GovAnalyticsModel();
      },
    );
  }

  /// 2. GET /api/v1/campaigns?ownerType=government — List government campaigns
  Future<ApiResponseModel<List<GovCampaignModel>>> getCampaigns({
    String? ownerType = 'government',
    String? status,
    String? search,
    int? page,
    int? limit,
  }) async {
    final query = <String, dynamic>{
      'ownerType': ownerType ?? 'government',
      if (status != null && status.isNotEmpty && status.toLowerCase() != 'all') 'status': status.toLowerCase(),
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (page != null) 'page': page,
      if (limit != null) 'limit': limit,
    };

    return _http.get<List<GovCampaignModel>>(
      ApiConstants.campaigns,
      queryParams: query,
      requiresAuth: true,
      create: (data) {
        final list = <GovCampaignModel>[];
        dynamic rawList;

        if (data is List) {
          rawList = data;
        } else if (data is Map) {
          rawList = data['items'] ?? data['rows'] ?? data['campaigns'] ?? data['data'];
        }

        if (rawList is List) {
          for (final item in rawList) {
            if (item is Map) {
              list.add(GovCampaignModel.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }
        return list;
      },
    );
  }

  /// 3. GET /api/v1/campaigns/:id — Single campaign details
  Future<ApiResponseModel<GovCampaignModel>> getCampaign(String id) async {
    return _http.get<GovCampaignModel>(
      ApiConstants.campaignOne(id),
      requiresAuth: true,
      create: (data) {
        if (data is Map) {
          final map = data.containsKey('campaign') && data['campaign'] is Map
              ? Map<String, dynamic>.from(data['campaign'])
              : Map<String, dynamic>.from(data);
          return GovCampaignModel.fromJson(map);
        }
        return GovCampaignModel();
      },
    );
  }

  /// 4. POST /api/v1/campaigns — Create new government campaign
  Future<ApiResponseModel<GovCampaignModel>> createCampaign(Map<String, dynamic> payload) async {
    final body = {
      'owner_type': 'government',
      'ownerType': 'government',
      ...payload,
    };

    return _http.post<GovCampaignModel>(
      ApiConstants.campaigns,
      body: body,
      requiresAuth: true,
      create: (data) {
        if (data is Map) {
          final map = data.containsKey('campaign') && data['campaign'] is Map
              ? Map<String, dynamic>.from(data['campaign'])
              : Map<String, dynamic>.from(data);
          return GovCampaignModel.fromJson(map);
        }
        return GovCampaignModel();
      },
    );
  }

  /// 5. PUT /api/v1/campaigns/:id — Update existing campaign
  Future<ApiResponseModel<dynamic>> updateCampaign(String id, Map<String, dynamic> data) async {
    return _http.put(
      ApiConstants.campaignOne(id),
      body: data,
      requiresAuth: true,
    );
  }

  /// 6. DELETE /api/v1/campaigns/:id — Delete campaign
  Future<ApiResponseModel<dynamic>> deleteCampaign(String id) async {
    return _http.delete(
      ApiConstants.campaignOne(id),
      requiresAuth: true,
    );
  }

  /// 7. POST /api/v1/campaigns/:id/pause — Pause campaign
  Future<ApiResponseModel<dynamic>> pauseCampaign(String id) async {
    return _http.post(
      ApiConstants.campaignPause(id),
      requiresAuth: true,
    );
  }

  /// 8. POST /api/v1/campaigns/:id/start — Start/Resume campaign
  Future<ApiResponseModel<dynamic>> startCampaign(String id) async {
    return _http.post(
      ApiConstants.campaignStart(id),
      requiresAuth: true,
    );
  }

  /// 8a. POST /api/v1/campaigns/:id/approve — Approve broadcast
  Future<ApiResponseModel<dynamic>> approveCampaign(String id) async {
    return _http.post(
      ApiConstants.campaignApprove(id),
      requiresAuth: true,
    );
  }

  /// 8b. POST /api/v1/campaigns/:id/reject — Reject campaign with remarks
  Future<ApiResponseModel<dynamic>> rejectCampaign(String id, String reason) async {
    return _http.post(
      ApiConstants.campaignReject(id),
      body: {'reason': reason, 'notes': reason},
      requiresAuth: true,
    );
  }

  /// 8c. POST /api/v1/campaigns/:id/end — End campaign
  Future<ApiResponseModel<dynamic>> endCampaign(String id) async {
    return _http.post(
      ApiConstants.campaignEnd(id),
      requiresAuth: true,
    );
  }

  /// POST /api/v1/campaigns/targeting/preview — Preview eligible buses for geofence targeting
  Future<ApiResponseModel<TargetingPreviewModel>> previewTargeting(Map<String, dynamic> payload) async {
    return _http.post<TargetingPreviewModel>(
      ApiConstants.campaignTargetingPreview,
      body: payload,
      requiresAuth: true,
      create: (data) => data is Map ? TargetingPreviewModel.fromJson(Map<String, dynamic>.from(data)) : TargetingPreviewModel(),
    );
  }

  /// POST /api/v1/campaigns/targeting/availability — Check location + schedule conflict
  Future<ApiResponseModel<TargetingAvailabilityModel>> checkTargetingAvailability(Map<String, dynamic> payload) async {
    return _http.post<TargetingAvailabilityModel>(
      ApiConstants.campaignTargetingAvailability,
      body: payload,
      requiresAuth: true,
      create: (data) => data is Map ? TargetingAvailabilityModel.fromJson(Map<String, dynamic>.from(data)) : TargetingAvailabilityModel(),
    );
  }

  /// GET /api/v1/campaigns/slots/availability — Check inventory route/screen/vehicle slot conflict
  Future<ApiResponseModel<SlotAvailabilityModel>> getSlotAvailability(Map<String, dynamic> params) async {
    return _http.get<SlotAvailabilityModel>(
      ApiConstants.campaignSlotAvailability,
      queryParams: params,
      requiresAuth: true,
      create: (data) {
        final map = data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
        return SlotAvailabilityModel.fromJson(map);
      },
    );
  }

  /// GET /api/v1/campaigns/:id/locations — Realtime vehicle states inside geofences for saved campaign
  Future<ApiResponseModel<GovCampaignLocationsModel>> getCampaignLocations(String campaignId) async {
    return _http.get<GovCampaignLocationsModel>(
      ApiConstants.campaignLocations(campaignId),
      requiresAuth: true,
      create: (data) => data is Map ? GovCampaignLocationsModel.fromJson(Map<String, dynamic>.from(data)) : GovCampaignLocationsModel(),
    );
  }

  /// POST /api/v1/emergency-broadcasts/targeting/preview — Preview emergency targeting
  Future<ApiResponseModel<TargetingPreviewModel>> previewEmergencyTargeting(Map<String, dynamic> payload) async {
    return _http.post<TargetingPreviewModel>(
      ApiConstants.emergencyBroadcastTargetingPreview,
      body: payload,
      requiresAuth: true,
      create: (data) => data is Map ? TargetingPreviewModel.fromJson(Map<String, dynamic>.from(data)) : TargetingPreviewModel(),
    );
  }

  /// 8d. POST /api/v1/campaigns/:id/submit — Submit for review
  Future<ApiResponseModel<dynamic>> submitCampaign(String id) async {
    return _http.post(
      ApiConstants.campaignSubmit(id),
      requiresAuth: true,
    );
  }

  /// 8e. POST /api/v1/campaigns/:id/share-payment-link — Share payment/sanction link
  Future<ApiResponseModel<dynamic>> sharePaymentLink(String id, Map<String, dynamic> data) async {
    final res = await _http.post<dynamic>(
      ApiConstants.campaignSharePaymentLink(id),
      body: data,
      requiresAuth: true,
      create: (r) => r is Map ? Map<String, dynamic>.from(r) : r,
    );
    final inner = res.data;
    if (res.success && inner is Map) {
      final innerSuccess = inner['success'];
      final bool resolvedSuccess = innerSuccess is bool
          ? innerSuccess
          : (innerSuccess == null ? true : innerSuccess.toString().toLowerCase() == 'true');
      final innerMsg = inner['message']?.toString().trim();
      return ApiResponseModel<dynamic>(
        success: resolvedSuccess,
        message: (innerMsg != null && innerMsg.isNotEmpty) ? innerMsg : res.message,
        data: inner,
        error: resolvedSuccess ? res.error : (inner['code']?.toString() ?? res.error),
        errors: res.errors,
        statusCode: res.statusCode,
        meta: res.meta,
      );
    }
    return res;
  }

  /// 9. GET /api/v1/emergency-broadcasts — List emergency broadcasts
  Future<ApiResponseModel<List<EmergencyBroadcastModel>>> getEmergencyBroadcasts({
    int? page,
    int? limit,
  }) async {
    final query = <String, dynamic>{
      if (page != null) 'page': page,
      if (limit != null) 'limit': limit,
    };

    return _http.get<List<EmergencyBroadcastModel>>(
      ApiConstants.emergencyBroadcasts,
      queryParams: query,
      requiresAuth: true,
      create: (data) {
        final list = <EmergencyBroadcastModel>[];
        dynamic rawList;

        if (data is List) {
          rawList = data;
        } else if (data is Map) {
          rawList = data['items'] ?? data['rows'] ?? data['broadcasts'] ?? data['data'];
        }

        if (rawList is List) {
          for (final item in rawList) {
            if (item is Map) {
              list.add(EmergencyBroadcastModel.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }
        return list;
      },
    );
  }

  /// 10. POST /api/v1/emergency-broadcasts — Create emergency broadcast override
  Future<ApiResponseModel<EmergencyBroadcastModel>> createEmergencyBroadcast(Map<String, dynamic> data) async {
    final rawScope = (data['targetScope'] ?? data['target_scope'] ?? 'all').toString().toLowerCase();
    final targetScope = rawScope == 'geofence' ? 'geofence' : 'all';

    final rawGeofences = data['geofences'];
    final List<Map<String, dynamic>> sanitizedGeofences = (rawGeofences is List ? rawGeofences : [])
        .map<Map<String, dynamic>>((f) {
          if (f is GovGeofenceModel) {
            return f.toJson();
          }
          final map = f is Map ? Map<String, dynamic>.from(f) : <String, dynamic>{};
          return {
            'label': (map['label'] ?? '').toString(),
            'address': (map['address'] ?? '').toString(),
            'latitude': double.tryParse(map['latitude']?.toString() ?? '') ?? 0.0,
            'longitude': double.tryParse(map['longitude']?.toString() ?? '') ?? 0.0,
            'radius_m': (num.tryParse(map['radius_m']?.toString() ?? '') ?? 1000).round(),
          };
        })
        .toList();

    // Media sanitation
    final rawMedia = data['media'];
    List<Map<String, dynamic>>? sanitizedMedia;
    if (rawMedia is List) {
      sanitizedMedia = rawMedia.map<Map<String, dynamic>>((m) {
        final map = m is Map ? Map<String, dynamic>.from(m) : <String, dynamic>{};
        final rawUrl = map['mediaUrl'] ?? map['media_url'] ?? map['url'] ?? '';
        final resolvedUrl = ApiConstants.resolveFileUrl(rawUrl.toString());
        return {
          'mediaUrl': resolvedUrl,
          'mediaType': (map['mediaType'] ?? map['media_type'] ?? 'image').toString().toLowerCase(),
          if (map['name'] != null) 'name': map['name'].toString(),
          'displayDurationSec': (num.tryParse(map['displayDurationSec']?.toString() ?? '') ?? 15).round(),
        };
      }).toList();
    }

    final topMediaUrl = data['mediaUrl'] != null && data['mediaUrl'].toString().isNotEmpty
        ? ApiConstants.resolveFileUrl(data['mediaUrl'].toString())
        : (sanitizedMedia != null && sanitizedMedia.isNotEmpty ? sanitizedMedia.first['mediaUrl'] : null);

    final topMediaType = data['mediaType'] != null && data['mediaType'].toString().isNotEmpty
        ? data['mediaType'].toString().toLowerCase()
        : (sanitizedMedia != null && sanitizedMedia.isNotEmpty ? sanitizedMedia.first['mediaType'] : null);

    final body = {
      'title': data['title'] ?? data['headline'] ?? 'gov_emergency.override_alert_fallback'.tr,
      'headline': data['headline'] ?? data['title'] ?? 'gov_emergency.headline_fallback'.tr,
      'message': data['message'] ?? data['bodyText'] ?? data['body_text'] ?? '',
      'bodyText': data['bodyText'] ?? data['message'] ?? '',
      'authority': data['authority'] ?? 'Department of Public Safety',
      'severity': (data['severity'] ?? 'critical').toString().toLowerCase(),
      'targetScope': targetScope,
      'targetArea': targetScope == 'all'
          ? (data['targetArea'] ?? 'Entire Transit Network')
          : (data['targetArea'] ?? (sanitizedGeofences.isNotEmpty ? sanitizedGeofences.first['label'] : 'Geofence Zone')),
      'geofences': targetScope == 'geofence' ? sanitizedGeofences : <Map<String, dynamic>>[],
      'tickerText': data['tickerText'] ?? data['message'],
      'sirenSound': data['sirenSound'] ?? true,
      'audioChime': data['audioChime'] ?? true,
      'pushNotification': data['pushNotification'] ?? true,
      'autoExpireMinutes': data['autoExpireMinutes'] ?? 360,
      if (topMediaUrl != null && topMediaUrl.toString().isNotEmpty) 'mediaUrl': topMediaUrl,
      if (topMediaType != null && topMediaType.toString().isNotEmpty) 'mediaType': topMediaType,
      if (data['emergencyNumber'] != null && data['emergencyNumber'].toString().trim().isNotEmpty)
        'emergencyNumber': data['emergencyNumber'].toString().trim(),
      if (sanitizedMedia != null && sanitizedMedia.isNotEmpty) 'media': sanitizedMedia,
    };

    return _http.post<EmergencyBroadcastModel>(
      ApiConstants.emergencyBroadcasts,
      body: body,
      requiresAuth: true,
      create: (resData) {
        if (resData is Map) {
          final map = resData.containsKey('broadcast') && resData['broadcast'] is Map
              ? Map<String, dynamic>.from(resData['broadcast'])
              : Map<String, dynamic>.from(resData);
          return EmergencyBroadcastModel.fromJson(map);
        }
        return EmergencyBroadcastModel();
      },
    );
  }

  /// 11. POST /api/v1/emergency-broadcasts/:id/revoke — Revoke emergency broadcast
  Future<ApiResponseModel<dynamic>> revokeEmergencyBroadcast(String id) async {
    return _http.post(
      ApiConstants.emergencyBroadcastRevoke(id),
      requiresAuth: true,
    );
  }

  /// 12. GET /api/v1/campaigns/tracking/live — Live vehicle telemetry & screen status
  Future<ApiResponseModel<LiveTrackingDataModel>> getLiveTracking({
    String? routeId,
    String? status,
    String? search,
    int? page,
    int? limit,
  }) async {
    final query = <String, dynamic>{
      if (routeId != null && routeId.isNotEmpty) 'routeId': routeId,
      if (status != null && status.isNotEmpty) 'status': status,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (page != null) 'page': page,
      if (limit != null) 'limit': limit,
    };

    return _http.get<LiveTrackingDataModel>(
      ApiConstants.campaignTrackingLive,
      queryParams: query,
      requiresAuth: true,
      create: (data) {
        if (data is Map) {
          return LiveTrackingDataModel.fromJson(Map<String, dynamic>.from(data));
        }
        return LiveTrackingDataModel();
      },
    );
  }

  /// POST /api/v1/google-apis/demo/geocode — Forward or reverse geocode
  Future<ApiResponseModel<Map<String, dynamic>>> geocodeLocation({
    String? address,
    double? lat,
    double? lng,
  }) async {
    final body = <String, dynamic>{
      if (address != null && address.trim().isNotEmpty) 'address': address.trim(),
      if (lat != null && lng != null) ...{'lat': lat, 'lng': lng},
    };
    return _http.post<Map<String, dynamic>>(
      ApiConstants.googleGeocodeDemo,
      body: body,
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  /// POST /api/v1/google-apis/demo/routes — Compute driving route & ETA
  Future<ApiResponseModel<Map<String, dynamic>>> computeTrackingRoute({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    return _http.post<Map<String, dynamic>>(
      ApiConstants.googleRoutesDemo,
      body: {
        'origin': {'lat': originLat, 'lng': originLng},
        'destination': {'lat': destLat, 'lng': destLng},
        'travelMode': 'DRIVE',
      },
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  /// Get live tracking telemetry for a specific campaign
  Future<ApiResponseModel<LiveTrackingDataModel>> getCampaignTracking(String campaignId) async {
    return getLiveTracking();
  }

  /// 13. GET /api/v1/campaigns/tracking/routes — Transit routes for live tracking
  Future<ApiResponseModel<List<TrackingRouteModel>>> getTrackingRoutes() async {
    return _http.get<List<TrackingRouteModel>>(
      ApiConstants.campaignTrackingRoutes,
      requiresAuth: true,
      create: (data) {
        final list = <TrackingRouteModel>[];
        dynamic rawList;

        if (data is List) {
          rawList = data;
        } else if (data is Map) {
          rawList = data['routes'] ?? data['items'] ?? data['rows'] ?? data['data'];
        }

        if (rawList is List) {
          for (final item in rawList) {
            if (item is Map) {
              list.add(TrackingRouteModel.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }
        return list;
      },
    );
  }

  /// 14. GET /api/v1/campaigns/fleet-options — Targeting fleet operators & routes
  Future<ApiResponseModel<Map<String, dynamic>>> getFleetOptions() async {
    return _http.get<Map<String, dynamic>>(
      ApiConstants.campaignFleetOptions,
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : {},
    );
  }

  /// 15. Upload Media File (Image / PDF) for Campaign or Emergency Broadcast
  Future<ApiResponseModel<Map<String, dynamic>>> uploadCampaignMedia(
    String filePath, {
    String purpose = 'campaign',
  }) async {
    return _http.uploadFile(
      filePath: filePath,
      endpoint: ApiConstants.uploads,
      purpose: purpose,
      fileField: 'file',
      requiresAuth: true,
    );
  }

  /// 15b. POST /api/v1/uploads/video — Upload Video Creative (field 'video', max 500 MB)
  Future<ApiResponseModel<Map<String, dynamic>>> uploadVideoFile(
    String filePath, {
    String purpose = 'campaign',
  }) async {
    return _http.uploadFile(
      filePath: filePath,
      endpoint: ApiConstants.uploadsVideo,
      purpose: purpose,
      fileField: 'video',
      requiresAuth: true,
      timeout: const Duration(minutes: 5),
    );
  }

  /// 16. GET /api/v1/trips/:id — Fetch trip dispatch details
  Future<ApiResponseModel<Map<String, dynamic>>> getTrip(String id) async {
    return _http.get<Map<String, dynamic>>(
      ApiConstants.tripOne(id),
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  /// 17. GET /api/v1/trips — Fetch trip list
  Future<ApiResponseModel<dynamic>> getTrips({int limit = 10}) async {
    return _http.get(
      ApiConstants.trips,
      queryParams: {'limit': limit},
      requiresAuth: true,
    );
  }

  /// 18. PATCH /api/v1/trips/:id/end — Complete / end active trip
  Future<ApiResponseModel<dynamic>> endTrip(String id) async {
    return _http.patch(
      ApiConstants.tripEnd(id),
      requiresAuth: true,
    );
  }

  /// 19. GET /api/v1/emergency-broadcasts/:id — Single emergency broadcast details
  Future<ApiResponseModel<EmergencyBroadcastModel>> getEmergencyBroadcastById(String id) async {
    return _http.get<EmergencyBroadcastModel>(
      ApiConstants.emergencyBroadcastOne(id),
      requiresAuth: true,
      create: (data) {
        if (data is Map) {
          final map = data.containsKey('broadcast') && data['broadcast'] is Map
              ? Map<String, dynamic>.from(data['broadcast'])
              : Map<String, dynamic>.from(data);
          return EmergencyBroadcastModel.fromJson(map);
        }
        return EmergencyBroadcastModel();
      },
    );
  }

  /// 20. PATCH /api/v1/emergency-broadcasts/:id — Update broadcast
  Future<ApiResponseModel<dynamic>> updateEmergencyBroadcast(String id, Map<String, dynamic> data) async {
    final sanitizedData = Map<String, dynamic>.from(data);
    sanitizedData.remove('targets');

    if (sanitizedData.containsKey('targetScope') || sanitizedData.containsKey('target_scope')) {
      final rawScope = (sanitizedData['targetScope'] ?? sanitizedData['target_scope'] ?? 'all').toString().toLowerCase();
      final targetScope = rawScope == 'geofence' ? 'geofence' : 'all';
      sanitizedData['targetScope'] = targetScope;

      final rawGeofences = sanitizedData['geofences'];
      if (targetScope == 'geofence' && rawGeofences is List) {
        sanitizedData['geofences'] = rawGeofences.map<Map<String, dynamic>>((f) {
          if (f is GovGeofenceModel) return f.toJson();
          final map = f is Map ? Map<String, dynamic>.from(f) : <String, dynamic>{};
          return {
            'label': (map['label'] ?? '').toString(),
            'address': (map['address'] ?? '').toString(),
            'latitude': double.tryParse(map['latitude']?.toString() ?? '') ?? 0.0,
            'longitude': double.tryParse(map['longitude']?.toString() ?? '') ?? 0.0,
            'radius_m': (num.tryParse(map['radius_m']?.toString() ?? '') ?? 1000).round(),
          };
        }).toList();
      } else {
        sanitizedData['geofences'] = <Map<String, dynamic>>[];
      }
    }

    if (sanitizedData['media'] is List) {
      sanitizedData['media'] = (sanitizedData['media'] as List).map<Map<String, dynamic>>((m) {
        final map = m is Map ? Map<String, dynamic>.from(m) : <String, dynamic>{};
        final rawUrl = map['mediaUrl'] ?? map['media_url'] ?? map['url'] ?? '';
        return {
          'mediaUrl': ApiConstants.resolveFileUrl(rawUrl.toString()),
          'mediaType': (map['mediaType'] ?? map['media_type'] ?? 'image').toString().toLowerCase(),
          if (map['name'] != null) 'name': map['name'].toString(),
          'displayDurationSec': (num.tryParse(map['displayDurationSec']?.toString() ?? '') ?? 15).round(),
        };
      }).toList();
    }

    if (sanitizedData['mediaUrl'] != null) {
      sanitizedData['mediaUrl'] = ApiConstants.resolveFileUrl(sanitizedData['mediaUrl'].toString());
    }

    return _http.patch(
      ApiConstants.emergencyBroadcastOne(id),
      body: sanitizedData,
      requiresAuth: true,
    );
  }

  /// 21. DELETE /api/v1/emergency-broadcasts/:id — Delete emergency alert
  Future<ApiResponseModel<dynamic>> deleteEmergencyBroadcast(String id) async {
    return _http.delete(
      ApiConstants.emergencyBroadcastOne(id),
      requiresAuth: true,
    );
  }

  /// 22. POST /api/v1/emergency-broadcasts/:id/approve — SuperAdmin approve emergency alert
  Future<ApiResponseModel<dynamic>> approveEmergencyBroadcast(String id) async {
    return _http.post(
      ApiConstants.emergencyBroadcastApprove(id),
      requiresAuth: true,
    );
  }

  /// 23. POST /api/v1/emergency-broadcasts/:id/reject — SuperAdmin reject emergency alert
  Future<ApiResponseModel<dynamic>> rejectEmergencyBroadcast(String id, {String? reason}) async {
    return _http.post(
      ApiConstants.emergencyBroadcastReject(id),
      body: {if (reason != null && reason.isNotEmpty) 'reason': reason},
      requiresAuth: true,
    );
  }

  /// 24. GET /api/v1/government/clearance-levels — List clearance levels
  Future<ApiResponseModel<dynamic>> getGovernmentClearanceLevels() async {
    return _http.get(
      ApiConstants.governmentClearanceLevels,
      requiresAuth: true,
    );
  }

  /// 25. GET /api/v1/government/department-categories — List department categories
  Future<ApiResponseModel<dynamic>> getGovernmentDepartmentCategories() async {
    return _http.get(
      ApiConstants.governmentDepartmentCategories,
      requiresAuth: true,
    );
  }

  /// 26. GET /api/v1/government/jurisdictions — List jurisdictions
  Future<ApiResponseModel<dynamic>> getGovernmentJurisdictions() async {
    return _http.get(
      ApiConstants.governmentJurisdictions,
      requiresAuth: true,
    );
  }

  /// 27. GET /api/v1/government/meta/options — Dropdown options for agency registration
  Future<ApiResponseModel<dynamic>> getGovernmentMetaOptions() async {
    return _http.get(
      ApiConstants.governmentMetaOptions,
      requiresAuth: true,
    );
  }

  /// 28. GET /api/v1/content/:type?role=... — Fetch CMS/Help content
  Future<ApiResponseModel<dynamic>> getContentPage(String type, {String? role}) async {
    final Map<String, dynamic> params = {};
    if (role != null && role.isNotEmpty) {
      params['role'] = role;
      params['role_code'] = role;
    }
    return _http.get(
      ApiConstants.contentPage(type),
      queryParams: params.isNotEmpty ? params : null,
      requiresAuth: false,
    );
  }

  /// 29. POST /api/v1/uploads — Upload support file/attachment
  Future<ApiResponseModel<Map<String, dynamic>>> uploadSupportFile(String filePath) async {
    return _http.uploadFile(
      filePath: filePath,
      purpose: 'support',
      requiresAuth: true,
    );
  }

  /// 30. POST /api/v1/support/tickets — Create a support ticket
  Future<ApiResponseModel<dynamic>> createTicket(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.createSupportTicket,
      body: data,
      requiresAuth: true,
    );
  }

  /// 31. GET /api/v1/me/support/tickets — Fetch current user's support tickets
  Future<ApiResponseModel<dynamic>> getMyTickets({int page = 1, int limit = 20}) async {
    return _http.get(
      ApiConstants.supportTickets,
      queryParams: {'page': page, 'limit': limit},
      requiresAuth: true,
    );
  }

  /// 32. GET /api/v1/billing/invoices — Fetch official billing invoices & tax receipts
  Future<ApiResponseModel<List<Map<String, dynamic>>>> getBillingInvoices() async {
    return _http.get<List<Map<String, dynamic>>>(
      ApiConstants.billingInvoices,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        } else if (data is Map && (data['rows'] is List || data['items'] is List || data['data'] is List)) {
          final list = (data['rows'] ?? data['items'] ?? data['data']) as List;
          return list
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList();
        }
        return <Map<String, dynamic>>[];
      },
    );
  }

  /// 33. GET /api/v1/campaigns/leads/summary — Per-advertisement scan vs. lead counts
  Future<ApiResponseModel<GovLeadSummaryResult>> getCampaignLeadsSummary({
    int page = 1,
    int limit = 10,
    String? search,
    String sort = 'newest',
    String? campaignId,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (sort.isNotEmpty && sort != 'newest') {
      query['sort'] = sort;
    }
    if (campaignId != null && campaignId.isNotEmpty && campaignId != 'all') {
      query['campaignId'] = campaignId;
    }

    final res = await _http.get<List<GovLeadSummaryRow>>(
      ApiConstants.campaignLeadsSummary,
      queryParams: query,
      requiresAuth: true,
      create: (data) => _parseLeadSummaryRows(data),
    );

    final list = res.data ?? const <GovLeadSummaryRow>[];
    final meta = res.meta ?? const <String, dynamic>{};
    final pagRaw = meta['pagination'];
    final pag = pagRaw is Map ? Map<String, dynamic>.from(pagRaw) : const <String, dynamic>{};
    int parseInt(dynamic v, int fallback) =>
        v is int ? v : (int.tryParse(v?.toString() ?? '') ?? fallback);

    final total = parseInt(pag['total'], list.length);
    final currentPage = parseInt(pag['page'], page);
    final currentLimit = parseInt(pag['limit'], limit);
    final calcPages = currentLimit > 0 ? (total / currentLimit).ceil() : 1;
    final totalPages = parseInt(pag['totalPages'], calcPages < 1 ? 1 : calcPages);

    final rawCampaigns = meta['campaigns'];
    final campaigns = rawCampaigns is List
        ? rawCampaigns
            .whereType<Map>()
            .map((e) => GovLeadCampaignOption.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <GovLeadCampaignOption>[];

    return ApiResponseModel<GovLeadSummaryResult>(
      success: res.success,
      message: res.message,
      error: res.error,
      errors: res.errors,
      statusCode: res.statusCode,
      meta: res.meta,
      data: GovLeadSummaryResult(
        rows: list,
        total: total,
        page: currentPage,
        limit: currentLimit,
        totalPages: totalPages < 1 ? 1 : totalPages,
        scanCount: parseInt(meta['scanCount'], 0),
        leadCount: parseInt(meta['leadCount'], 0),
        campaigns: campaigns,
      ),
    );
  }

  /// 34. GET /api/v1/campaigns/leads — Paginated campaign QR enquiry leads
  Future<ApiResponseModel<GovLeadsPageResult>> getCampaignLeads({
    int page = 1,
    int limit = 10,
    String? search,
    String? contact,
    String sort = 'newest',
    String? campaignId,
    String? advertisementId,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (contact != null && contact.isNotEmpty && contact != 'all') {
      query['contact'] = contact;
    }
    if (sort.isNotEmpty && sort != 'newest') {
      query['sort'] = sort;
    }
    if (campaignId != null && campaignId.isNotEmpty && campaignId != 'all') {
      query['campaignId'] = campaignId;
    }
    if (advertisementId != null && advertisementId.isNotEmpty) {
      query['advertisementId'] = advertisementId;
    }

    final res = await _http.get<List<GovLeadModel>>(
      ApiConstants.campaignLeads,
      queryParams: query,
      requiresAuth: true,
      create: (data) => _parseLeadList(data),
    );

    final list = res.data ?? const <GovLeadModel>[];
    final meta = res.meta ?? const <String, dynamic>{};
    final pagRaw = meta['pagination'];
    final pag = pagRaw is Map ? Map<String, dynamic>.from(pagRaw) : const <String, dynamic>{};
    int parseInt(dynamic v, int fallback) =>
        v is int ? v : (int.tryParse(v?.toString() ?? '') ?? fallback);

    final total = parseInt(pag['total'], list.length);
    final currentPage = parseInt(pag['page'], page);
    final currentLimit = parseInt(pag['limit'], limit);
    final calcPages = currentLimit > 0 ? (total / currentLimit).ceil() : 1;
    final totalPages = parseInt(pag['totalPages'], calcPages < 1 ? 1 : calcPages);

    return ApiResponseModel<GovLeadsPageResult>(
      success: res.success,
      message: res.message,
      error: res.error,
      errors: res.errors,
      statusCode: res.statusCode,
      meta: res.meta,
      data: GovLeadsPageResult(
        leads: list,
        total: total,
        page: currentPage,
        limit: currentLimit,
        totalPages: totalPages < 1 ? 1 : totalPages,
        scanCount: parseInt(meta['scanCount'], 0),
        leadCount: parseInt(meta['leadCount'], total),
      ),
    );
  }

  /// 35. GET /api/v1/campaigns/leads/:leadId — Individual lead detail
  Future<ApiResponseModel<GovLeadModel>> getCampaignLeadDetails(String leadId) async {
    return _http.get<GovLeadModel>(
      ApiConstants.campaignLeadOne(leadId),
      requiresAuth: true,
      create: (data) {
        if (data is Map) {
          return GovLeadModel.fromJson(Map<String, dynamic>.from(data));
        }
        return const GovLeadModel(id: '', name: '', phone: '');
      },
    );
  }

  /// 36. GET /api/v1/campaigns/leads/:leadId/followups — Contact history for one lead
  Future<ApiResponseModel<List<GovLeadFollowupModel>>> getCampaignLeadFollowups(
    String leadId,
  ) async {
    return _http.get<List<GovLeadFollowupModel>>(
      ApiConstants.campaignLeadFollowups(leadId),
      requiresAuth: true,
      create: (data) => _parseFollowupList(data),
    );
  }

  /// 37. POST /api/v1/campaigns/leads/:leadId/followups — Log follow-up note
  Future<ApiResponseModel<GovLeadFollowupModel?>> addCampaignLeadFollowup(
    String leadId, {
    required String method,
    required String outcome,
    required String notes,
    required DateTime contactedAt,
    DateTime? nextFollowUpAt,
  }) async {
    final body = <String, dynamic>{
      'method': method,
      'outcome': outcome,
      'notes': notes.trim(),
      'contactedAt': contactedAt.toUtc().toIso8601String(),
      'nextFollowUpAt': nextFollowUpAt?.toUtc().toIso8601String(),
    };

    return _http.post<GovLeadFollowupModel?>(
      ApiConstants.campaignLeadFollowups(leadId),
      body: body,
      requiresAuth: true,
      create: (data) => data is Map
          ? GovLeadFollowupModel.fromJson(Map<String, dynamic>.from(data))
          : null,
    );
  }

  /// 38. PATCH /api/v1/campaigns/leads/:leadId/contact — Toggle contacted state
  Future<ApiResponseModel<GovLeadModel?>> updateCampaignLeadContacted(
    String leadId,
    bool contacted,
  ) async {
    return _http.patch<GovLeadModel?>(
      ApiConstants.campaignLeadContact(leadId),
      body: {'contacted': contacted},
      requiresAuth: true,
      create: (data) => data is Map
          ? GovLeadModel.fromJson(Map<String, dynamic>.from(data))
          : null,
    );
  }

  /// 39. GET /api/v1/campaigns/:id/leads — Up to 500 leads for a specific campaign
  Future<ApiResponseModel<List<GovLeadModel>>> getCampaignLeadsByCampaign(String campaignId) async {
    return _http.get<List<GovLeadModel>>(
      ApiConstants.campaignLeadsByCampaign(campaignId),
      requiresAuth: true,
      create: (data) => _parseLeadList(data),
    );
  }

  /// 40. POST /api/v1/reports/generate (format: xlsx) + binary download to Downloads folder
  Future<({bool success, String? filePath, String? fileName, String? errorMessage})>
      generateAndDownloadGovernmentExcelReport({
    String? campaignId,
    String? category,
    String filePrefix = 'Government_Campaign_Report',
  }) async {
    final params = <String, dynamic>{
      'campaignId': (campaignId != null && campaignId.isNotEmpty && campaignId != 'all')
          ? campaignId
          : null,
      'ownerType': 'government',
      if (category != null && category.isNotEmpty && category != 'all') 'category': category,
    };

    final genRes = await _http.post<Map<String, dynamic>>(
      ApiConstants.reportGenerate,
      body: {
        'reportType': 'campaign_performance',
        'format': 'xlsx',
        'params': params,
      },
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );

    if (!genRes.success || genRes.data == null) {
      return (
        success: false,
        filePath: null,
        fileName: null,
        errorMessage: genRes.displayErrorMessage,
      );
    }

    final report = genRes.data!;
    final reportId = (report['id'] ?? '').toString().trim();
    final status = (report['status'] ?? '').toString().toLowerCase();
    final fileUrl = (report['file_url'] ?? report['fileUrl'] ?? '').toString().trim();

    if (status != 'ready' || (fileUrl.isEmpty && reportId.isEmpty)) {
      return (
        success: false,
        filePath: null,
        fileName: null,
        errorMessage: 'gov_reports.excel_failed'.tr,
      );
    }

    final dlRes = fileUrl.isNotEmpty
        ? await _http.downloadBinary(fileUrl, requiresAuth: true)
        : await _http.downloadBinary(
            ApiConstants.reportDownload(reportId),
            requiresAuth: true,
            isApiEndpoint: true,
          );

    if (!dlRes.success || dlRes.bytes == null || dlRes.bytes!.isEmpty) {
      return (
        success: false,
        filePath: null,
        fileName: null,
        errorMessage: dlRes.errorMessage ?? 'gov_reports.excel_failed'.tr,
      );
    }

    final safePrefix = filePrefix.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final suffix = reportId.isNotEmpty ? reportId : '${DateTime.now().millisecondsSinceEpoch}';
    final rawName = (dlRes.filename != null && dlRes.filename!.trim().isNotEmpty)
        ? dlRes.filename!.trim()
        : '${safePrefix}_$suffix.xlsx';
    final safeName = rawName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

    final candidateDirs = <Directory>[
      Directory('/storage/emulated/0/Download'),
      Directory('/storage/emulated/0/Downloads'),
      Directory.systemTemp,
    ];

    Object? lastError;
    for (final dir in candidateDirs) {
      try {
        if (!await dir.exists()) {
          if (dir.path != Directory.systemTemp.path) continue;
        }
        final targetFile = File('${dir.path}/$safeName');
        await targetFile.writeAsBytes(dlRes.bytes!, flush: true);
        return (
          success: true,
          filePath: targetFile.path,
          fileName: safeName,
          errorMessage: null,
        );
      } catch (e) {
        lastError = e;
      }
    }

    return (
      success: false,
      filePath: null,
      fileName: null,
      errorMessage: lastError?.toString() ?? 'gov_reports.excel_failed'.tr,
    );
  }

  List<GovLeadSummaryRow> _parseLeadSummaryRows(dynamic data) {
    dynamic rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map) {
      rawList = data['rows'] ?? data['items'] ?? data['data'];
    }
    if (rawList is! List) return <GovLeadSummaryRow>[];
    return rawList
        .whereType<Map>()
        .map((e) => GovLeadSummaryRow.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  List<GovLeadFollowupModel> _parseFollowupList(dynamic data) {
    dynamic rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map) {
      rawList = data['rows'] ?? data['items'] ?? data['followups'] ?? data['data'];
    }
    if (rawList is! List) return <GovLeadFollowupModel>[];
    return rawList
        .whereType<Map>()
        .map((e) => GovLeadFollowupModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  List<GovLeadModel> _parseLeadList(dynamic data) {
    dynamic rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map) {
      rawList = data['rows'] ?? data['items'] ?? data['leads'] ?? data['data'];
    }
    if (rawList is! List) return <GovLeadModel>[];
    return rawList
        .whereType<Map>()
        .map((e) => GovLeadModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
