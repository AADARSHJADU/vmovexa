import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/services/advertiser_service.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';
import 'package:vmovexa/app/routes/app_routes.dart';

class AdvertiserLeadsController extends GetxController {
  final AdvertiserService _advService = AdvertiserService.to;

  // Level 1 (null) = Campaign/Ad scan summary; Level 2 (non-null) = Submitted enquiries for selected row
  final Rxn<CampaignLeadSummaryRow> selectedSummary = Rxn<CampaignLeadSummaryRow>();

  final RxList<CampaignLeadSummaryRow> summaryRows = <CampaignLeadSummaryRow>[].obs;
  final RxList<CampaignLeadCampaignOption> campaignOptions = <CampaignLeadCampaignOption>[].obs;
  final RxInt summaryScanCount = 0.obs;
  final RxInt summaryLeadCount = 0.obs;

  final RxList<CampaignLeadModel> leads = <CampaignLeadModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  final RxBool isDemoMode = false.obs;
  final RxString viewMode = 'card'.obs; // 'card' | 'table'

  final TextEditingController searchController = TextEditingController();
  final RxString searchText = ''.obs;
  final RxString activeSearchQuery = ''.obs;
  final RxString campaignFilter = 'all'.obs; // Level 1 filter
  final RxString contactFilter = 'all'.obs; // Level 2 filter: 'all' | 'email' | 'message'
  final RxString sortOrder = 'newest'.obs; // 'newest' | 'oldest'

  final RxInt currentPage = 1.obs;
  final RxInt pageSize = 10.obs;
  final RxInt totalItems = 0.obs;
  final RxInt totalPages = 1.obs;

  static const List<int> pageSizeOptions = [10, 20, 50, 100];

  Timer? _debounceTimer;

