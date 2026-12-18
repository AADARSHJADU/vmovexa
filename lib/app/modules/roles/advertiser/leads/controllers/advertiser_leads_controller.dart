import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/data/services/advertiser_service.dart';
import 'package:vmovexa/app/routes/app_routes.dart';

class AdvertiserLeadsController extends GetxController {
  final AdvertiserService _advService = AdvertiserService.to;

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
  final RxString contactFilter = 'all'.obs; // 'all' | 'email' | 'message'
  final RxString sortOrder = 'newest'.obs; // 'newest' | 'oldest'

  final RxInt currentPage = 1.obs;
  final RxInt pageSize = 10.obs;
  final RxInt totalItems = 0.obs;
  final RxInt totalPages = 1.obs;

  static const List<int> pageSizeOptions = [10, 20, 50, 100];

  Timer? _debounceTimer;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(_onSearchChanged);
    fetchLeads();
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
        if (isDemoMode.value) {
          _applyDemoData();
        } else {
          fetchLeads();
        }
      }
    });
  }

  Future<void> fetchLeads({bool silent = false}) async {
    if (isDemoMode.value) {
      _applyDemoData();
      return;
    }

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
    await fetchLeads(silent: true);
    isRefreshing.value = false;
  }

  void toggleDemoMode() {
    isDemoMode.value = !isDemoMode.value;
    currentPage.value = 1;
    if (isDemoMode.value) {
      _applyDemoData();
    } else {
      fetchLeads();
    }
  }

  void setContactFilter(String value) {
    if (contactFilter.value == value) return;
    contactFilter.value = value;
    currentPage.value = 1;
    if (isDemoMode.value) {
      _applyDemoData();
    } else {
      fetchLeads();
    }
  }

  void setSortOrder(String value) {
    if (sortOrder.value == value) return;
    sortOrder.value = value;
    currentPage.value = 1;
    if (isDemoMode.value) {
      _applyDemoData();
    } else {
      fetchLeads();
    }
  }

  void setPageSize(int size) {
    if (pageSize.value == size) return;
    pageSize.value = size;
    currentPage.value = 1;
    if (isDemoMode.value) {
      _applyDemoData();
    } else {
      fetchLeads();
    }
  }

  void goToPage(int page) {
    if (page < 1 || page > totalPages.value || page == currentPage.value) return;
    currentPage.value = page;
    if (isDemoMode.value) {
      _applyDemoData();
    } else {
      fetchLeads();
    }
  }

  void clearSearch() {
    searchController.clear();
    if (activeSearchQuery.value.isNotEmpty) {
      _debounceTimer?.cancel();
      activeSearchQuery.value = '';
      currentPage.value = 1;
      if (isDemoMode.value) {
        _applyDemoData();
      } else {
        fetchLeads();
      }
    }
  }

  void openCampaignDetails(CampaignLeadModel lead) {
    final cid = lead.campaignId;
    if (cid == null || cid.isEmpty || isDemoMode.value) return;
    Get.toNamed(Routes.CAMPAIGN_DETAILS, arguments: {'id': cid});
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

  List<CampaignLeadModel> _buildDemoRows() {
    return List.generate(14, (index) {
      final numLabel = (index + 1).toString().padLeft(2, '0');
      final dt = DateTime.utc(2026, 12, 18 - index, 8, 30);
      return CampaignLeadModel(
        id: 'D$numLabel',
        name: '${'leads.sample_name'.tr} ${index + 1}',
        phone: '90000000${index + 10}',
        email: 'sample${index + 1}@example.com',
        message: 'leads.sample_message'.tr,
        advertisementName: '${'leads.sample_ad'.tr} ${(index % 3) + 1}',
        campaignTitle: '${'leads.sample_campaign'.tr} ${(index % 4) + 1}',
        campaignCode: 'DEMO-${index + 1}',
        createdAtRaw: dt.toIso8601String(),
        createdAt: dt,
      );
    });
  }

  void _applyDemoData() {
    isLoading.value = false;
    hasError.value = false;
    errorMessage.value = '';

    final q = activeSearchQuery.value.toLowerCase();
    final filter = contactFilter.value;
    final oldestFirst = sortOrder.value == 'oldest';

    final filtered = _buildDemoRows().where((lead) {
      if (filter == 'email' && (lead.email == null || lead.email!.isEmpty)) {
        return false;
      }
      if (filter == 'message' && (lead.message == null || lead.message!.isEmpty)) {
        return false;
      }
      if (q.isEmpty) return true;
      return [
        lead.name,
        lead.phone,
        lead.email ?? '',
        lead.message ?? '',
        lead.advertisementName ?? '',
        lead.campaignTitle ?? '',
        lead.campaignCode ?? '',
      ].any((v) => v.toLowerCase().contains(q));
    }).toList();

    filtered.sort((a, b) {
      final aMs = a.createdAt?.millisecondsSinceEpoch ?? 0;
      final bMs = b.createdAt?.millisecondsSinceEpoch ?? 0;
      return oldestFirst ? aMs.compareTo(bMs) : bMs.compareTo(aMs);
    });

    final total = filtered.length;
    final size = pageSize.value;
    final pages = total == 0 ? 1 : (total / size).ceil();
    if (currentPage.value > pages) currentPage.value = pages;

    final start = (currentPage.value - 1) * size;
    final end = (start + size) > total ? total : (start + size);

    totalItems.value = total;
    totalPages.value = pages;
    leads.assignAll(start < total ? filtered.sublist(start, end) : <CampaignLeadModel>[]);
  }

  String formatLeadDate(CampaignLeadModel lead) {
    final dt = lead.createdAt?.toLocal();
    if (dt == null) {
      return (lead.createdAtRaw != null && lead.createdAtRaw!.isNotEmpty)
          ? lead.createdAtRaw!
          : '—';
    }
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hh = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}, $hh:$mm $period';
  }
}
