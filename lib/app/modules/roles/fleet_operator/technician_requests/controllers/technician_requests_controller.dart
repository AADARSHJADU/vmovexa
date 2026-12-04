import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/models/work_order_model.dart';
import '../../../../../data/services/auth_service.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../routes/app_routes.dart';

class TechnicianRequestsController extends GetxController {
  final RxList<WorkOrderModel> workOrders = <WorkOrderModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  // Search, Filters & View Mode (matching Admin Panel TechRequestsPage.jsx)
  final TextEditingController searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString statusFilter = 'all'.obs; // all, submitted, approved, dispatched, on_site, resolved, closed, rejected
  final RxString urgencyFilter = 'all'.obs; // all, critical, high, normal, low
  final RxString viewMode = 'grid'.obs; // 'table' or 'grid'

  // Pagination (backed by server meta.pagination)
  final RxInt currentPage = 1.obs;
  final RxInt pageSize = 10.obs;
  final RxInt totalItems = 0.obs;
  final RxInt totalPages = 1.obs;

  Timer? _debounceTimer;

  // Admin-panel aligned RBAC permission helpers
  bool can(String rel) {
    final user =
        Get.isRegistered<AuthService>() ? AuthService.to.currentUser : null;
    if (user == null) return false;
    final perms = user.permissions;
    if (perms.isEmpty || perms.contains('*')) return true;
    final roleUpper = (user.role ?? '').toUpperCase();
    String portal = 'fleet';
    if (roleUpper.contains('SUPER')) {
      portal = 'superadmin';
    } else if (roleUpper.contains('TENANT') || roleUpper.contains('ADMIN')) {
      portal = 'admin';
    } else if (roleUpper.contains('FLEET')) {
      portal = 'fleet';
    }
    return perms.contains(rel) || perms.contains('$portal.$rel');
  }

  bool get canView => can('work_orders.view');
  bool get canCreate => can('work_orders.create');

  @override
  void onInit() {
    super.onInit();
    if (canView) {
      fetchWorkOrders();
    }
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }

  void onSearchChanged(String val) {
    final trimmed = val.trim();
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      if (searchQuery.value != trimmed) {
        searchQuery.value = trimmed;
        currentPage.value = 1;
        fetchWorkOrders();
      }
    });
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    searchController.clear();
    if (searchQuery.value.isNotEmpty) {
      searchQuery.value = '';
      currentPage.value = 1;
      fetchWorkOrders();
    }
  }

  void setStatusFilter(String val) {
    if (statusFilter.value == val) return;
    statusFilter.value = val;
    currentPage.value = 1;
    fetchWorkOrders();
  }

  void setUrgencyFilter(String val) {
    if (urgencyFilter.value == val) return;
    urgencyFilter.value = val;
    currentPage.value = 1;
    fetchWorkOrders();
  }

  void toggleCriticalQuickChip() {
    urgencyFilter.value =
        urgencyFilter.value == 'critical' ? 'all' : 'critical';
    currentPage.value = 1;
    fetchWorkOrders();
  }

  void selectAllQuickChip() {
    statusFilter.value = 'all';
    urgencyFilter.value = 'all';
    currentPage.value = 1;
    fetchWorkOrders();
  }

  void setViewMode(String mode) {
    viewMode.value = mode;
  }

  bool get hasActiveFilters =>
      searchQuery.value.trim().isNotEmpty ||
      statusFilter.value != 'all' ||
      urgencyFilter.value != 'all';

  void resetFilters() {
    _debounceTimer?.cancel();
    searchController.clear();
    searchQuery.value = '';
    statusFilter.value = 'all';
    urgencyFilter.value = 'all';
    currentPage.value = 1;
    fetchWorkOrders();
  }

  Future<void> fetchWorkOrders() async {
    if (!canView) return;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final res = await FleetService.to.getWorkOrders(
        page: currentPage.value,
        limit: pageSize.value,
        search: searchQuery.value,
        urgency: urgencyFilter.value,
        status: statusFilter.value,
      );

      if (res.success && res.data != null) {
        workOrders.assignAll(res.data!);

        // Parse server pagination meta cleanly (matches Admin technicianRequest.service.js)
        final rawPagination = res.meta?['pagination'];
        if (rawPagination is Map) {
          final pTotal = int.tryParse(rawPagination['total']?.toString() ?? '');
          final pPages =
              int.tryParse(rawPagination['totalPages']?.toString() ?? '');
          totalItems.value = pTotal ?? res.data!.length;
          totalPages.value = pPages ??
              ((totalItems.value / pageSize.value).ceil().clamp(1, 999));
        } else {
          totalItems.value = res.data!.length;
          totalPages.value =
              (totalItems.value / pageSize.value).ceil().clamp(1, 999);
        }
      } else {
        workOrders.clear();
        totalItems.value = 0;
        totalPages.value = 1;
        if (!res.success && res.displayErrorMessage.isNotEmpty) {
          errorMessage.value = res.displayErrorMessage;
        }
      }
    } catch (e) {
      debugPrint('Error loading technician work orders: $e');
      workOrders.clear();
      totalItems.value = 0;
      totalPages.value = 1;
      errorMessage.value = 'failed_load_tech_requests'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  /// Client-side defensive filter on top of server response (if backend ignores a query param)
  List<WorkOrderModel> get displayedOrders {
    final q = searchQuery.value.trim().toLowerCase();
    final st = statusFilter.value.toLowerCase();
    final urg = urgencyFilter.value.toLowerCase();

    return workOrders.where((o) {
      if (st != 'all' && o.status.toLowerCase() != st) return false;
      if (urg != 'all' && o.urgency.toLowerCase() != urg) return false;
      if (q.isEmpty) return true;
      return o.code.toLowerCase().contains(q) ||
          o.busNumber.toLowerCase().contains(q) ||
          o.issueCategory.toLowerCase().contains(q) ||
          o.depotName.toLowerCase().contains(q) ||
          o.description.toLowerCase().contains(q) ||
          (o.technician?.name.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  void goToPage(int page) {
    if (page >= 1 && page <= totalPages.value) {
      currentPage.value = page;
      fetchWorkOrders();
    }
  }

  void setPageSize(int size) {
    if (pageSize.value == size) return;
    pageSize.value = size;
    currentPage.value = 1;
    fetchWorkOrders();
  }

  void openCreateRequest() async {
    final result = await Get.toNamed(Routes.CREATE_TECHNICIAN_REQUEST);
    if (result == true) {
      fetchWorkOrders();
    }
  }

  void openEditRequest(WorkOrderModel order) async {
    final result = await Get.toNamed(
      Routes.CREATE_TECHNICIAN_REQUEST,
      arguments: {
        'order': order,
        'orderId': order.id,
        'isEdit': true,
      },
    );
    if (result == true) {
      fetchWorkOrders();
    }
  }

  void openRequestDetails(WorkOrderModel order) async {
    final result = await Get.toNamed(
      Routes.TECHNICIAN_REQUEST_DETAILS,
      arguments: {
        'order': order,
        'orderId': order.id,
      },
    );
    if (result == true) {
      fetchWorkOrders();
    }
  }

  String statusLabel(String status) {
    switch (status.toLowerCase().trim()) {
      case 'submitted':
        return 'wo_status_submitted'.tr;
      case 'approved':
        return 'wo_status_approved'.tr;
      case 'dispatched':
        return 'wo_status_dispatched'.tr;
      case 'on_site':
        return 'wo_status_on_site'.tr;
      case 'resolved':
        return 'wo_status_resolved'.tr;
      case 'closed':
        return 'wo_status_closed'.tr;
      case 'rejected':
        return 'wo_status_rejected'.tr;
      default:
        return 'wo_status_unknown'.tr;
    }
  }

  String urgencyLabel(String urgency) {
    switch (urgency.toLowerCase().trim()) {
      case 'critical':
        return 'wo_urgency_critical'.tr;
      case 'high':
        return 'wo_urgency_high'.tr;
      case 'normal':
        return 'wo_urgency_normal'.tr;
      case 'low':
        return 'wo_urgency_low'.tr;
      default:
        return 'wo_urgency_unknown'.tr;
    }
  }
}