  bool get isDetailLevel => selectedSummary.value != null;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchChanged);
    fetchCurrentView();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.onClose();
  }

  void _onSearchChanged() {
    final text = searchController.text;
    searchText.value = text;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      final trimmed = text.trim();
      if (activeSearchQuery.value != trimmed) {
        activeSearchQuery.value = trimmed;
        currentPage.value = 1;
        fetchCurrentView();
      }
    });
  }

  Future<void> fetchCurrentView({bool silent = false}) async {
    if (isDemoMode.value) {
      _applyDemoData();
      return;
    }
    if (isDetailLevel) {
      await _fetchLeads(silent: silent);
    } else {
      await _fetchSummary(silent: silent);
    }
  }

  Future<void> _fetchSummary({bool silent = false}) async {
    if (!silent) {
      isLoading.value = true;
    }
    hasError.value = false;
    errorMessage.value = '';

    try {
      final res = await _advService.getCampaignLeadsSummary(
        page: currentPage.value,
        limit: pageSize.value,
        search: activeSearchQuery.value,
        sort: sortOrder.value,
        campaignId: campaignFilter.value,
      );

      if (res.success && res.data != null) {
        summaryRows.assignAll(res.data!.rows);
        totalItems.value = res.data!.total;
        totalPages.value = res.data!.totalPages;
        summaryScanCount.value = res.data!.scanCount;
        summaryLeadCount.value = res.data!.leadCount;
        if (res.data!.campaigns.isNotEmpty || campaignFilter.value == 'all') {
          campaignOptions.assignAll(res.data!.campaigns);
        }
      } else {
        hasError.value = true;
        errorMessage.value = res.displayErrorMessage;
      }
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> _fetchLeads({bool silent = false}) async {
    final sel = selectedSummary.value;
    if (!silent) {
      isLoading.value = true;
    }
    hasError.value = false;
    errorMessage.value = '';

    try {
      final res = await _advService.getCampaignLeads(
        page: currentPage.value,
        limit: pageSize.value,
        search: activeSearchQuery.value,
        contact: contactFilter.value,
        sort: sortOrder.value,
        campaignId: sel?.campaignId,
        advertisementId: sel?.advertisementId,
      );

      if (res.success && res.data != null) {
        leads.assignAll(res.data!.leads);
        totalItems.value = res.data!.total;
        totalPages.value = res.data!.totalPages;
      } else {
        hasError.value = true;
        errorMessage.value = res.displayErrorMessage;
      }
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> handleRefresh() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    await fetchCurrentView(silent: true);
    isRefreshing.value = false;
  }

  void toggleDemoMode() {
    isDemoMode.value = !isDemoMode.value;
    selectedSummary.value = null;
    campaignFilter.value = 'all';
    contactFilter.value = 'all';
    currentPage.value = 1;
    _resetSearchImmediate();
    fetchCurrentView();
  }

  void openSummary(CampaignLeadSummaryRow row) {
    selectedSummary.value = row;
    contactFilter.value = 'all';
    currentPage.value = 1;
    _resetSearchImmediate();
    fetchCurrentView();
  }

  void backToSummary() {
    selectedSummary.value = null;
    currentPage.value = 1;
    _resetSearchImmediate();
    fetchCurrentView();
  }

  void setCampaignFilter(String value) {
    if (campaignFilter.value == value) return;
    campaignFilter.value = value;
    currentPage.value = 1;
    fetchCurrentView();
  }

  void setContactFilter(String value) {
    if (contactFilter.value == value) return;
    contactFilter.value = value;
    currentPage.value = 1;
    fetchCurrentView();
  }

  void setSortOrder(String value) {
    if (sortOrder.value == value) return;
    sortOrder.value = value;
    currentPage.value = 1;
    fetchCurrentView();
  }

  void setPageSize(int size) {
    if (pageSize.value == size) return;
    pageSize.value = size;
    currentPage.value = 1;
    fetchCurrentView();
  }

  void goToPage(int page) {
    if (page < 1 || page > totalPages.value || page == currentPage.value) return;
    currentPage.value = page;
    fetchCurrentView();
  }

  void _resetSearchImmediate() {
    _debounceTimer?.cancel();
    searchController.clear();
    searchText.value = '';
    activeSearchQuery.value = '';
  }

  void clearSearch() {
    searchController.clear();
    searchText.value = '';
    if (activeSearchQuery.value.isNotEmpty) {
      _debounceTimer?.cancel();
      activeSearchQuery.value = '';
      currentPage.value = 1;
      fetchCurrentView();
    }
  }

  Future<void> openLeadDetails(CampaignLeadModel lead) async {
    final result = await Get.toNamed(
      Routes.ADVERTISER_LEAD_DETAILS,
      arguments: {
        'leadId': lead.id,
        'lead': lead,
        'selected': selectedSummary.value,
        'demo': isDemoMode.value,
      },
    );
    if (result == true && !isDemoMode.value) {
      await fetchCurrentView(silent: true);
    }
  }

  void openCampaignDetails(String? campaignId) {
    if (campaignId == null || campaignId.isEmpty || isDemoMode.value) return;
    Get.toNamed(Routes.CAMPAIGN_DETAILS, arguments: {'id': campaignId});
  }

  Future<void> copyText(String value, String label) async {
    if (value.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value.trim()));
    Get.snackbar(
      'copied_title'.tr,
      '$label: ${'copied_to_clipboard_msg'.tr}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF1E293B),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(12),
    );
  }

  void _applyDemoData() {
    isLoading.value = false;
    hasError.value = false;
    errorMessage.value = '';

    final q = activeSearchQuery.value.toLowerCase();
    final oldestFirst = sortOrder.value == 'oldest';
    final dt = DateTime.utc(2026, 12, 18, 8, 30);

    if (!isDetailLevel) {
      final sampleSummary = [
        CampaignLeadSummaryRow(
          campaignId: 'sample',
          campaignTitle: 'leads.sample_campaign'.tr,
          campaignCode: 'sample_lead_code'.tr,
          advertisementId: 'sample',
          advertisementName: 'leads.sample_ad'.tr,
          scanCount: 5,
          campaignScanCount: 5,
          leadCount: 1,
          lastScanAtRaw: dt.toIso8601String(),
          lastScanAt: dt,
        ),
      ];

      campaignOptions.assignAll([
        CampaignLeadCampaignOption(
          id: 'sample',
          title: 'leads.sample_campaign'.tr,
          code: 'sample_lead_code'.tr,
        ),
      ]);

      final filtered = sampleSummary.where((row) {
        if (campaignFilter.value != 'all' && row.campaignId != campaignFilter.value) {
          return false;
        }
        if (q.isEmpty) return true;
        return [
          row.campaignTitle,
          row.campaignCode ?? '',
          row.advertisementName,
        ].any((v) => v.toLowerCase().contains(q));
      }).toList();

      summaryScanCount.value = 5;
      summaryLeadCount.value = 1;
      totalItems.value = filtered.length;
      totalPages.value = 1;
      summaryRows.assignAll(filtered);
      return;
    }

    final sampleLeads = [
      CampaignLeadModel(
        id: 'sample-1',
        campaignId: 'sample',
        advertisementId: 'sample',
        name: 'leads.sample_name'.tr,
        phone: '9000000010',
        email: 'sample@example.com',
        message: 'leads.sample_message'.tr,
        contacted: false,
        advertisementName: 'leads.sample_ad'.tr,
        campaignTitle: 'leads.sample_campaign'.tr,
        campaignCode: 'sample_lead_code'.tr,
        createdAtRaw: dt.toIso8601String(),
        createdAt: dt,
      ),
    ];

    final filter = contactFilter.value;
    final filtered = sampleLeads.where((lead) {
      if (filter == 'email' && (lead.email == null || lead.email!.isEmpty)) return false;
      if (filter == 'message' && (lead.message == null || lead.message!.isEmpty)) return false;
      if (q.isEmpty) return true;
      return [
        lead.name,
        lead.phone,
        lead.email ?? '',
        lead.message ?? '',
      ].any((v) => v.toLowerCase().contains(q));
    }).toList();

    filtered.sort((a, b) {
      final aMs = a.createdAt?.millisecondsSinceEpoch ?? 0;
      final bMs = b.createdAt?.millisecondsSinceEpoch ?? 0;
      return oldestFirst ? aMs.compareTo(bMs) : bMs.compareTo(aMs);
    });

    totalItems.value = filtered.length;
    totalPages.value = 1;
    leads.assignAll(filtered);
  }

  String formatDate(DateTime? dt, String? rawFallback) {
    if (dt == null) {
      return (rawFallback != null && rawFallback.isNotEmpty) ? rawFallback : '—';
    }
    final local = dt.toLocal();
    final hh = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final mm = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'time_pm'.tr : 'time_am'.tr;
    return '${AdvertiserL10n.formatDate(local)}, $hh:$mm $period';
  }
}
