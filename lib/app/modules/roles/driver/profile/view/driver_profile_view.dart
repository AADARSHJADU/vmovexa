import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/controller/driver_profile_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_colors.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_l10n.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/theme/theme_controller.dart';

class DriverProfileView extends GetView<DriverProfileController> {
  const DriverProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: _buildHeader(p),
            ),
            Expanded(
              child: Obx(
                () => controller.isLoading.value &&
                        controller.fullName.value == 'Driver'
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.gradientBlue,
                        ),
                      )
                    : RefreshIndicator(
                        color: AppTheme.gradientBlue,
                        backgroundColor: p.cardBg,
                        onRefresh: controller.onRefresh,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            const SizedBox(height: 8),
                            _buildHeroIdentityCard(p),
                            const SizedBox(height: 20),
                            _buildSectionTitle(p, 'personal_contact_details'.tr),
                            const SizedBox(height: 10),
                            _buildPersonalContactCard(p),
                            const SizedBox(height: 20),
                            _buildSectionTitle(p, 'duty_licensing_details'.tr),
                            const SizedBox(height: 10),
                            _buildDutyLicensingCard(p),
                            const SizedBox(height: 20),
                            _buildSectionTitle(p, 'account_settings_security'.tr),
                            const SizedBox(height: 10),
                            _buildAccountCard(p),
                            const SizedBox(height: 20),
                            _buildSectionTitle(p, 'support_caps'.tr),
                            const SizedBox(height: 10),
                            _buildSupportCard(p),
                            const SizedBox(height: 20),
                            _buildLogoutButton(p),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader(DriverPalette p) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'profile'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: controller.onOpenSettings,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.edit_outlined,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'edit_profile'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Hero Identity Card (mirrors DriverProfilePage.jsx) ----------------
  Widget _buildHeroIdentityCard(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Obx(
        () => Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Builder(
                      builder: (_) {
                        final raw = controller.avatarUrl.value.trim();
                        final resolved = ApiConstants.resolveFileUrl(raw);
                        final isUploading = controller.isUploadingAvatar.value;

                        return Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppTheme.gradientBlue.withValues(alpha: 0.5),
                              width: 1.5,
                            ),
                          ),
                          child: isUploading
                              ? const Center(
                                  child: SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : ClipOval(
                                  child: resolved.isNotEmpty
                                      ? Image.network(
                                          resolved,
                                          fit: BoxFit.cover,
                                          width: 62,
                                          height: 62,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  const Icon(
                                            Icons.person,
                                            color: Colors.white,
                                            size: 30,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.person,
                                          color: Colors.white,
                                          size: 30,
                                        ),
                                ),
                        );
                      },
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: controller.onChangeAvatar,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.cardBg, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DriverL10n.localizeLabel(controller.fullName.value),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _buildBadge(
                            text: 'drv_id_prefix'.trParams({'id': controller.driverId.value}),
                            bgColor: p.bluePillBg,
                            borderColor:
                                AppTheme.gradientBlue.withValues(alpha: 0.3),
                            textColor: p.blueSoftText,
                          ),
                          _buildBadge(
                            text: DriverL10n.localizeLabel(controller.accountStatus.value),
                            bgColor: p.greenPillBg,
                            borderColor:
                                p.green.withValues(alpha: 0.3),
                            textColor: p.greenText,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: controller.onViewCompanyDetails,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          AppTheme.primaryGradient.createShader(bounds),
                      child: const Icon(
                        Icons.business_outlined,
                        color: Colors.white,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        DriverL10n.localizeLabel(controller.companyName.value),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildMiniStat(
                    p: p,
                    icon: Icons.location_on_outlined,
                    label: 'primary_depot'.tr,
                    value: controller.depotName.value,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMiniStat(
                    p: p,
                    icon: Icons.directions_bus_outlined,
                    label: 'assigned_bus'.tr,
                    value: DriverL10n.localizeLabel(controller.assignedVehicleText.value),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMiniStat(
                    p: p,
                    icon: Icons.access_time_outlined,
                    label: 'active_shift'.tr,
                    value: DriverL10n.localizeShiftType(controller.activeShift.value),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge({
    required String text,
    required Color bgColor,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildMiniStat({
    required DriverPalette p,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: p.textMuted, size: 12),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Personal & Contact Details (5 rows, matches DriverProfilePage.jsx) ----------------
  Widget _buildPersonalContactCard(DriverPalette p) {
    return Obx(
      () => _buildDetailsCard(p, [
        _DetailRowData(
          icon: Icons.person_outline_rounded,
          label: 'full_name'.tr,
          value: DriverL10n.localizeLabel(controller.fullName.value),
        ),
        _DetailRowData(
          icon: Icons.email_outlined,
          label: 'email_address'.tr,
          value: controller.email.value,
        ),
        _DetailRowData(
          icon: Icons.phone_outlined,
          label: 'mobile_phone'.tr,
          value: controller.phone.value,
        ),
        _DetailRowData(
          icon: Icons.contact_phone_outlined,
          label: 'emergency_contact'.tr,
          value: controller.emergencyPhone.value,
        ),
        _DetailRowData(
          icon: Icons.bloodtype_outlined,
          label: 'blood_group'.tr,
          value: controller.bloodGroup.value,
        ),
      ]),
    );
  }

  // ---------------- Duty & Licensing Details (5 rows, matches DriverProfilePage.jsx) ----------------
  Widget _buildDutyLicensingCard(DriverPalette p) {
    return Obx(
      () => _buildDetailsCard(p, [
        _DetailRowData(
          icon: Icons.directions_bus_outlined,
          label: 'assigned_bus'.tr,
          value: DriverL10n.localizeLabel(controller.assignedVehicleText.value),
        ),
        _DetailRowData(
          icon: Icons.location_on_outlined,
          label: 'primary_depot'.tr,
          value: controller.depotName.value,
        ),
        _DetailRowData(
          icon: Icons.schedule_outlined,
          label: 'active_shift'.tr,
          value: DriverL10n.localizeShiftType(controller.activeShift.value),
        ),
        _DetailRowData(
          icon: Icons.badge_outlined,
          label: 'driving_license_dl'.tr,
          value: controller.licenseNumber.value,
        ),
        _DetailRowData(
          icon: Icons.verified_user_outlined,
          label: 'license_type_expiry'.tr,
          value: controller.licenseTypeAndExpiry,
        ),
      ]),
    );
  }

  Widget _buildDetailsCard(DriverPalette p, List<_DetailRowData> rows) {
    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            _buildDetailRow(p, rows[i]),
            if (i < rows.length - 1) _buildDivider(p),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(DriverPalette p, _DetailRowData row) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: ShaderMask(
              shaderCallback: (bounds) =>
                  AppTheme.primaryGradient.createShader(bounds),
              child: Icon(row.icon, color: Colors.white, size: 17),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.label,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  row.value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Account Settings & Security Card (mirrors DriverProfilePage.jsx) ----------------
  Widget _buildAccountCard(DriverPalette p) {
    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          _buildActionRow(
            p: p,
            icon: Icons.manage_accounts_outlined,
            title: 'profile_settings'.tr,
            subtitle: 'edit_photo_contact_info'.tr,
            onTap: controller.onOpenSettings,
          ),
          _buildDivider(p),
          _buildActionRow(
            p: p,
            icon: Icons.lock_outline_rounded,
            title: 'security_password'.tr,
            subtitle: 'change_login_credentials'.tr,
            onTap: controller.onSecurityTap,
          ),
          _buildDivider(p),
          _buildActionRow(
            p: p,
            icon: Icons.notifications_none_rounded,
            title: 'alert_preferences'.tr,
            subtitle: 'shift_notification_alerts'.tr,
            onTap: controller.onNotificationPreferencesTap,
          ),
          _buildDivider(p),
          _buildThemeSwitchRow(p),
        ],
      ),
    );
  }

  Widget _buildThemeSwitchRow(DriverPalette p) {
    return Obx(() {
      final isDark = ThemeController.to.isDark;
      return InkWell(
        onTap: ThemeController.to.toggleTheme,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: ShaderMask(
                  shaderCallback: (bounds) =>
                      AppTheme.primaryGradient.createShader(bounds),
                  child: Icon(
                    isDark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    color: Colors.white,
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
                      isDark ? 'dark_mode'.tr : 'light_mode'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isDark
                          ? 'switch_to_light_appearance'.tr
                          : 'switch_to_dark_appearance'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: isDark,
                activeTrackColor: AppTheme.gradientBlue,
                activeThumbColor: Colors.white,
                onChanged: (_) => ThemeController.to.toggleTheme(),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ---------------- Support card ----------------
  Widget _buildSupportCard(DriverPalette p) {
    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          _buildActionRow(
            p: p,
            icon: Icons.help_outline_rounded,
            title: 'help_support'.tr,
            subtitle: 'faqs_contact_dispatch'.tr,
            onTap: controller.onHelpSupportTap,
          ),
          _buildDivider(p),
          _buildActionRow(
            p: p,
            icon: Icons.info_outline_rounded,
            title: 'about_vmovexa'.tr,
            subtitle: 'version_1_0_0'.tr,
            onTap: controller.onAboutTap,
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow({
    required DriverPalette p,
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(9),
              ),
              child: ShaderMask(
                shaderCallback: (bounds) =>
                    AppTheme.primaryGradient.createShader(bounds),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              color: p.textSubtle,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(DriverPalette p) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 14),
      color: p.border,
    );
  }

  // ---------------- Logout Button ----------------
  Widget _buildLogoutButton(DriverPalette p) {
    return GestureDetector(
      onTap: controller.confirmLogout,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: p.isDark ? const Color(0xFF2B171D) : p.redPillBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: p.red.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.logout_rounded,
              color: p.isDark ? const Color(0xFFFF6B6B) : p.redText,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              'logout_driver_portal'.tr,
              style: TextStyle(
                color: p.isDark ? const Color(0xFFFF6B6B) : p.redText,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(DriverPalette p, String title) {
    return Text(
      title,
      style: TextStyle(
        color: p.textMuted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
      ),
    );
  }
}

class _DetailRowData {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRowData({
    required this.icon,
    required this.label,
    required this.value,
  });
}
