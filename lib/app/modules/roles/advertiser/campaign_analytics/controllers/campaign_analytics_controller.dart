import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/services/advertiser_service.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';

class CampaignAnalyticsController extends GetxController {
  static CampaignAnalyticsController get to => Get.find<CampaignAnalyticsController>();

  final AdvertiserService _service = AdvertiserService.to;

  // Active state & filters matching CampaignAnalyticsPage.jsx
  final RxList<CampaignModel> campaigns = <CampaignModel>[].obs;
  final RxString selectedCampaignId = 'all'.obs;
  final RxString activeTab = 'overview'.obs; // 'overview' | 'qr'
  final RxString period = 'all'.obs; // '7d' | '30d' | 'all'

  // Loading & Action states
  final RxBool isLoading = false.obs;
  final RxBool refreshing = false.obs;
  final RxBool isExporting = false.obs;

  // Analytics response & reviews from backend (with scope guard)
  final RxMap<String, dynamic> analyticsData = <String, dynamic>{}.obs;
  final RxString loadedScope = ''.obs;
  final Rx<CampaignReviewsData?> reviewsData = Rx<CampaignReviewsData?>(null);
  final RxString reviewsScope = ''.obs;

  // Pagination states
  final RxInt telemetryPage = 1.obs;
  final RxInt telemetryPageSize = 10.obs;

  @override
  void onInit() {
    super.onInit();
    _initArgs();
    initLoad();
  }

  void _initArgs() {
    final dynamic args = Get.arguments;
    if (args is CampaignModel) {
      selectedCampaignId.value = args.id;
    } else if (args is Map) {
      if (args['campaign'] is CampaignModel) {
        selectedCampaignId.value = (args['campaign'] as CampaignModel).id;
      } else if (args['id'] != null) {
        selectedCampaignId.value = args['id'].toString();
      } else if (args['campaignId'] != null) {
        selectedCampaignId.value = args['campaignId'].toString();
      }
    }
  }

