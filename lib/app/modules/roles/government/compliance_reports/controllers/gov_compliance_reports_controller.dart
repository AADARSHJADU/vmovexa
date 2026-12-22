import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/data/services/government_service.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

class GovComplianceReportsController extends GetxController {
  late final GovernmentService _govService;

  final RxString dateRange = '7days'.obs; // '7days' | '30days' | 'month' | 'lastmonth'
  final RxString selectedCategory = 'all'.obs;
  final RxString selectedExcelCampaign = 'all'.obs;
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString viewMode = 'card'.obs; // 'card' | 'table'

  final RxInt currentPage = 1.obs;
  final RxInt itemsPerPage = 6.obs;

  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isExporting = false.obs;

  final Rx<GovAnalyticsModel> analytics = GovAnalyticsModel().obs;
  final RxList<GovCampaignModel> campaigns = <GovCampaignModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    try {
      _govService = Get.find<GovernmentService>();
    } catch (_) {
      _govService = GovernmentService();
    }

    searchController.addListener(() {
      searchQuery.value = searchController.text.trim();
      currentPage.value = 1;
    });

    fetchReportsData();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchReportsData({bool showLoading = true}) async {
    if (showLoading) isLoading.value = true;
    try {
      final range = dateRange.value;
      final cat = selectedCategory.value == 'all' ? null : selectedCategory.value;

      final results = await Future.wait([
        _govService.getAgencyAnalytics(dateRange: range, category: cat),
        _govService.getCampaigns(ownerType: 'government'),
      ]);

      if (results[0].success && results[0].data != null) {
        analytics.value = results[0].data as GovAnalyticsModel;
      }
      if (results[1].success && results[1].data != null) {
        campaigns.value = results[1].data as List<GovCampaignModel>;
      }
    } catch (e) {
      debugPrint('Error fetching compliance reports data: $e');
    } finally {
      if (showLoading) isLoading.value = false;
    }
  }

  Future<void> handleRefresh() async {
    isRefreshing.value = true;
    try {
      await fetchReportsData(showLoading: false);
    } finally {
      isRefreshing.value = false;
    }
  }

  void onDateRangeChanged(String newRange) {
    if (dateRange.value != newRange) {
      dateRange.value = newRange;
      currentPage.value = 1;
      fetchReportsData();
    }
  }

  void onCategoryChanged(String newCategory) {
    if (selectedCategory.value != newCategory) {
      selectedCategory.value = newCategory;
      currentPage.value = 1;
      fetchReportsData();
    }
  }

