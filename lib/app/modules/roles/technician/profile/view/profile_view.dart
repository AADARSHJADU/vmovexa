import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import '../controller/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  static const Color kBg = Color(0xFF0B0B14);
  static const Color kCardBg = Color(0xFF15151F);
  static const Color kFieldBg = Color(0xFF1B1B27);
  static const Color kPurple = Color(0xFFB042FF);
  static const Color kBorder = Color(0x14FFFFFF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: _buildHeader(context),
            ),
            Expanded(
              child: RefreshIndicator(
                color: kPurple,
                backgroundColor: kCardBg,
                onRefresh: () => controller.loadProfileData(showLoader: false),
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  children: [
                    const SizedBox(height: 6),
                    _buildProfileHeaderCard(),
              const SizedBox(height: 24),
              
              // Account Section
              _buildSectionHeader(
                svgPath: 'assets/icons/profile.svg',
                title: 'account'.tr,
              ),
              const SizedBox(height: 10),
              _buildAccountCard(),
              const SizedBox(height: 24),

              // Preferences Section
              _buildSectionHeader(
                svgPath: 'assets/icons/fleet_operator_icons/appPreferenceA.svg',
                title: 'preferences'.tr,
              ),
              const SizedBox(height: 10),
              _buildPreferencesCard(),
              const SizedBox(height: 24),

              // Security Section
              _buildSectionHeader(
                svgPath: 'assets/icons/fleet_operator_icons/securityA.svg',
                title: 'security'.tr,
              ),
              const SizedBox(height: 10),
              _buildSecurityCard(),
              const SizedBox(height: 24),

              // Help & Support Section
              _buildSectionHeader(
                icon: Icons.support_agent_outlined,
                title: 'help_support'.tr,
              ),
              const SizedBox(height: 10),
              _buildHelpSupportCard(),
              const SizedBox(height: 28),

              // Log Out Button
              _buildLogOutButton(),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    ],
  ),
),
);
  }

  // ---------------- Header ----------------
  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: controller.onBackPressed,
          child: Container(
            padding: const EdgeInsets.all(8),
            child: const Icon(
              Icons.arrow_back,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'technician_profile'.tr,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'manage_profile_info'.tr,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Profile Header Card ----------------

  Widget _buildProfileHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Obx(() {
        final data = controller.profile.value;

        if (data == null && controller.isLoading.value) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(color: kPurple),
            ),
          );
        }

        if (data == null) {
          return const SizedBox.shrink();
        }

        final photoUrl =
        data.profilePicture != null && data.profilePicture!.isNotEmpty
            ? ApiConstants.resolveFileUrl(data.profilePicture)
            : null;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Avatar + Profile Information
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile Photo
                GestureDetector(
                  onTap: controller.changePhoto,
                  child: Stack(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kPurple.withValues(alpha: 0.12),
                          border: Border.all(
                            color: kPurple.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: controller.isUploadingPhoto.value
                              ? const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: kPurple,
                                strokeWidth: 2.2,
                              ),
                            ),
                          )
                              : (photoUrl != null && photoUrl.isNotEmpty)
                              ? Image.network(
                            photoUrl,
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) =>
                                Center(
                                  child: SvgPicture.asset(
                                    'assets/icons/profile.svg',
                                    width: 34,
                                    height: 34,
                                  ),
                                ),
                          )
                              : Center(
                            child: SvgPicture.asset(
                              'assets/icons/profile.svg',
                              width: 34,
                              height: 34,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: kCardBg,
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: kPurple,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 11,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 14),

                // Profile Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        data.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        data.role,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                        style: const TextStyle(
                          color: kPurple,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        data.organizationName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        softWrap: true,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '${'tech_id'.tr}: ${data.techId}',
                        softWrap: true,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Edit Profile Button - Right Aligned
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: controller.editProfile,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        'assets/icons/fleet_operator_icons/editA.svg',
                        width: 13,
                        height: 13,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'edit_profile'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // ---------------- Section Header ----------------
  Widget _buildSectionHeader({
    IconData? icon,
    String? svgPath,
    required String title,
  }) {
    return Row(
      children: [
        if (svgPath != null)
          SvgPicture.asset(svgPath, width: 16, height: 16)
        else if (icon != null)
          Icon(icon, color: kPurple, size: 16),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: kPurple,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ---------------- Account Options Card ----------------
  Widget _buildAccountCard() {
    return Container(
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Column(
        children: [
          _buildSettingsRow(
            svgPath: 'assets/icons/profile.svg',
            title: 'personal_information'.tr,
            subtitle: 'update_personal_details'.tr,
            onTap: controller.editProfile,
          ),
          _buildDivider(),
          _buildSettingsRow(
            svgPath: 'assets/icons/fleet_operator_icons/changePasswordA.svg',
            title: 'change_password'.tr,
            subtitle: 'update_account_password'.tr,
            onTap: controller.changePassword,
          ),
        ],
      ),
    );
  }

  // ---------------- Preferences Options Card ----------------
  Widget _buildPreferencesCard() {
    return Container(
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Column(
        children: [
          _buildSettingsRow(
            svgPath: 'assets/icons/fleet_operator_icons/notificationSettingA.svg',
            title: 'notification_settings'.tr,
            subtitle: 'manage_notification_pref'.tr,
            onTap: controller.goToNotificationSettings,
          ),
          // _buildDivider(),
          // Obx(() => _buildSettingsRow(
          //       svgPath: 'assets/icons/fleet_operator_icons/languageA.svg',
          //       title: 'Language',
          //       subtitle: 'Choose your preferred language',
          //       trailing: Row(
          //         mainAxisSize: MainAxisSize.min,
          //         children: [
          //           Text(
          //             controller.selectedLanguage.value,
          //             style: const TextStyle(
          //               color: AppColors.textSecondary,
          //               fontSize: 12,
          //             ),
          //           ),
          //           const SizedBox(width: 4),
          //           const Icon(
          //             Icons.chevron_right_rounded,
          //             color: AppColors.textMuted,
          //             size: 18,
          //           ),
          //         ],
          //       ),
          //       onTap: controller.changeLanguage,
          //     )),
          // _buildDivider(),
          // Obx(() => _buildSettingsRow(
          //       icon: Icons.dark_mode_outlined,
          //       title: 'Dark Mode',
          //       subtitle: 'Choose your theme preference',
          //       trailing: Switch(
          //         value: controller.isDarkMode.value,
          //         onChanged: controller.toggleDarkMode,
          //         activeColor: kPurple,
          //         activeTrackColor: kPurple.withOpacity(0.3),
          //         inactiveThumbColor: AppColors.textSecondary,
          //         inactiveTrackColor: kFieldBg,
          //       ),
          //     )),
        ],
      ),
    );
  }

  // ---------------- Security Options Card ----------------
  Widget _buildSecurityCard() {
    return Container(
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Column(
        children: [
          _buildSettingsRow(
            svgPath: 'assets/icons/fleet_operator_icons/privacyPolicyA.svg',
            title: 'privacy_policy'.tr,
            subtitle: 'view_privacy_policy'.tr,
            onTap: controller.goToPrivacyPolicy,
          ),
          _buildDivider(),
          _buildSettingsRow(
            svgPath: 'assets/icons/advertiser_ic/termConditionHeaderA.svg',
            title: 'terms_conditions'.tr,
            subtitle: 'view_terms_conditions'.tr,
            onTap: controller.goToTermsConditions,
          ),
          // _buildDivider(),
          // _buildSettingsRow(
          //   svgPath: 'assets/icons/advertiser_ic/monitor.svg',
          //   title: 'Device Sessions',
          //   subtitle: 'Manage your active sessions',
          //   onTap: controller.goToDeviceSessions,
          // ),
        ],
      ),
    );
  }

  // ---------------- Help & Support Card ----------------
  Widget _buildHelpSupportCard() {
    return Container(
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Column(
        children: [
          _buildSettingsRow(
            icon: Icons.support_agent_outlined,
            title: 'help_support'.tr,
            subtitle: 'support_sub'.tr,
            onTap: controller.goToHelpSupport,
          ),
        ],
      ),
    );
  }

  // ---------------- Log Out Button ----------------
  Widget _buildLogOutButton() {
    return GestureDetector(
      onTap: controller.confirmLogout,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: kCardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.redAccent.withValues(alpha: 0.25),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/fleet_operator_icons/logoutA.svg',
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(
                Colors.redAccent,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'log_out'.tr,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Shared Row Builder ----------------
  Widget _buildSettingsRow({
    IconData? icon,
    String? svgPath,
    Widget? leadingWidget,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final Widget leading = leadingWidget ??
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: kPurple.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: svgPath != null
              ? SvgPicture.asset(
                  svgPath,
                  width: 18,
                  height: 18,
                )
              : Icon(icon, color: kPurple, size: 18),
        );

    final Widget tail = trailing ??
        const Icon(
          Icons.chevron_right_rounded,
          color: AppColors.textMuted,
          size: 20,
        );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            tail,
          ],
        ),
      ),
    );
  }

  // Divider
  Widget _buildDivider() {
    return Divider(
      color: Colors.white.withValues(alpha: 0.06),
      height: 1,
      indent: 14,
      endIndent: 14,
    );
  }
}
