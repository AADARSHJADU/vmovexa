import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/theme_controller.dart';
import '../../utils/gov_palette.dart';
import '../controller/goverment_profile_controller.dart';
import '../../dashboard/controllers/government_dashboard_controller.dart';

class GovernmentProfileView extends StatelessWidget {
  const GovernmentProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.gov;
    final c = Get.isRegistered<GovernmentProfileController>()
        ? Get.find<GovernmentProfileController>()
        : Get.put(GovernmentProfileController());

    return Container(
      color: p.bg,
      child: Column(
        children: [
          // Top Navigation Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'officer_profile'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 22),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: 'refresh_profile_tooltip'.tr,
                      onPressed: c.loadProfileData,
                    ),
                    const SizedBox(width: 12),
                    InkWell(
                      onTap: () => Get.toNamed(Routes.ACCOUNT_SETTINGS),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: SvgPicture.asset(
                          'assets/icons/fleet_operator_icons/profileHeaderSettingA.svg',
                          width: 20,
                          height: 20,
                          colorFilter: ColorFilter.mode(p.iconPrimary, BlendMode.srcIn),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Main Scrollable Content with Pull-To-Refresh
          Expanded(
            child: RefreshIndicator(
              onRefresh: c.loadProfileData,
              color: p.indigo,
              backgroundColor: p.elevatedBg,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Hero Officer Profile Card
                    _buildHeroProfileCard(c, p),
                    const SizedBox(height: 18),

                    // 2. 3 Core Metric Stat Pills matching Web
                    _buildStatsRow(c, p),
                    const SizedBox(height: 24),

                    // 3. Account & Security Section
                    Text(
                      'account_and_security'.tr.toUpperCase(),
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildAccountSecurityPanel(p),
                    const SizedBox(height: 24),

                    // 4. Helpdesk & Legal Section
                    Text(
                      'help_and_legal'.tr.toUpperCase(),
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildHelpdeskLegalPanel(p),
                    const SizedBox(height: 32),

                    // 5. Logout Account Button
                    OutlinedButton.icon(
                      onPressed: () => c.showLogoutDialog(context),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: p.red.withValues(alpha: 0.5), width: 1.2),
                        backgroundColor: p.redPillBg,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: Icon(Icons.logout_rounded, color: p.red, size: 18),
                      label: Text(
                        'log_out'.tr,
                        style: TextStyle(
                          color: p.red,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 1. Hero Officer Profile Card with online badge & photo changer
  Widget _buildHeroProfileCard(GovernmentProfileController c, GovPalette p) {
    return Obx(() {
      final avatar = c.avatarUrl;
      final isUploading = c.isUploadingPhoto.value;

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
            // Circular Avatar with online indicator & camera overlay
            GestureDetector(
              onTap: c.changePhoto,
              child: Stack(
                children: [
                  Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.fieldBg,
                      border: Border.all(color: p.blue.withValues(alpha: 0.4), width: 2),
                      image: avatar.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(avatar),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: avatar.isEmpty
                        ? Center(
                            child: Icon(Icons.person_rounded, color: p.iconSecondary, size: 38),
                          )
                        : null,
                  ),

                  // Uploading spinner or edit camera icon
                  if (isUploading)
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.6),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        ),
                      ),
                    )
                  else
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6),
                          shape: BoxShape.circle,
                          border: Border.all(color: p.cardBg, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 12),
                      ),
                    ),

                  // Emerald Online status dot (top right)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 13,
                      height: 13,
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

            // Officer Information
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.officerName,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),

                  // Role Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: p.bluePillBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.blue.withValues(alpha: 0.38), width: 0.8),
                    ),
                    child: Text(
                      c.officerRole,
                      style: TextStyle(
                        color: p.blueText,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Department / Organization
                  Row(
                    children: [
                      Icon(Icons.account_balance_rounded, color: p.textSecondary, size: 12),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          c.officerOrg,
                          style: TextStyle(color: p.textSecondary, fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),

                  // Officer Badge ID
                  Text(
                    '${'badge_id_prefix'.tr}${c.officerId}',
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 10,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  /// 2. 3 Core Metric Stat Pills matching Web
  Widget _buildStatsRow(GovernmentProfileController c, GovPalette p) {
    return Obx(() {
      final isLoading = c.isLoadingStats.value;
      final campaigns = c.campaignsCount.value;
      final broadcasts = c.broadcastsCount.value;
      final monitored = c.monitoredUnitsCount.value;

      return Row(
        children: [
          // 1. Campaigns
          Expanded(
            child: _buildStatItem(
              p,
              label: 'campaigns'.tr.toUpperCase(),
              value: isLoading ? '...' : campaigns.toString(),
              valueColor: p.textPrimary,
              iconColor: p.indigoText,
              icon: Icons.campaign_rounded,
              onTap: () {
                if (Get.isRegistered<GovernmentDashboardController>()) {
                  Get.find<GovernmentDashboardController>().selectedNavIndex.value = 1;
                }
              },
            ),
          ),
          const SizedBox(width: 8),

          // 2. Broadcasts (Red accent matching Web)
          Expanded(
            child: _buildStatItem(
              p,
              label: 'broadcasts'.tr.toUpperCase(),
              value: isLoading ? '...' : broadcasts.toString(),
              valueColor: p.red,
              iconColor: p.red,
              icon: Icons.warning_amber_rounded,
              onTap: () {
                if (Get.isRegistered<GovernmentDashboardController>()) {
                  Get.find<GovernmentDashboardController>().selectedNavIndex.value = 2;
                }
              },
            ),
          ),
          const SizedBox(width: 8),

          // 3. Monitored Units (Blue accent matching Web)
          Expanded(
            child: _buildStatItem(
              p,
              label: 'monitored'.tr.toUpperCase(),
              value: isLoading ? '...' : monitored.toString(),
              valueColor: p.blue,
              iconColor: p.blue,
              icon: Icons.directions_bus_rounded,
              onTap: () {
                Get.toNamed(Routes.GOV_LIVE_TRACKING);
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStatItem(
    GovPalette p, {
    required String label,
    required String value,
    required Color valueColor,
    required Color iconColor,
    required IconData icon,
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
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: p.textMuted,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// 3. Account & Security Panel matching Web GovProfilePage
  Widget _buildAccountSecurityPanel(GovPalette p) {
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
          const SizedBox(height: 4),
          _buildAppearanceTile(p),
          Divider(color: p.divider, height: 18),
          _buildMenuRow(
            p,
            label: 'account_settings'.tr,
            subtitle: 'account_settings_sub'.tr,
            iconData: Icons.badge_outlined,
            iconColor: p.blue,
            onTap: () => Get.toNamed(Routes.ACCOUNT_SETTINGS),
          ),
          Divider(color: p.divider, height: 14),
          _buildMenuRow(
            p,
            label: 'security_password'.tr,
            subtitle: 'security_password_sub'.tr,
            iconData: Icons.lock_outline_rounded,
            iconColor: p.violet,
            onTap: () => Get.toNamed(Routes.CHANGE_PASSWORD),
          ),
          Divider(color: p.divider, height: 14),
          _buildMenuRow(
            p,
            label: 'notification_settings'.tr,
            subtitle: 'notification_settings_sub'.tr,
            iconData: Icons.notifications_none_rounded,
            iconColor: p.amber,
            onTap: () => Get.toNamed(Routes.NOTIFICATION_SETTINGS),
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceTile(GovPalette p) {
    return Obx(() {
      final isDark = ThemeController.to.isDark;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: ThemeController.to.toggleTheme,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.borderStrong),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: (isDark ? p.amber : p.indigo).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: (isDark ? p.amber : p.indigo).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(
                    isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                    color: isDark ? p.amberText : p.indigo,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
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
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isDark
                            ? 'switch_to_light_appearance'.tr
                            : 'switch_to_dark_appearance'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textMuted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: isDark,
                  activeThumbColor: p.violet,
                  activeTrackColor: p.violet.withValues(alpha: 0.45),
                  onChanged: (_) => ThemeController.to.toggleTheme(),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  /// 4. Helpdesk & Legal Panel matching Web GovProfilePage
  Widget _buildHelpdeskLegalPanel(GovPalette p) {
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
            p,
            label: 'help_support'.tr,
            subtitle: 'gov_help.summary'.tr,
            iconData: Icons.headset_mic_outlined,
            iconColor: p.green,
            onTap: () => Get.toNamed(Routes.GOV_HELP_SUPPORT),
          ),
          Divider(color: p.divider, height: 14),
          _buildMenuRow(
            p,
            label: 'privacy_policy'.tr,
            subtitle: 'privacy_policy_sub'.tr,
            iconData: Icons.shield_outlined,
            iconColor: p.cyan,
            onTap: () => Get.toNamed(Routes.PRIVACY_POLICY),
          ),
          Divider(color: p.divider, height: 14),
          _buildMenuRow(
            p,
            label: 'terms_conditions'.tr,
            subtitle: 'terms_conditions_sub'.tr,
            iconData: Icons.description_outlined,
            iconColor: p.textSecondary,
            onTap: () => Get.toNamed(Routes.TERMS_CONDITIONS),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuRow(
    GovPalette p, {
    required String label,
    required String subtitle,
    required IconData iconData,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: iconColor.withValues(alpha: 0.25), width: 1),
              ),
              child: Icon(iconData, color: iconColor, size: 18),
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
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.iconMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
