import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import '../../../../../theme/app_theme.dart';
import '../controller/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  static const Color kBg = Color(0xFF0B0B14);
  static const Color kCardBg = Color(0xFF15151F);
  static const Color kFieldBg = Color(0xFF1B1B27);
  static const Color kPurple = Color(0xFFB042FF);
  static const Color kIndigo = Color(0xFF6A5CFF);
  static const Color kBorder = Color(0x14FFFFFF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildAvatarCard(),
                  const SizedBox(height: 20),

                  _buildSectionHeader(
                    svgPath: 'assets/icons/profile.svg',
                    title: 'personal_information'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildPersonalFields(context),
                  const SizedBox(height: 24),

                  _buildSectionHeader(
                    svgPath:
                    'assets/icons/fleet_operator_icons/fleetsManagedA.svg',
                    title: 'work_information'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildWorkFields(),
                  const SizedBox(height: 24),

                  _buildSectionHeader(
                    svgPath:
                    'assets/icons/fleet_operator_icons/securityA.svg',
                    title: 'account_and_security'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildSecurityFields(),
                  const SizedBox(height: 32),

                  _buildSaveButton(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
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
          Flexible(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'edit_profile'.tr,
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
                    'update_personal_and_account'.tr,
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
          ),
        ],
      ),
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
          SvgPicture.asset(
            svgPath,
            width: 16,
            height: 16,
          )
        else if (icon != null)
          Icon(
            icon,
            color: kPurple,
            size: 16,
          ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: kPurple,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Personal Fields ----------------

  Widget _buildPersonalFields(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Column(
        children: [
          _buildEditableTextField(
            label: 'full_name'.tr,
            controller: controller.nameController,
            hint: 'enter_full_name'.tr,
            svgPath: 'assets/icons/profile.svg',
          ),
          const SizedBox(height: 16),

          _buildEditableTextField(
            label: 'email_address'.tr,
            controller: controller.emailController,
            hint: 'enter_email'.tr,
            svgPath: 'assets/icons/gmail.svg',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),

          _buildEditableTextField(
            label: 'phone_number'.tr,
            controller: controller.phoneController,
            hint: 'enter_phone_number'.tr,
            svgPath: 'assets/icons/fleet_operator_icons/phone.svg',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),

          _buildDatePickerField(
            context: context,
            label: 'date_of_birth'.tr,
            controller: controller.dobController,
            svgPath: 'assets/icons/calendar.svg',
          ),
          const SizedBox(height: 16),

          _buildGenderDropdownField(
            label: 'gender'.tr,
            controller: controller.genderController,
            svgPath:
            'assets/icons/new_fleet-op-ic/lucide_venus-and-mars.svg',
          ),
          const SizedBox(height: 16),

          _buildEditableTextField(
            label: 'address'.tr,
            controller: controller.addressController,
            hint: 'enter_address'.tr,
            svgPath: 'assets/icons/fleet_operator_icons/locationA.svg',
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  // ---------------- Work Fields ----------------

  Widget _buildWorkFields() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Obx(
            () => Column(
          children: [
            _buildReadOnlyField(
              label: 'role_label'.tr,
              value: controller.role.value,
              svgPath: 'assets/icons/fleet_operator_icons/employeeIdA.svg',
            ),
            const SizedBox(height: 16),

            _buildReadOnlyField(
              label: 'department'.tr,
              value: controller.department.value,
              svgPath: 'assets/icons/fleet_operator_icons/officeA.svg',
            ),
            const SizedBox(height: 16),

            _buildReadOnlyField(
              label: 'reporting_manager'.tr,
              value: controller.reportingManager.value,
              svgPath: 'assets/icons/profile.svg',
            ),
            const SizedBox(height: 16),

            _buildReadOnlyField(
              label: 'work_location'.tr,
              value: controller.workLocation.value,
              svgPath: 'assets/icons/fleet_operator_icons/locationA.svg',
            ),
            const SizedBox(height: 16),

            _buildReadOnlyField(
              label: 'joined_on'.tr,
              value: controller.joinedDate.value,
              svgPath: 'assets/icons/calendar.svg',
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Security Fields ----------------

  Widget _buildSecurityFields() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Obx(
            () => Column(
          children: [
            _buildReadOnlyField(
              label: 'username'.tr,
              value: controller.username.value,
              svgPath: 'assets/icons/gmail.svg',
            ),
            const SizedBox(height: 16),

            _buildReadOnlyField(
              label: 'password'.tr,
              value: '••••••••',
              svgPath:
              'assets/icons/fleet_operator_icons/changePasswordA.svg',
              suffixWidget: TextButton(
                onPressed: controller.changePassword,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'change'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: kPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Avatar Card ----------------

  Widget _buildAvatarCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Center(
        child: Column(
          children: [
            Obx(() {
              final photo = controller.avatarUrl.value;
              final photoUrl = photo.isNotEmpty
                  ? ApiConstants.resolveFileUrl(photo)
                  : null;

              return GestureDetector(
                onTap: controller.changePhoto,
                child: Stack(
                  children: [
                    Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kPurple.withOpacity(0.12),
                        border: Border.all(
                          color: kPurple.withOpacity(0.4),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: controller.isUploadingPhoto.value
                            ? const Center(
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              color: kPurple,
                              strokeWidth: 2.5,
                            ),
                          ),
                        )
                            : (photoUrl != null && photoUrl.isNotEmpty)
                            ? Image.network(
                          photoUrl,
                          width: 86,
                          height: 86,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) {
                            return Center(
                              child: SvgPicture.asset(
                                'assets/icons/profile.svg',
                                width: 40,
                                height: 40,
                              ),
                            );
                          },
                        )
                            : Center(
                          child: SvgPicture.asset(
                            'assets/icons/profile.svg',
                            width: 40,
                            height: 40,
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
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: kPurple,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),

            TextButton(
              onPressed: controller.changePhoto,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'change_profile_photo'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: kPurple,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Save Button ----------------

  Widget _buildSaveButton() {
    return Obx(() {
      final isSaving = controller.isSaving.value;

      return GestureDetector(
        onTap: isSaving ? null : controller.saveProfile,
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: kPurple.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: isSaving
              ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.2,
            ),
          )
              : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/icons/fleet_operator_icons/saveChangesA.svg',
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'save_changes'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ---------------- Common Field Prefix Icon ----------------

  Widget _buildFieldPrefixIcon({
    IconData? icon,
    String? svgPath,
  }) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Center(
        child: svgPath != null
            ? SvgPicture.asset(
          svgPath,
          width: 18,
          height: 18,
          fit: BoxFit.contain,
          alignment: Alignment.center,
        )
            : Icon(
          icon ?? Icons.info_outline,
          color: kPurple,
          size: 18,
        ),
      ),
    );
  }

  // ---------------- Editable Text Field ----------------

  Widget _buildEditableTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    String? svgPath,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13.5,
      ),
      decoration: _getInputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: _buildFieldPrefixIcon(
          icon: icon,
          svgPath: svgPath,
        ),
      ),
    );
  }

  // ---------------- Date Picker Field ----------------

  Widget _buildDatePickerField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    IconData? icon,
    String? svgPath,
  }) {
    return TextField(
      controller: controller,
      readOnly: true,
      onTap: () => this.controller.selectDate(context),
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13.5,
      ),
      decoration: _getInputDecoration(
        labelText: label,
        hintText: 'select_dob_hint'.tr,
        prefixIcon: _buildFieldPrefixIcon(
          icon: icon,
          svgPath: svgPath,
        ),
        suffixIcon: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/calendar.svg',
              width: 16,
              height: 16,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- Gender Dropdown Field ----------------

  Widget _buildGenderDropdownField({
    required String label,
    required TextEditingController controller,
    IconData? icon,
    String? svgPath,
  }) {
    final List<Map<String, String>> genders = [
      {'value': 'Male', 'key': 'gender_male'},
      {'value': 'Female', 'key': 'gender_female'},
      {'value': 'Other', 'key': 'gender_other'},
    ];

    final currentVal = controller.text;

    final match = genders.firstWhereOrNull(
          (g) => g['value'] == currentVal,
    ) ??
        genders[0];

    return DropdownButtonFormField<String>(
      isExpanded: true,
      dropdownColor: kCardBg,
      value: match['value'],
      items: genders.map((opt) {
        return DropdownMenuItem<String>(
          value: opt['value'],
          child: Text(
            opt['key']!.tr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (val) {
        controller.text = val ?? 'Male';
      },
      style: const TextStyle(
        color: Colors.white,
        fontSize: 13.5,
      ),
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: Colors.white70,
      ),
      decoration: _getInputDecoration(
        labelText: label,
        hintText: 'select_gender_hint'.tr,
        prefixIcon: _buildFieldPrefixIcon(
          icon: icon,
          svgPath: svgPath,
        ),
      ),
    );
  }

  // ---------------- Read Only Field ----------------

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    IconData? icon,
    String? svgPath,
    Widget? suffixWidget,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: kFieldBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: kBorder,
          width: 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Center(
              child: svgPath != null
                  ? SvgPicture.asset(
                svgPath,
                width: 18,
                height: 18,
                fit: BoxFit.contain,
              )
                  : Icon(
                icon ?? Icons.info_outline,
                color: AppColors.textMuted,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          if (suffixWidget != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: suffixWidget,
            ),
          ],
        ],
      ),
    );
  }

  // ---------------- Common Input Decoration ----------------

  InputDecoration _getInputDecoration({
    required String labelText,
    required String hintText,
    required Widget prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
      ),
      hintText: hintText,
      hintStyle: const TextStyle(
        color: Colors.white24,
        fontSize: 12.5,
      ),

      // Fixed icon dimensions for consistent vertical alignment.
      prefixIcon: prefixIcon,
      prefixIconConstraints: const BoxConstraints(
        minWidth: 48,
        maxWidth: 48,
        minHeight: 48,
        maxHeight: 48,
      ),

      suffixIcon: suffixIcon,
      suffixIconConstraints: const BoxConstraints(
        minWidth: 48,
        maxWidth: 48,
        minHeight: 48,
        maxHeight: 48,
      ),

      filled: true,
      fillColor: kFieldBg,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: kBorder,
          width: 1.2,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: kPurple,
          width: 1.5,
        ),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}




/*
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import '../../../../../theme/app_theme.dart';
import '../controller/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  static const Color kBg = Color(0xFF0B0B14);
  static const Color kCardBg = Color(0xFF15151F);
  static const Color kFieldBg = Color(0xFF1B1B27);
  static const Color kPurple = Color(0xFFB042FF);
  static const Color kIndigo = Color(0xFF6A5CFF);
  static const Color kBorder = Color(0x14FFFFFF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                children: [
                  // Avatar Section
                  _buildAvatarCard(),
                  const SizedBox(height: 20),

                  // Personal Information Section (Editable)
                  _buildSectionHeader(
                    svgPath: 'assets/icons/profile.svg',
                    title: 'personal_information'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildPersonalFields(context),
                  const SizedBox(height: 24),

                  // Work Information Section (Read-Only)
                  _buildSectionHeader(
                    svgPath: 'assets/icons/fleet_operator_icons/fleetsManagedA.svg',
                    title: 'work_information'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildWorkFields(),
                  const SizedBox(height: 24),

                  // Account & Security Section (Read-Only & Change Password)
                  _buildSectionHeader(
                    svgPath: 'assets/icons/fleet_operator_icons/securityA.svg',
                    title: 'account_and_security'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildSecurityFields(),
                  const SizedBox(height: 32),

                  // Save Changes Button
                  _buildSaveButton(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: controller.onBackPressed,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'edit_profile'.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'update_personal_and_account'.tr,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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

  // ---------------- Personal Fields (Editable) ----------------
  Widget _buildPersonalFields(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Column(
        children: [
          _buildEditableTextField(
            label: 'full_name'.tr,
            controller: controller.nameController,
            hint: 'enter_full_name'.tr,
            svgPath: 'assets/icons/profile.svg',
          ),
          const SizedBox(height: 16),
          _buildEditableTextField(
            label: 'email_address'.tr,
            controller: controller.emailController,
            hint: 'enter_email'.tr,
            svgPath: 'assets/icons/gmail.svg',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          _buildEditableTextField(
            label: 'phone_number'.tr,
            controller: controller.phoneController,
            hint: 'enter_phone_number'.tr,
            svgPath: 'assets/icons/fleet_operator_icons/phone.svg',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          _buildDatePickerField(
            context: context,
            label: 'date_of_birth'.tr,
            controller: controller.dobController,
            svgPath: 'assets/icons/calendar.svg',
          ),
          const SizedBox(height: 16),
          _buildGenderDropdownField(
            label: 'gender'.tr,
            controller: controller.genderController,
            svgPath: 'assets/icons/new_fleet-op-ic/lucide_venus-and-mars.svg',
          ),
          const SizedBox(height: 16),
          _buildEditableTextField(
            label: 'address'.tr,
            controller: controller.addressController,
            hint: 'enter_address'.tr,
            svgPath: 'assets/icons/fleet_operator_icons/locationA.svg',
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  // ---------------- Work Fields (Read-Only) ----------------
  Widget _buildWorkFields() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Obx(() => Column(
            children: [
              _buildReadOnlyField(
                label: 'role_label'.tr,
                value: controller.role.value,
                svgPath: 'assets/icons/fleet_operator_icons/employeeIdA.svg',
              ),
              const SizedBox(height: 16),
              _buildReadOnlyField(
                label: 'department'.tr,
                value: controller.department.value,
                svgPath: 'assets/icons/fleet_operator_icons/officeA.svg',
              ),
              const SizedBox(height: 16),
              _buildReadOnlyField(
                label: 'reporting_manager'.tr,
                value: controller.reportingManager.value,
                svgPath: 'assets/icons/profile.svg',
              ),
              const SizedBox(height: 16),
              _buildReadOnlyField(
                label: 'work_location'.tr,
                value: controller.workLocation.value,
                svgPath: 'assets/icons/fleet_operator_icons/locationA.svg',
              ),
              const SizedBox(height: 16),
              _buildReadOnlyField(
                label: 'joined_on'.tr,
                value: controller.joinedDate.value,
                svgPath: 'assets/icons/calendar.svg',
              ),
            ],
          )),
    );
  }

  // ---------------- Security Fields (Read-Only + Action) ----------------
  Widget _buildSecurityFields() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Obx(() => Column(
            children: [
              _buildReadOnlyField(
                label: 'username'.tr,
                value: controller.username.value,
                svgPath: 'assets/icons/gmail.svg',
              ),
              const SizedBox(height: 16),
              _buildReadOnlyField(
                label: 'password'.tr,
                value: '••••••••',
                svgPath: 'assets/icons/fleet_operator_icons/changePasswordA.svg',
                suffixWidget: TextButton(
                  onPressed: controller.changePassword,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'change'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: kPurple,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              // const SizedBox(height: 16),
              // _buildReadOnlyField(
              //   label: 'Two-Factor Authentication',
              //   value: 'Enabled',
              //   icon: Icons.security_rounded,
              //   suffixWidget: Row(
              //     mainAxisSize: MainAxisSize.min,
              //     children: [
              //       Text(
              //         'Enabled',
              //         style: TextStyle(
              //           color: Colors.greenAccent.shade400,
              //           fontSize: 11,
              //           fontWeight: FontWeight.bold,
              //         ),
              //       ),
              //       const SizedBox(width: 4),
              //       const Icon(
              //         Icons.chevron_right_rounded,
              //         color: AppColors.textMuted,
              //         size: 16,
              //       ),
              //     ],
              //   ),
              // ),
            ],
          )),
    );
  }

  // ---------------- Avatar Card ----------------
  Widget _buildAvatarCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Center(
        child: Column(
          children: [
            Obx(() {
              final photo = controller.avatarUrl.value;
              final photoUrl = photo.isNotEmpty ? ApiConstants.resolveFileUrl(photo) : null;

              return GestureDetector(
                onTap: controller.changePhoto,
                child: Stack(
                  children: [
                    Container(
                      width: 86,
                      height: 86,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kPurple.withOpacity(0.12),
                        border: Border.all(color: kPurple.withOpacity(0.4), width: 2),
                      ),
                      child: ClipOval(
                        child: controller.isUploadingPhoto.value
                            ? const Center(
                                child: SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    color: kPurple,
                                    strokeWidth: 2.5,
                                  ),
                                ),
                              )
                            : (photoUrl != null && photoUrl.isNotEmpty)
                                ? Image.network(
                                    photoUrl,
                                    width: 86,
                                    height: 86,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Center(
                                      child: SvgPicture.asset(
                                        'assets/icons/profile.svg',
                                        width: 40,
                                        height: 40,
                                      ),
                                    ),
                                  )
                                : Center(
                                    child: SvgPicture.asset(
                                      'assets/icons/profile.svg',
                                      width: 40,
                                      height: 40,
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
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: kPurple,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 10),
            TextButton(
              onPressed: controller.changePhoto,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'change_profile_photo'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: kPurple,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Save Button ----------------
  Widget _buildSaveButton() {
    return Obx(() {
      final isSaving = controller.isSaving.value;
      return GestureDetector(
        onTap: isSaving ? null : controller.saveProfile,
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: kPurple.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: isSaving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.2,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/fleet_operator_icons/saveChangesA.svg',
                      width: 20,
                      height: 20,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'save_changes'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      );
    });
  }

  // ---------------- UI Helpers ----------------
  Widget _buildEditableTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    String? svgPath,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white, fontSize: 13.5),
      decoration: _getInputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: svgPath != null
            ? Padding(
                padding: const EdgeInsets.all(12),
                child: SvgPicture.asset(
                  svgPath,
                  width: 18,
                  height: 18,
                ),
              )
            : Icon(icon, color: kPurple, size: 18),
      ),
    );
  }

  Widget _buildDatePickerField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    IconData? icon,
    String? svgPath,
  }) {
    return TextField(
      controller: controller,
      readOnly: true,
      onTap: () => this.controller.selectDate(context),
      style: const TextStyle(color: Colors.white, fontSize: 13.5),
      decoration: _getInputDecoration(
        labelText: label,
        hintText: 'select_dob_hint'.tr,
        prefixIcon: svgPath != null
            ? Padding(
                padding: const EdgeInsets.all(12),
                child: SvgPicture.asset(
                  svgPath,
                  width: 18,
                  height: 18,
                ),
              )
            : Icon(icon, color: kPurple, size: 18),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(12),
          child: SvgPicture.asset(
            'assets/icons/calendar.svg',
            width: 16,
            height: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildGenderDropdownField({
    required String label,
    required TextEditingController controller,
    IconData? icon,
    String? svgPath,
  }) {
    final List<Map<String, String>> genders = [
      {'value': 'Male', 'key': 'gender_male'},
      {'value': 'Female', 'key': 'gender_female'},
      {'value': 'Other', 'key': 'gender_other'},
    ];
    final currentVal = controller.text;
    final match = genders.firstWhereOrNull((g) => g['value'] == currentVal) ?? genders[0];

    return
      DropdownButtonFormField<String>(
        isExpanded: true,
        dropdownColor: kCardBg,
        value: match['value'],

        items: genders.map((opt) {
          return DropdownMenuItem<String>(
            value: opt['value'],
            child: Text(
              opt['key']!.tr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),

        onChanged: (val) {
          controller.text = val ?? 'Male';
        },

        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
        ),

        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: Colors.white70,
        ),

        decoration: _getInputDecoration(
          labelText: label,
          hintText: 'select_gender_hint'.tr,
          prefixIcon: svgPath != null
              ? Padding(
            padding: const EdgeInsets.all(12),
            child: SvgPicture.asset(
              svgPath,
              width: 18,
              height: 18,
            ),
          )
              : Icon(
            icon,
            color: kPurple,
            size: 18,
          ),
        ),
      );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    IconData? icon,
    String? svgPath,
    Widget? suffixWidget,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: kFieldBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBorder, width: 1.0),
      ),
      child: Row(
        children: [
          if (svgPath != null)
            SvgPicture.asset(
              svgPath,
              width: 18,
              height: 18,
            )
          else if (icon != null)
            Icon(icon, color: AppColors.textMuted, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (suffixWidget != null) suffixWidget,
        ],
      ),
    );
  }

  InputDecoration _getInputDecoration({
    required String labelText,
    required String hintText,
    required Widget prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.white24, fontSize: 12.5),
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: kFieldBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kPurple, width: 1.5),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
*/
