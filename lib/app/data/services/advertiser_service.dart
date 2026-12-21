import 'dart:typed_data';
import 'package:get/get.dart';
import '../constants/api_constants.dart';
import '../models/api_response_model.dart';
import '../models/campaign_model.dart';
import '../models/advertiser_report_model.dart';
import '../models/advertiser_billing_model.dart';
import '../models/fleet_models.dart';
import '../models/notification_model.dart';
import 'http_client_service.dart';

class AdvertiserService extends GetxService {
  static AdvertiserService get to => Get.find<AdvertiserService>();

  HttpClientService get _http => HttpClientService.to;

  // ==========================================================
  // SECTION 1: Campaigns Core CRUD & Lifecycle
  // ==========================================================

  /// GET /api/v1/campaigns
  Future<ApiResponseModel<List<CampaignModel>>> getCampaigns({
    String? ownerType = 'advertiser',
    String? status,
    String? search,
    int page = 1,
    int limit = 50,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (ownerType != null && ownerType.isNotEmpty) 'ownerType': ownerType,
      if (status != null && status.isNotEmpty && status.toLowerCase() != 'all') 'status': status,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    return _http.get<List<CampaignModel>>(
      ApiConstants.campaigns,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => CampaignModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List)
              .whereType<Map>()
              .map((item) => CampaignModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List)
              .whereType<Map>()
              .map((item) => CampaignModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['campaigns'] is List) {
          return (data['campaigns'] as List)
              .whereType<Map>()
              .map((item) => CampaignModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
        return <CampaignModel>[];
      },
    );
  }

  /// GET /api/v1/campaigns/:id
  Future<ApiResponseModel<CampaignModel>> getCampaignById(String id) async {
    return _http.get<CampaignModel>(
      ApiConstants.campaignOne(id),
      requiresAuth: true,
      create: (data) {
        final map = data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
        return CampaignModel.fromJson(map);
      },
    );
  }

  /// POST /api/v1/campaigns
  Future<ApiResponseModel<CampaignModel>> createCampaign(Map<String, dynamic> data) async {
    return _http.post<CampaignModel>(
      ApiConstants.campaigns,
      body: data,
      requiresAuth: true,
      create: (res) {
        final map = res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{};
        return CampaignModel.fromJson(map);
      },
    );
  }

  /// POST /api/v1/uploads (general campaign media / images / PDF, max 50 MB)
  Future<ApiResponseModel<Map<String, dynamic>>> uploadCreativeFile(String filePath) async {
    return _http.uploadFile(
      filePath: filePath,
      endpoint: ApiConstants.uploads,
      purpose: 'campaigns',
      fileField: 'file',
      requiresAuth: true,
    );
  }

  /// POST /api/v1/uploads/video (video creative upload, field 'video', max 500 MB)
  Future<ApiResponseModel<Map<String, dynamic>>> uploadVideoFile(String filePath) async {
    return _http.uploadFile(
      filePath: filePath,
      endpoint: ApiConstants.uploadsVideo,
      purpose: 'campaigns',
      fileField: 'video',
      requiresAuth: true,
      timeout: const Duration(minutes: 5),
    );
  }

  /// POST /api/v1/uploads/document (offline payment proof / compliance documents, field 'file')
  Future<ApiResponseModel<Map<String, dynamic>>> uploadDocumentFile(
    String filePath, {
    String purpose = 'campaign',
  }) async {
    return _http.uploadFile(
      filePath: filePath,
      endpoint: ApiConstants.uploadsDocument,
      purpose: purpose,
      fileField: 'file',
      requiresAuth: true,
      timeout: const Duration(minutes: 2),
    );
  }

  /// PUT /api/v1/campaigns/:id or PATCH
  Future<ApiResponseModel<CampaignModel>> updateCampaign(String id, Map<String, dynamic> data) async {
    return _http.put<CampaignModel>(
      ApiConstants.campaignOne(id),
      body: data,
      requiresAuth: true,
      create: (res) {
        final map = res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{};
        return CampaignModel.fromJson(map);
      },
    );
  }

  /// DELETE /api/v1/campaigns/:id
  Future<ApiResponseModel<dynamic>> deleteCampaign(String id) async {
    return _http.delete<dynamic>(
      ApiConstants.campaignOne(id),
      requiresAuth: true,
      create: (data) => data,
    );
  }

  /// POST /api/v1/campaigns/:id/submit
  Future<ApiResponseModel<CampaignModel>> submitCampaign(String id) async {
    return _http.post<CampaignModel>(
      ApiConstants.campaignSubmit(id),
      body: {},
      requiresAuth: true,
      create: (res) {
        final map = res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{};
        return CampaignModel.fromJson(map);
      },
    );
  }

  /// POST /api/v1/campaigns/:id/start
  Future<ApiResponseModel<dynamic>> startCampaign(String id) async {
    return _http.post<dynamic>(
      ApiConstants.campaignStart(id),
      body: {},
      requiresAuth: true,
      create: (data) => data,
    );
  }

  /// POST /api/v1/campaigns/:id/pause
  Future<ApiResponseModel<dynamic>> pauseCampaign(String id) async {
    return _http.post<dynamic>(
      ApiConstants.campaignPause(id),
      body: {},
      requiresAuth: true,
      create: (data) => data,
    );
  }

  /// POST /api/v1/campaigns/:id/stop
  Future<ApiResponseModel<dynamic>> stopCampaign(String id) async {
    return _http.post<dynamic>(
      ApiConstants.campaignStop(id),
      body: {},
      requiresAuth: true,
      create: (data) => data,
    );
  }

  /// POST /api/v1/campaigns/:id/end
  Future<ApiResponseModel<dynamic>> endCampaign(String id) async {
    return _http.post<dynamic>(
      ApiConstants.campaignEnd(id),
      body: {},
      requiresAuth: true,
      create: (data) => data,
    );
  }

  /// POST /api/v1/campaigns/:id/complete
  Future<ApiResponseModel<dynamic>> completeCampaign(String id) async {
    return _http.post<dynamic>(
      ApiConstants.campaignComplete(id),
      body: {},
      requiresAuth: true,
      create: (data) => data,
    );
  }

  // ==========================================================
  // SECTION 2: Telematics, Fleet & Slot Options
  // ==========================================================

  /// GET /api/v1/campaigns/fleet-options
  Future<ApiResponseModel<List<FleetOptionModel>>> getFleetOptions() async {
    return _http.get<List<FleetOptionModel>>(
      ApiConstants.campaignFleetOptions,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => FleetOptionModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List)
              .whereType<Map>()
              .map((item) => FleetOptionModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
        return <FleetOptionModel>[];
      },
    );
  }

