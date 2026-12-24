import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_palette.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/app_logout_dialog.dart';
import 'package:vmovexa/app/widgets/language_selector_sheet.dart';
import '../dashboard/controllers/advertiser_dashboard_controller.dart';
import '../profile/controllers/advertiser_profile_controller.dart';

class AdvertiserDrawerWidget extends StatelessWidget {
  const AdvertiserDrawerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    final profileCtrl = Get.isRegistered<AdvertiserProfileController>()
        ? Get.find<AdvertiserProfileController>()
        : Get.put(AdvertiserProfileController());

    return Drawer(
      backgroundColor: p.drawerBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Advertiser Profile Header
            InkWell(
              onTap: () {
                Navigator.pop(context);
                _switchTab(4); // Navigate to Profile Tab
              },
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: p.cardAltBg,
                  border: Border(
                    bottom: BorderSide(color: p.border, width: 1),
                  ),
                ),
                child: Obx(() {
                  final u = profileCtrl.user.value ??
                      (Get.isRegistered<StorageService>() ? StorageService.to.getUser() : null);

                  final name = profileCtrl.displayName.value.isNotEmpty
                      ? profileCtrl.displayName.value
                      : (u?.companyName?.isNotEmpty == true
                          ? u!.companyName!
                          : (u?.organizationName?.isNotEmpty == true
                              ? u!.organizationName!
                              : (u?.name?.isNotEmpty == true ? u!.name! : 'commercial_advertiser_title'.tr)));

                  final email = profileCtrl.email.value.isNotEmpty
                      ? profileCtrl.email.value
                      : (u?.email ?? '');

                  final role = profileCtrl.displayRole.value.isNotEmpty
                      ? profileCtrl.displayRole.value
                      : (u?.role ?? 'role_commercial_advertiser'.tr);

                  final rawAvatar = profileCtrl.avatarUrl.value.isNotEmpty
                      ? profileCtrl.avatarUrl.value
                      : (u?.avatarUrl ?? '');
                  final resolvedAvatar = ApiConstants.resolveFileUrl(rawAvatar);

                  final initial = name.trim().isNotEmpty
                      ? name.trim()[0].toUpperCase()
                      : 'adv_initials_fallback'.tr;

                  return Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.primaryGradient,
                          border: Border.all(
                            color: const Color(0xFF8B5CF6).withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                        ),
                        child: ClipOval(
                          child: resolvedAvatar.isNotEmpty
                              ? Image.network(
                                  resolvedAvatar,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (ctx, err, stack) => _buildInitials(initial),
                                  loadingBuilder: (ctx, child, progress) {
                                    if (progress == null) return child;
                                    return Center(
                                      child: SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          value: progress.expectedTotalBytes != null
                                              ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                                              : null,
                                          color: Colors.white,
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : _buildInitials(initial),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (email.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                email,
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 11.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.indigoPillBg,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: p.indigo.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                role,
                                style: TextStyle(
                                  color: p.indigoText,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),

            // Scrollable Menu Items (Exact Mirror of Admin Panel advertiserNavLinks)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  // SECTION 1: OVERVIEW
                  _buildSectionHeader(p, 'overview'.tr),
                  _buildMenuItem(
                    p,
                    icon: Icons.dashboard_outlined,
                    label: 'dashboard'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      _switchTab(0);
                    },
                  ),

                  const SizedBox(height: 12),

                  // SECTION 2: CAMPAIGNS
                  _buildSectionHeader(p, 'campaigns_title'.tr),
                  _buildMenuItem(
                    p,
                    icon: Icons.campaign_outlined,
                    label: 'campaigns'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      _switchTab(1);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.add_circle_outline_rounded,
                    label: 'create_campaign'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.CREATE_CAMPAIGN);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.account_tree_outlined,
                    label: 'lifecycle_and_flow'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      _switchTab(2);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.bar_chart_outlined,
                    label: 'campaign_analytics'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      _switchTab(3);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.contact_mail_outlined,
                    label: 'leads.title'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.ADVERTISER_LEADS);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.description_outlined,
                    label: 'campaign_reports_title'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.ADVERTISER_REPORTS);
                    },
                  ),

                  const SizedBox(height: 12),

                  // SECTION 3: BILLING & ALERTS
                  _buildSectionHeader(p, 'billing_and_alerts'.tr),
                  _buildMenuItem(
                    p,
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'billing'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.ADVERTISER_BILLING);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.notifications_none_outlined,
                    label: 'notifications_alerts'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.ADVERTISER_NOTIFICATIONS);
                    },
                  ),

                  const SizedBox(height: 12),

                  // SECTION 4: ACCOUNT & LEGAL
                  _buildSectionHeader(p, 'account_and_legal'.tr),
                  _buildMenuItem(
                    p,
                    icon: Icons.person_outline_rounded,
                    label: 'brand_profile'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      _switchTab(4);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.manage_accounts_outlined,
                    label: 'account_settings'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.ADVERTISER_EDIT_PROFILE);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.help_outline_rounded,
                    label: 'help_documentation'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.ADVERTISER_HELP_SUPPORT);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.privacy_tip_outlined,
                    label: 'privacy_policy'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.PRIVACY_POLICY, arguments: {'role': 'ROLE-ADVERTISER'});
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.gavel_outlined,
                    label: 'terms_conditions'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.TERMS_CONDITIONS, arguments: {'role': 'ROLE-ADVERTISER'});
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.lock_outline_rounded,
                    label: 'change_password'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.ADVERTISER_CHANGE_PASSWORD);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.language_rounded,
                    label: 'change_language'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      LanguageSelectorSheet.show(context);
                    },
                  ),
                ],
              ),
            ),

            // Logout Action
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: p.border, width: 1),
                ),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                tileColor: p.redPillBg,
                leading: Icon(Icons.logout, color: p.redText, size: 22),
                title: Text(
                  'log_out'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.redText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Get.back();
                  showAppLogoutConfirmDialog();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _switchTab(int index) {
    if (Get.isRegistered<AdvertiserDashboardController>()) {
      Get.find<AdvertiserDashboardController>().changeTab(index);
    }
  }

  Widget _buildSectionHeader(AdvertiserPalette p, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 12,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.sectionHeader,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    AdvertiserPalette p, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      dense: true,
      horizontalTitleGap: 12,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
      leading: Icon(icon, color: p.textSecondary, size: 20),
      title: Text(
        label,
        style: TextStyle(
          color: p.textBody,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: p.textSubtle,
        size: 16,
      ),
      onTap: onTap,
    );
  }

  Widget _buildInitials(String initial) {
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
}
