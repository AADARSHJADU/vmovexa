import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_palette.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../controllers/advertiser_change_password_controller.dart';

class AdvertiserChangePasswordView extends GetView<AdvertiserChangePasswordController> {
  const AdvertiserChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'security_and_password'.tr,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'update_credentials_sub'.tr,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textSecondary, fontSize: 13)),
                  ),
                ],
              ),
            ),
            Divider(color: p.divider, height: 1),

            // Form Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Form Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: p.cardBorder, width: 1.2),
                        boxShadow: p.cardShadows,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Card Header
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: p.blue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'change_account_password_hdr'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          // 1. Current Password
                          Text(
                            'current_password_label'.tr,
                            style: TextStyle(color: p.textBody, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Obx(() => _buildPasswordField(
                                p,
                                controller: controller.currentPasswordController,
                                obscure: controller.currentObscure.value,
                                onToggleObscure: () => controller.currentObscure.toggle(),
                                hintText: 'enter_current_password_hint'.tr,
                                prefixIcon: Icons.lock_outline_rounded,
                              )),
                          const SizedBox(height: 18),

                          // 2. New Password
                          Text(
                            'new_password'.tr,
                            style: TextStyle(color: p.textBody, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Obx(() => _buildPasswordField(
                                p,
                                controller: controller.newPasswordController,
                                obscure: controller.newObscure.value,
                                onToggleObscure: () => controller.newObscure.toggle(),
                                hintText: 'enter_new_password_hint'.tr,
                                prefixIcon: Icons.key_rounded,
                              )),
                          const SizedBox(height: 12),

                          // Strength Meter
                          Obx(() {
                            final score = controller.passedCount.value;
                            final strength = controller.strengthText.value;
                            final color = controller.strengthColor.value;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text('password_strength'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textSecondary, fontSize: 11))),
                                    const SizedBox(width: 8),
                                    Text(
                                      strength,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: List.generate(4, (index) {
                                    final isActive = index < score;
                                    return Expanded(
                                      child: Container(
                                        height: 4,
                                        margin: EdgeInsets.only(right: index < 3 ? 4 : 0),
                                        decoration: BoxDecoration(
                                          color: isActive ? color : p.borderStrong,
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            );
                          }),
                          const SizedBox(height: 16),

                          // Security Criteria Checklist
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: p.fieldBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: p.borderStrong),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'password_requirements_title'.tr,
                                  style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                ),
                                const SizedBox(height: 8),
                                Obx(() => _buildCriteriaItem(p, 'password_rule_min_length'.tr, controller.hasMinLength.value)),
                                const SizedBox(height: 4),
                                Obx(() => _buildCriteriaItem(p, 'password_rule_uppercase'.tr, controller.hasUppercase.value)),
                                const SizedBox(height: 4),
                                Obx(() => _buildCriteriaItem(p, 'password_rule_number'.tr, controller.hasNumber.value)),
                                const SizedBox(height: 4),
                                Obx(() => _buildCriteriaItem(p, 'password_rule_special'.tr, controller.hasSpecial.value)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // 3. Confirm New Password
                          Text(
                            'confirm_new_password'.tr,
                            style: TextStyle(color: p.textBody, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Obx(() => _buildPasswordField(
                                p,
                                controller: controller.confirmPasswordController,
                                obscure: controller.confirmObscure.value,
                                onToggleObscure: () => controller.confirmObscure.toggle(),
                                hintText: 'reenter_new_password_hint'.tr,
                                prefixIcon: Icons.lock_clock_outlined,
                              )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Update Password Button
                    Obx(() {
                      final loading = controller.isLoading.value;
                      return Container(
                        width: double.infinity,
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: loading ? null : () => controller.updatePassword(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.shield_rounded, color: Colors.white, size: 18),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'save_new_password_btn'.tr,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField(
    AdvertiserPalette p, {
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onToggleObscure,
    required String hintText,
    required IconData prefixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.borderStrong),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: TextStyle(color: p.textPrimary, fontSize: 13),
        decoration: InputDecoration(
          prefixIcon: Icon(prefixIcon, color: p.textMuted, size: 18),
          suffixIcon: IconButton(
            icon: Icon(
              obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: p.textMuted,
              size: 18,
            ),
            onPressed: onToggleObscure,
          ),
          hintText: hintText,
          hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildCriteriaItem(AdvertiserPalette p, String title, bool isSatisfied) {
    return Row(
      children: [
        Icon(
          isSatisfied ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          color: isSatisfied ? p.greenText : p.textMuted,
          size: 14,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isSatisfied ? p.textPrimary : p.textMuted,
              fontSize: 11,
              fontWeight: isSatisfied ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}

