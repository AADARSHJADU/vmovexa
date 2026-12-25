import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/language_selector_sheet.dart';
import 'package:vmovexa/app/widgets/app_logout_dialog.dart';
import '../finance_dashboard/controller/finance_dashboard_controller.dart';
import '../payments/controller/finance_payments_controller.dart';
import '../utils/finance_palette.dart';

class FinanceDrawerWidget extends StatelessWidget {
  const FinanceDrawerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    String userName = 'finance_officer'.tr;
    String userEmail = '';
    String userRole = 'finance_officer'.tr.toUpperCase();
    String initial = 'F';

    try {
      if (Get.isRegistered<StorageService>()) {
        final u = StorageService.to.getUser();
        if (u != null) {
          final name = u.name ?? '';
          if (name.isNotEmpty) {
            userName = name;
            initial = name[0].toUpperCase();
          }
          final email = u.email ?? '';
          if (email.isNotEmpty) {
            userEmail = email;
          }
        }
      }
    } catch (_) {}

    return Drawer(
      backgroundColor: p.drawerBg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Officer Profile Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.drawerHeaderBg,
                border: Border(
                  bottom: BorderSide(color: p.slateBorder, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppTheme.primaryGradient,
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (userEmail.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            userEmail,
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 12,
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
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            userRole,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Menu Items (Exact Mirror of Admin Panel financeNavLinks)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  // SECTION 1: OVERVIEW
                  _buildSectionHeader(p, 'overview'.tr.toUpperCase()),
                  _buildMenuItem(
                    p,
                    icon: Icons.dashboard_outlined,
                    label: 'overview_dashboard'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      _switchTab(0);
                    },
                  ),

                  const SizedBox(height: 12),

                  // SECTION 2: FINANCIAL MANAGEMENT
                  _buildSectionHeader(p, 'financial_management_caps'.tr),
                  _buildMenuItem(
                    p,
                    icon: Icons.domain_outlined,
                    label: 'tenants'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      _switchTab(3);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.receipt_long_outlined,
                    label: 'invoices_billing'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      _switchTab(1);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.campaign_outlined,
                    label: 'campaign_payments'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.FINANCE_CAMPAIGN_PAYMENTS);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.payments_outlined,
                    label: 'payments_ledger'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      _switchTab(2);
                      if (Get.isRegistered<FinancePaymentsController>()) {
                        Get.find<FinancePaymentsController>().selectedTab.value = 0;
                      }
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.bar_chart_outlined,
                    label: 'revenue_reports'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.REVENUE_REPORTING);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.account_balance_outlined,
                    label: 'gst_tax_returns'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.GST_MANAGEMENT);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.sync_alt_outlined,
                    label: 'bank_reconciliation'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.FINANCIAL_RECONCILIATION);
                    },
                  ),

                  const SizedBox(height: 12),

                  // SECTION 3: ALERTS & SETTINGS
                  _buildSectionHeader(p, 'alerts_and_settings_caps'.tr),
                  _buildMenuItem(
                    p,
                    icon: Icons.notifications_none_outlined,
                    label: 'financial_alerts'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.FINANCE_NOTIFICATIONS);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.settings_outlined,
                    label: 'finance_settings'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.FINANCE_SETTINGS);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.person_outline,
                    label: 'finance_profile'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      _switchTab(4);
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
                  _buildMenuItem(
                    p,
                    icon: Icons.help_outline,
                    label: 'help_support'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.FINANCE_HELP_SUPPORT);
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.privacy_tip_outlined,
                    label: 'privacy_policy'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.PRIVACY_POLICY, arguments: {'role': 'ROLE-FINANCE-OFFICER'});
                    },
                  ),
                  _buildMenuItem(
                    p,
                    icon: Icons.description_outlined,
                    label: 'terms_slas'.tr,
                    onTap: () {
                      Navigator.pop(context);
                      Get.toNamed(Routes.TERMS_CONDITIONS, arguments: {'role': 'ROLE-FINANCE-OFFICER'});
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
                  top: BorderSide(color: p.slateBorder, width: 1),
                ),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                tileColor: p.red.withValues(alpha: 0.08),
                leading: Icon(Icons.logout, color: p.redText, size: 22),
                title: Text(
                  'log_out'.tr,
                  style: TextStyle(
                    color: p.redText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Get.back();
                  confirmLogout();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _switchTab(int index) {
    if (Get.isRegistered<FinanceDashboardController>()) {
      Get.find<FinanceDashboardController>().onNavItemTapped(index);
    }
  }

  // void _handleLogout(BuildContext context) {
  //   Navigator.pop(context);
  //   Get.defaultDialog(
  //     title: 'confirm_logout'.tr,
  //     middleText: 'confirm_logout_finance_msg'.tr,
  //     textConfirm: 'log_out'.tr,
  //     textCancel: 'cancel'.tr,
  //     confirmTextColor: Colors.white,
  //     buttonColor: Colors.redAccent,
  //     onConfirm: () {
  //       try {
  //         if (Get.isRegistered<StorageService>()) {
  //           StorageService.to.clearAuth();
  //         }
  //       } catch (_) {}
  //       Get.offAllNamed(Routes.LOGIN);
  //     },
  //   );
  // }
  /// Shows logout confirmation dialog before logging out.
  void confirmLogout() => showAppLogoutConfirmDialog(logout);

  Future<void> logout() => performAppLogout();


  Widget _buildSectionHeader(FinPalette p, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          color: p.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    FinPalette p, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Icon(icon, color: p.iconSecondary, size: 20),
      title: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: p.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: p.textMuted,
        size: 16,
      ),
      onTap: onTap,
    );
  }
}
