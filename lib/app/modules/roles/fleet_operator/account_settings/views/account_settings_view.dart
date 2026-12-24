import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../controllers/account_settings_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../utils/fleet_op_palette.dart';

class AccountSettingsView extends StatelessWidget {
  const AccountSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    // Self-binding controller fallback
    final controller = Get.isRegistered<AccountSettingsController>()
        ? Get.find<AccountSettingsController>()
        : Get.put(AccountSettingsController());

    return Scaffold(
      backgroundColor: p.bg,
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
                      style: TextStyle(
                        color: p.textPrimary,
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
                    icon: Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 20),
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
                      p,
                      "assets/icons/profile.svg",
                      'personal_information'.tr,
                      'change_photo'.tr,
                      controller.changePhoto,
                    ),
                    const SizedBox(height: 12),
                    _buildPersonalCard(p, controller),
                    const SizedBox(height: 24),

                    // Organization Information Section
                    _buildSectionHeader(
                      p,
                      "assets/icons/fleet_operator_icons/fleetsManagedA.svg",
                      'organization_information'.tr,
                      iconColor: p.indigoText,
                    ),
                    const SizedBox(height: 12),
                    _buildOrgCard(p, controller),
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
                        side: BorderSide(color: p.borderStrong),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        backgroundColor: Colors.transparent,
                      ),
                      icon: SvgPicture.asset(
                        "assets/icons/fleet_operator_icons/cancelA.svg",
                        colorFilter: ColorFilter.mode(p.blue, BlendMode.srcIn),
                        width: 16,
                        height: 16,
                      ),
                      label: Text(
                        'cancel'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.blue, fontSize: 13, fontWeight: FontWeight.bold),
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

  Widget _buildSectionHeader(FleetOpPalette p, String icon, String title, {Color? iconColor}) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          width: 16,
          height: 16,
          colorFilter: iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSectionHeaderWithAction(
    FleetOpPalette p,
    String icon,
    String title,
    String actionLabel,
    VoidCallback onAction,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            SvgPicture.asset(icon, width: 16, height: 16),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        TextButton.icon(
          onPressed: onAction,
          icon: Icon(Icons.camera_alt_outlined, color: p.blue, size: 14),
          label: Text(actionLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.blue, fontSize: 11, fontWeight: FontWeight.bold)),
          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
        ),
      ],
    );
  }

  Widget _buildPersonalCard(FleetOpPalette p, AccountSettingsController controller) {
    return Obx(() {
      final avatar = controller.avatarUrl.value;
      final name = controller.fullName.value;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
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
                      border: Border.all(color: p.blue, width: 1.5),
                      color: p.darkSurface,
                    ),
                    child: ClipOval(
                      child: controller.isUploadingPhoto.value
                          ? Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(color: p.indigo, strokeWidth: 2),
                              ),
                            )
                          : (avatar.isNotEmpty
                              ? Image.network(
                                  avatar,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => _buildAvatarFallback(p, name),
                                )
                              : _buildAvatarFallback(p, name)),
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
                    p: p,
                    label: 'full_name_label'.tr,
                    value: controller.fullName.value.isEmpty ? 'not_set'.tr : controller.fullName.value,
                    icon: "assets/icons/profile.svg",
                    onTap: () => controller.openEditSheet(
                      title: 'full_name_label'.tr,
                      currentVal: controller.fullName.value,
                      onSaved: (val) => controller.fullName.value = val,
                    ),
                  ),
                  Divider(color: p.divider, height: 16),
                  _buildEditableFieldRow(
                    p: p,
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
                  Divider(color: p.divider, height: 16),
                  _buildEditableFieldRow(
                    p: p,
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
                  Divider(color: p.divider, height: 16),
                  _buildReadOnlyFieldRow(p, 'operator_id_prefix'.tr.replaceAll(':', '').trim(), controller.employeeId.value, "assets/icons/fleet_operator_icons/employeeIdA.svg"),
                  Divider(color: p.divider, height: 16),
                  _buildReadOnlyFieldRow(p, 'classification_label'.tr, controller.role.value, "assets/icons/fleet_operator_icons/securityA.svg"),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAvatarFallback(FleetOpPalette p, String name) {
    final initials = name.trim().isNotEmpty
        ? name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
        : 'op_initials_fallback'.tr;
    return Center(
      child: Text(
        initials,
        style: TextStyle(color: p.textPrimary, fontSize: 22, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildEditableFieldRow({
    required FleetOpPalette p,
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
                  Text(label, style: TextStyle(color: p.textMuted, fontSize: 9)),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.edit_outlined, color: p.indigo, size: 14),
          ],
        ),
      ),
    );
  }

  Widget _buildReadOnlyFieldRow(FleetOpPalette p, String label, String value, String icon) {
    return Row(
      children: [
        SvgPicture.asset(icon, width: 14, height: 14),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: p.textMuted, fontSize: 9)),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Icon(Icons.lock_outline_rounded, color: p.textMuted, size: 14),
      ],
    );
  }

  Widget _buildOrgCard(FleetOpPalette p, AccountSettingsController controller) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            _buildOrgEditableRow(
              p: p,
              label: 'organization_information'.tr,
              value: controller.companyName.value.isEmpty ? 'not_set'.tr : controller.companyName.value,
              icon: "assets/icons/fleet_operator_icons/fleetsManagedA.svg",
              iconColor: p.indigoText,
              onTap: () => controller.openEditSheet(
                title: 'organization_information'.tr,
                currentVal: controller.companyName.value,
                onSaved: (val) => controller.companyName.value = val,
              ),
            ),
            Divider(color: p.divider, height: 16),
            _buildOrgEditableRow(
              p: p,
              label: 'branch_location_label'.tr,
              value: controller.branch.value.isEmpty ? 'not_set'.tr : controller.branch.value,
              icon: "assets/icons/fleet_operator_icons/locationA.svg",
              onTap: () => controller.openEditSheet(
                title: 'branch_location_label'.tr,
                currentVal: controller.branch.value,
                onSaved: (val) => controller.branch.value = val,
              ),
            ),
            Divider(color: p.divider, height: 16),
            _buildOrgEditableRow(
              p: p,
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
    required FleetOpPalette p,
    required String label,
    required String value,
    required String icon,
    Color? iconColor,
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
            SvgPicture.asset(
              icon,
              width: 14,
              height: 14,
              colorFilter: iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(color: p.textMuted, fontSize: 9)),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.bold, height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.edit_outlined, color: p.indigo, size: 14),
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
    required FleetOpPalette p,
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
              child: Text(label, style: TextStyle(color: p.textSecondary, fontSize: 11.5, fontWeight: FontWeight.bold)),
            ),
            Text(value, style: TextStyle(color: p.textMuted, fontSize: 11)),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityCard(FleetOpPalette p, AccountSettingsController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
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
                        Text('change_pw_credentials'.tr, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 3),
                        Text('keep_account_secure_desc'.tr, style: TextStyle(color: p.textMuted, fontSize: 9.5)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 18),
                ],
              ),
            ),
          ),
          Divider(color: p.divider, height: 16),
          Row(
            children: [
              SvgPicture.asset("assets/icons/fleet_operator_icons/securityA.svg", width: 16, height: 16),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('two_factor_auth'.tr, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 3),
                    Text('extra_layer_security'.tr, style: TextStyle(color: p.textMuted, fontSize: 9.5)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: p.subtleOverlay,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('status_disabled'.tr, style: TextStyle(color: p.textMuted, fontSize: 10)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
