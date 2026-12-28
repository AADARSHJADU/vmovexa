import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_palette.dart';
import 'package:vmovexa/app/theme/theme_controller.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../routes/app_routes.dart';
import '../controllers/advertiser_profile_controller.dart';

class AdvertiserProfileView extends GetView<AdvertiserProfileController> {
  const AdvertiserProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'brand_profile'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_note_rounded, color: p.violet, size: 24),
                    onPressed: () => Get.toNamed(Routes.ADVERTISER_EDIT_PROFILE),
                    tooltip: 'edit_profile'.tr,
                  ),
                  IconButton(
                    icon: Icon(Icons.refresh_rounded, color: p.textPrimary, size: 22),
                    onPressed: () => controller.loadProfileData(),
                    tooltip: 'refresh_profile_tooltip'.tr,
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: AdvertiserProfileContent(controller: controller),
            ),
          ],
        ),
      ),
    );
  }
}

/// Unified Profile Content widget matching AdvertiserProfilePage.jsx
class AdvertiserProfileContent extends StatelessWidget {
  final AdvertiserProfileController controller;
  final bool showHeaderBanner;

  const AdvertiserProfileContent({
    super.key,
    required this.controller,
    this.showHeaderBanner = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(color: p.violet),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadProfileData,
        color: p.violet,
        backgroundColor: p.cardBg,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            // 1. Header Banner (with Logout)
            if (showHeaderBanner) ...[
              _buildHeaderBanner(p),
              const SizedBox(height: 16),
            ],

            // 2. Hero Profile Card & 3 Stat Pills
            _buildHeroProfileCard(p),
            const SizedBox(height: 20),

            // 3. Account & Security Section (includes Appearance switcher)
            _buildAccountSecuritySection(p),
            const SizedBox(height: 20),

            // 4. Helpdesk & Legal Section
            _buildHelpdeskLegalSection(p),
            const SizedBox(height: 20),

            // 5. Logout Button (Below Terms & Conditions)
            _buildLogoutButton(p),
            const SizedBox(height: 32),
          ],
        ),
      );
    });
  }

  // ==========================================================
  // 1. HEADER BANNER
  // ==========================================================
  Widget _buildHeaderBanner(AdvertiserPalette p) {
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
          Text(
            'profile_and_account'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'manage_profile_account_desc'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 11, height: 1.35),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // 2. HERO PROFILE CARD MATCHING ADMIN PANEL
  // ==========================================================
  Widget _buildHeroProfileCard(AdvertiserPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar with Online Indicator
              Stack(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: p.fieldBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: p.borderStrong, width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Obx(() {
                        final url = controller.resolvedAvatarUrl;
                        if (url.isNotEmpty) {
                          return Image.network(
                            url,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => _buildAvatarFallback(),
                          );
                        }
                        return _buildAvatarFallback();
                      }),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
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
              const SizedBox(width: 14),

              // Name, Role & Company
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Obx(() => Text(
                                controller.displayName.value,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                      ),
                      child: Obx(() => Text(
                            controller.displayRole.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.blueText,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                          )),
                    ),
                    const SizedBox(height: 6),
                    Obx(() => Text(
                          controller.orgName.value,
                          style: TextStyle(color: p.textBody, fontSize: 11.5, fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )),
                    const SizedBox(height: 2),
                    Obx(() => Text(
                          '${'advertiser_id_label'.tr}: ${controller.advId.value}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textMuted, fontSize: 10, fontFamily: 'monospace'),
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: p.borderStrong, height: 1),
          const SizedBox(height: 14),

          // 3 Core Stat Pills (Campaigns, Active, Wallet Balance)
          Row(
            children: [
              // Pill 1: Campaigns
              Expanded(
                child: Obx(() => _buildStatPill(
                      p,
                      label: 'campaigns_caps'.tr,
                      val: '${controller.campaignCount.value}',
                      valColor: p.textPrimary,
                    )),
              ),
              const SizedBox(width: 8),

              // Pill 2: Active
              Expanded(
                child: Obx(() => _buildStatPill(
                      p,
                      label: 'active_upper'.tr,
                      val: '${controller.activeCampaigns.value}',
                      valColor: p.greenText,
                    )),
              ),
              const SizedBox(width: 8),

              // Pill 3: Wallet Balance
              Expanded(
                child: Obx(() => _buildStatPill(
                      p,
                      label: 'wallet_balance_caps'.tr,
                      val: controller.walletBalance.value,
                      valColor: p.blueText,
                    )),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.primaryGradient,
      ),
      child: Center(
        child: Obx(() {
          final name = controller.displayName.value;
          final initials = name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join('').toUpperCase();
          return Text(
            initials.isNotEmpty ? initials : 'adv_initials_fallback'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          );
        }),
      ),
    );
  }

  Widget _buildStatPill(
    AdvertiserPalette p, {
    required String label,
    required String val,
    required Color valColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.borderStrong),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(color: p.textMuted, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.3),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            val,
            style: TextStyle(color: valColor, fontSize: 15, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // 3. ACCOUNT & SECURITY SECTION
  // ==========================================================
  Widget _buildAccountSecuritySection(AdvertiserPalette p) {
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
          Text(
            'account_and_security_caps'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),

          // Appearance Switch Row (Dark / Light Mode)
          _buildAppearanceTile(p),
          const SizedBox(height: 10),

          // 1. Account Settings (Edit Profile)
          _buildActionItem(
            p,
            icon: Icons.person_outline_rounded,
            title: 'account_settings'.tr,
            subtitle: 'update_profile_info_sub'.tr,
            iconColor: p.blue,
            onTap: () => Get.toNamed(Routes.ADVERTISER_EDIT_PROFILE),
          ),
          const SizedBox(height: 10),

          // 2. Security & Password
          _buildActionItem(
            p,
            icon: Icons.key_rounded,
            title: 'security_password'.tr,
            subtitle: 'change_credentials_sub'.tr,
            iconColor: p.amber,
            onTap: () => Get.toNamed(Routes.ADVERTISER_CHANGE_PASSWORD),
          ),
          const SizedBox(height: 10),

          // 3. Notification Settings
          _buildActionItem(
            p,
            icon: Icons.notifications_none_rounded,
            title: 'notification_settings'.tr,
            subtitle: 'choose_alert_preferences_sub'.tr,
            iconColor: p.violet,
            onTap: () => Get.toNamed(Routes.ADVERTISER_NOTIFICATION_SETTINGS),
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceTile(AdvertiserPalette p) {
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

  // ==========================================================
  // 4. HELPDESK & LEGAL SECTION
  // ==========================================================
  Widget _buildHelpdeskLegalSection(AdvertiserPalette p) {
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
          Text(
            'helpdesk_legal'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),

          // 1. Help & Support
          _buildActionItem(
            p,
            icon: Icons.headset_mic_outlined,
            title: 'help_support'.tr,
            subtitle: 'reach_support_desk_sub'.tr,
            iconColor: p.cyan,
            onTap: () => Get.toNamed(Routes.ADVERTISER_HELP_SUPPORT),
          ),
          const SizedBox(height: 10),

          // 2. Privacy Policy
          _buildActionItem(
            p,
            icon: Icons.shield_outlined,
            title: 'privacy_policy'.tr,
            subtitle: 'review_privacy_policy_sub'.tr,
            iconColor: p.green,
            onTap: () => Get.toNamed(Routes.PRIVACY_POLICY, arguments: {'role': 'ROLE-ADVERTISER'}),
          ),
          const SizedBox(height: 10),

          // 3. Terms & Conditions
          _buildActionItem(
            p,
            icon: Icons.description_outlined,
            title: 'terms_conditions'.tr,
            subtitle: 'read_terms_guidelines_sub'.tr,
            iconColor: p.violet,
            onTap: () => Get.toNamed(Routes.TERMS_CONDITIONS, arguments: {'role': 'ROLE-ADVERTISER'}),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(
    AdvertiserPalette p, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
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
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: iconColor.withValues(alpha: 0.3)),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(AdvertiserPalette p) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.redPillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.red.withValues(alpha: 0.3), width: 1.2),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: controller.logout,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: p.red.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.logout_rounded, color: p.redText, size: 18),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'log_out_of_account'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.redText,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}