  // Distinct campaign options for Excel export & Location Breakdown
  List<Map<String, String>> get excelCampaignOptions {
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

  String _campaignNameById(String campaignId) {
    for (final c in campaigns) {
      if ((c.id ?? '').trim() == campaignId.trim()) {
        return c.displayName;
      }
    }
    return campaignId.isEmpty ? '—' : campaignId;
  }

  List<Map<String, dynamic>> get locationImpressionRows {
    final ads = analytics.value.adAnalytics?.advertisements ?? const <GovAdPerformanceItem>[];
    final cid = selectedExcelCampaign.value;
    final rows = <Map<String, dynamic>>[];

    for (final ad in ads) {
      if (cid != 'all' && ad.campaignId != cid) continue;
      final cName = _campaignNameById(ad.campaignId);
      final aName = ad.name.isNotEmpty ? ad.name : ad.id;
      for (final loc in ad.locations) {
        rows.add({
          'campaignName': cName,
          'adName': aName,
          'locationName': loc.name.isNotEmpty ? loc.name : '—',
          'impressions': loc.impressions,
        });
      }
    }
    return rows;
  }

  // Distinct category options for filter (prefer analytics.availableCategories like GovReportsPage.jsx)
  List<String> get availableCategories {
    if (analytics.value.availableCategories.isNotEmpty) {
      return analytics.value.availableCategories;
    }
    final list = <String>{};
    if (campaigns.isNotEmpty) {
      for (final c in campaigns) {
        if (c.category != null && c.category!.trim().isNotEmpty) {
          list.add(c.category!.trim());
        }
      }
    }
    return list.toList();
  }

  int get daysInPeriod {
    final range = dateRange.value;
    if (range == '30days') return 30;
    if (range == 'month') return DateTime.now().day > 0 ? DateTime.now().day : 1;
    if (range == 'lastmonth') {
      final now = DateTime.now();
      return DateTime(now.year, now.month, 0).day;
    }
    return 7;
  }

  int? _tryInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString().trim());
  }

  GovCampaignModel? _findCampaignByIdOrCode(String idStr, String codeStr) {
    for (final c in campaigns) {
      if (idStr.isNotEmpty && (c.id ?? '').trim() == idStr) return c;
      if (codeStr.isNotEmpty && (c.code ?? '').trim() == codeStr) return c;
    }
    return null;
  }

  // Mapped Report Items (matching GovReportsPage.jsx: prefer analytics.topCampaigns, fallback to campaigns)
  List<Map<String, dynamic>> get allReportItems {
    final days = max(1, daysInPeriod);
    final rawTop = analytics.value.rawJson?['topCampaigns'];

    if (rawTop is List) {
      return analytics.value.topCampaigns.whereType<Map>().map((raw) {
        final c = Map<String, dynamic>.from(raw);
        final rawId = (c['id'] ?? '').toString().trim();
        final rawCode = (c['code'] ?? c['campaign_code'] ?? '').toString().trim();
        final matched = _findCampaignByIdOrCode(rawId, rawCode);

        final qrList = c['qrCodes'] is List ? c['qrCodes'] as List : null;
        final firstQrScan = (qrList != null && qrList.isNotEmpty && qrList.first is Map)
            ? _tryInt((qrList.first as Map)['scan_count'])
            : null;

        final scans = _tryInt(c['qrScans'] ?? c['qr_scans_count'] ?? c['qr_scans']) ??
            firstQrScan ??
            matched?.qrScansCount ??
            matched?.clicks ??
            0;
        final unique = _tryInt(c['uniqueScans'] ?? c['unique_scans'] ?? c['qr_unique_scanners']) ??
            matched?.qrUniqueScanners ??
            scans;
        final impressions = _tryInt(c['impressions'] ?? c['impressions_delivered']) ??
            matched?.impressions ??
            0;
        final targetImp = _tryInt(c['targetImpressions'] ?? c['target_impressions'] ?? c['budget']) ??
            matched?.targetImpressions ??
            0;

        final rateStr = impressions > 0
            ? '${((scans / impressions) * 100).toStringAsFixed(2)}%'
            : '0.00%';
        final avgPerDay = (scans / days).round();

        final loc = (c['location'] ?? c['target_area'] ?? c['agencyName'] ?? c['brand_name'] ?? '').toString().trim();
        final resolvedLoc = loc.isNotEmpty
            ? loc
            : (matched != null && matched.displayLocations.isNotEmpty
                ? matched.displayLocations
                : 'gov_reports.transit_network'.tr);

        final rawCat = (c['category'] ?? matched?.category ?? '').toString().trim();
        final rawStatus = (c['status'] ?? matched?.status ?? 'draft').toString().toLowerCase().trim();
        final displayCode = rawCode.isNotEmpty
            ? rawCode
            : (rawId.isNotEmpty ? 'CMP-$rawId' : (matched?.code ?? 'gov_reports.cmp_unknown'.tr));
        final name = (c['name'] ?? c['title'] ?? '').toString().trim();

        return {
          'id': displayCode,
          'rawId': rawId.isNotEmpty ? rawId : matched?.id,
          'name': name.isNotEmpty ? name : (matched?.displayName ?? 'untitled_campaign'.tr),
          'qrScans': scans,
          'unique': unique,
          'rate': rateStr,
          'avgPerDay': avgPerDay,
          'location': resolvedLoc,
          'rawCategory': rawCat,
          'category': localizedCategory(rawCat),
          'status': localizedStatusLabel(rawStatus).toUpperCase(),
          'rawStatus': rawStatus,
          'impressions': impressions,
          'targetImp': targetImp,
          'busesCount': _tryInt(c['busesCount']) ?? matched?.totalBuses ?? 0,
        };
      }).toList();
    }

    return campaigns.map((c) {
      final scans = (c.qrScansCount ?? c.clicks ?? 0);
      final unique = (c.qrUniqueScanners ?? scans);
      final impressions = (c.impressions ?? 0);
      final targetImp = (c.targetImpressions ?? 0);

      final rateStr = impressions > 0
          ? '${((scans / impressions) * 100).toStringAsFixed(2)}%'
          : '0.00%';
      final avgPerDay = (scans / days).round();

      final loc = c.displayLocations.isNotEmpty ? c.displayLocations : 'gov_reports.transit_network'.tr;
      final rawStatus = (c.status ?? 'draft').toLowerCase().trim();

      return {
        'id': c.code != null && c.code!.isNotEmpty ? c.code! : (c.id != null ? 'CMP-${c.id}' : 'gov_reports.cmp_unknown'.tr),
        'rawId': c.id,
        'name': c.displayName,
        'qrScans': scans,
        'unique': unique,
        'rate': rateStr,
        'avgPerDay': avgPerDay,
        'location': loc,
        'rawCategory': (c.category ?? '').trim(),
        'category': localizedCategory(c.category ?? ''),
        'status': localizedStatusLabel(rawStatus).toUpperCase(),
        'rawStatus': rawStatus,
        'impressions': impressions,
        'targetImp': targetImp,
        'busesCount': c.totalBuses,
      };
    }).toList();
  }

  String localizedCategory(String rawCategory) =>
      GovCampaignModel.localizeCategory(rawCategory, fallbackKey: 'gov_reports.public_psa');

  String localizedStatusLabel(String rawStatus) {
    final s = rawStatus.trim().toLowerCase();
    if (s == 'live' || s == 'active') return 'common.live'.tr;
    if (s == 'completed') return 'common.completed'.tr;
    if (s == 'approved') return 'common.approved'.tr;
    if (s == 'rejected') return 'gov_analytics.status_rejected'.tr;
    if (s == 'paused') return 'status_paused'.tr;
    if (s == 'scheduled') return 'status_scheduled'.tr;
    if (s == 'draft') return 'status_draft'.tr;
    if (s == 'pending_approval' || s == 'pending') return 'pending'.tr;
    return s.isEmpty ? 'status_draft'.tr : s.replaceAll('_', ' ');
  }

  // Filtered reports by category and search query
  List<Map<String, dynamic>> get filteredReports {
    final query = searchQuery.value.toLowerCase();
    final cat = selectedCategory.value.trim().toLowerCase();

    return allReportItems.where((item) {
      if (cat != 'all' && cat.isNotEmpty) {
        final rawCat = item['rawCategory']?.toString().trim().toLowerCase() ?? '';
        if (rawCat != cat) return false;
      }

      if (query.isEmpty) return true;

      final name = item['name']?.toString().toLowerCase() ?? '';
      final location = item['location']?.toString().toLowerCase() ?? '';
      final category = item['category']?.toString().toLowerCase() ?? '';
      final id = item['id']?.toString().toLowerCase() ?? '';

      return name.contains(query) ||
          location.contains(query) ||
          category.contains(query) ||
          id.contains(query);
    }).toList();
  }

  int get totalItems => filteredReports.length;
  int get totalPages => max(1, (totalItems / itemsPerPage.value).ceil());

  List<Map<String, dynamic>> get paginatedReports {
    final list = filteredReports;
    final startIndex = (currentPage.value - 1) * itemsPerPage.value;
    if (startIndex >= list.length) return [];
    final endIndex = min(startIndex + itemsPerPage.value, list.length);
    return list.sublist(startIndex, endIndex);
  }

  // Real Day-by-Day DOOH Playback Telemetry matching GovReportsPage.jsx
  List<Map<String, dynamic>> get daysTrend {
    // 1. If API provides daysTrend, use it directly (matches Admin panel GovReportsPage.jsx line 126)
    if (analytics.value.daysTrend.isNotEmpty) {
      final list = <Map<String, dynamic>>[];
      for (final item in analytics.value.daysTrend) {
        if (item is Map) {
          final count = (item['count'] as num?) ?? (item['plays'] as num?) ?? (item['total'] as num?) ?? 0;
          String day = item['day']?.toString() ?? '';
          final date = item['date']?.toString() ?? '';
          if (day.isEmpty && date.isNotEmpty) {
            final dt = DateTime.tryParse(date);
            if (dt != null) {
              day = '${dt.day} ${_monthName(dt.month)}';
            }
          }
          list.add({
            'day': day.isNotEmpty ? day : date,
            'date': date,
            'count': count,
          });
        }
      }
      if (list.isNotEmpty) return list;
    }

    // 2. Fallback: generate dates for daysInPeriod with count: 0 (matches Admin panel GovReportsPage.jsx line 129-140)
    final list = <Map<String, dynamic>>[];
    final today = DateTime.now();
    final count = daysInPeriod;

    for (int i = count - 1; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      final dayLabel = '${d.day} ${_monthName(d.month)}';
      final dateKey = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

      list.add({
        'day': dayLabel,
        'date': dateKey,
        'count': 0, // Real 0 telemetry (no fake mock/seed numbers!)
      });
    }

    return list;
  }

  String _monthName(int month) {
    const monthKeys = [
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
    return monthKeys[(month - 1).clamp(0, 11)].tr;
  }

  num get maxDayCount {
    final trend = daysTrend;
    if (trend.isEmpty) return 1;
    num m = 1;
    for (final d in trend) {
      final c = (d['count'] as num?) ?? 0;
      if (c > m) m = c;
    }
    return m;
  }

  num get totalPlaysInWindow {
    return daysTrend.fold<num>(0, (acc, d) => acc + ((d['count'] as num?) ?? 0));
  }

  // ==========================================
  // EXPORT ENGINE (CSV & PDF WITH STORAGE SAVE)
  // ==========================================

  void showExportOptionsSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1.2)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.file_download_outlined, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'gov_reports.export_options_title'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'gov_reports.export_options_sub'.tr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 20),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Option 1: Excel (.xlsx) Export
              _buildExportOptionTile(
                icon: Icons.table_view_rounded,
                iconColor: const Color(0xFF3B82F6),
                title: 'gov_reports.export_excel'.tr,
                subtitle: 'gov_reports.export_excel_desc'.tr,
                onTap: () {
                  Get.back();
                  exportExcel();
                },
              ),
              const SizedBox(height: 12),

              // Option 2: CSV Export
              _buildExportOptionTile(
                icon: Icons.table_chart_rounded,
                iconColor: const Color(0xFF10B981),
                title: 'gov_reports.export_csv'.tr,
                subtitle: 'gov_reports.export_csv_desc'.tr,
                onTap: () {
                  Get.back();
                  exportCsv();
                },
              ),
              const SizedBox(height: 12),

              // Option 2: PDF Document Export
              _buildExportOptionTile(
                icon: Icons.picture_as_pdf_rounded,
                iconColor: const Color(0xFFEF4444),
                title: 'gov_reports.export_pdf'.tr,
                subtitle: 'gov_reports.export_pdf_desc'.tr,
                onTap: () {
                  Get.back();
                  exportPdf();
                },
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildExportOptionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder, width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: iconColor.withValues(alpha: 0.3)),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 14),
            ],
          ),
        ),
      ),
    );
  }

  String _csvCell(dynamic v) => '"${(v?.toString() ?? '').replaceAll('"', '""')}"';

  String _escapeHtml(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }

  String _localizedDateRangeLabel(String range) {
    switch (range) {
      case '30days':
        return 'gov_analytics.last_30_days'.tr;
      case 'month':
        return 'gov_analytics.current_month'.tr;
      case 'lastmonth':
        return 'gov_analytics.last_month'.tr;
      case '7days':
      default:
        return 'gov_analytics.last_7_days'.tr;
    }
  }

  Future<void> exportExcel() async {
    if (isExporting.value) return;
    isExporting.value = true;
    try {
      final res = await _govService.generateAndDownloadGovernmentExcelReport(
        campaignId: selectedExcelCampaign.value,
        category: selectedCategory.value,
        filePrefix: 'Government_Compliance_Report',
      );
      if (res.success && res.filePath != null) {
        _showDownloadCompleteSheet(
          savedPath: res.filePath!,
          fileName: res.fileName ?? 'Government_Compliance_Report.xlsx',
          format: 'gov_reports.fmt_excel'.tr,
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
      isExporting.value = false;
    }
  }

  Future<void> exportCsv() async {
    isExporting.value = true;
    try {
      final items = filteredReports;
      final buffer = StringBuffer();

      // Headers
      buffer.writeln([
        'gov_reports.col_campaign_id'.tr,
        'gov_reports.col_campaign_title'.tr,
        'gov_analytics.category'.tr,
        'common.status'.tr,
        'gov_analytics.impressions'.tr,
        'gov_reports.total_scans'.tr,
        'gov_reports.unique_scanners'.tr,
        'gov_reports.scan_rate'.tr,
        'gov_reports.avg_day'.tr,
        'gov_reports.primary_location'.tr,
      ].map(_csvCell).join(','));

      // Rows
      for (final i in items) {
        final id = (i['id']?.toString() ?? '').replaceAll('"', '""');
        final name = (i['name']?.toString() ?? '').replaceAll('"', '""');
        final category = (i['category']?.toString() ?? '').replaceAll('"', '""');
        final status = (i['status']?.toString() ?? '').replaceAll('"', '""');
        final impressions = i['impressions'] ?? 0;
        final qrScans = i['qrScans'] ?? 0;
        final unique = i['unique'] ?? 0;
        final rate = (i['rate']?.toString() ?? '').replaceAll('"', '""');
        final avgPerDay = i['avgPerDay'] ?? 0;
        final location = (i['location']?.toString() ?? '').replaceAll('"', '""');

        buffer.writeln('"$id","$name","$category","$status",$impressions,$qrScans,$unique,"$rate",$avgPerDay,"$location"');
      }

      final fileName = 'Gov_Compliance_Report_${dateRange.value}_${DateTime.now().millisecondsSinceEpoch}.csv';
      final savedPath = await _saveContentToDevice(buffer.toString(), fileName);

      _showDownloadCompleteSheet(
        savedPath: savedPath,
        fileName: fileName,
        format: 'CSV',
      );
    } catch (e) {
      Get.snackbar(
        'gov_reports.export_failed'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } finally {
      isExporting.value = false;
    }
  }

  Future<void> exportPdf() async {
    isExporting.value = true;
    try {
      final items = filteredReports;
      final auth = AuthService.to;
      final agencyName = auth.currentUser?.organization?.name ?? 'default_transit_agency'.tr;
      final officerName = auth.currentUser?.name ?? 'gov_official_title'.tr;
      final scopeLabel = _localizedDateRangeLabel(dateRange.value);
      final generatedAt = DateTime.now().toIso8601String();

      final buffer = StringBuffer();
      buffer.writeln('<!DOCTYPE html>');
      buffer.writeln('<html><head><meta charset="utf-8">');
      buffer.writeln('<title>${_escapeHtml('gov_reports.html_doc_title'.tr)}</title>');
      buffer.writeln('<style>');
      buffer.writeln('body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; background: #0B111E; color: #F8FAFC; padding: 28px; }');
      buffer.writeln('.header { border-bottom: 2px solid #3B82F6; padding-bottom: 16px; margin-bottom: 24px; }');
      buffer.writeln('.title { font-size: 22px; font-weight: bold; color: #FFFFFF; }');
      buffer.writeln('.meta { font-size: 12px; color: #94A3B8; margin-top: 6px; }');
      buffer.writeln('.kpis { display: flex; gap: 16px; margin-bottom: 24px; }');
      buffer.writeln('.kpi-box { background: #1E293B; padding: 14px 18px; border-radius: 10px; border: 1px solid #334155; flex: 1; }');
      buffer.writeln('.kpi-label { font-size: 11px; text-transform: uppercase; color: #94A3B8; }');
      buffer.writeln('.kpi-val { font-size: 20px; font-weight: bold; color: #FFFFFF; margin-top: 4px; }');
      buffer.writeln('table { width: 100%; border-collapse: collapse; margin-top: 16px; font-size: 12px; }');
      buffer.writeln('th { background: #1E293B; color: #94A3B8; text-align: left; padding: 10px 12px; border: 1px solid #334155; text-transform: uppercase; font-size: 10px; }');
      buffer.writeln('td { padding: 10px 12px; border: 1px solid #334155; color: #F1F5F9; }');
      buffer.writeln('.badge { padding: 3px 8px; border-radius: 4px; font-size: 10px; font-weight: bold; background: #064E3B; color: #34D399; }');
      buffer.writeln('.footer { margin-top: 32px; font-size: 11px; color: #64748B; border-top: 1px solid #334155; padding-top: 12px; text-align: center; }');
      buffer.writeln('</style></head><body>');

      buffer.writeln('<div class="header">');
      buffer.writeln('<div class="title">${_escapeHtml('gov_reports.html_manifest_heading'.tr)}</div>');
      buffer.writeln('<div class="meta">${_escapeHtml('gov_reports.html_agency'.tr)}: ${_escapeHtml(agencyName)} | ${_escapeHtml('gov_reports.html_officer'.tr)}: ${_escapeHtml(officerName)} | ${_escapeHtml('gov_reports.html_scope'.tr)}: ${_escapeHtml(scopeLabel)} | ${_escapeHtml('gov_reports.html_generated'.tr)}: ${_escapeHtml(generatedAt)}</div>');
      buffer.writeln('</div>');

      buffer.writeln('<div class="kpis">');
      buffer.writeln('<div class="kpi-box"><div class="kpi-label">${_escapeHtml('gov_reports.html_total_broadcasts'.tr)}</div><div class="kpi-val">${items.length}</div></div>');
      buffer.writeln('<div class="kpi-box"><div class="kpi-label">${_escapeHtml('gov_reports.html_verified_plays'.tr)}</div><div class="kpi-val">${totalPlaysInWindow.toInt()}</div></div>');
      buffer.writeln('<div class="kpi-box"><div class="kpi-label">${_escapeHtml('gov_reports.html_citizen_scans'.tr)}</div><div class="kpi-val">${items.fold<num>(0, (s, i) => s + (i['qrScans'] as num? ?? 0)).toInt()}</div></div>');
      buffer.writeln('</div>');

      buffer.writeln('<table>');
      buffer.writeln('<thead><tr>');
      buffer.writeln('<th>${_escapeHtml('gov_reports.col_campaign_id'.tr)}</th><th>${_escapeHtml('gov_reports.col_title'.tr)}</th><th>${_escapeHtml('gov_analytics.category'.tr)}</th><th>${_escapeHtml('gov_reports.primary_location'.tr)}</th><th>${_escapeHtml('gov_analytics.impressions'.tr)}</th><th>${_escapeHtml('qr_scans_metric'.tr)}</th><th>${_escapeHtml('gov_reports.scan_rate'.tr)}</th><th>${_escapeHtml('common.status'.tr)}</th>');
      buffer.writeln('</tr></thead><tbody>');

      for (final i in items) {
        buffer.writeln('<tr>');
        buffer.writeln('<td>${_escapeHtml(i['id']?.toString() ?? '')}</td>');
        buffer.writeln('<td><b>${_escapeHtml(i['name']?.toString() ?? '')}</b></td>');
        buffer.writeln('<td>${_escapeHtml(i['category']?.toString() ?? '')}</td>');
        buffer.writeln('<td>${_escapeHtml(i['location']?.toString() ?? '')}</td>');
        buffer.writeln('<td>${i['impressions']}</td>');
        buffer.writeln('<td>${i['qrScans']}</td>');
        buffer.writeln('<td>${_escapeHtml(i['rate']?.toString() ?? '')}</td>');
        buffer.writeln('<td><span class="badge">${_escapeHtml(i['status']?.toString() ?? '')}</span></td>');
        buffer.writeln('</tr>');
      }

      buffer.writeln('</tbody></table>');
      buffer.writeln('<div class="footer">${_escapeHtml('gov_reports.html_footer'.tr)}</div>');
      buffer.writeln('</body></html>');

      final fileName = 'Gov_Compliance_Audit_${dateRange.value}_${DateTime.now().millisecondsSinceEpoch}.html';
      final savedPath = await _saveContentToDevice(buffer.toString(), fileName);

      _showDownloadCompleteSheet(
        savedPath: savedPath,
        fileName: fileName,
        format: 'gov_reports.fmt_pdf_html'.tr,
      );
    } catch (e) {
      Get.snackbar(
        'gov_reports.export_failed'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.9),
        colorText: Colors.white,
      );
    } finally {
      isExporting.value = false;
    }
  }

  Future<String> _saveContentToDevice(String content, String fileName) async {
    // 1. Try public Android Downloads directory
    try {
      final downloadDir = Directory('/storage/emulated/0/Download');
      if (await downloadDir.exists()) {
        final targetFile = File('${downloadDir.path}/$fileName');
        await targetFile.writeAsString(content);
        return targetFile.path;
      }
    } catch (_) {}

    // 2. Fallback to system temp directory
    try {
      final tempDir = Directory.systemTemp;
      final targetFile = File('${tempDir.path}/$fileName');
      await targetFile.writeAsString(content);
      return targetFile.path;
    } catch (e) {
      debugPrint('Fallback save error: $e');
    }

    return fileName;
  }

  void _showDownloadCompleteSheet({
    required String savedPath,
    required String fileName,
    required String format,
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
                  border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4), width: 1.5),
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

              // File Path Box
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
                      style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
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

              // Action buttons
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
                      child: Text('gov_reports.done'.tr, style: const TextStyle(color: Colors.white70, fontSize: 12)),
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
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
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
}
