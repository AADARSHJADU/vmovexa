import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/translations/models/language_model.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_l10n.dart';
import '../controller/driver_edit_profile_controller.dart';

class DriverEditProfileView extends GetView<DriverEditProfileController> {
  const DriverEditProfileView({super.key});

  static const Color kBg = Color(0xFF0B0B14);
  static const Color kCardBg = Color(0xFF15151F);
  static const Color kFieldBg = Color(0xFF1B1B27);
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
                    icon: Icons.person_outline_rounded,
                    title: 'personal_information'.tr,
                    subtitle: 'driver_personal_desc'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildPersonalSection(),
                  const SizedBox(height: 24),

                  // 2. Depot & Vehicle Assignment (Fleet Managed) + Language & Timezone
                  _buildSectionHeader(
                    icon: Icons.directions_bus_outlined,
                    title: 'driver_depot_assignment_title'.tr,
                    subtitle: 'driver_depot_assignment_desc'.tr,
                    badge: 'driver_fleet_managed'.tr,
                  ),
                  const SizedBox(height: 12),
                  _buildDepotAndPreferencesSection(),
                  const SizedBox(height: 30),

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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: controller.onBackPressed,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.arrow_back, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'driver_account_settings_title'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'driver_account_settings_sub'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    String? subtitle,
    String? badge,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.gradientBlue, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.35)),
                      ),
                      child: Text(
                        badge,
                        style: const TextStyle(
                          color: Color(0xFFFBBF24),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (subtitle != null && subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Obx(() {
            final photo = controller.avatarUrl.value;
            final photoUrl = photo.isNotEmpty ? ApiConstants.resolveFileUrl(photo) : '';

            return GestureDetector(
              onTap: controller.changePhoto,
              child: Stack(
                children: [
                  Container(
                    width: 82,
                    height: 82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: photoUrl.isEmpty ? AppTheme.primaryGradient : null,
                      border: Border.all(color: AppTheme.gradientBlue.withValues(alpha: 0.5), width: 2),
                    ),
                    child: ClipOval(
                      child: controller.isUploadingPhoto.value || controller.isRemovingPhoto.value
                          ? const Center(
                              child: SizedBox(
                                width: 26,
                                height: 26,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                              ),
                            )
                          : (photoUrl.isNotEmpty
                              ? Image.network(
                                  photoUrl,
                                  width: 82,
                                  height: 82,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(Icons.person, color: Colors.white, size: 38),
                                )
                              : const Icon(Icons.person, color: Colors.white, size: 38)),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                        border: Border.all(color: kCardBg, width: 2),
                      ),
                      child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 13),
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
                    side: BorderSide(color: AppTheme.gradientBlue.withValues(alpha: 0.5)),
                    backgroundColor: AppTheme.gradientBlue.withValues(alpha: 0.1),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.camera_alt_outlined, color: AppTheme.gradientBlue, size: 15),
                  label: Text(
                    controller.isUploadingPhoto.value ? 'uploading_photo'.tr : 'change_photo'.tr,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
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
                      style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPersonalSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Column(
        children: [
          _buildTextField(
            label: 'full_name_req'.tr,
            controller: controller.nameController,
            hint: 'enter_full_name'.tr,
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 14),
          _buildTextField(
            label: 'driver_id_label'.tr,
            controller: controller.driverIdController,
            hint: 'DRV-001',
            icon: Icons.badge_outlined,
            enabled: false,
          ),
          const SizedBox(height: 14),
          _buildTextField(
            label: 'driver_corporate_email'.tr,
            controller: controller.emailController,
            hint: 'enter_email'.tr,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          _buildTextField(
            label: 'driver_primary_mobile'.tr,
            controller: controller.phoneController,
            hint: 'enter_phone_number'.tr,
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          _buildTextField(
            label: 'driver_emergency_sos'.tr,
            controller: controller.emergencyPhoneController,
            hint: 'driver_emergency_sos_hint'.tr,
            icon: Icons.emergency_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          _buildTextField(
            label: 'driver_hmv_license'.tr,
            controller: controller.licenseNumberController,
            hint: '—',
            icon: Icons.credit_card_outlined,
            enabled: false,
          ),
        ],
      ),
    );
  }

  Widget _buildDepotAndPreferencesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder, width: 1.2),
      ),
      child: Column(
        children: [
          _buildTextField(
            label: 'driver_home_depot'.tr,
            controller: controller.depotController,
            hint: '—',
            icon: Icons.warehouse_outlined,
            enabled: false,
          ),
          const SizedBox(height: 14),
          _buildTextField(
            label: 'driver_current_bus'.tr,
            controller: controller.assignedBusController,
            hint: 'unassigned'.tr,
            icon: Icons.directions_bus_outlined,
            enabled: false,
          ),
          const SizedBox(height: 14),
          Obx(() {
            final currentLang = LanguageModel.supportedLanguages.any(
              (l) => l.languageCode == controller.selectedLanguage.value,
            )
                ? controller.selectedLanguage.value
                : 'en';

            return DropdownButtonFormField<String>(
              key: ValueKey('drv_lang_$currentLang'),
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
              decoration: _inputDecoration(
                labelText: 'driver_app_language'.tr,
                hintText: 'select_language'.tr,
                icon: Icons.language_rounded,
              ),
            );
          }),
          const SizedBox(height: 14),
          Obx(() {
            final currentTz = controller.timezones.any(
              (t) => t['code'] == controller.selectedTimezone.value,
            )
                ? controller.selectedTimezone.value
                : 'Asia/Kolkata';

            return DropdownButtonFormField<String>(
              key: ValueKey('drv_tz_$currentTz'),
              isExpanded: true,
              dropdownColor: kCardBg,
              initialValue: currentTz,
              items: controller.timezones.map((tz) {
                return DropdownMenuItem<String>(
                  value: tz['code'],
                  child: Text(
                    DriverL10n.localizeTimezone(tz['code']!, fallback: tz['name']),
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
              decoration: _inputDecoration(
                labelText: 'time_zone_label'.tr,
                hintText: 'time_zone_label'.tr,
                icon: Icons.schedule_rounded,
              ),
            );
          }),
        ],
      ),
    );
  }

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
                minimumSize: const Size(0, 50),
                side: const BorderSide(color: Color(0xFF2D2D3D)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'cancel'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: GestureDetector(
              onTap: isSaving ? null : controller.saveProfile,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'driver_save_account_settings'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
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

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      style: TextStyle(color: enabled ? Colors.white : Colors.white54, fontSize: 13.5),
      decoration: _inputDecoration(
        labelText: label,
        hintText: hint,
        icon: icon,
        enabled: enabled,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String labelText,
    required String hintText,
    required IconData icon,
    bool enabled = true,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.white24, fontSize: 12.5),
      prefixIcon: Icon(icon, color: enabled ? AppTheme.gradientBlue : Colors.white38, size: 18),
      filled: true,
      fillColor: enabled ? kFieldBg : kFieldBg.withValues(alpha: 0.45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kBorder, width: 1.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.gradientBlue, width: 1.5),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
