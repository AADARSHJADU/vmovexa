import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/register_controller.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../../widgets/custom_checkbox.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/social_button.dart';
import '../../../../widgets/theme_toggle_button.dart';
import '../../../../theme/app_colors.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Align(
                alignment: Alignment.centerRight,
                child: ThemeToggleButton(),
              ),
              const SizedBox(height: 4),

              // Header Logo (Image 1)
              //const AppLogoHeader(height: 70),
              Image.asset(
                'assets/app_logo/oneLogo_transparent.png',
                height: 150,
                width: 150,
              ),

              // Title & Subtitle
              Text(
                'Create Your Account',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Join VMOVEXA to manage your fleet with intelligent mobility.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Form Input Fields (Image 1)
              CustomTextField(
                hintText: 'Full Name',
                prefixIcon: Icons.person_outline_rounded,
                controller: controller.fullNameController,
              ),
              const SizedBox(height: 14),

              CustomTextField(
                hintText: 'Organization Name',
                prefixIcon: Icons.apartment_outlined,
                controller: controller.orgNameController,
              ),
              const SizedBox(height: 14),

              Obx(
                () => CustomTextField(
                  hintText: 'Select Operator',
                  isDropdown: true,
                  dropdownValue: controller.selectedOperator.value,
                  dropdownItems: controller.operatorTypes,
                  onDropdownChanged: controller.setSelectedOperator,
                ),
              ),
              const SizedBox(height: 14),

              CustomTextField(
                hintText: 'Business Email',
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                controller: controller.emailController,
              ),
              const SizedBox(height: 14),

              CustomTextField(
                hintText: 'Mobile Number',
                prefixIcon: Icons.smartphone_outlined,
                keyboardType: TextInputType.phone,
                controller: controller.mobileController,
              ),
              const SizedBox(height: 14),

              Obx(
                () => CustomTextField(
                  hintText: 'Enter your password',
                  prefixIcon: Icons.lock_outline_rounded,
                  isPassword: true,
                  isObscured: controller.isPasswordObscured.value,
                  onToggleObscure: controller.togglePasswordVisibility,
                  controller: controller.passwordController,
                ),
              ),
              const SizedBox(height: 18),

              // Terms & Privacy Policy Checkbox
              Obx(
                () => CustomCheckbox(
                  value: controller.isTermsAgreed.value,
                  onChanged: controller.toggleTerms,
                  text: 'I agree to the ',
                  boldText: 'Terms & Privacy Policy',
                ),
              ),
              const SizedBox(height: 24),

              // Create Account Button
              Obx(
                () => CustomButton(
                  text: 'Create Account',
                  isLoading: controller.isLoading.value,
                  onTap: controller.registerAccount,
                ),
              ),
              const SizedBox(height: 28),

              // Divider "Or Continue With"
              Row(
                children: [
                  Expanded(
                    child: Divider(color: colors.divider, thickness: 1.2),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      'Or Continue With',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(color: colors.divider, thickness: 1.2),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Social Sign-in Buttons (Google, Apple, Zoho)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SocialButton(
                    assetPath: 'assets/icons/google-ic.svg',
                    isSvg: true,
                    onTap: () {},
                  ),
                  SocialButton(
                    assetPath: 'assets/icons/apple-ic.svg',
                    isSvg: true,
                    onTap: () {},
                  ),
                  SocialButton(
                    assetPath: 'assets/icons/zoho.png',
                    isSvg: false,
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Footer Navigation Text
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  GestureDetector(
                    onTap: controller.goToLogin,
                    child: Text(
                      'Log-In',
                      style: TextStyle(
                        color: colors.textLink,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
