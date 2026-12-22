import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/models/work_order_model.dart';
import 'package:vmovexa/app/data/models/edge_device_model.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/data/services/technician_service.dart';
import 'package:vmovexa/app/modules/roles/technician/home/model/home_models.dart';
import 'package:vmovexa/app/modules/roles/technician/technician_dashboard/controller/technician_dashboard_controller.dart';
import 'package:vmovexa/app/modules/roles/technician/utils/technician_l10n.dart';
import '../../../../../routes/app_routes.dart';

class HomeController extends GetxController {
  // ---------------- Sync status ----------------
  final RxBool isSynced = true.obs;
  final RxString lastSyncedText = 'just_now'.tr.obs;

  // ---------------- Loading state ----------------
  final RxBool isLoading = false.obs;

  // ---------------- Technician Profile Info ----------------
  final RxString technicianName = 'technician'.tr.obs;
  final RxString technicianEmail = ''.obs;
  final RxString technicianRole = 'tech_central_field_tech'.tr.obs;
  final RxString depotName = 'tech_central_depot'.tr.obs;
  final RxString badgeId = 'TECH-001'.obs;
  final RxString avatarUrl = ''.obs;

  // ---------------- Rating & Performance Stats (matching Admin Panel) ----------------
  final Rx<TechnicianStatsModel> stats = TechnicianStatsModel.defaultMock().obs;

  double? get averageRating => stats.value.averageRating;
  String get formattedRating => stats.value.formattedRating;
  int get totalRatingsCount => stats.value.totalRatingsCount;
  String get certLevel => stats.value.certLevel ?? 'tech_cert_master_l3'.tr;
  List<TechRatingBreakdownItem> get ratingBreakdown => stats.value.ratingBreakdown;
  List<TechnicianReviewItem> get recentRatings => stats.value.recentRatings;

  // ---------------- Live KPIs (matching admin panel metrics) ----------------
  final RxInt onlineDevicesCount = 0.obs;
  final RxInt offlineDevicesCount = 0.obs;
  final RxInt issuesDevicesCount = 0.obs;
  final RxInt totalDevicesCount = 0.obs;
  final RxInt unreadNotificationCount = 0.obs;

