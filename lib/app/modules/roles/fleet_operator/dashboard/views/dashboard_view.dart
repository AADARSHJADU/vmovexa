import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/theme_toggle_button.dart';
import '../../utils/fleet_op_palette.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/fleet_op_drawer.dart';
import '../../../../../routes/app_routes.dart';
import '../../vehicle_list/views/vehicle_list_view.dart';
import '../../driver_staff/views/driver_staff_view.dart';
import '../../profile/views/profile_view.dart';
import '../../../../../data/models/fleet_models.dart';

class FleetOpDashboardView extends StatelessWidget {
  const FleetOpDashboardView({super.key});

  FleetOpDashboardController get controller => Get.isRegistered<FleetOpDashboardController>()
      ? Get.find<FleetOpDashboardController>()
      : Get.put(FleetOpDashboardController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      drawer: const FleetOpDrawer(),
      body: SafeArea(
        child: Obx(() {
          switch (controller.selectedNavIndex.value) {
            case 1:
              return const VehicleListView();
            case 2:
              return const DriverStaffListView();
            case 3:
              return const ProfileView();
            default:
              return _buildDashboardHome(context, p);
          }
        }),
      ),

      // 4 Bottom Navigation Bar Tabs (Dashboard, Vehicles, Drivers, Profile)
      bottomNavigationBar: Obx(
        () => Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: p.cardBorder, width: 1.2)),
          ),
          child: BottomNavigationBar(
            currentIndex: controller.selectedNavIndex.value,
            onTap: controller.onNavItemTapped,
            backgroundColor: p.cardBg,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: p.indigo,
            unselectedItemColor: p.textMuted,
            selectedFontSize: 10,
            unselectedFontSize: 10,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.dashboard_rounded),
                label: 'dashboard'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.directions_car_rounded),
                label: 'vehicles'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.badge_outlined),
                label: 'drivers'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline_rounded),
                label: 'profile'.tr,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardHome(BuildContext context, FleetOpPalette p) {
    return Column(
      children: [
        // Top App Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Builder(
                builder: (ctx) => IconButton(
                  icon: Icon(Icons.menu_rounded, color: p.iconPrimary, size: 28),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                  tooltip: 'open_menu'.tr,
                ),
              ),

              // Image.asset(
              //   p.isDark
              //       ? 'assets/app_logo/vmovexa_one_transparent.png'
              //       // ? 'assets/app_logo/newLogo.png'
              //       : 'assets/app_logo/vmovexa_one_black.png',
              //       // : 'assets/app_logo/logo-black.png',
              //   width:  p.isDark?170:120,
              //   height: p.isDark? 70:40,
              //   fit: BoxFit.contain,
              // ),
              Image.asset(
                p.isDark
                    ? 'assets/app_logo/oneDarkTheme.png'
                    : 'assets/app_logo/oneLightTheme.png',
                    // : 'assets/app_logo/logo-black.png',
                width: 100,
                height: 100,
                // fit: BoxFit.contain,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ThemeToggleButton(compact: true),
                  const SizedBox(width: 10),
                  // Notifications with dynamic badge
                  Obx(() {
                    final count = controller.unreadNotificationCount.value;
                    return InkWell(
                      onTap: () async {
                        await Get.toNamed(Routes.NOTIFICATIONS_LIST);
                        controller.fetchUnreadNotificationCount();
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          SvgPicture.asset(
                            'assets/icons/notification.svg',
                            width: 24,
                            height: 24,
                          ),
                          if (count > 0)
                            Positioned(
                              right: -4,
                              top: -4,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minWidth: 18,
                                  minHeight: 18,
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: p.bg,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.35),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    count > 99 ? '99+' : (count > 9 ? '9+' : '$count'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                  // const SizedBox(width: 14),
                  // // Profile Avatar
                  // GestureDetector(
                  //   onTap: () => controller.setNavIndex(4),
                  //   child: Container(
                  //     width: 32,
                  //     height: 32,
                  //     decoration: const BoxDecoration(
                  //       shape: BoxShape.circle,
                  //       gradient: AppColors.primaryGradient,
                  //     ),
                  //     child: const Center(
                  //       child: Text(
                  //         'FO',
                  //         style: TextStyle(
                  //           color: Colors.white,
                  //           fontSize: 12,
                  //           fontWeight: FontWeight.bold,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
        ),

        // Scrollable Body
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.refreshDashboard,
            color: p.indigo,
            backgroundColor: p.cardBg,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Console Welcome Banner
                  _buildWelcomeBanner(p),
                  const SizedBox(height: 16),

                  // 2. 4 Metric KPI Cards
                  _buildKpiCardsGrid(p),
                  const SizedBox(height: 20),

                  // 3. Quick Actions Grid
                  _buildQuickActions(p),
                  const SizedBox(height: 22),

                  // 4. Assigned Fleet Vehicles Preview
                  _buildAssignedVehiclesSection(p),
                  const SizedBox(height: 22),

                  // 5. Live Telematics & Alerts Strip
                  _buildAlertsBanner(p),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeBanner(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: p.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'good_morning'.tr,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              Obx(
                () => IconButton(
                  icon: controller.isRefreshing.value
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: p.indigo),
                        )
                      : Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 20),
                  onPressed: controller.refreshDashboard,
                  tooltip: 'refresh_metrics'.tr,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'fleet_ops_console'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'fleet_ops_sub'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 14),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(Routes.LIVE_TRACKING),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.btnMutedBg,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: p.borderStrong),
                    ),
                  ),
                  icon: Icon(Icons.explore_outlined, color: p.rose, size: 16),
                  label: Text(
                    'live_tracking'.tr,
                    style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF9333EA).withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () async {
                        final res = await Get.toNamed(Routes.ADD_VEHICLE);
                        if (res == true) {
                          controller.setNavIndex(1);
                          if (Get.isRegistered<VehicleListController>()) {
                            Get.find<VehicleListController>().loadVehicles();
                          }
                        }
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.add, color: Colors.white, size: 20),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'add_vehicle'.tr,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCardsGrid(FleetOpPalette p) {
    return Obx(() {
      final totalVeh = controller.totalVehiclesCount;
      final onRoute = controller.onRouteCount;
      final inDepot = controller.inDepotCount;
      final assignedDrivers = controller.assignedDriversCount;
      final assignedGps = controller.assignedGpsCount;

      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.32,
        children: [
          _buildKpiCard(
            p: p,
            title: 'fleet_vehicles'.tr,
            value: '$totalVeh',
            subtitle: '$inDepot ${'in_depot_count'.tr} • $onRoute ${'on_route_count'.tr}',
            subtitleColor: p.lightBlue,
            icon: Icons.directions_car_rounded,
            iconColor: p.lightBlue,
            onTap: controller.goToVehicles,
          ),
          _buildKpiCard(
            p: p,
            title: 'assigned_drivers_kpi'.tr,
            value: '$assignedDrivers',
            subtitle: '$assignedDrivers of $totalVeh ${'Vehicles Assigned'.tr}',
            subtitleColor: p.green,
            icon: Icons.badge_outlined,
            iconColor: p.green,
            onTap: controller.goToDrivers,
          ),
          _buildKpiCard(
            p: p,
            title: 'Assigned Edge Devices'.tr,
            // title: 'gps_units'.tr,/
            value: '$assignedGps',
            subtitle: '$assignedGps of $totalVeh ${'Buses Connected'.tr}',
            subtitleColor: p.amberText,
            icon: Icons.memory_rounded,
            iconColor: p.amberText,
            onTap: controller.goToGpsDevices,
          ),
          _buildKpiCard(
            p: p,
            title: 'live_telematics'.tr,
            value: '$onRoute',
            subtitle: '$onRoute ${'Moving on Route'.tr}',
            subtitleColor: p.rose,
            icon: Icons.my_location_rounded,
            iconColor: p.rose,
            onTap: controller.goToLiveTracking,
          ),
        ],
      );
    });
  }


  Widget _buildKpiCard({
    required FleetOpPalette p,
    required String title,
    required String value,
    required String subtitle,
    required Color subtitleColor,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: p.cardBorder,
            width: 1.2,
          ),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Title + Icon
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 16,
                  ),
                ),
              ],
            ),

            // Value + Subtitle
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                  ),
                ),

                const SizedBox(height: 2),

                Row(
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: subtitleColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),

                    Expanded(
                      child: Text(
                        subtitle,
                        style: TextStyle(
                          color: subtitleColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildQuickActions(FleetOpPalette p) {
    final actions = [
      {'title': 'routes'.tr, 'icon': Icons.alt_route_rounded, 'color': p.indigo, 'onTap': () => Get.toNamed(Routes.ROUTES_LIST)},
      {'title': 'vehicles'.tr, 'icon': Icons.directions_car_rounded, 'color': p.lightBlue, 'onTap': controller.goToVehicles},
      {'title': 'drivers'.tr, 'icon': Icons.badge_outlined, 'color': p.green, 'onTap': controller.goToDrivers},
      {'title': 'trips'.tr, 'icon': Icons.schedule_rounded, 'color': p.purple, 'onTap': controller.goToTrips},
      {'title': 'tracking'.tr, 'icon': Icons.my_location_rounded, 'color': p.rose, 'onTap': controller.goToLiveTracking},
      {'title': 'emergency'.tr, 'icon': Icons.warning_amber_rounded, 'color': p.red, 'onTap': () => Get.toNamed(Routes.FLEET_INCIDENTS)},
      {'title': 'gps'.tr, 'icon': Icons.memory_rounded, 'color': p.amberText, 'onTap': controller.goToGpsDevices},
      {'title': 'reports'.tr, 'icon': Icons.bar_chart_rounded, 'color': p.teal, 'onTap': controller.goToReports},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'quick_actions'.tr,
          style: TextStyle(
            color: p.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 10),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: actions.map((act) {
              final color = act['color'] as Color;

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: InkWell(
                  onTap: act['onTap'] as VoidCallback,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 80,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                    decoration: BoxDecoration(
                      color: p.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: p.cardBorder,
                        width: 1.2,
                      ),
                      boxShadow: p.cardShadows,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            act['icon'] as IconData,
                            size: 20,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 8),

                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            act['title'] as String,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }


  Widget _buildAssignedVehiclesSection(FleetOpPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Row(
          children: [
            // Assigned Fleet Vehicles
            Expanded(
              child: Text(
                'assigned_fleet_vehicles'.tr,
                style: TextStyle(
                  color: p.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.9,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            const SizedBox(width: 8),

            // View All
            TextButton(
              onPressed: controller.goToVehicles,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                '${'view_all'.tr} →',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.indigo,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Obx(() {
          if (controller.assignedVehicles.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Center(
                child: Text('no_vehicles_registered'.tr, style: TextStyle(color: p.textMuted, fontSize: 12)),
              ),
            );
          }

          return Column(
            children: controller.assignedVehicles.map((vehicle) => _buildVehicleCard(p, vehicle)).toList(),
          );
        }),
      ],
    );
  }

  Widget _buildVehicleCard(FleetOpPalette p, VehicleItemModel vehicle) {
    final statusStr = vehicle.status.toLowerCase();
    Color statusColor = p.textMuted;
    String statusLabel = vehicle.status;
    if (statusStr == 'on_route' || statusStr == 'active') {
      statusColor = p.green;
      statusLabel = 'on_route_status'.tr;
    } else if (statusStr == 'in_depot' || statusStr == 'idle') {
      statusColor = p.lightBlue;
      statusLabel = 'in_depot_status'.tr;
    } else if (statusStr == 'maintenance') {
      statusColor = p.amberText;
      statusLabel = 'maintenance_status'.tr;
    }

    final hasGps = vehicle.gpsDeviceId != null && vehicle.gpsDeviceId!.isNotEmpty;
    final driverName = (vehicle.assignedDriverName != null && vehicle.assignedDriverName!.isNotEmpty)
        ? vehicle.assignedDriverName!
        : 'unassigned'.tr;

    return InkWell(
      onTap: () => Get.toNamed(Routes.VEHICLE_DETAILS, arguments: {'id': vehicle.id}),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: p.lightBlue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.directions_car_rounded, size: 18, color: p.lightBlue),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vehicle.registrationNumber,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              [vehicle.make, vehicle.model].where((s) => s.isNotEmpty).join(' • '),
                              style: TextStyle(color: p.textMuted, fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      statusLabel.toUpperCase(),
                      style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: p.subtleOverlay,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  // Driver Name
                  Expanded(
                    flex: 4,
                    child: Row(
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 13,
                          color: p.green,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            driverName,
                            style: TextStyle(
                              color: p.textBody,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 5),

                  // GPS Status
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Icon(
                          Icons.memory_rounded,
                          size: 13,
                          color: hasGps
                              ? p.amberText
                              : p.textMuted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            hasGps ? 'gps_linked'.tr : 'no_gps'.tr,
                            style: TextStyle(
                              color: hasGps
                                  ? p.amberText
                                  : p.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 5),

                  // Speed
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Icon(
                          Icons.speed_rounded,
                          size: 13,
                          color: p.cyanText,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${(vehicle.speedKmh ?? 0).toStringAsFixed(0)} ${'km_per_hour'.tr}',
                            style: TextStyle(
                              color: p.cyanText,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertsBanner(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: p.alertsBannerGradient,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.indigo.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: p.indigo.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.security_update_good_rounded, color: p.indigoText, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'iot_gateway_online'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Obx(() => Text(
                  '${controller.assignedGpsCount} ${'gps_trackers_streaming'.tr}',
                  style: TextStyle(color: p.textMuted, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
