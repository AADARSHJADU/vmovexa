import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/translations/models/language_model.dart';
import '../../../../../theme/app_theme.dart';
import '../controller/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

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
            const SizedBox(height: 8),
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildAvatarCard(),
                  const SizedBox(height: 20),

                  // 1. Personal Information
                  _buildSectionHeader(
                    svgPath: 'assets/icons/profile.svg',
                    title: 'personal_information_sec'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildPersonalFields(),
                  const SizedBox(height: 24),

                  // 2. Depot & Station Assignment
                  _buildSectionHeader(
                    svgPath: 'assets/icons/fleet_operator_icons/fleetsManagedA.svg',
                    title: 'depot_station_assignment_sec'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildDepotAssignmentFields(),
                  const SizedBox(height: 24),

                  // 3. Regional Preferences
                  _buildSectionHeader(
                    svgPath: 'assets/icons/fleet_operator_icons/appPreferenceA.svg',
                    title: 'regional_preferences_sec'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildRegionalPreferencesFields(),
                  const SizedBox(height: 32),

                  _buildActionButtons(),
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
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'account_settings'.tr,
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
                  'tech_account_subtitle'.tr,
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
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Avatar Card ----------------

  Widget _buildAvatarCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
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
                        color: kPurple.withValues(alpha: 0.12),
                        border: Border.all(
                          color: kPurple.withValues(alpha: 0.4),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: controller.isUploadingPhoto.value || controller.isRemovingPhoto.value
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
                                    errorBuilder: (_, _, _) => Center(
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
            const SizedBox(height: 12),
            Obx(() {
              final hasPhoto = controller.avatarUrl.value.isNotEmpty;
              final busy = controller.isUploadingPhoto.value || controller.isRemovingPhoto.value;
              return Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: busy ? null : controller.changePhoto,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: kPurple.withValues(alpha: 0.45)),
                      backgroundColor: kPurple.withValues(alpha: 0.1),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.camera_alt_outlined, color: kPurple, size: 15),
                    label: Text(
                      controller.isUploadingPhoto.value ? 'uploading_photo'.tr : 'change_photo'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (hasPhoto)
                    OutlinedButton.icon(
                      onPressed: busy ? null : controller.removePhoto,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.4)),
                        backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 15),
                      label: Text(
                        controller.isRemovingPhoto.value ? 'removing_photo'.tr : 'remove_photo'.tr,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  // ---------------- Section 1: Personal Information ----------------

  Widget _buildPersonalFields() {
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
          _buildEditableTextField(
            label: 'technician_badge_id'.tr,
            controller: controller.badgeIdController,
            hint: 'TECH-001',
            svgPath: 'assets/icons/fleet_operator_icons/employeeIdA.svg',
            enabled: false,
          ),
        ],
      ),
    );
  }

  // ---------------- Section 2: Depot & Station Assignment ----------------

  Widget _buildDepotAssignmentFields() {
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
            label: 'assigned_depot_station'.tr,
            controller: controller.companyNameController,
            hint: 'assigned_depot_station'.tr,
            svgPath: 'assets/icons/fleet_operator_icons/officeA.svg',
          ),
          const SizedBox(height: 16),
          _buildEditableTextField(
            label: 'division_department'.tr,
            controller: controller.branchController,
            hint: 'division_department'.tr,
            svgPath: 'assets/icons/fleet_operator_icons/fleetsManagedA.svg',
          ),
          const SizedBox(height: 16),
          _buildEditableTextField(
            label: 'workshop_bay_address'.tr,
            controller: controller.addressController,
            hint: 'enter_address'.tr,
            svgPath: 'assets/icons/fleet_operator_icons/locationA.svg',
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  // ---------------- Section 3: Regional Preferences ----------------

  Widget _buildRegionalPreferencesFields() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final currentLang = LanguageModel.supportedLanguages.any(
              (l) => l.languageCode == controller.selectedLanguage.value,
            )
                ? controller.selectedLanguage.value
                : 'en';

            return DropdownButtonFormField<String>(
              key: ValueKey('lang_$currentLang'),
              isExpanded: true,
              dropdownColor: kCardBg,
              initialValue: currentLang,
              items: LanguageModel.supportedLanguages.map((lang) {
                return DropdownMenuItem<String>(
                  value: lang.languageCode,
                  child: Text(
                    '${lang.nativeName} (${lang.languageCode})',
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  controller.selectedLanguage.value = val;
                }
              },
              style: const TextStyle(color: Colors.white, fontSize: 13.5),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70),
              decoration: _getInputDecoration(
                labelText: 'language'.tr,
                hintText: 'select_language'.tr,
                prefixIcon: _buildFieldPrefixIcon(
                  svgPath: 'assets/icons/fleet_operator_icons/languageA.svg',
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Obx(() {
            final currentTz = controller.timezones.any(
              (t) => t['code'] == controller.selectedTimezone.value,
            )
                ? controller.selectedTimezone.value
                : 'Asia/Kolkata';

            return DropdownButtonFormField<String>(
              key: ValueKey('tz_$currentTz'),
              isExpanded: true,
              dropdownColor: kCardBg,
              initialValue: currentTz,
              items: controller.timezones.map((tz) {
                return DropdownMenuItem<String>(
                  value: tz['code'],
                  child: Text(
                    (tz['labelKey'] ?? tz['name']!).tr,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  controller.selectedTimezone.value = val;
                }
              },
              style: const TextStyle(color: Colors.white, fontSize: 13.5),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70),
              decoration: _getInputDecoration(
                labelText: 'time_zone_label'.tr,
                hintText: 'time_zone_label'.tr,
                prefixIcon: _buildFieldPrefixIcon(icon: Icons.schedule_rounded),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ---------------- Action Buttons (Cancel & Save) ----------------

  Widget _buildActionButtons() {
    return Obx(() {
      final isSaving = controller.isSaving.value;
      return Row(
        children: [
          Expanded(
            flex: 2,
            child: OutlinedButton(
              onPressed: isSaving ? null : controller.onBackPressed,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 52),
                side: const BorderSide(color: Color(0xFF2D2D3D)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'cancel'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: isSaving ? null : controller.saveProfile,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: kPurple.withValues(alpha: 0.2),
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
                            width: 18,
                            height: 18,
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
                                fontSize: 14,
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
      );
    });
  }

  // ---------------- Shared Field Builders ----------------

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

  Widget _buildEditableTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    String? svgPath,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(
        color: enabled ? Colors.white : Colors.white54,
        fontSize: 13.5,
      ),
      decoration: _getInputDecoration(
        labelText: label,
        hintText: hint,
        enabled: enabled,
        prefixIcon: _buildFieldPrefixIcon(
          icon: icon,
          svgPath: svgPath,
        ),
      ),
    );
  }

  InputDecoration _getInputDecoration({
    required String labelText,
    required String hintText,
    required Widget prefixIcon,
    Widget? suffixIcon,
    bool enabled = true,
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
      fillColor: enabled ? kFieldBg : kFieldBg.withValues(alpha: 0.45),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: kBorder,
          width: 1.0,
        ),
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
