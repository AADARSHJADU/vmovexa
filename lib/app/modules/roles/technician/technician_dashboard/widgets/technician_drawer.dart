import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/modules/roles/technician/home/controller/home_controller.dart';
import 'package:vmovexa/app/modules/roles/technician/profile/controller/profile_controller.dart';
import 'package:vmovexa/app/modules/roles/technician/utils/tech_palette.dart';
import 'package:vmovexa/app/modules/roles/technician/utils/technician_l10n.dart';
import 'package:vmovexa/app/widgets/language_selector_sheet.dart';
import '../controller/technician_dashboard_controller.dart';

class TechnicianDrawer extends StatelessWidget {
  const TechnicianDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboardCtrl = Get.find<TechnicianDashboardController>();
    final p = context.tech;

    return Drawer(
      backgroundColor: p.drawerBg,
      child: SafeArea(
        child: Column(
          children: [
            // Header with Live Profile Avatar & Details
            _buildDrawerHeader(dashboardCtrl, p),

            // Navigation List Items (1:1 Match with Admin Panel technicianNavLinks)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                children: [
                  // 1. Overview
                  _buildSectionHeader(p, 'overview'.tr.toUpperCase()),
                  _buildDrawerItem(
                    p,
                    title: 'overview_dashboard'.tr,
                    icon: 'assets/icons/home.svg',
                    isSelected: dashboardCtrl.selectedNavIndex.value == 0,
                    onTap: () {
                      Get.back();
                      dashboardCtrl.onNavItemTapped(0);
                    },
                  ),

                  const SizedBox(height: 12),
                  // 2. Work Orders & Field Tasks
                  _buildSectionHeader(p, 'work_orders_field_tasks'.tr.toUpperCase()),
                  _buildDrawerItem(
                    p,
                    title: 'field_work_orders'.tr,
                    icon: 'assets/icons/fleet_operator_icons/fleetsManagedA2.svg',
                    isSelected: dashboardCtrl.selectedNavIndex.value == 1,
                    onTap: () {
                      Get.back();
                      dashboardCtrl.onNavItemTapped(1);
                    },
                  ),

                  const SizedBox(height: 12),
                  // 3. Device Operations
                  _buildSectionHeader(p, 'device_operations'.tr.toUpperCase()),
                  _buildDrawerItem(
                    p,
                    title: 'edge_setup'.tr,
                    icon: 'assets/icons/tv.svg',
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.TECH_EDGE_SETUP);
                    },
                  ),
                  _buildDrawerItem(
                    p,
                    title: 'edge_devices'.tr,
                    icon: 'assets/icons/allDisplay.svg',
                    isSelected: dashboardCtrl.selectedNavIndex.value == 2,
                    onTap: () {
                      Get.back();
                      dashboardCtrl.onNavItemTapped(2);
                    },
                  ),
                  _buildDrawerItem(
                    p,
                    title: 'hardware_configuration'.tr,
                    icon: 'assets/icons/fleet_operator_icons/profileHeaderSettingA.svg',
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.HARDWARE_CONFIGURATION);
                    },
                  ),
                  _buildDrawerItem(
                    p,
                    title: 'hardware_status'.tr,
                    icon: 'assets/icons/monitor_heart.svg',
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.HARDWARE_STATUS);
                    },
                  ),
                  _buildDrawerItem(
                    p,
                    title: 'diagnostics_tests'.tr,
                    icon: 'assets/icons/doctor.svg',
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.DEVICE_DIAGNOSTICS);
                    },
                  ),

                  const SizedBox(height: 12),
                  // 4. Alerts & Account
                  _buildSectionHeader(p, 'alerts_account'.tr.toUpperCase()),
                  _buildDrawerItem(
                    p,
                    title: 'alerts_events'.tr,
                    icon: 'assets/icons/notification.svg',
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.ALERT_NOTIFICATION);
                    },
                  ),
                  _buildDrawerItem(
                    p,
                    title: 'technician_profile'.tr,
                    icon: 'assets/icons/profile.svg',
                    isSelected: dashboardCtrl.selectedNavIndex.value == 3,
                    onTap: () {
                      Get.back();
                      dashboardCtrl.onNavItemTapped(3);
                    },
                  ),
                  _buildDrawerItem(
                    p,
                    title: 'account_settings'.tr,
                    icon: 'assets/icons/fleet_operator_icons/profileHeaderSettingA.svg',
                    onTap: () async {
                      Get.back();
                      final res = await Get.toNamed(Routes.TECHNICIAN_EDIT_PROFILE);
                      if (res == true && Get.isRegistered<ProfileController>()) {
                        Get.find<ProfileController>().loadProfileData(showLoader: false);
                      }
                    },
                  ),
                  _buildDrawerItem(
                    p,
                    title: 'help_documentation'.tr,
                    icon: 'assets/icons/fleet_operator_icons/helpSupportA.svg',
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.TECHNICIAN_HELP_SUPPORT);
                    },
                  ),
                  _buildDrawerItem(
                    p,
                    title: 'privacy_policy'.tr,
                    icon: 'assets/icons/fleet_operator_icons/privacyPolicyA.svg',
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.PRIVACY_POLICY, arguments: {'role': 'ROLE-CENTRAL-TECH'});
                    },
                  ),
                  _buildDrawerItem(
                    p,
                    title: 'terms_sla'.tr,
                    icon: 'assets/icons/advertiser_ic/termConditionHeaderA.svg',
                    onTap: () {
                      Get.back();
                      Get.toNamed(Routes.TERMS_CONDITIONS, arguments: {'role': 'ROLE-CENTRAL-TECH'});
                    },
                  ),
                  _buildDrawerItem(
                    p,
                    title: 'change_language'.tr,
                    icon: 'assets/icons/fleet_operator_icons/languageA.svg',
                    onTap: () {
                      Get.back();
                      LanguageSelectorSheet.show(context);
                    },
                  ),
                ],
              ),
            ),

            // Logout Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.divider, width: 1.2)),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                leading: Icon(Icons.logout_rounded, color: p.red, size: 20),
                title: Text(
                  'log_out'.tr,
                  style: TextStyle(
                    color: p.red,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () {
                  Get.back();
                  dashboardCtrl.confirmLogout();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader(TechnicianDashboardController controller, TechPalette p) {
    final homeCtrl = Get.isRegistered<HomeController>() ? Get.find<HomeController>() : null;

    Widget buildHeaderContent() {
      final user = Get.isRegistered<StorageService>() ? StorageService.to.getUser() : null;
      final userName = (homeCtrl != null && homeCtrl.technicianName.value.isNotEmpty)
          ? homeCtrl.technicianName.value
          : (user?.name ?? 'tech_central_technician'.tr);
      final userEmail = (homeCtrl != null && homeCtrl.technicianEmail.value.isNotEmpty)
          ? homeCtrl.technicianEmail.value
          : (user?.email ?? 'tech@vmovexa.com');
      final userRole = user?.role ?? 'ROLE-TECHNICIAN';
      final avatarUrl = homeCtrl != null
          ? homeCtrl.avatarUrl.value
          : ApiConstants.resolveFileUrl(user?.avatarUrl);

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: p.divider, width: 1.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: avatarUrl.isEmpty ? AppTheme.primaryGradient : null,
                border: Border.all(color: p.indigo, width: 1.8),
                color: p.fieldBg,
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
                      TechnicianL10n.displayRole(userRole),
                      style: TextStyle(
                        color: p.indigoText,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 20),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () {
        Get.back();
        controller.onNavItemTapped(3); // Profile tab
      },
      child: homeCtrl != null ? Obx(buildHeaderContent) : buildHeaderContent(),
    );
  }

  Widget _buildFallbackInitial(String name) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'T';
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(TechPalette p, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 10, bottom: 6),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: p.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    TechPalette p, {
    required String title,
    required String icon,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 3),
      decoration: BoxDecoration(
        gradient: isSelected ? AppTheme.primaryGradient : null,
        color: isSelected ? null : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppTheme.gradientPink.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: SvgPicture.asset(
          icon,
          width: 18,
          height: 18,
          colorFilter: ColorFilter.mode(
            isSelected ? Colors.white : p.textMuted,
            BlendMode.srcIn,
          ),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isSelected ? Colors.white : p.textPrimary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        trailing: isSelected
            ? Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
