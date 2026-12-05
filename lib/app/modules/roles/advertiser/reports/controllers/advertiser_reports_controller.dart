import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/models/advertiser_report_model.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/services/advertiser_service.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

class AdvertiserReportsController extends GetxController {
  static AdvertiserReportsController get to => Get.find<AdvertiserReportsController>();

  final AdvertiserService _service = AdvertiserService.to;

  // Campaign & Date Filter states matching ReportsHubPage.jsx
  final RxList<CampaignModel> campaigns = <CampaignModel>[].obs;
  final RxString selectedCampaignId = ''.obs; // '' means All Campaigns
  final Rx<DateTime?> startDate = Rx<DateTime?>(null);
  final Rx<DateTime?> endDate = Rx<DateTime?>(null);

  final RxList<AdvertiserReportModel> reports = <AdvertiserReportModel>[].obs;

  // Archive Search, Format Filter (ONLY 2: all, csv matching Admin Panel) & Pagination
  final RxString reportSearch = ''.obs;
  final RxString formatFilter = 'all'.obs; // 'all' | 'csv'
  final RxInt currentPage = 1.obs;
  final RxInt pageSize = 10.obs;

  final RxBool isLoading = false.obs;
  final RxBool refreshing = false.obs;
  final RxBool isGenerating = false.obs;
  final RxString downloadingReportId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    initLoad();
  }

  Future<void> initLoad() async {
    isLoading.value = true;
    try {
      await Future.wait([
        loadCampaigns(),
        loadReports(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadCampaigns() async {
    try {
      final res = await _service.getCampaigns(
        ownerType: 'advertiser',
        page: 1,
        limit: 100,
      );
      if (res.success && res.data != null) {
        final commercialOnly = res.data!.where((c) {
          final isGov = c.ownerType.toLowerCase() == 'government' ||
              (c.type ?? '').toLowerCase() == 'government_psa';
          return !isGov;
        }).toList();
        campaigns.assignAll(commercialOnly);
      }
    } catch (e) {
      debugPrint('Error loading campaigns for reports: $e');
    }
  }

  Future<void> loadReports() async {
    try {
      final res = await _service.getReports({'page': 1, 'limit': 100});
      if (res.success && res.data != null) {
        reports.assignAll(res.data!);
        if (currentPage.value > totalPages) {
          currentPage.value = totalPages;
        }
      } else {
        reports.clear();
      }
    } catch (e) {
      debugPrint('Error loading reports: $e');
      reports.clear();
    }
  }

  Future<void> handleRefresh() async {
    refreshing.value = true;
    try {
      await Future.wait([
        loadCampaigns(),
        loadReports(),
      ]);
    } finally {
      refreshing.value = false;
    }
  }

  CampaignModel? get activeCampaign {
    if (selectedCampaignId.value.isEmpty) return null;
    return campaigns.firstWhereOrNull((c) => c.id == selectedCampaignId.value);
  }

  String get formattedStartDate =>
      startDate.value != null ? DateFormat('yyyy-MM-dd').format(startDate.value!) : '';

  String get formattedEndDate =>
      endDate.value != null ? DateFormat('yyyy-MM-dd').format(endDate.value!) : '';

  void setStartDate(DateTime? dt) {
    startDate.value = dt;
    if (dt != null && endDate.value != null && endDate.value!.isBefore(dt)) {
      endDate.value = null;
    }
  }

  void setEndDate(DateTime? dt) {
    if (dt != null && startDate.value != null && dt.isBefore(startDate.value!)) {
      endDate.value = null;
      Get.snackbar(
        'invalid_date_range_title'.tr,
        'invalid_date_range_msg'.tr,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    endDate.value = dt;
  }

  void clearDateFilter() {
    startDate.value = null;
    endDate.value = null;
  }

  int get totalCampaignsCount => campaigns.length;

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
      default:
        return raw.isEmpty ? 'status_unavailable_label'.tr : raw.replaceAll('_', ' ');
    }
  }

  String localizedReportStatus(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'ready':
        return 'ready_status_badge'.tr;
      case 'completed':
        return 'status_completed'.tr;
      case 'processing':
      case 'pending':
        return 'status_processing_badge'.tr;
      case 'failed':
        return 'failed_status'.tr;
      default:
        return raw.toUpperCase();
    }
  }

  // Filtered & Paginated Reports (Admin Panel parity: 'all' | 'csv')
  List<AdvertiserReportModel> get filteredReports {
    return reports.where((r) {
      final rFmt = r.format.toLowerCase();
      if (formatFilter.value != 'all' && rFmt != formatFilter.value) {
        return false;
      }
      if (reportSearch.value.trim().isNotEmpty) {
        final q = reportSearch.value.trim().toLowerCase();
        final matchTitle = r.title.toLowerCase().contains(q);
        final matchId = r.id.toLowerCase().contains(q);
        if (!matchTitle && !matchId) return false;
      }
      return true;
    }).toList();
  }

  int get totalPages => (filteredReports.isEmpty)
      ? 1
      : ((filteredReports.length + pageSize.value - 1) ~/ pageSize.value);

  List<AdvertiserReportModel> get paginatedReports {
    final all = filteredReports;
    final from = (currentPage.value - 1) * pageSize.value;
    if (from >= all.length) return [];
    final to = (from + pageSize.value).clamp(0, all.length);
    return all.sublist(from, to);
  }

  void setFormatFilter(String fmt) {
    formatFilter.value = fmt == 'csv' ? 'csv' : 'all';
    currentPage.value = 1;
  }

  void setReportSearch(String query) {
    reportSearch.value = query;
    currentPage.value = 1;
  }

  // ==========================================================
  // TOP ACTION: GENERATE CSV VIA BACKEND & DOWNLOAD REAL FILE
  // ==========================================================

  Future<void> handleExportCsv() async {
    if (startDate.value != null &&
        endDate.value != null &&
        startDate.value!.isAfter(endDate.value!)) {
      Get.snackbar(
        'invalid_date_range_title'.tr,
        'invalid_date_range_msg'.tr,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isGenerating.value = true;
    try {
      final reqBody = {
        'type': 'campaign_performance',
        'reportType': 'campaign_performance',
        'format': 'csv',
        'params': {
          'campaignId': selectedCampaignId.value.isNotEmpty ? selectedCampaignId.value : null,
          'startDate': formattedStartDate.isNotEmpty ? formattedStartDate : null,
          'endDate': formattedEndDate.isNotEmpty ? formattedEndDate : null,
          'format': 'csv',
        },
      };

      final res = await _service.generateReport(reqBody);
      if (!res.success || res.data == null) {
        throw Exception(res.displayErrorMessage);
      }

      final report = res.data!;
      final fileUrl = report.fileUrl;
      if (fileUrl == null || fileUrl.trim().isEmpty) {
        throw Exception('file_not_available_msg'.tr);
      }

      final savedPath = await _downloadAndSaveReport(fileUrl: fileUrl, report: report);
      await loadReports();
      _autoOpenFile(savedPath);

      _showDownloadCompleteSheet(
        title: 'download_complete_title'.tr,
        filePath: savedPath,
        report: report,
      );
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'export_failed_title'.tr,
        'could_not_generate_csv_err'.trParams({'error': msg}),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isGenerating.value = false;
    }
  }

  // ==========================================================
  // ARCHIVE LIST ACTION: DOWNLOAD REAL REPORT FILE FROM BACKEND
  // ==========================================================

  Future<void> handleDownloadReport(AdvertiserReportModel report) async {
    final fileUrl = report.fileUrl;
    if (fileUrl == null || fileUrl.trim().isEmpty) {
      Get.snackbar(
        'download_failed_title'.tr,
        'file_not_available_msg'.tr,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    downloadingReportId.value = report.id;
    try {
      final savedPath = await _downloadAndSaveReport(fileUrl: fileUrl, report: report);
      _autoOpenFile(savedPath);

      _showDownloadCompleteSheet(
        title: 'download_complete_title'.tr,
        filePath: savedPath,
        report: report,
      );
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      Get.snackbar(
        'download_failed_title'.tr,
        'report_download_failed_err'.trParams({'error': msg}),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      downloadingReportId.value = '';
    }
  }

  /// Automatically attempt to open the downloaded file on device
  Future<void> _autoOpenFile(String filePath) async {
    try {
      final fileUri = Uri.file(filePath);
      if (await canLaunchUrl(fileUri)) {
        await launchUrl(fileUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Auto-open file note: $e');
    }
  }

  /// Downloads real compiled report bytes from backend and writes to device storage
  Future<String> _downloadAndSaveReport({
    required String fileUrl,
    required AdvertiserReportModel report,
  }) async {
    final result = await _service.downloadReportFile(fileUrl);
    if (!result.success || result.bytes == null) {
      throw Exception(result.errorMessage ?? 'file_not_available_msg'.tr);
    }

    final cleanId = report.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final ext = report.format.toLowerCase() == 'csv' ? 'csv' : 'html';
    final fallbackName = 'Campaign_Report_${cleanId}_${DateTime.now().millisecondsSinceEpoch}.$ext';
    final rawName = (result.filename != null && result.filename!.isNotEmpty)
        ? result.filename!
        : fallbackName;
    final safeName = rawName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

    try {
      final downloadDir = Directory('/storage/emulated/0/Download');
      if (await downloadDir.exists()) {
        final targetFile = File('${downloadDir.path}/$safeName');
        await targetFile.writeAsBytes(result.bytes!);
        return targetFile.path;
      }
    } catch (_) {}

    final tempDir = Directory.systemTemp;
    final targetFile = File('${tempDir.path}/$safeName');
    await targetFile.writeAsBytes(result.bytes!);
    return targetFile.path;
  }

  void _showDownloadCompleteSheet({
    required String title,
    required String filePath,
    required AdvertiserReportModel report,
  }) {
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
                    child: const Icon(Icons.download_done_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'file_saved_downloads_msg'.tr,
                          style: const TextStyle(
                            color: Color(0xFF34D399),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // File Path Container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'saved_file_path_hdr'.tr,
                      style: const TextStyle(color: Colors.white38, fontSize: 8.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      filePath,
                      style: const TextStyle(
                        color: Color(0xFF38BDF8),
                        fontFamily: 'monospace',
                        fontSize: 11,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        Get.back();
                        await _autoOpenFile(filePath);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(Icons.open_in_new_rounded, color: Colors.white, size: 16),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'open_view_file_btn'.tr,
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
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: filePath));
                      Get.back();
                      Get.snackbar(
                        'path_copied_title'.tr,
                        'file_path_copied_msg'.tr,
                        backgroundColor: const Color(0xFF10B981),
                        colorText: Colors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.copy_rounded, color: Colors.white70, size: 15),
                          const SizedBox(width: 6),
                          Text(
                            'copy_path'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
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
