import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/services/finance_service.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import '../../../../../routes/app_routes.dart';
import '../model/invoice_model.dart';

class InvoiceController extends GetxController {
  // ---------------- State ----------------
  final RxBool isLoading = true.obs;
  final RxBool isRefreshing = false.obs;

  final RxList<InvoiceModel> _allInvoices = <InvoiceModel>[].obs;
  final RxList<InvoiceModel> filteredInvoices = <InvoiceModel>[].obs;

  // Search, Filter Tabs, Type & Sort
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  Timer? _searchDebounceTimer;
  final RxString selectedTab = 'all'.obs; // 'all' | 'paid' | 'pending' | 'overdue'
  final RxString typeFilter = 'all'.obs; // 'all' | 'ad_spend' | 'psa_spend' | 'saas_subscription' | 'payout'
  final RxString sortBy = 'newest'.obs; // 'newest' | 'oldest' | 'amount_high' | 'amount_low' | 'due_soon' | 'client'
  final RxList<String> availableTypes = <String>[
    'ad_spend',
    'psa_spend',
    'saas_subscription',
    'payout',
  ].obs;

  // Tab Counts from KPIs
  final RxInt totalCount = 0.obs;
  final RxInt paidCount = 0.obs;
  final RxInt pendingCount = 0.obs;
  final RxInt overdueCount = 0.obs;

