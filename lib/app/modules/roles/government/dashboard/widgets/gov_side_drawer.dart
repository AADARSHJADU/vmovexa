import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/modules/roles/government/utils/gov_palette.dart';
import 'package:vmovexa/app/widgets/app_logout_dialog.dart';
import 'package:vmovexa/app/widgets/language_selector_sheet.dart';
import '../controllers/government_dashboard_controller.dart';

class GovSideDrawer extends StatelessWidget {
  const GovSideDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.gov;
    final controller = Get.find<GovernmentDashboardController>();
    final authService = AuthService.to;
    final user = authService.currentUser;

    final officerName = user?.name ?? 'gov_official_title'.tr;
    final agencyName = user?.organization?.name ?? 'default_transit_agency'.tr;
    final rawAvatar = user?.avatarUrl;
    final avatarUrl = rawAvatar != null && rawAvatar.isNotEmpty
        ? ApiConstants.resolveFileUrl(rawAvatar)
        : '';

    return Drawer(
      backgroundColor: p.drawerBg,
      child: SafeArea(
        child: Column(
          children: [
            // 1. Top Drawer Header with Brand Logo & Close Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: p.cardBorder, width: 1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Image.asset(
                            p.isDark
                                ? 'assets/app_logo/vmovexa_one_transparent.png'
                                : 'assets/app_logo/vmovexa_one_black.png',
                            height: p.isDark ? 48 : 32,
                            fit: BoxFit.contain,
                            errorBuilder: (ctx, err, stack) => Text(
                              'app_name'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textPrimary, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.violetPillBg,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: p.violet.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            'gov_badge'.tr,
                            maxLines: 1,
                            style: TextStyle(color: p.violetText, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.keyboard_double_arrow_left_rounded, color: p.iconSecondary, size: 24),
                    tooltip: 'collapse_menu'.tr,
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
            ),

            // 2. Official Agency Badge & Officer Identity Card
            InkWell(
              onTap: () {
                Get.back();
                controller.selectedNavIndex.value = 4; // Profile tab
              },
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.cardBorder, width: 1),
                  boxShadow: p.cardShadows,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                        ),
                        border: Border.all(color: p.borderStrong, width: 1.5),
                      ),
                      child: ClipOval(
                        child: avatarUrl.isNotEmpty
                            ? Image.network(
                                avatarUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) => _buildInitials(officerName),
                              )
                            : _buildInitials(officerName),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: p.green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'official_state_agency'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.greenText,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            officerName,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            agencyName,
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 10,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded, color: p.iconMuted, size: 12),
                  ],
                ),
              ),
            ),

            // 3. Scrollable Navigation Sections matching Website Sidebar exactly
            Expanded(
              child: Obx(() {
                final currentIndex = controller.selectedNavIndex.value;
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // --- OVERVIEW ---
                    _buildSectionHeader(p, 'overview'.tr.toUpperCase()),
                    _buildNavItem(
                      p,
                      icon: Icons.dashboard_rounded,
                      title: 'dashboard'.tr,
                      isActive: currentIndex == 0,
                      onTap: () {
                        Get.back();
                        controller.selectedNavIndex.value = 0;
                      },
                    ),

                    const SizedBox(height: 12),

                    // --- PUBLIC SERVICES ---
                    _buildSectionHeader(p, 'public_services'.tr),
                    _buildNavItem(
                      p,
                      icon: Icons.campaign_rounded,
                      title: 'campaigns_hub'.tr,
                      isActive: currentIndex == 1,
                      onTap: () {
                        Get.back();
                        controller.selectedNavIndex.value = 1;
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.contact_mail_outlined,
                      title: 'leads.title'.tr,
                      onTap: () {
                        Get.back();
                        Get.toNamed(Routes.GOV_LEADS);
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.add_circle_outline_rounded,
                      title: 'launch_new_campaign'.tr,
                      onTap: () {
                        Get.back();
                        Get.toNamed(Routes.GOVERNMENT_CREATE_CAMPAIGN);
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.warning_amber_rounded,
                      title: 'emergency_broadcast'.tr,
                      badge: 'alert'.tr.toUpperCase(),
                      badgeColor: p.red,
                      isActive: currentIndex == 2,
                      onTap: () {
                        Get.back();
                        controller.selectedNavIndex.value = 2;
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.radar_rounded,
                      title: 'sovereign_fleet_tracking'.tr,
                      badge: 'live'.tr.toUpperCase(),
                      badgeColor: p.green,
                      onTap: () {
                        Get.back();
                        Get.toNamed(Routes.GOV_LIVE_TRACKING);
                      },
                    ),

                    const SizedBox(height: 12),

                    // --- ANALYTICS & REPORTS ---
                    _buildSectionHeader(p, 'analytics_and_reports'.tr),
                    _buildNavItem(
                      p,
                      icon: Icons.analytics_outlined,
                      title: 'transit_analytics'.tr,
                      isActive: currentIndex == 3,
                      onTap: () {
                        Get.back();
                        controller.selectedNavIndex.value = 3;
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.insert_chart_outlined_rounded,
                      title: 'gov_reports.compliance_reports'.tr,
                      onTap: () {
                        Get.back();
                        Get.toNamed(Routes.GOV_COMPLIANCE_REPORTS);
                      },
                    ),

                    const SizedBox(height: 12),

                    // --- BILLING & ALERTS ---
                    _buildSectionHeader(p, 'billing_and_alerts'.tr),
                    _buildNavItem(
                      p,
                      icon: Icons.receipt_long_outlined,
                      title: 'billing_and_invoices'.tr,
                      onTap: () {
                        Get.back();
                        Get.toNamed(Routes.GOV_BILLING);
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.notifications_none_rounded,
                      title: 'alerts_and_messages'.tr,
                      onTap: () {
                        Get.back();
                        Get.toNamed(Routes.NOTIFICATIONS_LIST);
                      },
                    ),

                    const SizedBox(height: 12),

                    // --- ACCOUNT & LEGAL ---
                    _buildSectionHeader(p, 'account_and_legal'.tr),
                    _buildNavItem(
                      p,
                      icon: Icons.person_outline_rounded,
                      title: 'profile'.tr,
                      isActive: currentIndex == 4,
                      onTap: () {
                        Get.back();
                        controller.selectedNavIndex.value = 4;
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.settings_outlined,
                      title: 'account_settings'.tr,
                      onTap: () {
                        Get.back();
                        Get.toNamed(Routes.ACCOUNT_SETTINGS);
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.help_outline_rounded,
                      title: 'help_and_docs'.tr,
                      onTap: () {
                        Get.back();
                        Get.toNamed(Routes.GOV_HELP_SUPPORT);
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.language_rounded,
                      title: 'change_language'.tr,
                      onTap: () {
                        Get.back();
                        LanguageSelectorSheet.show(context);
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.privacy_tip_outlined,
                      title: 'privacy_policy'.tr,
                      onTap: () {
                        Get.back();
                        Get.toNamed(Routes.PRIVACY_POLICY);
                      },
                    ),
                    _buildNavItem(
                      p,
                      icon: Icons.description_outlined,
                      title: 'terms_conditions'.tr,
                      onTap: () {
                        Get.back();
                        Get.toNamed(Routes.TERMS_CONDITIONS);
                      },
                    ),
                  ],
                );
              }),
            ),

            // 4. Logout Portal Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.cardBorder, width: 1)),
              ),
              child: InkWell(
                onTap: () {
                  Get.back();
                  showAppLogoutConfirmDialog();
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: p.redPillBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.red.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout_rounded, color: p.redText, size: 18),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'logout'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.redText,
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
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

  Widget _buildSectionHeader(GovPalette p, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, top: 8, bottom: 6),
      child: Text(
        title,
        style: TextStyle(
          color: p.textMuted,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _buildNavItem(
    GovPalette p, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isActive = false,
    String? badge,
    Color? badgeColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: isActive
            ? const LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6), Color(0xFFD946EF)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
            : null,
      ),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        leading: Icon(
          icon,
          color: isActive ? Colors.white : p.textSecondary,
          size: 19,
        ),
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isActive ? Colors.white : p.textBody,
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        trailing: badge != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (badgeColor ?? p.blue).withValues(alpha: p.isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: badgeColor ?? p.blue, width: 0.8),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    color: badgeColor ?? p.blueText,
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }

  Widget _buildInitials(String name) {
    final initials = name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join();
    return Center(
      child: Text(
        initials.isNotEmpty ? initials.toUpperCase() : 'gov_officer_initials'.tr,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }

}
