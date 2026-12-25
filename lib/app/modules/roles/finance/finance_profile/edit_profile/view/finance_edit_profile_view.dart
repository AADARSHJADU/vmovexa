import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../../utils/finance_palette.dart';
import '../controller/finance_edit_profile_controller.dart';

class FinanceEditProfileView extends GetView<FinanceEditProfileController> {
  const FinanceEditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    if (!Get.isRegistered<FinanceEditProfileController>()) {
      Get.put(FinanceEditProfileController());
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildHeader(p),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                children: [
                  _buildPhotoSection(p),
                  const SizedBox(height: 14),
                  _buildCorporateSettingsQuickNav(p),
                  const SizedBox(height: 16),
                  _buildPersonalInformationSection(p),
                  const SizedBox(height: 16),
                  _buildCorporateDepartmentSection(p),
                  const SizedBox(height: 16),
                  _buildPreferencesSection(p),
                  const SizedBox(height: 24),
                  _buildActionButtons(p),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 1. Header (Back button, Title, Subtitle)
  Widget _buildHeader(FinPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: controller.onBackPressed,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                  boxShadow: p.cardShadows,
                ),
                child: Icon(Icons.arrow_back, color: p.iconPrimary, size: 18),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'finance_officer_title'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'finance_officer_subtitle'.tr,
          style: TextStyle(color: p.textFaint, fontSize: 11.5),
        ),
      ],
    );
  }

  // 2. Photo Upload Section
  Widget _buildPhotoSection(FinPalette p) {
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
          Stack(
            children: [
              Obx(() {
                final url = controller.avatarUrl.value;
                final resolved = ApiConstants.resolveFileUrl(url);
                return Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: p.btnMutedBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.gradientBlue.withValues(alpha: 0.5), width: 1.5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: resolved.isNotEmpty
                      ? Image.network(
                          resolved,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => _buildAvatarFallback(p),
                        )
                      : _buildAvatarFallback(p),
                );
              }),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: p.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.cardBg, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'finance_officer_avatar_title'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'finance_officer_avatar_desc'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 10.5),
                ),
                const SizedBox(height: 10),
                Column(
                  children: [
                    Obx(
                      () => GestureDetector(
                        onTap: controller.isUploadingPhoto.value
                            ? null
                            : controller.openPhotoSourcePicker,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (controller.isUploadingPhoto.value) ...[
                                const SizedBox(
                                  width: 13,
                                  height: 13,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.8,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'uploading'.tr,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ] else ...[
                                const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 14),
                                const SizedBox(width: 6),
                                Text(
                                  'finance_officer_change_photo'.tr,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Obx(() {
                      if (controller.avatarUrl.value.isEmpty) return const SizedBox.shrink();
                      return GestureDetector(
                        onTap: controller.removePhoto,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: p.red.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: p.red.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            'finance_officer_remove_photo'.tr,
                            style: TextStyle(
                              color: p.red,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarFallback(FinPalette p) {
    final name = controller.fullNameController.text.trim();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'F';
    return Container(
      color: p.btnMutedBg,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: p.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // 2b. Corporate Settings Quick Nav Card (Matches Admin Panel 1:1)
  Widget _buildCorporateSettingsQuickNav(FinPalette p) {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.FINANCE_SETTINGS),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.gradientBlue.withValues(alpha: 0.3)),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.gradientBlue.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.business_outlined, color: AppTheme.gradientBlue, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'finance_officer_corp_q'.tr,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'finance_officer_corp_desc'.tr,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'finance_officer_open_corp'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  // 3. Section 1: Officer Personal Information
  Widget _buildPersonalInformationSection(FinPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: p.blueText,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'finance_officer_sec1_title'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildTextField(
            p,
            label: 'finance_officer_full_name'.tr,
            isRequired: true,
            controller: controller.fullNameController,
            hint: 'finance_officer_ph_name'.tr,
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            p,
            label: 'finance_officer_email'.tr,
            isRequired: true,
            controller: controller.emailController,
            hint: 'finance_officer_ph_email'.tr,
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            p,
            label: 'finance_officer_mobile'.tr,
            controller: controller.phoneController,
            hint: 'finance_officer_ph_phone'.tr,
            icon: Icons.call_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            p,
            label: 'finance_officer_badge_id'.tr,
            controller: controller.badgeIdController,
            hint: 'finance_officer_ph_badge'.tr,
            icon: Icons.badge_outlined,
            enabled: false,
          ),
        ],
      ),
    );
  }

  // 4. Section 2: Corporate Department & Role
  Widget _buildCorporateDepartmentSection(FinPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: p.purpleText,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'finance_officer_sec2_title'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildTextField(
            p,
            label: 'finance_officer_legal_entity'.tr,
            controller: controller.companyNameController,
            hint: 'finance_officer_ph_entity'.tr,
            icon: Icons.business_outlined,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            p,
            label: 'finance_officer_assigned_branch'.tr,
            controller: controller.branchController,
            hint: 'finance_officer_ph_branch'.tr,
            icon: Icons.account_tree_outlined,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            p,
            label: 'finance_officer_office_address'.tr,
            controller: controller.addressController,
            hint: 'finance_officer_ph_address'.tr,
            icon: Icons.location_on_outlined,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  // 5. Section 3: Preferences
  Widget _buildPreferencesSection(FinPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: p.greenText,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'finance_officer_sec3_title'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'finance_officer_interface_lang'.tr,
            style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: controller.languages.any((l) => l['code'] == controller.selectedLanguage.value)
                      ? controller.selectedLanguage.value
                      : 'en',
                  dropdownColor: p.cardBg,
                  icon: Icon(Icons.arrow_drop_down, color: p.iconSecondary),
                  items: controller.languages.map((lang) {
                    return DropdownMenuItem<String>(
                      value: lang['code'],
                      child: Text(
                        (lang['labelKey'] ?? lang['name'] ?? '').tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 13),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) controller.selectedLanguage.value = val;
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'finance_officer_tz_clock'.tr,
            style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: controller.timezones.any((tz) => tz['code'] == controller.selectedTimezone.value)
                      ? controller.selectedTimezone.value
                      : 'Asia/Kolkata',
                  dropdownColor: p.cardBg,
                  icon: Icon(Icons.arrow_drop_down, color: p.iconSecondary),
                  items: controller.timezones.map((tz) {
                    return DropdownMenuItem<String>(
                      value: tz['code'],
                      child: Text(
                        (tz['labelKey'] ?? tz['name'] ?? '').tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 13),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) controller.selectedTimezone.value = val;
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 6. Action Buttons
  Widget _buildActionButtons(FinPalette p) {
    return Column(
      children: [
        Obx(() {
          final saving = controller.isSaving.value;
          return GestureDetector(
            onTap: saving ? null : controller.saveProfile,
            child: Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (saving)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  else
                    const Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      saving ? 'saving_changes'.tr : 'finance_officer_save_btn'.tr,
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
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: controller.onBackPressed,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: p.border),
              backgroundColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'cancel'.tr,
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    FinPalette p, {
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isRequired = false,
    bool enabled = true,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isRequired)
              Text(
                ' *',
                style: TextStyle(color: p.red, fontSize: 12, fontWeight: FontWeight.bold),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: enabled ? p.inputBg : p.fieldBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.border),
          ),
          child: TextField(
            controller: controller,
            enabled: enabled,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: TextStyle(
              color: enabled ? p.textPrimary : p.textSubtle,
              fontSize: 13,
              fontFamily: !enabled ? 'monospace' : null,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
              prefixIcon: Icon(icon, color: p.iconMuted, size: 18),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }
}
