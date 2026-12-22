import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../controllers/account_settings_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../theme/app_colors.dart';

class AccountSettingsView extends StatelessWidget {
  const AccountSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    // Self-binding controller fallback
    final controller = Get.isRegistered<AccountSettingsController>()
        ? Get.find<AccountSettingsController>()
        : Get.put(AccountSettingsController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'account_settings'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, color: Colors.white70, size: 20),
                    onPressed: controller.loadUserData,
                    tooltip: 'refresh'.tr,
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Personal Information Section
                    _buildSectionHeaderWithAction(
                      "assets/icons/profile.svg",
                      'personal_information'.tr,
                      'change_photo'.tr,
                      controller.changePhoto,
                    ),
                    const SizedBox(height: 12),
                    _buildPersonalCard(controller),
                    const SizedBox(height: 24),

                    // Organization Information Section
                    _buildSectionHeader(
                      "assets/icons/fleet_operator_icons/fleetsManagedA.svg",
                      'organization_information'.tr,
                    ),
                    const SizedBox(height: 12),
                    _buildOrgCard(controller),
                    const SizedBox(height: 24),

                    // Preferences Section
                    /*_buildSectionHeader(
                      "assets/icons/fleet_operator_icons/appPreferenceA.svg",
                      'preferences'.tr,
                    ),
                    const SizedBox(height: 12),
                    _buildPreferencesCard(controller),
                    const SizedBox(height: 24),*/

                    // // Security Section
                    // _buildSectionHeader(
                    //   "assets/icons/fleet_operator_icons/securityA.svg",
                    //   'security_and_password'.tr,
                    // ),
                    // const SizedBox(height: 12),
                    // _buildSecurityCard(controller),
                    // const SizedBox(height: 36),