  /// GET /api/v1/campaigns/slots/availability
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

  /// GET /api/v1/campaigns/mqtt-status
  Future<ApiResponseModel<Map<String, dynamic>>> getMqttStatus() async {
    return _http.get<Map<String, dynamic>>(
      ApiConstants.campaignMqttStatus,
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  // ==========================================================
  // SECTION 2B: Geofencing & Place Targeting
  // ==========================================================

  /// POST /api/v1/google-apis/demo/places (no auth required per API doc)
  Future<ApiResponseModel<List<GooglePlaceItemModel>>> searchPlaces(String query) async {
    return _http.post<List<GooglePlaceItemModel>>(
      ApiConstants.googlePlacesDemo,
      body: {'query': query},
      requiresAuth: false,
      create: (data) {
        if (data is Map && data['places'] is List) {
          return (data['places'] as List)
              .whereType<Map>()
              .map((p) => GooglePlaceItemModel.fromJson(Map<String, dynamic>.from(p)))
              .toList();
        }
        if (data is List) {
          return data
              .whereType<Map>()
              .map((p) => GooglePlaceItemModel.fromJson(Map<String, dynamic>.from(p)))
              .toList();
        }
        return <GooglePlaceItemModel>[];
      },
    );
  }

  /// POST /api/v1/campaigns/targeting/preview
  Future<ApiResponseModel<CampaignLocationCoverageModel>> previewCampaignTargeting(
    Map<String, dynamic> data,
  ) async {
    return _http.post<CampaignLocationCoverageModel>(
      ApiConstants.campaignTargetingPreview,
      body: data,
      requiresAuth: true,
      create: (res) {
        final map = res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{};
        return CampaignLocationCoverageModel.fromJson(map);
      },
    );
  }

  /// POST /api/v1/campaigns/targeting/availability
  Future<ApiResponseModel<GeofenceAvailabilityModel>> checkTargetingAvailability(
    Map<String, dynamic> data,
  ) async {
    return _http.post<GeofenceAvailabilityModel>(
      ApiConstants.campaignTargetingAvailability,
      body: data,
      requiresAuth: true,
      create: (res) {
        final map = res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{};
        return GeofenceAvailabilityModel.fromJson(map);
      },
    );
  }

  /// GET /api/v1/campaigns/:id/locations
  Future<ApiResponseModel<CampaignLocationCoverageModel>> getCampaignLocations(String id) async {
    return _http.get<CampaignLocationCoverageModel>(
      ApiConstants.campaignLocations(id),
      requiresAuth: true,
      create: (res) {
        final map = res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{};
        return CampaignLocationCoverageModel.fromJson(map);
      },
    );
  }

  // ==========================================================
  // SECTION 3: Analytics & Reviews
  // ==========================================================

  /// GET /api/v1/campaigns/analytics/overview
  Future<ApiResponseModel<Map<String, dynamic>>> getOverviewAnalytics() async {
    return _http.get<Map<String, dynamic>>(
      ApiConstants.campaignAnalyticsOverview,
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  /// GET /api/v1/campaigns/:id/analytics (Raw full payload matching fronted campaignAnalytics)
  Future<ApiResponseModel<Map<String, dynamic>>> getCampaignAnalyticsMap(String id) async {
    return _http.get<Map<String, dynamic>>(
      ApiConstants.campaignAnalytics(id),
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  /// GET /api/v1/campaigns/:id/analytics
  Future<ApiResponseModel<CampaignStats>> getCampaignAnalytics(String id) async {
    return _http.get<CampaignStats>(
      ApiConstants.campaignAnalytics(id),
      requiresAuth: true,
      create: (data) {
        final map = data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
        return CampaignStats.fromJson(map);
      },
    );
  }

  /// GET /api/v1/campaigns/:id/reviews (Structured object containing count, averages, reviews)
  Future<ApiResponseModel<CampaignReviewsData>> getCampaignReviewsData(String id) async {
    return _http.get<CampaignReviewsData>(
      ApiConstants.campaignReviews(id),
      requiresAuth: true,
      create: (data) {
        if (data is Map) {
          return CampaignReviewsData.fromJson(Map<String, dynamic>.from(data));
        }
        return CampaignReviewsData();
      },
    );
  }

  /// GET /api/v1/campaigns/:id/reviews
  Future<ApiResponseModel<List<CampaignReviewModel>>> getCampaignReviews(String id) async {
    return _http.get<List<CampaignReviewModel>>(
      ApiConstants.campaignReviews(id),
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => CampaignReviewModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List)
              .whereType<Map>()
              .map((item) => CampaignReviewModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
        return <CampaignReviewModel>[];
      },
    );
  }

  // ==========================================================
  // SECTION 4: Payments & Billing
  // ==========================================================

  /// POST /api/v1/campaigns/:id/pay
  Future<ApiResponseModel<Map<String, dynamic>>> initiatePayment(String id) async {
    return _http.post<Map<String, dynamic>>(
      ApiConstants.campaignPay(id),
      body: {},
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  /// POST /api/v1/campaigns/:id/confirm-payment
  Future<ApiResponseModel<Map<String, dynamic>>> confirmPayment(String id, Map<String, dynamic> data) async {
    return _http.post<Map<String, dynamic>>(
      ApiConstants.campaignPayConfirm(id),
      body: data,
      requiresAuth: true,
      create: (res) => res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{},
    );
  }

  /// POST /api/v1/campaigns/:id/record-offline-payment
  Future<ApiResponseModel<Map<String, dynamic>>> recordOfflinePayment(String id, Map<String, dynamic> data) async {
    return _http.post<Map<String, dynamic>>(
      ApiConstants.campaignRecordOfflinePayment(id),
      body: data,
      requiresAuth: true,
      create: (res) => res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{},
    );
  }

  /// POST /api/v1/campaigns/:id/share-payment-link
  Future<ApiResponseModel<Map<String, dynamic>>> sharePaymentLink(String id, Map<String, dynamic> data) async {
    final res = await _http.post<Map<String, dynamic>>(
      ApiConstants.campaignSharePaymentLink(id),
      body: data,
      requiresAuth: true,
      create: (res) => res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{},
    );
    final inner = res.data;
    if (res.success && inner != null) {
      final innerSuccess = inner['success'];
      final bool resolvedSuccess = innerSuccess is bool
          ? innerSuccess
          : (innerSuccess == null ? true : innerSuccess.toString().toLowerCase() == 'true');
      final innerMsg = inner['message']?.toString().trim();
      return ApiResponseModel<Map<String, dynamic>>(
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

  /// GET /api/v1/billing/wallet
  Future<ApiResponseModel<Map<String, dynamic>>> getWalletBalance() async {
    return _http.get<Map<String, dynamic>>(
      ApiConstants.billingWallet,
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  /// GET /api/v1/billing/invoices
  Future<ApiResponseModel<dynamic>> getInvoices({int page = 1, int limit = 20}) async {
    return _http.get<dynamic>(
      ApiConstants.billingInvoices,
      queryParams: {'page': page, 'limit': limit},
      requiresAuth: true,
      create: (data) => data,
    );
  }

  /// GET /api/v1/billing/transactions
  Future<ApiResponseModel<dynamic>> getTransactions([Map<String, dynamic>? params]) async {
    return _http.get<dynamic>(
      ApiConstants.billingTransactions,
      queryParams: params,
      requiresAuth: true,
      create: (data) => data,
    );
  }

  /// GET /api/v1/reports
  Future<ApiResponseModel<List<AdvertiserReportModel>>> getReports([Map<String, dynamic>? queryParams]) async {
    return _http.get<List<AdvertiserReportModel>>(
      ApiConstants.reports,
      queryParams: queryParams ?? {'page': 1, 'limit': 100},
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => AdvertiserReportModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map &&
            (data['rows'] is List ||
                data['items'] is List ||
                data['reports'] is List ||
                data['data'] is List)) {
          final list = (data['rows'] ?? data['items'] ?? data['reports'] ?? data['data']) as List;
          return list
              .whereType<Map>()
              .map((item) => AdvertiserReportModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
        return <AdvertiserReportModel>[];
      },
    );
  }

  /// POST /api/v1/reports/generate
  Future<ApiResponseModel<AdvertiserReportModel>> generateReport(Map<String, dynamic> body) async {
    return _http.post<AdvertiserReportModel>(
      ApiConstants.reportGenerate,
      body: body,
      requiresAuth: true,
      create: (data) {
        if (data is Map) {
          return AdvertiserReportModel.fromJson(Map<String, dynamic>.from(data));
        }
        return AdvertiserReportModel(
          id: '${DateTime.now().millisecondsSinceEpoch}',
          title: (body['reportType'] ?? 'campaign_performance').toString(),
          format: (body['format'] ?? 'csv').toString().toUpperCase(),
          generatedOn: '—',
        );
      },
    );
  }

  /// Download real generated report file from backend `file_url`
  Future<({bool success, Uint8List? bytes, String? filename, String? errorMessage})> downloadReportFile(
    String fileUrl,
  ) {
    return _http.downloadBinary(fileUrl, requiresAuth: true);
  }

  // ==========================================================
  // SECTION 5: Advertiser Organization & Profile
  // ==========================================================

  /// GET /api/v1/advertisers/:id
  Future<ApiResponseModel<Map<String, dynamic>>> getAdvertiserProfile(String id) async {
    return _http.get<Map<String, dynamic>>(
      ApiConstants.advertiserOne(id),
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  /// PATCH /api/v1/advertisers/:id
  Future<ApiResponseModel<Map<String, dynamic>>> updateAdvertiserProfile(String id, Map<String, dynamic> data) async {
    return _http.patch<Map<String, dynamic>>(
      ApiConstants.advertiserOne(id),
      body: data,
      requiresAuth: true,
      create: (res) => res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{},
    );
  }

  // ==========================================================
  // SECTION 6: Billing & Invoices (Admin Panel Parity)
  // ==========================================================

  /// GET /api/v1/billing/invoices
  Future<ApiResponseModel<List<AdvertiserInvoiceModel>>> getBillingInvoices() async {
    return _http.get<List<AdvertiserInvoiceModel>>(
      ApiConstants.billingInvoices,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => AdvertiserInvoiceModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List)
              .whereType<Map>()
              .map((item) => AdvertiserInvoiceModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List)
              .whereType<Map>()
              .map((item) => AdvertiserInvoiceModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
        return <AdvertiserInvoiceModel>[];
      },
    );
  }

  /// GET /api/v1/billing/transactions
  Future<ApiResponseModel<List<AdvertiserTransactionModel>>> getBillingTransactions({
    Map<String, dynamic>? queryParams,
  }) async {
    return _http.get<List<AdvertiserTransactionModel>>(
      ApiConstants.billingTransactions,
      queryParams: queryParams,
      requiresAuth: true,
      create: (data) {
        if (data is List) {
          return data
              .whereType<Map>()
              .map((item) => AdvertiserTransactionModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['rows'] is List) {
          return (data['rows'] as List)
              .whereType<Map>()
              .map((item) => AdvertiserTransactionModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (data is Map && data['items'] is List) {
          return (data['items'] as List)
              .whereType<Map>()
              .map((item) => AdvertiserTransactionModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }
        return <AdvertiserTransactionModel>[];
      },
    );
  }

  /// GET /api/v1/billing/wallet
  Future<ApiResponseModel<Map<String, dynamic>>> getBillingWallet() async {
    return _http.get<Map<String, dynamic>>(
      ApiConstants.billingWallet,
      requiresAuth: true,
      create: (data) => data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
    );
  }

  /// GET /api/v1/billing/invoices/:id
  Future<ApiResponseModel<AdvertiserInvoiceModel>> getBillingInvoiceOne(String id) async {
    return _http.get<AdvertiserInvoiceModel>(
      ApiConstants.billingInvoiceOne(id),
      requiresAuth: true,
      create: (data) => AdvertiserInvoiceModel.fromJson(data is Map ? Map<String, dynamic>.from(data) : {}),
    );
  }

  /// GET /api/v1/billing/invoices/:id/html — real tax invoice HTML document
  Future<({bool success, Uint8List? bytes, String? filename, String? errorMessage})> downloadInvoiceHtml(
    String invoiceId, {
    bool print = false,
  }) {
    final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final query = print ? '?print=true' : '';
    final url = '$base${ApiConstants.billingInvoiceHtml(invoiceId)}$query';
    return _http.downloadBinary(url, requiresAuth: true);
  }

  /// GET /api/v1/campaigns/:id/public-invoice — public campaign tax invoice fallback
  Future<({bool success, Uint8List? bytes, String? filename, String? errorMessage})> downloadCampaignPublicInvoice(
    String campaignId, {
    String? token,
    bool print = false,
  }) {
    final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final params = <String>[];
    if (token != null && token.trim().isNotEmpty) {
      params.add('token=${Uri.encodeComponent(token.trim())}');
    }
    if (print) {
      params.add('print=true');
    }
    final query = params.isNotEmpty ? '?${params.join('&')}' : '';
    final url = '$base${ApiConstants.campaignPublicInvoice(campaignId)}$query';
    return _http.downloadBinary(url, requiresAuth: true);
  }

  /// GET /api/v1/notifications/settings
  Future<ApiResponseModel<dynamic>> getNotificationSettings() async {
    return _http.get(ApiConstants.notificationSettings, requiresAuth: true);
  }

  /// PATCH /api/v1/notifications/settings
  Future<ApiResponseModel<dynamic>> updateNotificationSettings(Map<String, dynamic> data) async {
    return _http.patch(ApiConstants.notificationSettings, body: data, requiresAuth: true);
  }

  /// GET /api/v1/content/:type?role=...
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

  /// POST /api/v1/uploads (for support attachments)
  Future<ApiResponseModel<Map<String, dynamic>>> uploadSupportFile(String filePath) async {
    return _http.uploadFile(
      filePath: filePath,
      purpose: 'support',
      requiresAuth: true,
    );
  }

  /// POST /api/v1/support/tickets
  Future<ApiResponseModel<dynamic>> createTicket(Map<String, dynamic> data) async {
    return _http.post(
      ApiConstants.createSupportTicket,
      body: data,
      requiresAuth: true,
    );
  }

  /// GET /api/v1/me/support/tickets
  Future<ApiResponseModel<dynamic>> getMyTickets({int page = 1, int limit = 20}) async {
    return _http.get(
      ApiConstants.supportTickets,
      queryParams: {'page': page, 'limit': limit},
      requiresAuth: true,
    );
  }

  /// GET /api/v1/support/tickets/:id — ticket details + conversation messages
  Future<ApiResponseModel<dynamic>> getTicketDetails(String id) async {
    return _http.get(
      ApiConstants.supportTicketOne(id),
      requiresAuth: true,
    );
  }

  /// POST /api/v1/support/tickets/:id/messages — two-way reply to ticket thread
  Future<ApiResponseModel<dynamic>> replyToTicket(
    String id, {
    required String body,
    List<Map<String, dynamic>>? attachments,
  }) async {
    final payload = <String, dynamic>{
      'body': body,
      'message': body,
      if (attachments != null && attachments.isNotEmpty) 'attachments': attachments,
    };
    return _http.post(
      ApiConstants.supportTicketMessages(id),
      body: payload,
      requiresAuth: true,
    );
  }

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

  /// POST /api/v1/notifications/:id/read
  Future<ApiResponseModel<dynamic>> markNotificationRead(String id) async {
    return _http.post(ApiConstants.notificationRead(id), requiresAuth: true);
  }

  /// POST /api/v1/notifications/read-all
  Future<ApiResponseModel<dynamic>> markAllNotificationsRead() async {
    return _http.post(ApiConstants.notificationReadAll, requiresAuth: true);
  }

  /// DELETE /api/v1/notifications/:id
  Future<ApiResponseModel<dynamic>> deleteNotification(String id) async {
    return _http.delete(ApiConstants.notificationDelete(id), requiresAuth: true);
  }

  /// GET /api/v1/campaigns/leads/summary — Per-advertisement scan counts vs. lead counts
  Future<ApiResponseModel<CampaignLeadSummaryResult>> getCampaignLeadsSummary({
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

    final res = await _http.get<List<CampaignLeadSummaryRow>>(
      ApiConstants.campaignLeadsSummary,
      queryParams: query,
      requiresAuth: true,
      create: (data) => _parseLeadSummaryRows(data),
    );

    final list = res.data ?? const <CampaignLeadSummaryRow>[];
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
            .map((e) => CampaignLeadCampaignOption.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <CampaignLeadCampaignOption>[];

    return ApiResponseModel<CampaignLeadSummaryResult>(
      success: res.success,
      message: res.message,
      error: res.error,
      errors: res.errors,
      statusCode: res.statusCode,
      meta: res.meta,
      data: CampaignLeadSummaryResult(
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

  /// GET /api/v1/campaigns/leads — Paginated campaign QR enquiry leads
  Future<ApiResponseModel<CampaignLeadsPageResult>> getCampaignLeads({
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

    final res = await _http.get<List<CampaignLeadModel>>(
      ApiConstants.campaignLeads,
      queryParams: query,
      requiresAuth: true,
      create: (data) => _parseLeadList(data),
    );

    final list = res.data ?? const <CampaignLeadModel>[];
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

    return ApiResponseModel<CampaignLeadsPageResult>(
      success: res.success,
      message: res.message,
      error: res.error,
      errors: res.errors,
      statusCode: res.statusCode,
      meta: res.meta,
      data: CampaignLeadsPageResult(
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

  /// GET /api/v1/campaigns/leads/:leadId — Individual lead detail
  Future<ApiResponseModel<CampaignLeadModel>> getCampaignLeadDetails(String leadId) async {
    return _http.get<CampaignLeadModel>(
      ApiConstants.campaignLeadOne(leadId),
      requiresAuth: true,
      create: (data) {
        if (data is Map) {
          return CampaignLeadModel.fromJson(Map<String, dynamic>.from(data));
        }
        return const CampaignLeadModel(id: '', name: '', phone: '');
      },
    );
  }

  /// GET /api/v1/campaigns/leads/:leadId/followups — Contact history for one lead
  Future<ApiResponseModel<List<CampaignLeadFollowupModel>>> getCampaignLeadFollowups(
    String leadId,
  ) async {
    return _http.get<List<CampaignLeadFollowupModel>>(
      ApiConstants.campaignLeadFollowups(leadId),
      requiresAuth: true,
      create: (data) => _parseFollowupList(data),
    );
  }

  /// POST /api/v1/campaigns/leads/:leadId/followups — Log follow-up note
  Future<ApiResponseModel<CampaignLeadFollowupModel?>> addCampaignLeadFollowup(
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

    return _http.post<CampaignLeadFollowupModel?>(
      ApiConstants.campaignLeadFollowups(leadId),
      body: body,
      requiresAuth: true,
      create: (data) => data is Map
          ? CampaignLeadFollowupModel.fromJson(Map<String, dynamic>.from(data))
          : null,
    );
  }

  /// PATCH /api/v1/campaigns/leads/:leadId/contact — Toggle contacted state
  Future<ApiResponseModel<CampaignLeadModel?>> updateCampaignLeadContacted(
    String leadId,
    bool contacted,
  ) async {
    return _http.patch<CampaignLeadModel?>(
      ApiConstants.campaignLeadContact(leadId),
      body: {'contacted': contacted},
      requiresAuth: true,
      create: (data) => data is Map
          ? CampaignLeadModel.fromJson(Map<String, dynamic>.from(data))
          : null,
    );
  }

  /// GET /api/v1/campaigns/:id/leads — Up to 500 leads for a specific campaign
  Future<ApiResponseModel<List<CampaignLeadModel>>> getCampaignLeadsByCampaign(String campaignId) async {
    return _http.get<List<CampaignLeadModel>>(
      ApiConstants.campaignLeadsByCampaign(campaignId),
      requiresAuth: true,
      create: (data) => _parseLeadList(data),
    );
  }

  List<CampaignLeadSummaryRow> _parseLeadSummaryRows(dynamic data) {
    dynamic rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map) {
      rawList = data['rows'] ?? data['items'] ?? data['data'];
    }
    if (rawList is! List) return <CampaignLeadSummaryRow>[];
    return rawList
        .whereType<Map>()
        .map((e) => CampaignLeadSummaryRow.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  List<CampaignLeadFollowupModel> _parseFollowupList(dynamic data) {
    dynamic rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map) {
      rawList = data['rows'] ?? data['items'] ?? data['followups'] ?? data['data'];
    }
    if (rawList is! List) return <CampaignLeadFollowupModel>[];
    return rawList
        .whereType<Map>()
        .map((e) => CampaignLeadFollowupModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  List<CampaignLeadModel> _parseLeadList(dynamic data) {
    dynamic rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map) {
      rawList = data['rows'] ?? data['items'] ?? data['leads'] ?? data['data'];
    }
    if (rawList is! List) return <CampaignLeadModel>[];
    return rawList
        .whereType<Map>()
        .map((e) => CampaignLeadModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}