  Future<void> initLoad() async {
    isLoading.value = true;
    try {
      await Future.wait([
        loadCampaigns(),
        loadCampaignAnalytics(selectedCampaignId.value),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  /// Load campaign list for selector dropdown
  Future<void> loadCampaigns() async {
    try {
      final res = await _service.getCampaigns(page: 1, limit: 100);
      if (res.success && res.data != null) {
        campaigns.assignAll(res.data!);
      }
    } catch (e) {
      debugPrint('Error loading campaigns list in analytics: $e');
    }
  }

  /// Load live analytics & reviews
  Future<void> loadCampaignAnalytics(String targetId) async {
    final normalizedTarget = targetId.trim().isEmpty ? 'all' : targetId.trim();
    try {
      final analyticsFuture = _service.getCampaignAnalyticsMap(normalizedTarget);
      final reviewsFuture = normalizedTarget != 'all'
          ? _service.getCampaignReviewsData(normalizedTarget)
          : Future.value(null);

      final res = await analyticsFuture;
      if (res.success && res.data != null) {
        analyticsData.assignAll(res.data!);
        loadedScope.value = normalizedTarget;
      } else {
        analyticsData.clear();
        loadedScope.value = '';
      }

      if (normalizedTarget != 'all') {
        final revRes = await reviewsFuture;
        reviewsScope.value = normalizedTarget;
        if (revRes != null && revRes.success && revRes.data != null) {
          reviewsData.value = revRes.data;
        } else {
          reviewsData.value = CampaignReviewsData();
        }
      } else {
        reviewsData.value = null;
        reviewsScope.value = '';
      }
    } catch (e) {
      debugPrint('Error loading campaign analytics ($normalizedTarget): $e');
    }
  }

  /// Refresh all data
  Future<void> handleRefresh() async {
    refreshing.value = true;
    try {
      final target = selectedCampaignId.value.isNotEmpty ? selectedCampaignId.value : 'all';
      await Future.wait([
        loadCampaigns(),
        loadCampaignAnalytics(target),
      ]);
    } finally {
      refreshing.value = false;
    }
  }

  /// Switch campaign from dropdown
  void handleCampaignChange(String newVal) {
    selectedCampaignId.value = newVal;
    telemetryPage.value = 1;
    loadCampaignAnalytics(newVal);
  }

  void setActiveTab(String tab) {
    activeTab.value = tab == 'qr' ? 'qr' : 'overview';
  }

  void setPeriod(String p) {
    period.value = p;
    telemetryPage.value = 1;
  }

  // ==========================================================
  // RESOLVED GETTERS (STRICT ADMIN PANEL ALIGNMENT)
  // ==========================================================

  bool get isOverview =>
      selectedCampaignId.value.trim().isEmpty || selectedCampaignId.value == 'all';

  CampaignModel? get currentCampaign {
    if (isOverview) return null;
    return campaigns.firstWhereOrNull(
      (c) => c.id == selectedCampaignId.value || c.code == selectedCampaignId.value,
    );
  }

  /// Prevents stale previous-scope data from showing while switching campaigns
  Map<String, dynamic>? get scopedAnalytics {
    if (analyticsData.isEmpty) return null;
    if (isOverview) {
      if (analyticsData['isOverview'] == true || loadedScope.value == 'all') {
        return analyticsData;
      }
      return null;
    }
    if (analyticsData['isOverview'] == true) return null;
    final requested = currentCampaign?.id ?? selectedCampaignId.value;
    final payloadId = analyticsData['campaignId']?.toString();
    if (loadedScope.value == selectedCampaignId.value ||
        loadedScope.value == requested ||
        payloadId == requested) {
      return analyticsData;
    }
    return null;
  }

  CampaignReviewsData? get selectedReviews {
    if (isOverview) return null;
    final requested = currentCampaign?.id ?? selectedCampaignId.value;
    if (reviewsScope.value == selectedCampaignId.value || reviewsScope.value == requested) {
      return reviewsData.value;
    }
    return null;
  }

  Map<String, dynamic>? get _kpisMap {
    final kpis = scopedAnalytics?['kpis'];
    return kpis is Map ? Map<String, dynamic>.from(kpis) : null;
  }

  num? _metric(dynamic value) {
    if (value == null) return null;
    final parsed = num.tryParse(value.toString());
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }

  String formatInt(num? value) {
    if (value == null) return '—';
    return NumberFormat('#,##,##0', 'en_IN').format(value.round());
  }

  String formatMoney(num? value) {
    if (value == null) return '—';
    return '₹ ${NumberFormat('#,##,##0.##', 'en_IN').format(value)}';
  }

  String localizedCampaignStatus(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'live':
        return 'live_status'.tr;
      case 'approved':
        return 'status_approved'.tr;
      case 'pending_approval':
      case 'pending':
        return 'status_under_review'.tr;
      case 'paused':
        return 'status_paused'.tr;
      case 'completed':
        return 'status_completed'.tr;
      case 'rejected':
        return 'status_rejected'.tr;
      case 'draft':
        return 'draft'.tr;
      case 'active':
        return 'active_status_label'.tr;
      case 'idle':
        return 'idle_status_label'.tr;
      default:
        return raw.isEmpty ? '—' : raw.replaceAll('_', ' ');
    }
  }

  String get title {
    if (isOverview) return 'all_campaigns_overview'.tr;
    final t = scopedAnalytics?['title']?.toString() ?? currentCampaign?.title;
    if (t != null && t.trim().isNotEmpty) return t;
    return 'campaign_analytics'.tr;
  }

  String get code {
    if (isOverview) return 'ALL-CAMPAIGNS';
    return scopedAnalytics?['code']?.toString() ??
        currentCampaign?.code ??
        selectedCampaignId.value;
  }

  String get rawStatus {
    if (isOverview) {
      return campaigns.any((c) => c.isLive) ? 'live' : 'idle';
    }
    return scopedAnalytics?['status']?.toString() ?? currentCampaign?.status ?? '';
  }

  String get status => localizedCampaignStatus(rawStatus);

  double _getCampTotal(CampaignModel? c) {
    if (c == null) return 0.0;
    if (c.paymentBreakdown != null) {
      final total = double.tryParse(c.paymentBreakdown!['totalAmount']?.toString() ?? '');
      if (total != null && total > 0) return total;
    }
    return c.rawBudget ?? 0.0;
  }

  double? get budgetNum {
    final s = scopedAnalytics;
    if (s != null) {
      final val = _metric(
        s['totalAmount'] ??
            s['totalBudget'] ??
            s['budget'] ??
            _kpisMap?['totalAmount'] ??
            _kpisMap?['totalBudget'] ??
            _kpisMap?['budget'],
      );
      if (val != null) return val.toDouble();
    }
    if (!isOverview && currentCampaign != null) {
      return _getCampTotal(currentCampaign);
    }
    if (isOverview && scopedAnalytics == null && campaigns.isEmpty) return null;
    return null;
  }

  double get budget => budgetNum ?? 0.0;

  double? get spentNum {
    final s = scopedAnalytics;
    if (s == null) return null;
    return _metric(s['spent'] ?? s['amountSpent'] ?? _kpisMap?['spent'])?.toDouble();
  }

  double get spent => spentNum ?? 0.0;

  int? get impressionsNum {
    final s = scopedAnalytics;
    if (s == null) return null;
    return _metric(
      s['impressionsDelivered'] ??
          s['impressions'] ??
          _kpisMap?['impressionsDelivered'] ??
          _kpisMap?['impressions'],
    )?.round();
  }

  int get impressions => impressionsNum ?? 0;

  int? get playbacksNum {
    final s = scopedAnalytics;
    if (s == null) return null;
    return _metric(
      s['totalPlaybacks'] ??
          s['playbacks'] ??
          s['screensPlayed'] ??
          _kpisMap?['totalPlaybacks'] ??
          _kpisMap?['playbacks'],
    )?.round();
  }

  int get playbacks => playbacksNum ?? 0;

  int? get scansNum {
    final s = scopedAnalytics;
    if (s == null) return null;
    return _metric(
      s['totalScans'] ??
          s['totalQrScans'] ??
          s['qrScans'] ??
          s['scans'] ??
          _kpisMap?['totalScans'] ??
          _kpisMap?['totalQrScans'],
    )?.round();
  }

  int get scans => scansNum ?? 0;

  String get formattedImpressions => formatInt(impressionsNum);
  String get formattedPlaybacks => formatInt(playbacksNum);
  String get formattedScans => formatInt(scansNum);
  String get formattedBudget => formatMoney(budgetNum);

  int get budgetUtilization {
    if (budget <= 0) return 0;
    return ((spent / budget) * 100).clamp(0, 100).round();
  }

  int get cpm {
    if (impressions > 0) {
      return ((spent / impressions) * 1000).round();
    }
    if (playbacks > 0) {
      return ((spent / playbacks) * 1000).round();
    }
    return 0;
  }

  String get ctr {
    if (impressions > 0) {
      return ((scans / impressions) * 100).toStringAsFixed(2);
    }
    return '0.00';
  }

  String get qrCodeValue {
    final raw = scopedAnalytics?['qrCode'] ?? scopedAnalytics?['qr_code'];
    if (raw == null) return '';
    final str = raw.toString().trim();
    return str == 'null' ? '' : str;
  }

  /// Whether single-campaign scope has a valid configured QR code
  bool get hasQrCode => !isOverview && qrCodeValue.isNotEmpty;

  /// True only in single-campaign mode when analytics finished loading without qrCode
  bool get showQrNotConfigured => !isOverview && scopedAnalytics != null && qrCodeValue.isEmpty;

  String get qrRedirectUrl {
    final raw = (scopedAnalytics?['qrRedirectUrl'] ??
            scopedAnalytics?['qr_redirect_url'] ??
            currentCampaign?.qrRedirectUrl ??
            '')
        .toString()
        .trim();
    return raw.isEmpty ? '—' : raw;
  }

  // ==========================================================
  // TAB 1: DAILY TELEMETRY (WORKS IN BOTH OVERVIEW & SINGLE CAMPAIGN)
  // ==========================================================

  List<Map<String, dynamic>> get dailyTelemetry {
    final s = scopedAnalytics;
    if (s == null) return [];

    final rawDaily = s['daily'];
    final list = <Map<String, dynamic>>[];

    if (rawDaily is List && rawDaily.isNotEmpty) {
      for (final item in rawDaily) {
        if (item is Map) {
          final dStr = item['date']?.toString() ?? '';
          final parsedDate = dStr.isNotEmpty ? DateTime.tryParse(dStr) : null;
          final formattedDate = parsedDate != null ? AdvertiserL10n.formatShortDate(parsedDate) : (dStr.isEmpty ? '—' : dStr);
          final impNum = _metric(item['impressions'] ?? item['impressions_delivered']);
          final playNum = _metric(item['screens_played'] ?? item['playbacks'] ?? item['plays']);

          list.add({
            'date': formattedDate,
            'rawDate': dStr,
            'sortMs': parsedDate?.millisecondsSinceEpoch ?? 0,
            'impressions': impNum?.round() ?? 0,
            'playbacks': playNum?.round() ?? 0,
          });
        }
      }
    }

    if (list.isEmpty) return [];

    list.sort((a, b) {
      final ma = a['sortMs'] as int;
      final mb = b['sortMs'] as int;
      if (ma != 0 || mb != 0) return ma.compareTo(mb);
      return (a['rawDate'] as String).compareTo(b['rawDate'] as String);
    });

    if (period.value == '7d') {
      return list.length > 7 ? list.sublist(list.length - 7) : list;
    }
    if (period.value == '30d') {
      return list.length > 30 ? list.sublist(list.length - 30) : list;
    }
    return list;
  }

  List<Map<String, dynamic>> get paginatedTelemetry {
    final all = dailyTelemetry;
    final from = (telemetryPage.value - 1) * telemetryPageSize.value;
    if (from >= all.length) return [];
    final to = (from + telemetryPageSize.value).clamp(0, all.length);
    return all.sublist(from, to);
  }

  int get totalTelemetryPages => (dailyTelemetry.isEmpty)
      ? 1
      : ((dailyTelemetry.length + telemetryPageSize.value - 1) ~/ telemetryPageSize.value);

  // ==========================================================
  // EXPORT CSV HANDLER (EXACT ADMIN PANEL SCHEMA)
  // ==========================================================

  Future<void> handleExportCsv() async {
    final s = scopedAnalytics;
    if (s == null) {
      Get.snackbar(
        'export_failed_title'.tr,
        'analytics_data_not_available_msg'.tr,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    isExporting.value = true;
    try {
      final rawOverviewReviews = s['reviews'] is List
          ? (s['reviews'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
          : <Map<String, dynamic>>[];
      final reportReviews = isOverview
          ? rawOverviewReviews
          : (selectedReviews?.reviews ?? <CampaignReviewItem>[])
              .map((r) => {
                    'id': r.id,
                    'campaignId': r.campaignId ?? currentCampaign?.id ?? '',
                    'createdAt': r.createdAt ?? '',
                    'driverRating': r.driverRating,
                    'busRating': r.busRating,
                    'serviceRating': r.serviceRating,
                    'busNumber': r.busNumber ?? r.vehicleId ?? '',
                    'driverName': r.driverName ?? r.driverId ?? '',
                    'edgeBoxId': r.edgeBoxId ?? r.edgeDeviceId ?? '',
                    'comment': r.comment ?? '',
                  })
              .toList();

      final rawSummary = s['reviewSummary'] is Map ? Map<String, dynamic>.from(s['reviewSummary']) : null;
      final rawSummaryAvgs = rawSummary?['averages'] is Map ? Map<String, dynamic>.from(rawSummary!['averages']) : null;

      final ratingDist = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
      for (final r in reportReviews) {
        final d = double.tryParse(r['driverRating']?.toString() ?? '0') ?? 0;
        final b = double.tryParse(r['busRating']?.toString() ?? '0') ?? 0;
        final sv = double.tryParse(r['serviceRating']?.toString() ?? '0') ?? 0;
        final avg = ((d + b + sv) / 3).round();
        if (avg >= 1 && avg <= 5) {
          ratingDist[avg] = (ratingDist[avg] ?? 0) + 1;
        }
      }

      final rows = <List<dynamic>>[
        ['csv_report_title'.tr, ''],
        ['csv_generated_date'.tr, DateTime.now().toIso8601String()],
        ['csv_scope'.tr, isOverview ? 'csv_all_campaigns'.tr : 'csv_selected_campaign'.tr],
        ['csv_campaign_title'.tr, title],
        ['csv_campaign_code'.tr, code],
        ['status_label'.tr, status],
        ['csv_total_budget_inr'.tr, budgetNum ?? 0],
        ['csv_amount_spent_inr'.tr, spentNum ?? 0],
        ['csv_impressions_delivered'.tr, impressionsNum ?? 0],
        ['csv_screen_playbacks'.tr, playbacksNum ?? 0],
        ['csv_smart_qr_scans'.tr, scansNum ?? 0],
        if (!isOverview) ...[
          ['csv_owner_type'.tr, s['ownerType'] ?? currentCampaign?.ownerType ?? ''],
          ['csv_campaign_type'.tr, AdvertiserL10n.campaignType((s['type'] ?? currentCampaign?.type)?.toString())],
          ['category_label'.tr, AdvertiserL10n.category((s['category'] ?? currentCampaign?.category)?.toString())],
          ['csv_brand_name'.tr, s['brandName'] ?? currentCampaign?.brandName ?? ''],
          ['csv_client_name'.tr, s['clientName'] ?? currentCampaign?.clientName ?? ''],
          ['csv_client_company'.tr, s['clientCompany'] ?? currentCampaign?.clientCompany ?? ''],
          ['csv_description'.tr, s['description'] ?? currentCampaign?.description ?? ''],
          ['csv_objective'.tr, AdvertiserL10n.objective((s['objective'] ?? currentCampaign?.objective)?.toString())],
          ['csv_target_audience'.tr, s['targetAudience'] ?? currentCampaign?.targetAudience ?? ''],
          ['csv_delivery_mode'.tr, AdvertiserL10n.deliveryMode((s['deliveryMode'] ?? currentCampaign?.deliveryMode)?.toString())],
          ['start_date_label'.tr, s['startDate'] ?? currentCampaign?.startDate ?? ''],
          ['end_date_label'.tr, s['endDate'] ?? currentCampaign?.endDate ?? ''],
          ['csv_daily_start_time'.tr, s['broadcastStartTime'] ?? currentCampaign?.broadcastStartTime ?? ''],
          ['csv_daily_end_time'.tr, s['broadcastEndTime'] ?? currentCampaign?.broadcastEndTime ?? ''],
          ['active_days_label'.tr, (s['activeDays'] is List ? (s['activeDays'] as List).map((d) => AdvertiserL10n.dayShort(d.toString())).join(' | ') : currentCampaign?.activeDays.map(AdvertiserL10n.dayShort).join(' | ') ?? '')],
          ['priority_label'.tr, AdvertiserL10n.priority((s['priority'] ?? currentCampaign?.priority)?.toString())],
          ['csv_payment_status'.tr, AdvertiserL10n.paymentStatus((s['paymentStatus'] ?? currentCampaign?.paymentStatus)?.toString())],
        ],
        ['', ''],
        ['csv_rating_summary'.tr, ''],
        ['csv_total_ratings'.tr, isOverview ? (rawSummary?['count'] ?? 0) : (selectedReviews?.count ?? 0)],
        ['csv_avg_driver_rating'.tr, isOverview ? (rawSummaryAvgs?['driver'] ?? 0) : (selectedReviews?.driverAvg ?? 0)],
        ['csv_avg_bus_rating'.tr, isOverview ? (rawSummaryAvgs?['bus'] ?? 0) : (selectedReviews?.busAvg ?? 0)],
        ['csv_avg_service_rating'.tr, isOverview ? (rawSummaryAvgs?['service'] ?? 0) : (selectedReviews?.serviceAvg ?? 0)],
        ['csv_star_ratings'.trParams({'stars': '5'}), ratingDist[5]],
        ['csv_star_ratings'.trParams({'stars': '4'}), ratingDist[4]],
        ['csv_star_ratings'.trParams({'stars': '3'}), ratingDist[3]],
        ['csv_star_ratings'.trParams({'stars': '2'}), ratingDist[2]],
        ['csv_star_ratings'.trParams({'stars': '1'}), ratingDist[1]],
        ['', ''],
        ['csv_daily_performance'.tr, '', ''],
        ['csv_date'.tr, 'csv_impressions'.tr, 'csv_playbacks'.tr],
        ...dailyTelemetry.map((d) => [
              d['rawDate']?.toString() ?? d['date']?.toString() ?? '',
              d['impressions']?.toString() ?? '0',
              d['playbacks']?.toString() ?? '0',
            ]),
      ];

      final overviewCampaigns = s['campaigns'] is List ? s['campaigns'] as List : <dynamic>[];
      if (isOverview && overviewCampaigns.isNotEmpty) {
        rows.add(['', '']);
        rows.add(['csv_campaign_wise_details'.tr, '']);
        rows.add([
          'csv_campaign_id'.tr, 'csv_code'.tr, 'csv_title'.tr, 'status_label'.tr, 'csv_type'.tr, 'category_label'.tr, 'csv_brand'.tr,
          'csv_budget_inr'.tr, 'csv_impressions'.tr, 'csv_playbacks'.tr, 'csv_qr_scans'.tr, 'start_date_label'.tr, 'end_date_label'.tr, 'csv_delivery_mode'.tr,
        ]);
        for (final item in overviewCampaigns.whereType<Map>()) {
          rows.add([
            item['id'] ?? '',
            item['code'] ?? '',
            item['title'] ?? '',
            item['status'] ?? '',
            item['type'] ?? '',
            item['category'] ?? '',
            item['brandName'] ?? '',
            item['budget'] ?? 0,
            item['impressions'] ?? 0,
            item['totalPlaybacks'] ?? 0,
            item['totalScans'] ?? 0,
            item['startDate'] ?? '',
            item['endDate'] ?? '',
            item['deliveryMode'] ?? '',
          ]);
        }
      }

      if (reportReviews.isNotEmpty) {
        rows.add(['', '']);
        rows.add(['csv_individual_ratings'.tr, '']);
        rows.add(['csv_review_id'.tr, 'csv_campaign_id'.tr, 'csv_submitted_at'.tr, 'csv_driver_rating'.tr, 'csv_bus_rating'.tr, 'csv_service_rating'.tr, 'csv_vehicle_bus'.tr, 'csv_driver'.tr, 'csv_edge_device'.tr, 'csv_comment'.tr]);
        for (final r in reportReviews) {
          rows.add([
            r['id'] ?? '',
            r['campaignId'] ?? '',
            r['createdAt'] ?? '',
            r['driverRating'] ?? '',
            r['busRating'] ?? '',
            r['serviceRating'] ?? '',
            r['busNumber'] ?? r['vehicleId'] ?? '',
            r['driverName'] ?? r['driverId'] ?? '',
            r['edgeBoxId'] ?? r['edgeDeviceId'] ?? '',
            r['comment'] ?? '',
          ]);
        }
      }

      final csvContent = rows
          .map((r) => r.map((c) => '"${c.toString().replaceAll('"', '""')}"').join(','))
          .join('\n');

      String? savedPath;
      try {
        final fileName =
            'Analytics_${code.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_')}_${DateTime.now().millisecondsSinceEpoch}.csv';
        final downloadDir = Directory('/storage/emulated/0/Download');
        if (await downloadDir.exists()) {
          final file = File('${downloadDir.path}/$fileName');
          await file.writeAsString(csvContent);
          savedPath = file.path;
        } else {
          final tempDir = Directory.systemTemp;
          final file = File('${tempDir.path}/$fileName');
          await file.writeAsString(csvContent);
          savedPath = file.path;
        }
      } catch (e) {
        debugPrint('File write note: $e');
      }

      _showExportSuccessSheet(csvContent, savedPath);
    } catch (e) {
      Get.snackbar(
        'export_failed_title'.tr,
        'failed_to_generate_csv_err'.trParams({'error': e.toString()}),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isExporting.value = false;
    }
  }

  void _showExportSuccessSheet(String csvContent, String? filePath) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1.2)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.check_circle_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('export_csv_report'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          filePath != null
                              ? 'csv_saved_to_msg'.trParams({'path': filePath})
                              : 'csv_generated_msg'.tr,
                          style: const TextStyle(color: Colors.white70, fontSize: 11),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: 110,
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    csvContent,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: Color(0xFF38BDF8),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: csvContent));
                        Get.back();
                        Get.snackbar(
                          'copied_to_clipboard'.tr,
                          'report_copied_success'.tr,
                          backgroundColor: const Color(0xFF10B981),
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF8B5CF6).withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.copy_rounded, color: Colors.white, size: 16),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text('copy_csv_data'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Text('close_button'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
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
    );
  }
}