  // Pagination (6 items per page like InvoicesListPage.jsx)
  final RxInt currentPage = 1.obs;
  final int itemsPerPage = 6;
  final RxInt totalItems = 0.obs;
  final RxInt totalPages = 1.obs;
  final RxBool isServerPaginated = false.obs;

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      final text = searchController.text.trim();
      if (searchQuery.value != text) {
        searchQuery.value = text;
        _searchDebounceTimer?.cancel();
        _searchDebounceTimer = Timer(const Duration(milliseconds: 350), () {
          currentPage.value = 1;
          fetchInvoices();
        });
      }
    });

    loadData();
  }

  @override
  void onClose() {
    _searchDebounceTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    try {
      await Future.wait([
        loadKpis(),
        fetchInvoices(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshInvoices() async {
    isRefreshing.value = true;
    try {
      await Future.wait([
        loadKpis(),
        fetchInvoices(),
      ]);
      Get.snackbar(
        'success'.tr,
        'invoices_refreshed_success'.tr,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        'error'.tr,
        'failed_to_refresh_invoices'.tr,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isRefreshing.value = false;
    }
  }

  // ---------------- Load KPIs for Tab Badges ----------------
  Future<void> loadKpis() async {
    try {
      final res = await FinanceService.to.getKpis();
      if (res.success && res.data != null) {
        final kpis = res.data!;
        totalCount.value = int.tryParse(kpis['totalInvoices']?.toString() ?? '0') ?? 0;
        paidCount.value = int.tryParse(kpis['paidInvoices']?.toString() ?? '0') ?? 0;
        pendingCount.value = int.tryParse(kpis['pendingInvoices']?.toString() ?? '0') ?? 0;
        overdueCount.value = int.tryParse(kpis['overdueInvoices']?.toString() ?? '0') ?? 0;
      }
    } catch (_) {}
  }

  // ---------------- Data loading ----------------
  Future<void> fetchInvoices() async {
    try {
      final statusParam = selectedTab.value == 'pending'
          ? 'issued'
          : (selectedTab.value == 'all' ? null : selectedTab.value);

      final res = await FinanceService.to.getInvoices(
        page: currentPage.value,
        limit: itemsPerPage,
        status: statusParam,
        type: typeFilter.value == 'all' ? null : typeFilter.value,
        sort: sortBy.value,
        search: searchQuery.value.trim(),
      );

      List<InvoiceModel> list = [];
      Map<String, dynamic>? metaMap = res.meta;
      if (res.success && res.data != null) {
        dynamic items = res.data;
        if (items is Map && items['meta'] is Map && metaMap == null) {
          metaMap = Map<String, dynamic>.from(items['meta'] as Map);
        }
        if (items is Map && items.containsKey('rows')) {
          items = items['rows'];
        } else if (items is Map && items.containsKey('items')) {
          items = items['items'];
        }

        if (items is List && items.isNotEmpty) {
          list = items
              .whereType<Map>()
              .map((it) => InvoiceModel.fromJson(Map<String, dynamic>.from(it)))
              .toList();
        }
      }

      _allInvoices.assignAll(list);
      filteredInvoices.assignAll(list);

      final pagination = metaMap?['pagination'] is Map
          ? Map<String, dynamic>.from(metaMap!['pagination'] as Map)
          : (res.data is Map && res.data['pagination'] is Map
              ? Map<String, dynamic>.from(res.data['pagination'] as Map)
              : metaMap);

      final filterOpts = pagination?['filterOptions'] is Map
          ? Map<String, dynamic>.from(pagination!['filterOptions'] as Map)
          : (metaMap?['filterOptions'] is Map
              ? Map<String, dynamic>.from(metaMap!['filterOptions'] as Map)
              : null);

      if (filterOpts != null && filterOpts['types'] is List) {
        final serverTypes = (filterOpts['types'] as List)
            .map((e) => e?.toString().trim() ?? '')
            .where((t) => t.isNotEmpty)
            .toList();
        if (typeFilter.value != 'all' && !serverTypes.contains(typeFilter.value)) {
          serverTypes.add(typeFilter.value);
        }
        if (serverTypes.isNotEmpty) {
          availableTypes.assignAll(serverTypes);
        }
      }

      final parsedTotal = int.tryParse((pagination?['total'] ?? metaMap?['total'] ?? '').toString());
      final parsedTotalPages = int.tryParse((pagination?['totalPages'] ?? metaMap?['totalPages'] ?? '').toString());
      isServerPaginated.value = parsedTotal != null || parsedTotalPages != null;
      totalItems.value = parsedTotal ?? list.length;
      if (parsedTotalPages != null && parsedTotalPages >= 1) {
        totalPages.value = parsedTotalPages;
      } else {
        totalPages.value = (totalItems.value / itemsPerPage).ceil().clamp(1, 999999);
      }

      // Fallback count calculation if KPIs endpoint returned 0
      if (totalCount.value == 0 && _allInvoices.isNotEmpty) {
        totalCount.value = totalItems.value > 0 ? totalItems.value : _allInvoices.length;
        paidCount.value = _allInvoices.where((i) => i.status == InvoiceStatus.paid).length;
        pendingCount.value = _allInvoices.where((i) => i.status == InvoiceStatus.pending).length;
        overdueCount.value = _allInvoices.where((i) => i.status == InvoiceStatus.overdue).length;
      }
    } catch (_) {
      _allInvoices.clear();
      filteredInvoices.clear();
      totalItems.value = 0;
      totalPages.value = 1;
    }
  }

  void onTabChanged(String tabId) {
    if (selectedTab.value != tabId) {
      selectedTab.value = tabId;
      currentPage.value = 1;
      fetchInvoices();
    }
  }

  void onTypeFilterChanged(String val) {
    if (typeFilter.value != val) {
      typeFilter.value = val;
      currentPage.value = 1;
      fetchInvoices();
    }
  }

  void onSortChanged(String val) {
    if (sortBy.value != val) {
      sortBy.value = val;
      currentPage.value = 1;
      fetchInvoices();
    }
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  // ---------------- Pagination ----------------
  List<InvoiceModel> get pagedInvoices {
    if (isServerPaginated.value || filteredInvoices.length <= itemsPerPage) {
      return filteredInvoices;
    }
    final start = (currentPage.value - 1) * itemsPerPage;
    if (start >= filteredInvoices.length) return [];
    final end = (start + itemsPerPage).clamp(0, filteredInvoices.length);
    return filteredInvoices.sublist(start, end);
  }

  void nextPage() {
    if (currentPage.value < totalPages.value) {
      currentPage.value++;
      fetchInvoices();
    }
  }

  void previousPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
      fetchInvoices();
    }
  }

  String formatTypeLabel(String t) {
    switch (t) {
      case 'ad_spend':
        return 'type_ad_campaign'.tr;
      case 'psa_spend':
        return 'type_psa_spend'.tr;
      case 'saas_subscription':
        return 'type_saas_subscription'.tr;
      case 'payout':
        return 'type_payout'.tr;
      default:
        return t.replaceAll('_', ' ').capitalizeFirst ?? t;
    }
  }

  // ---------------- Actions ----------------
  void onInvoiceTap(InvoiceModel invoice) {
    Get.toNamed(Routes.FINANCE_INVOICE_DETAILS, arguments: invoice);
  }

  Future<void> downloadInvoicePdf(InvoiceModel invoice) async {
    try {
      final token = StorageService.to.getAccessToken();
      final base = ApiConstants.baseUrl;
      final targetId = invoice.id.isNotEmpty ? invoice.id : invoice.code;
      final url = '$base${ApiConstants.billingInvoiceHtml(targetId)}?print=false${token != null && token.isNotEmpty ? '&token=$token' : ''}';
      
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        Get.snackbar(
          'notice'.tr,
          'opening_invoice_doc'.tr,
          backgroundColor: const Color(0xFF6366F1),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (_) {
      Get.snackbar(
        'error'.tr,
        'failed_to_download_pdf'.tr,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> markInvoiceAsPaid(
    String invoiceId, {
    required String paymentMethod,
    required String referenceNumber,
    required double amountPaid,
    String? notes,
  }) async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1))),
        barrierDismissible: false,
      );

      final res = await FinanceService.to.markInvoicePaid(invoiceId, {
        'method': paymentMethod,
        'paymentMethod': paymentMethod,
        'utrRef': referenceNumber,
        'transactionRef': referenceNumber,
        'reference': referenceNumber,
        'amount_paid': amountPaid,
        'paid_at': DateTime.now().toIso8601String(),
        'notes': notes ?? '',
      });

      if (Get.isDialogOpen ?? false) Get.back();

      if (res.success) {
        Get.snackbar(
          'success'.tr,
          'invoice_marked_paid_success'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await Future.wait([loadKpis(), fetchInvoices()]);
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_to_update_status'.tr,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back();
      Get.snackbar(
        'error'.tr,
        'failed_to_update_status'.tr,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