                    // Save Changes Action Button
                    Obx(
                      () => Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ElevatedButton(
                          onPressed: controller.isSaving.value ? null : controller.saveChanges,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: controller.isSaving.value
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      "assets/icons/fleet_operator_icons/saveChangesA.svg",
                                      colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                                      width: 18,
                                      height: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'save_changes'.tr,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: controller.cancel,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF1E293B)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        backgroundColor: Colors.transparent,
                      ),
                      icon: SvgPicture.asset(
                        "assets/icons/fleet_operator_icons/cancelA.svg",
                        colorFilter: const ColorFilter.mode(Color(0xFF3B82F6), BlendMode.srcIn),
                        width: 16,
                        height: 16,
                      ),
                      label: Text(
                        'cancel'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF3B82F6), fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String icon, String title) {
    return Row(
      children: [
        SvgPicture.asset(icon, width: 16, height: 16),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSectionHeaderWithAction(String icon, String title, String actionLabel, VoidCallback onAction) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            SvgPicture.asset(icon, width: 16, height: 16),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        TextButton.icon(
          onPressed: onAction,
          icon: const Icon(Icons.camera_alt_outlined, color: Color(0xFF3B82F6), size: 14),
          label: Text(actionLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF3B82F6), fontSize: 11, fontWeight: FontWeight.bold)),
          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
        ),
      ],
    );
  }

  Widget _buildPersonalCard(AccountSettingsController controller) {
    return Obx(() {
      final avatar = controller.avatarUrl.value;
      final name = controller.fullName.value;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Avatar picture
            GestureDetector(
              onTap: controller.changePhoto,
              child: Stack(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF3B82F6), width: 1.5),
                      color: const Color(0xFF0F172A),
                    ),
                    child: ClipOval(
                      child: controller.isUploadingPhoto.value
                          ? const Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              ),
                            )
                          : (avatar.isNotEmpty
                              ? Image.network(
                                  avatar,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => _buildAvatarFallback(name),
                                )
                              : _buildAvatarFallback(name)),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: Color(0xFF3729e8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 11),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),

            // Right details list fields with Prefix Icons & Tap-to-Edit
            Expanded(
              child: Column(
                children: [
                  _buildEditableFieldRow(
                    label: 'full_name_label'.tr,
                    value: controller.fullName.value.isEmpty ? 'not_set'.tr : controller.fullName.value,
                    icon: "assets/icons/profile.svg",
                    onTap: () => controller.openEditSheet(
                      title: 'full_name_label'.tr,
                      currentVal: controller.fullName.value,
                      onSaved: (val) => controller.fullName.value = val,
                    ),
                  ),
                  const Divider(color: AppColors.cardBorder, height: 16),
                  _buildEditableFieldRow(
                    label: 'email_address_label'.tr,
                    value: controller.email.value.isEmpty ? 'not_set'.tr : controller.email.value,
                    icon: "assets/icons/fleet_operator_icons/emailA.svg",
                    onTap: () => controller.openEditSheet(
                      title: 'email_address_label'.tr,
                      currentVal: controller.email.value,
                      keyboardType: TextInputType.emailAddress,
                      onSaved: (val) => controller.email.value = val,
                    ),
                  ),
                  const Divider(color: AppColors.cardBorder, height: 16),
                  _buildEditableFieldRow(
                    label: 'phone_number_label'.tr,
                    value: controller.phone.value.isEmpty ? 'not_set'.tr : controller.phone.value,
                    icon: "assets/icons/fleet_operator_icons/mobileNumberA.svg",
                    onTap: () => controller.openEditSheet(
                      title: 'phone_number_label'.tr,
                      currentVal: controller.phone.value,
                      keyboardType: TextInputType.phone,
                      onSaved: (val) => controller.phone.value = val,
                    ),
                  ),
                  const Divider(color: AppColors.cardBorder, height: 16),
                  _buildReadOnlyFieldRow('operator_id_prefix'.tr.replaceAll(':', '').trim(), controller.employeeId.value, "assets/icons/fleet_operator_icons/employeeIdA.svg"),
                  const Divider(color: AppColors.cardBorder, height: 16),
                  _buildReadOnlyFieldRow('classification_label'.tr, controller.role.value, "assets/icons/fleet_operator_icons/securityA.svg"),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAvatarFallback(String name) {
    final initials = name.trim().isNotEmpty
        ? name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
        : 'op_initials_fallback'.tr;
    return Center(
      child: Text(
        initials,
        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildEditableFieldRow({
    required String label,
    required String value,
    required String icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            SvgPicture.asset(icon, width: 14, height: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 9)),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.edit_outlined, color: Color(0xFF6366F1), size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildReadOnlyFieldRow(String label, String value, String icon) {
    return Row(
      children: [
        SvgPicture.asset(icon, width: 14, height: 14),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 9)),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5, fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const Icon(Icons.lock_outline_rounded, color: AppColors.textMuted, size: 14),
      ],
    );
  }

  Widget _buildOrgCard(AccountSettingsController controller) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          children: [
            _buildOrgEditableRow(
              label: 'organization_information'.tr,
              value: controller.companyName.value.isEmpty ? 'not_set'.tr : controller.companyName.value,
              icon: "assets/icons/fleet_operator_icons/fleetsManagedA.svg",
              onTap: () => controller.openEditSheet(
                title: 'organization_information'.tr,
                currentVal: controller.companyName.value,
                onSaved: (val) => controller.companyName.value = val,
              ),
            ),
            const Divider(color: AppColors.cardBorder, height: 16),
            _buildOrgEditableRow(
              label: 'branch_location_label'.tr,
              value: controller.branch.value.isEmpty ? 'not_set'.tr : controller.branch.value,
              icon: "assets/icons/fleet_operator_icons/locationA.svg",
              onTap: () => controller.openEditSheet(
                title: 'branch_location_label'.tr,
                currentVal: controller.branch.value,
                onSaved: (val) => controller.branch.value = val,
              ),
            ),
            const Divider(color: AppColors.cardBorder, height: 16),
            _buildOrgEditableRow(
              label: 'address'.tr,
              value: controller.officeAddress.value.isEmpty ? 'tap_to_enter_address'.tr : controller.officeAddress.value,
              icon: "assets/icons/fleet_operator_icons/officeA.svg",
              onTap: () => controller.openEditSheet(
                title: 'address'.tr,
                currentVal: controller.officeAddress.value,
                onSaved: (val) => controller.officeAddress.value = val,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrgEditableRow({
    required String label,
    required String value,
    required String icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.asset(icon, width: 14, height: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 9)),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold, height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.edit_outlined, color: Color(0xFF6366F1), size: 14),
          ],
        ),
      ),
    );
  }

  /*Widget _buildPreferencesCard(AccountSettingsController controller) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          children: [
            _buildPreferenceItem(
              label: 'language'.tr,
              value: controller.language.value,
              icon: "assets/icons/fleet_operator_icons/languageA.svg",
              onTap: () => controller.openEditSheet(
                title: 'language'.tr,
                currentVal: controller.language.value,
                onSaved: (val) => controller.language.value = val,
              ),
            ),
            const Divider(color: AppColors.cardBorder, height: 16),
            _buildPreferenceItem(
              label: 'timezone_label'.tr,
              value: controller.timezone.value,
              icon: "assets/icons/fleet_operator_icons/timeZoneA.svg",
              onTap: () => controller.openEditSheet(
                title: 'timezone_label'.tr,
                currentVal: controller.timezone.value,
                onSaved: (val) => controller.timezone.value = val,
              ),
            ),
          ],
        ),
      ),
    );
  }*/

  Widget _buildPreferenceItem({
    required String label,
    required String value,
    required String icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SvgPicture.asset(icon, width: 14, height: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold)),
            ),
            Text(value, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityCard(AccountSettingsController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: controller.goToChangePassword,
            child: Container(
              color: Colors.transparent,
              child: Row(
                children: [
                  SvgPicture.asset("assets/icons/fleet_operator_icons/changePasswordA.svg", width: 16, height: 16),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('change_pw_credentials'.tr, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text('keep_account_secure_desc'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 18),
                ],
              ),
            ),
          ),
          const Divider(color: AppColors.cardBorder, height: 16),
          Row(
            children: [
              SvgPicture.asset("assets/icons/fleet_operator_icons/securityA.svg", width: 16, height: 16),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('two_factor_auth'.tr, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 3),
                    Text('extra_layer_security'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('status_disabled'.tr, style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