  // ---------------- Today's Tasks / Field Work Orders ----------------
  final RxList<WorkOrderModel> todaysWorkOrders = <WorkOrderModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserProfile();
    fetchDashboardData();
  }

  Future<void> _loadUserProfile() async {
    // 1. Cached user
    if (Get.isRegistered<StorageService>()) {
      final user = StorageService.to.getUser();
      if (user != null) {
        _applyUserData(user);
      }
    }

    // 2. Fresh user data from GET /auth/me
    try {
      if (Get.isRegistered<AuthService>()) {
        final res = await AuthService.to.getMe();
        if (res.success && res.data != null) {
          _applyUserData(res.data!);
        }
      }
    } catch (_) {}
  }

  void _applyUserData(dynamic user) {
    technicianName.value = (user.name != null && user.name.toString().isNotEmpty)
        ? user.name.toString()
        : 'technician'.tr;
    technicianEmail.value = user.email?.toString() ?? '';
    final rawRole = user.role?.toString();
    technicianRole.value = (rawRole != null && rawRole.isNotEmpty)
        ? TechnicianL10n.displayRole(rawRole)
        : 'tech_central_field_tech'.tr;
    depotName.value = user.depotName?.toString() ??
        user.companyName?.toString() ??
        user.organization?.name?.toString() ??
        user.organizationName?.toString() ??
        'tech_central_depot'.tr;
    badgeId.value = user.enrollmentNo?.toString() ??
        user.code?.toString() ??
        (user.id != null ? 'TECH-${user.id}' : 'TECH-501');
    if (user.avatarUrl != null && user.avatarUrl.toString().trim().isNotEmpty) {
      avatarUrl.value = ApiConstants.resolveFileUrl(user.avatarUrl.toString());
    } else {
      avatarUrl.value = '';
    }
  }

  Future<void> fetchDashboardData() async {
    isLoading.value = true;
    try {
      await _loadUserProfile();
      await Future.wait([
        _fetchStatsAndKpis(),
        _fetchTodaysWorkOrders(),
        fetchUnreadNotificationCount(),
      ]);
      _refreshSyncStatus();
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchUnreadNotificationCount() async {
    try {
      final res = await TechnicianService.to.getNotifications(limit: 50);
      if (res.success && res.data != null) {
        unreadNotificationCount.value = res.data!.where((n) => !n.isRead.value).length;
      }
    } catch (_) {}
  }

  Future<void> _fetchStatsAndKpis() async {
    try {
      final results = await Future.wait([
        TechnicianService.to.getTechnicianStats(),
        TechnicianService.to.getEdgeDevices(page: 1, limit: 100),
      ]);

      final statsRes = results[0] as dynamic;
      final devRes = results[1] as dynamic;

      if (statsRes.success == true && statsRes.data != null) {
        stats.value = statsRes.data as TechnicianStatsModel;
      }

      // Match TechnicianDashboard.jsx: compute KPI counts directly from edge devices list
      if (devRes.success == true && devRes.data != null) {
        final List<EdgeDeviceModel> list = devRes.data as List<EdgeDeviceModel>;
        final online = list.where((d) => d.status.toLowerCase() == 'online').length;
        final offline = list.where((d) => d.status.toLowerCase() == 'offline').length;
        totalDevicesCount.value = list.length;
        onlineDevicesCount.value = online;
        offlineDevicesCount.value = offline;
        issuesDevicesCount.value = (list.length - online - offline).clamp(0, list.length);
      } else if (statsRes.success == true && statsRes.data != null) {
        totalDevicesCount.value = stats.value.totalDevices;
        onlineDevicesCount.value = stats.value.onlineDevices;
        offlineDevicesCount.value = stats.value.offlineDevices;
        issuesDevicesCount.value = stats.value.issuesDevices;
      }
    } catch (_) {}
  }

  Future<void> _fetchTodaysWorkOrders() async {
    try {
      final res = await TechnicianService.to.getMyWorkOrders(page: 1, limit: 10);
      if (res.success && res.data != null) {
        todaysWorkOrders.assignAll(res.data!);
      }
    } catch (_) {}
  }

  void _refreshSyncStatus() {
    isSynced.value = true;
    lastSyncedText.value = 'just_now'.tr;
  }

  // ---------------- Actions & Navigation ----------------

  void openDrawer() {
    if (Get.isRegistered<TechnicianDashboardController>()) {
      Get.find<TechnicianDashboardController>().openDrawer();
    }
  }

  Future<void> goToNotifications() async {
    await Get.toNamed(Routes.ALERT_NOTIFICATION);
    fetchUnreadNotificationCount();
  }

  void onViewAllTasks() {
    if (Get.isRegistered<TechnicianDashboardController>()) {
      Get.find<TechnicianDashboardController>().onNavItemTapped(1); // Field Work Orders tab
    }
  }

  void goToEdgeDevicesTab() {
    if (Get.isRegistered<TechnicianDashboardController>()) {
      Get.find<TechnicianDashboardController>().onNavItemTapped(2); // Edge Devices tab
    }
  }

  void goToHardwareConfigTab() {
    Get.toNamed(Routes.HARDWARE_CONFIGURATION);
  }

  void goToGpsInstallation() {
    Get.toNamed(Routes.GPS_INSTALLATION);
  }

  void goToDiagnostics() {
    Get.toNamed(Routes.DEVICE_DIAGNOSTICS);
  }

  void goToConnectivity() {
    Get.toNamed(Routes.CONNECTIVITY_TROUBLESHOOTING);
  }

  void goToHardwareStatus() {
    Get.toNamed(Routes.HARDWARE_STATUS);
  }

  void onTaskTap(BuildContext context, WorkOrderModel order) {
    Get.toNamed(Routes.TECHNICIAN_WORK_ORDER_DETAILS, arguments: order)?.then((_) => fetchDashboardData());
  }

  Future<void> onRefresh() async {
    await fetchDashboardData();
  }
}
