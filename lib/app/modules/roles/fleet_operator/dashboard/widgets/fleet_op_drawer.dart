import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/widgets/language_selector_sheet.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_l10n_helper.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../controllers/dashboard_controller.dart';

class FleetOpDrawer extends StatelessWidget {
  const FleetOpDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    final controller = Get.isRegistered<FleetOpDashboardController>()
        ? Get.find<FleetOpDashboardController>()
        : Get.put(FleetOpDashboardController(), permanent: true);

    return Drawer(
      backgroundColor: p.drawerBg,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header with Live Profile Avatar
            Obx(() {
              final user = controller.user.value ?? (Get.isRegistered<StorageService>() ? StorageService.to.getUser() : null);
              final userName = user?.name ?? 'fleet_operator'.tr;
              final userEmail = user?.email ?? 'operator@vmovexa.com';
              final userRole = user?.role ?? 'ROLE-FLEET-OPERATOR';
              final rawAvatar = user?.avatarUrl;
              final avatarUrl = ApiConstants.resolveFileUrl(rawAvatar);

              return InkWell(
                onTap: () {
                  Get.back();
                  controller.setNavIndex(3); // Navigate to Profile tab
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: p.cardBorder, width: 1.2)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: avatarUrl.isEmpty ? AppColors.primaryGradient : null,
                          border: Border.all(color: p.indigo, width: 1.8),
                          color: p.darkSurface,
                        ),
                        child: ClipOval(
                          child: avatarUrl.isNotEmpty
                              ? Image.network(
                                  avatarUrl,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => _buildFallbackInitial(userName),
                                )
                              : _buildFallbackInitial(userName),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              userEmail,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: p.indigoPillBg,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: p.indigo.withValues(alpha: 0.4)),
                              ),
                              child: Text(
                                FleetL10n.roleLabel(userRole),
                                style: TextStyle(
                                  color: p.indigoText,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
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
              );
            }),

            // Scrollable Menu Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                children: [
                  // --- SECTION 1: OVERVIEW ---
                  _buildSectionHeader(p, 'overview_dashboard'.tr.toUpperCase()),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.dashboard_rounded,
                    title: 'overview_dashboard'.tr,
                    color: p.indigo,
                    onTap: () {
                      Get.back();
                      controller.setNavIndex(0);
                    },
                  ),

                  const SizedBox(height: 12),
                  // --- SECTION 2: FLEET & TELEMATICS ---
                  _buildSectionHeader(p, 'fleet_telematics'.tr.toUpperCase()),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.alt_route_rounded,
                    title: 'transit_routes'.tr,
                    color: p.teal,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.ROUTES_LIST);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.directions_car_rounded,
                    title: 'vehicles'.tr,
                    color: p.lightBlue,
                    onTap: () {
                      Get.back();
                      controller.setNavIndex(1);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.badge_outlined,
                    title: 'drivers'.tr,
                    color: p.green,
                    onTap: () {
                      Get.back();
                      controller.setNavIndex(2);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.calendar_month_rounded,
                    title: 'vehicle_slots_timetable'.tr,
                    color: p.cyanText,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.FLEET_VEHICLE_SLOTS);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.memory_rounded,
                    title: 'edge_devices'.tr,
                    color: p.amber,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.GPS_LIST);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.my_location_rounded,
                    title: 'live_telematics'.tr,
                    color: p.rose,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.LIVE_TRACKING);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.schedule_rounded,
                    title: 'trips_dispatch'.tr,
                    color: p.purple,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.FLEET_TRIPS);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.build_circle_outlined,
                    title: 'technician_requests'.tr,
                    color: p.cyanText,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.TECHNICIAN_REQUESTS);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.warning_amber_rounded,
                    title: 'report_incident'.tr,
                    color: p.red,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.FLEET_REPORT_INCIDENT);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.assignment_outlined,
                    title: 'incidents_log'.tr,
                    color: p.amberText,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.FLEET_INCIDENTS);
                    },
                  ),

                  const SizedBox(height: 12),
                  // --- SECTION 3: ANALYTICS & ALERTS ---
                  _buildSectionHeader(p, 'analytics_alerts'.tr.toUpperCase()),
                  // _buildSectionHeader('analytics_alerts'.tr.toUpperCase()),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.bar_chart_rounded,
                    title: 'analytics_reports'.tr,
                    color: p.green,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.VEHICLE_ANALYTICS);
                    },
                  ),
                 /* _buildDrawerItem(
                    icon: Icons.history_rounded,
                    title: 'activity_logs'.tr,
                    color: const Color(0xFF06B6D4),
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.ACTIVITY_LOGS);
                    },
                  ),*/
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.notifications_active_outlined,
                    title: 'alerts_events'.tr,
                    color: p.purple,
                    badgeText: '5',
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.NOTIFICATIONS_LIST);
                    },
                  ),

                  const SizedBox(height: 12),
                  // --- SECTION 4: ACCOUNT & SUPPORT ---
                  _buildSectionHeader(p, 'settings'.tr.toUpperCase()),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.person_outline_rounded,
                    title: 'profile'.tr,
                    color: p.iconSecondary,
                    onTap: () {
                      Get.back();
                      controller.setNavIndex(3);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.language_rounded,
                    title: 'change_language'.tr,
                    color: p.blueText,
                    onTap: () {
                      Get.back();
                      LanguageSelectorSheet.show(context);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.help_outline_rounded,
                    title: 'help_support'.tr,
                    color: p.iconSecondary,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.HELP_SUPPORT);
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.shield_outlined,
                    title: 'privacy_policy'.tr,
                    color: p.iconSecondary,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.PRIVACY_POLICY, arguments: {'role': 'ROLE-FLEET-OPERATOR'});
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.article_outlined,
                    title: 'terms_conditions'.tr,
                    color: p.iconSecondary,
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.TERMS_CONDITIONS, arguments: {'role': 'ROLE-FLEET-OPERATOR'});
                    },
                  ),
                  _buildDrawerItem(
                    p: p,
                    icon: Icons.logout_rounded,
                    title: 'logout'.tr,
                    color: p.red,
                    onTap: () {
                      Get.back();
                      controller.confirmLogout();
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(FleetOpPalette p, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 8, bottom: 6),
      child: Text(
        title,
        style: TextStyle(
          color: p.sectionHeader,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required FleetOpPalette p,
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    String? badgeText,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        splashColor: color.withValues(alpha: 0.1),
        highlightColor: color.withValues(alpha: 0.05),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badgeText != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackInitial(String name) {
    final initials = name.trim().isNotEmpty
        ? name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
        : 'F';
    return Center(
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
