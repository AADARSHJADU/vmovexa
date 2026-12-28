import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/theme/theme_controller.dart';
import 'package:vmovexa/app/widgets/custom_button.dart';
import '../../../utils/finance_palette.dart';
import '../controller/finance_profile_controller.dart';

class FinanceProfileView extends GetView<FinanceProfileController> {
  const FinanceProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    final c = Get.isRegistered<FinanceProfileController>()
        ? Get.find<FinanceProfileController>()
        : Get.put(FinanceProfileController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (c.totalRevenue.value == '₹0' && c.invoiceCount.value == '0' && c.settledCount.value == '₹0') {
        c.fetchProfileData();
      }
    });

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: _buildHeader(p),
            ),
            Expanded(
              child: Obx(
                () => controller.isLoading.value
                    ? Center(child: CircularProgressIndicator(color: p.purple))
                    : RefreshIndicator(
                        color: p.purple,
                        backgroundColor: p.cardBg,
                        onRefresh: controller.onRefresh,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          children: [
                            _buildIdentityHeroCard(p),
                            const SizedBox(height: 14),
                            _build3CoreStatPills(p),
                            const SizedBox(height: 22),

                      // Section 1: Account & Security (Admin Panel Mirror)
                      Text(
                        'account_security_caps'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildMenuCard(p, [
                        _MenuItem(
                          icon: Icons.person_outline,
                          iconColor: p.blueText,
                          title: 'personal_profile_settings'.tr,
                          subtitle: 'personal_profile_sub'.tr,
                          onTap: controller.onPersonalProfileSettingsTap,
                          trailingText: '${'edit'.tr} →',
                        ),
                        _MenuItem(
                          icon: Icons.lock_outline,
                          iconColor: p.amberText,
                          title: 'security_password'.tr,
                          subtitle: 'security_password_sub'.tr,
                          onTap: controller.onSecurityTap,
                        ),
                        _MenuItem(
                          icon: Icons.notifications_none_outlined,
                          iconColor: p.violetText,
                          title: 'notification_preferences'.tr,
                          subtitle: 'notification_preferences_sub'.tr,
                          onTap: controller.onNotificationSettingsTap,
                        ),
                      ], footerWidget: _buildThemeSwitchRow(p)),

                      const SizedBox(height: 22),

                      // Section 2: Helpdesk & Legal (Admin Panel Mirror)
                      Text(
                        'help_and_legal_caps'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildMenuCard(p, [
                        _MenuItem(
                          icon: Icons.headset_mic_outlined,
                          iconColor: p.cyanText,
                          title: 'help_support'.tr,
                          subtitle: 'helpdesk_gst_filing_sub'.tr,
                          onTap: controller.onHelpSupportTap,
                        ),
                        _MenuItem(
                          icon: Icons.shield_outlined,
                          iconColor: p.greenText,
                          title: 'privacy_policy'.tr,
                          subtitle: 'fin_security_compliance_sub'.tr,
                          onTap: controller.onPrivacyPolicyTap,
                        ),
                        _MenuItem(
                          icon: Icons.description_outlined,
                          iconColor: p.pinkText,
                          title: 'terms_slas'.tr,
                          subtitle: 'commercial_sla_sub'.tr,
                          onTap: controller.onTermsTap,
                        ),
                      ]),

                      const SizedBox(height: 20),

                      // Logout Row
                      InkWell(
                        onTap: controller.confirmLogout,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.red.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: p.red.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.logout, color: p.red, size: 18),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'log_out'.tr,
                                  style: TextStyle(
                                    color: p.red,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Icon(Icons.chevron_right, color: p.red, size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 1. Header with Breadcrumb and Edit Profile custom gradient button
  Widget _buildHeader(FinPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // const Text(
            //   'Finance Portal  /  ',
            //   style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
            // ),
            // const Text(
            //   'Finance Profile',
            //   style: TextStyle(
            //     color: Color(0xFF818CF8),
            //     fontSize: 11,
            //     fontWeight: FontWeight.w600,
            //   ),
            // ),
            // const Spacer(),
            // IconButton(
            //   onPressed: controller.onRefresh,
            //   icon: const Icon(Icons.refresh, color: Colors.white70, size: 18),
            //   tooltip: 'Refresh Profile',
            // ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'profile_finance_account'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'manage_finance_credentials'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textFaint, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            CustomButton(
              text: 'edit_profile'.tr,
              isGradient: true,
              width: 125,
              height: 30,
              onTap: controller.onEditProfile,
              // prefixIcon: const Icon(Icons.edit_outlined, color: Colors.white, size: 14),
            ),
          ],
        ),
      ],
    );
  }

  // 2. Identity Hero Card (Avatar with network image & camera quick upload, Name, Role, Org, ID)
  Widget _buildIdentityHeroCard(FinPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar Stack with network image & Camera quick upload
          Stack(
            children: [
              Obx(() {
                final url = controller.avatarUrl.value;
                final resolved = ApiConstants.resolveFileUrl(url);
                return Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: p.btnMutedBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.purple.withValues(alpha: 0.5), width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: resolved.isNotEmpty
                      ? Image.network(
                          resolved,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _buildAvatarFallback(p),
                        )
                      : _buildAvatarFallback(p),
                );
              }),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: controller.changeAvatar,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB042FF), Color(0xFF6366F1)],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(color: p.cardBg, width: 2),
                    ),
                    child: Obx(
                      () => controller.isUploadingAvatar.value
                          ? const SizedBox(
                              width: 10,
                              height: 10,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.camera_alt, color: Colors.white, size: 10),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Obx(
              () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          controller.fullName.value,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.indigoPillBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.indigo.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          controller.roleLabel.value,
                          style: TextStyle(
                            color: p.indigoText,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    controller.orgName.value,
                    style: TextStyle(color: p.textLight70, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${'finance_id_label'.tr}: ${controller.financeId.value}',
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarFallback(FinPalette p) {
    return Container(
      color: p.btnMutedBg,
      alignment: Alignment.center,
      child: Obx(
        () => Text(
          controller.initials.value,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // 3. Core Stat Pills (Revenue, Invoices, Settled) from real GET /finance/kpis
  Widget _build3CoreStatPills(FinPalette p) {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _buildStatPill(
              p,
              title: 'revenue_caps'.tr,
              value: controller.totalRevenue.value,
              valueColor: p.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatPill(
              p,
              title: 'invoices_caps'.tr,
              value: controller.invoiceCount.value,
              valueColor: p.blueText,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatPill(
              p,
              title: 'settled_caps'.tr,
              value: controller.settledCount.value,
              valueColor: p.greenText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(
    FinPalette p, {
    required String title,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
              ),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  // Generic menu container
  Widget _buildMenuCard(
    FinPalette p,
    List<_MenuItem> items, {
    Widget? footerWidget,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          ...List.generate(items.length, (index) {
            final item = items[index];
            final isLast = index == items.length - 1 && footerWidget == null;
            return Column(
              children: [
                InkWell(
                  onTap: item.onTap,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: item.iconColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(item.icon, color: item.iconColor, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle,
                                style: TextStyle(
                                  color: p.textSecondary,
                                  fontSize: 10.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (item.trailingText != null) ...[
                          Text(
                            item.trailingText!,
                            style: TextStyle(
                              color: item.iconColor,
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ] else ...[
                          Icon(
                            Icons.chevron_right,
                            color: p.textMuted,
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (!isLast)
                  Divider(
                    color: p.border,
                    height: 1,
                    indent: 14,
                    endIndent: 14,
                  ),
              ],
            );
          }),
          ?footerWidget,
        ],
      ),
    );
  }

  Widget _buildThemeSwitchRow(FinPalette p) {
    return Obx(() {
      final isDark = ThemeController.to.isDark;
      return InkWell(
        onTap: ThemeController.to.toggleTheme,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (isDark ? p.amber : p.indigo).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  color: isDark ? p.amberText : p.indigoText,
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
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isDark
                          ? 'switch_to_light_appearance'.tr
                          : 'switch_to_dark_appearance'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 10.5,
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
}

class _MenuItem {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? trailingText;

  _MenuItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingText,
  });
}
