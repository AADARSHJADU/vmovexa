import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../../routes/app_routes.dart';
import '../../../../theme/app_theme.dart';
import '../../../../widgets/custom_back_button.dart';
import '../../../../widgets/theme_toggle_button.dart';
import '../../../../theme/app_colors.dart';

class PasswordUpdatedView extends StatelessWidget {
  const PasswordUpdatedView({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isFromForgot = Get.arguments is Map && Get.arguments['from_forgot_password'] == true;
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  CustomBackButton(
                    onTap: () {
                      if (isFromForgot) {
                        Get.offAllNamed(Routes.LOGIN);
                      } else {
                        Get.back();
                      }
                    },
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'password_updated'.tr,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const ThemeToggleButton(compact: true),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    // Neon Success Checkmark ring
                    SvgPicture.asset(
                      "assets/icons/fleet_operator_icons/passwordUpatedA.svg",
                      width: 80,
                      height: 80,
                      fit: BoxFit.fill,
                    ),
                    const SizedBox(height: 32),

                    // Success Texts
                    Text(
                      'password_updated'.tr,
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'password_updated_sub'.tr,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 36),

                    // What's Changed Card
                    _buildWhatsChangedCard(colors),
                    const SizedBox(height: 48),

                    // Redirect Button
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (isFromForgot) {
                            Get.offAllNamed(Routes.LOGIN);
                          } else {
                            // Return to Dashboard and navigate to Profile tab index (4)
                            Get.offAllNamed(Routes.FLEET_OP_DASHBOARD, arguments: {'tab': 3});
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 16),
                        label: Text(
                          isFromForgot ? 'back_to_login'.tr : 'back_to_profile'.tr,
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhatsChangedCard(AppColorScheme colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SvgPicture.asset("assets/icons/fleet_operator_icons/accountSecureA.svg", width: 25, height: 25),
              const SizedBox(width: 10),
              Text(
                'whats_changed'.tr,
                style: TextStyle(color: colors.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Row 1: Password updated
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.asset("assets/icons/fleet_operator_icons/changePasswordA.svg", width: 25, height: 25),
                  const SizedBox(width: 10),
                  Text('password_updated'.tr, style: TextStyle(color: colors.textSecondary, fontSize: 11)),
                ],
              ),
              Text('15 Jul 2026, 09:45 AM', style: TextStyle(color: colors.textMuted, fontSize: 10)),
            ],
          ),
          Divider(color: colors.cardBorder, height: 24),

          // Row 2: Account stays secure
          Row(
            children: [
              SvgPicture.asset("assets/icons/profile.svg", width: 25, height: 25),
              const SizedBox(width: 10),
              Text('account_stays_secure'.tr, style: TextStyle(color: colors.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
