import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/theme/theme_controller.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/dashboard/controllers/dashboard_controller.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    // Self-binding controller fallback
    final controller = Get.isRegistered<FleetOpProfileController>()
        ? Get.find<FleetOpProfileController>()
        : Get.put(FleetOpProfileController());

    return Container(
      color: p.bg,
      child: Column(
        children: [
          // Top Navigation Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 22),
                  onPressed: controller.loadProfileData,
                  tooltip: 'refresh'.tr,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'operator_profile'.tr,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => Get.toNamed(Routes.ACCOUNT_SETTINGS),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: SvgPicture.asset(
                      'assets/icons/fleet_operator_icons/profileHeaderSettingA.svg',
                      width: 22,
                      height: 22,
                      colorFilter: ColorFilter.mode(p.iconPrimary, BlendMode.srcIn),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main Scrollable Body with Pull-to-Refresh
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.loadProfileData,
              color: p.indigo,
              backgroundColor: p.cardBg,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Hero Profile Card
                    _buildProfileHeaderCard(controller, p),
                    const SizedBox(height: 16),

                    // 2. 3 Core Stat Pills (Fleets, Vehicles, Drivers)
                    _buildStatsRow(controller, p),
                    const SizedBox(height: 24),

                    // 3. Account & Security Section
                    Text(
                      'account_and_security_caps'.tr,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildSettingsPanel(p),
                    const SizedBox(height: 24),

                    // 4. Helpdesk & Legal Section
                    Text(
                      'helpdesk_and_legal'.tr,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildSupportPanel(p),
                    const SizedBox(height: 28),

                    // 5. Logout Button (Styled to match Admin Panel logout)
                    OutlinedButton.icon(
                      onPressed: controller.confirmLogout,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: p.red, width: 1.2),
                        backgroundColor: p.red.withValues(alpha: 0.08),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: Icon(Icons.logout_rounded, color: p.red, size: 18),
                      label: Text(
                        'logout'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.red,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Dynamic Profile Hero Card
  Widget _buildProfileHeaderCard(FleetOpProfileController controller, FleetOpPalette p) {
    return Obx(() {
      final name = controller.displayName;
      final role = controller.displayRole;
      final org = controller.organizationName;
      final opId = controller.operatorId;
      final avatar = controller.avatarUrl;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: p.cardShadow,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar with Online Indicator
            GestureDetector(
              onTap: () => Get.toNamed(Routes.ACCOUNT_SETTINGS),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: (avatar != null && avatar.isNotEmpty) ? null : AppColors.primaryGradient,
                      border: Border.all(color: p.indigo, width: 2),
                      color: p.darkSurface,
                    ),
                    child: ClipOval(
                      child: avatar != null && avatar.isNotEmpty
                          ? Image.network(
                              avatar,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => _buildAvatarFallback(name),
                            )
                          : _buildAvatarFallback(name),
                    ),
                  ),
                  // Green active dot
                  Positioned(
                    bottom: 2,
                    right: 2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: p.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.cardBg, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),

            // Profile info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Role Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: p.bluePillBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: p.blue.withValues(alpha: 0.4),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      role,
                      style: TextStyle(
                        color: p.blueSoftText,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Organization Name
                  Row(
                    children: [
                      Icon(Icons.business_rounded, color: p.textMuted, size: 13),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          org,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  // Operator ID
                  Text(
                    '${'operator_id_prefix'.tr}$opId',
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 24),
              onPressed: () => Get.toNamed(Routes.ACCOUNT_SETTINGS),
            ),
          ],
        ),
      );
    });
  }

  /// Avatar fallback with Initials
  Widget _buildAvatarFallback(String name) {
    final initials = name.trim().isNotEmpty
        ? name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
        : 'op_initials_fallback'.tr;
    return Center(
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  /// 3 Core Stat Pills Grid (Fleets, Vehicles, Drivers)
  Widget _buildStatsRow(FleetOpProfileController controller, FleetOpPalette p) {
    return Obx(() {
      return Row(
        children: [
          // Expanded(
          //   child: _buildStatItem(
          //     value: '${controller.fleetCount.value}',
          //     label: 'fleets_caps'.tr,
          //     iconPath: 'assets/icons/fleet_operator_icons/fleetsManagedA2.svg',
          //     iconColor: const Color(0xFF38BDF8),
          //     onTap: () {
          //       if (Get.isRegistered<FleetOpDashboardController>()) {
          //         Get.find<FleetOpDashboardController>().setNavIndex(1);
          //       } else {
          //         Get.toNamed(Routes.FLEET_LIST);
          //       }
          //     },
          //   ),
          // ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildStatItem(
              p: p,
              value: '${controller.vehicleCount.value}',
              label: 'vehicles_caps'.tr,
              iconPath: 'assets/icons/fleet_operator_icons/fleetsManagedA2.svg',
              iconColor: p.indigoText,
              onTap: () {
                if (Get.isRegistered<FleetOpDashboardController>()) {
                  Get.find<FleetOpDashboardController>().setNavIndex(1);
                } else {
                  Get.toNamed(Routes.FLEET_LIST);
                }
                // if (Get.isRegistered<FleetOpDashboardController>()) {
                //   Get.find<FleetOpDashboardController>().setNavIndex(2);
                // }
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildStatItem(
              p: p,
              value: '${controller.driverCount.value}',
              label: 'drivers_caps'.tr,
              iconPath: 'assets/icons/fleet_operator_icons/driverA.svg',
              iconColor: p.greenText,
              onTap: () {
                if (Get.isRegistered<FleetOpDashboardController>()) {
                  Get.find<FleetOpDashboardController>().setNavIndex(2);
                }
                // if (Get.isRegistered<FleetOpDashboardController>()) {
                //   Get.find<FleetOpDashboardController>().setNavIndex(3);
                // }
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStatItem({
    required FleetOpPalette p,
    required String value,
    required String label,
    required String iconPath,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              iconPath,
              width: 18,
              height: 18,
              colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: p.textMuted,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Account & Security Options Panel
  Widget _buildSettingsPanel(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          _buildMenuRow(
            p: p,
            label: 'account_settings'.tr,
            subtitle: 'personal_branch_org_info'.tr,
            iconPath: 'assets/icons/profile.svg',
            iconBg: p.bluePillBg,
            iconColor: p.blueText,
            onTap: () => Get.toNamed(Routes.ACCOUNT_SETTINGS),
          ),
          Divider(color: p.divider, height: 16),
          _buildMenuRow(
            p: p,
            label: 'security_and_password'.tr,
            subtitle: 'change_pw_credentials'.tr,
            iconPath: 'assets/icons/fleet_operator_icons/securityA.svg',
            iconBg: p.amberPillBg,
            iconColor: p.amberText,
            onTap: () => Get.toNamed(Routes.CHANGE_PASSWORD),
          ),
          Divider(color: p.divider, height: 16),
          _buildMenuRow(
            p: p,
            label: 'notification_settings'.tr,
            subtitle: 'push_alerts_email_reports'.tr,
            iconPath: 'assets/icons/fleet_operator_icons/notificationSettingA.svg',
            iconBg: p.purplePillBg,
            iconColor: p.purpleText,
            onTap: () => Get.toNamed(Routes.NOTIFICATION_SETTINGS),
          ),
          Divider(color: p.divider, height: 16),
          _buildThemeSwitchRow(p),
        ],
      ),
    );
  }

  Widget _buildThemeSwitchRow(FleetOpPalette p) {
    return Obx(() {
      final isDark = ThemeController.to.isDark;
      return InkWell(
        onTap: ThemeController.to.toggleTheme,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: p.indigoPillBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  color: isDark ? p.amberText : p.indigo,
                  size: 18,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isDark ? 'dark_mode'.tr : 'light_mode'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isDark
                          ? 'switch_to_light_appearance'.tr
                          : 'switch_to_dark_appearance'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: isDark,
                activeTrackColor: AppTheme.gradientBlue,
                activeThumbColor: Colors.white,
                onChanged: (_) => ThemeController.to.toggleTheme(),
              ),
            ],
          ),
        ),
      );
    });
  }

  /// Support & Legal Options Panel
  Widget _buildSupportPanel(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          _buildMenuRow(
            p: p,
            label: 'help_and_support_desk'.tr,
            subtitle: 'submit_support_tickets_faqs'.tr,
            iconPath: 'assets/icons/fleet_operator_icons/helpSupportA.svg',
            iconBg: p.greenPillBg,
            iconColor: p.greenText,
            onTap: () => Get.toNamed(Routes.HELP_SUPPORT),
          ),
          Divider(color: p.divider, height: 16),
          _buildMenuRow(
            p: p,
            label: 'privacy_policy'.tr,
            subtitle: 'data_sec_encryption_rights'.tr,
            iconPath: 'assets/icons/fleet_operator_icons/privacyPolicyA.svg',
            iconBg: p.cyan.withValues(alpha: 0.15),
            iconColor: p.cyanText,
            onTap: () => Get.toNamed(Routes.PRIVACY_POLICY, arguments: {'role': 'ROLE-FLEET-OPERATOR'}),
          ),
          Divider(color: p.divider, height: 16),
          _buildMenuRow(
            p: p,
            label: 'terms_and_conditions'.tr,
            subtitle: 'sla_governing_policies'.tr,
            iconPath: 'assets/icons/fleet_operator_icons/securityA.svg',
            iconBg: p.indigoPillBg,
            iconColor: p.indigoText,
            onTap: () => Get.toNamed(Routes.TERMS_CONDITIONS, arguments: {'role': 'ROLE-FLEET-OPERATOR'}),
          ),
          Divider(color: p.divider, height: 16),
          _buildMenuRow(
            p: p,
            label: 'about_vmovexa'.tr,
            subtitle: 'platform_version_suite'.tr,
            iconPath: 'assets/icons/fleet_operator_icons/AboutA.svg',
            iconBg: p.subtleOverlay,
            iconColor: p.iconSecondary,
            onTap: () {
              Get.defaultDialog(
                title: 'about_vmovexa'.tr,
                titleStyle: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold),
                backgroundColor: p.dialogBg,
                content: Column(
                  children: [
                    Image.asset(
                      p.isDark
                          ? 'assets/app_logo/vmovexa_one_transparent.png'
                          : 'assets/app_logo/vmovexa_one_black.png',
                      width: p.isDark ? 170 : 130,
                      height: p.isDark ? 65 : 42,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'about_vmovexa_dialog_desc'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.textMuted, fontSize: 12),
                    ),
                  ],
                ),
                confirm: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.indigo,
                  ),
                  child: Text('close'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white)),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuRow({
    required FleetOpPalette p,
    required String label,
    required String subtitle,
    required String iconPath,
    required Color iconBg,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: SvgPicture.asset(
                  iconPath,
                  width: 18,
                  height: 18,
                  colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
