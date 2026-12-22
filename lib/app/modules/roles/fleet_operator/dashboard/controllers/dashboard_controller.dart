import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/widgets/app_logout_dialog.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/data/models/user_model.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/theme/app_colors.dart';

class FleetOpDashboardController extends GetxController {
  final RxInt selectedNavIndex = 0.obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxInt unreadNotificationCount = 0.obs;

  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final Rx<FleetKpisModel> kpis = FleetKpisModel().obs;
  final RxList<VehicleItemModel> assignedVehicles = <VehicleItemModel>[].obs;

  int get totalVehiclesCount => kpis.value.totalVehicles > 0 ? kpis.value.totalVehicles : assignedVehicles.length;
  int get onRouteCount => kpis.value.activeVehicles > 0
      ? kpis.value.activeVehicles
      : assignedVehicles.where((v) => v.status.toLowerCase() == 'on_route' || v.status.toLowerCase() == 'active' || v.status.toLowerCase() == 'moving').length;
  int get inDepotCount {
    final count = assignedVehicles.where((v) => v.status.toLowerCase() == 'in_depot' || v.status.toLowerCase() == 'idle').length;
    return count > 0 ? count : (totalVehiclesCount - onRouteCount).clamp(0, 9999);
  }
  int get assignedDriversCount => kpis.value.activeDrivers > 0
      ? kpis.value.activeDrivers
      : assignedVehicles.where((v) => (v.assignedDriverName != null && v.assignedDriverName!.isNotEmpty) || v.assignedDriverId != null).length;
  int get assignedGpsCount => kpis.value.onlineGps > 0
      ? kpis.value.onlineGps
      : assignedVehicles.where((v) => v.gpsDeviceId != null && v.gpsDeviceId!.isNotEmpty).length;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args.containsKey('tab')) {
      selectedNavIndex.value = args['tab'];
    }
    loadUserData();
    loadDashboardData();
  }

  void loadUserData() {
    if (Get.isRegistered<StorageService>()) {
      user.value = StorageService.to.getUser();
    }
  }

  void onNavItemTapped(int index) {
    selectedNavIndex.value = index;
  }

  void setNavIndex(int index) {
    selectedNavIndex.value = index;
  }

  Future<void> loadDashboardData() async {
    isLoading.value = true;
    try {
      await Future.wait([
        _loadKpis(),
        _loadAssignedVehicles(),
        fetchUnreadNotificationCount(),
      ]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshDashboard() async {
    isRefreshing.value = true;
    try {
      await Future.wait([
        _loadKpis(),
        _loadAssignedVehicles(),
        fetchUnreadNotificationCount(),
      ]);
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> fetchUnreadNotificationCount() async {
    try {
      final res = await FleetService.to.getNotifications(page: 1, limit: 50);
      if (res.success && res.data != null) {
        unreadNotificationCount.value = res.data!.where((n) => !n.isRead.value).length;
      }
    } catch (e) {
      debugPrint('[FleetOpDashboard] Error fetching unread notifications: $e');
    }
  }

  Future<void> _loadKpis() async {
    try {
      final res = await FleetService.to.getDashboardKpis();
      if (res.success && res.data != null) {
        kpis.value = res.data!;
      } else {
        kpis.value = FleetKpisModel();
      }
    } catch (_) {
      kpis.value = FleetKpisModel();
    }
  }

  Future<void> _loadAssignedVehicles() async {
    try {
      final res = await FleetService.to.getVehicles(limit: 4);
      if (res.success && res.data != null && res.data!.isNotEmpty) {
        assignedVehicles.assignAll(res.data!);
      } else {
        assignedVehicles.clear();
      }
    } catch (_) {
      assignedVehicles.clear();
    }
  }

  void goToVehicles() {
    selectedNavIndex.value = 1;
  }

  void goToDrivers() {
    selectedNavIndex.value = 2;
  }

  void goToProfile() {
    selectedNavIndex.value = 3;
  }

  void goToLiveTracking() {
    Get.toNamed(Routes.LIVE_TRACKING);
  }

  void goToReports() {
    Get.toNamed(Routes.VEHICLE_ANALYTICS);
  }

  void goToGpsDevices() {
    Get.toNamed(Routes.GPS_LIST);
  }

  void goToTrips() {
    Get.toNamed(Routes.FLEET_TRIPS);
  }

  void openDepotsDialog() {
    final titles = [
      'fleet_depot_sample_1_title'.tr,
      'fleet_depot_sample_2_title'.tr,
      'fleet_depot_sample_3_title'.tr,
    ];
    final subtitles = [
      'fleet_depot_sample_1_sub'.tr,
      'fleet_depot_sample_2_sub'.tr,
      'fleet_depot_sample_3_sub'.tr,
    ];
    Get.defaultDialog(
      title: 'depots_transit_yards'.tr,
      titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: AppColors.cardBg,
      radius: 14,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            _buildDialogItem(titles[0], subtitles[0], Icons.warehouse_rounded, Colors.indigoAccent),
            const SizedBox(height: 8),
            _buildDialogItem(titles[1], subtitles[1], Icons.warehouse_rounded, Colors.cyanAccent),
            const SizedBox(height: 8),
            _buildDialogItem(titles[2], subtitles[2], Icons.warehouse_rounded, Colors.amberAccent),
          ],
        ),
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
        onPressed: () => Get.back(),
        child: Text('close'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  void openRoutesDialog() {
    Get.defaultDialog(
      title: 'transit_routes_corridors'.tr,
      titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: AppColors.cardBg,
      radius: 14,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            _buildDialogItem('fleet_route_sample_1_title'.tr, 'fleet_route_sample_1_sub'.tr, Icons.alt_route_rounded, Colors.tealAccent),
            const SizedBox(height: 8),
            _buildDialogItem('fleet_route_sample_2_title'.tr, 'fleet_route_sample_2_sub'.tr, Icons.alt_route_rounded, Colors.pinkAccent),
            const SizedBox(height: 8),
            _buildDialogItem('fleet_route_sample_3_title'.tr, 'fleet_route_sample_3_sub'.tr, Icons.alt_route_rounded, Colors.amberAccent),
          ],
        ),
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
        onPressed: () => Get.back(),
        child: Text('close'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  void openTechnicianDialog() {
    Get.defaultDialog(
      title: 'technician_work_orders'.tr,
      titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: AppColors.cardBg,
      radius: 14,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            _buildDialogItem('fleet_wo_sample_1_title'.tr, 'fleet_wo_sample_1_sub'.tr, Icons.build_circle_outlined, Colors.cyanAccent),
            const SizedBox(height: 8),
            _buildDialogItem('fleet_wo_sample_2_title'.tr, 'fleet_wo_sample_2_sub'.tr, Icons.build_circle_outlined, Colors.amberAccent),
          ],
        ),
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
        onPressed: () => Get.back(),
        child: Text('close'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  void openIncidentsDialog() {
    Get.defaultDialog(
      title: 'emergency_incidents_sos'.tr,
      titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: AppColors.cardBg,
      radius: 14,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            _buildDialogItem('fleet_inc_sample_1_title'.tr, 'fleet_inc_sample_1_sub'.tr, Icons.warning_amber_rounded, Colors.amberAccent),
            const SizedBox(height: 8),
            _buildDialogItem('fleet_inc_sample_2_title'.tr, 'fleet_inc_sample_2_sub'.tr, Icons.timer_outlined, Colors.redAccent),
          ],
        ),
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
        onPressed: () => Get.back(),
        child: Text('close'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white)),
      ),
    );
  }



  Widget _buildDialogItem(String title, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Shows logout confirmation dialog before logging out.
  void confirmLogout() => showAppLogoutConfirmDialog(logout);

  Future<void> logout() => performAppLogout();
}
