import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/controller/driver_profile_controller.dart';
import 'package:vmovexa/app/modules/roles/driver/utils/driver_l10n.dart';
import 'package:vmovexa/app/theme/app_theme.dart';

class DriverProfileView extends GetView<DriverProfileController> {
  const DriverProfileView({super.key});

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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: _buildHeader(),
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
                        backgroundColor: kCardBg,
                        onRefresh: controller.onRefresh,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            const SizedBox(height: 8),
                            _buildHeroIdentityCard(),
                            const SizedBox(height: 20),
                            _buildSectionTitle('personal_contact_details'.tr),
                            const SizedBox(height: 10),
                            _buildPersonalContactCard(),
                            const SizedBox(height: 20),
                            _buildSectionTitle('duty_licensing_details'.tr),
                            const SizedBox(height: 10),
                            _buildDutyLicensingCard(),
                            const SizedBox(height: 20),
                            _buildSectionTitle('account_settings_security'.tr),
                            const SizedBox(height: 10),
                            _buildAccountCard(),
                            const SizedBox(height: 20),
                            _buildSectionTitle('support_caps'.tr),
                            const SizedBox(height: 10),
                            _buildSupportCard(),
                            const SizedBox(height: 20),
                            _buildLogoutButton(),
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
  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'profile'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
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
  Widget _buildHeroIdentityCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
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
                            border: Border.all(color: kCardBg, width: 2),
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
                        style: const TextStyle(
                          color: Colors.white,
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
                            bgColor: AppTheme.gradientBlue.withValues(alpha: 0.14),
                            borderColor:
                                AppTheme.gradientBlue.withValues(alpha: 0.3),
                            textColor: const Color(0xFF93C5FD),
                          ),
                          _buildBadge(
                            text: DriverL10n.localizeLabel(controller.accountStatus.value),
                            bgColor:
                                const Color(0xFF10B981).withValues(alpha: 0.14),
                            borderColor:
                                const Color(0xFF10B981).withValues(alpha: 0.3),
                            textColor: const Color(0xFF34D399),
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
                  color: kFieldBg,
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
                        style: const TextStyle(
                          color: Colors.white,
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
                    icon: Icons.location_on_outlined,
                    label: 'primary_depot'.tr,
                    value: controller.depotName.value,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMiniStat(
                    icon: Icons.directions_bus_outlined,
                    label: 'assigned_bus'.tr,
                    value: DriverL10n.localizeLabel(controller.assignedVehicleText.value),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMiniStat(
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
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: kFieldBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white54, size: 12),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white54,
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
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Personal & Contact Details (5 rows, matches DriverProfilePage.jsx) ----------------
  Widget _buildPersonalContactCard() {
    return Obx(
      () => _buildDetailsCard([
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
  Widget _buildDutyLicensingCard() {
    return Obx(
      () => _buildDetailsCard([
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

  Widget _buildDetailsCard(List<_DetailRowData> rows) {
    return Container(
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            _buildDetailRow(rows[i]),
            if (i < rows.length - 1) _buildDivider(),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(_DetailRowData row) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: kFieldBg,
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
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  row.value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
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
  Widget _buildAccountCard() {
    return Container(
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        children: [
          _buildActionRow(
            icon: Icons.manage_accounts_outlined,
            title: 'profile_settings'.tr,
            subtitle: 'edit_photo_contact_info'.tr,
            onTap: controller.onOpenSettings,
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Icons.lock_outline_rounded,
            title: 'security_password'.tr,
            subtitle: 'change_login_credentials'.tr,
            onTap: controller.onSecurityTap,
          ),
          _buildDivider(),
          _buildActionRow(
            icon: Icons.notifications_none_rounded,
            title: 'alert_preferences'.tr,
            subtitle: 'shift_notification_alerts'.tr,
            onTap: controller.onNotificationPreferencesTap,
          ),
        ],
      ),
    );
  }

  // ---------------- Support card ----------------
  Widget _buildSupportCard() {
    return Container(
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        children: [
          _buildActionRow(
            icon: Icons.help_outline_rounded,
            title: 'help_support'.tr,
            subtitle: 'faqs_contact_dispatch'.tr,
            onTap: controller.onHelpSupportTap,
          ),
          _buildDivider(),
          _buildActionRow(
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
                color: kFieldBg,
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
                    style: const TextStyle(
                      color: Colors.white,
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
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white38,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 14),
      color: kBorder,
    );
  }

  // ---------------- Logout Button ----------------
  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: controller.confirmLogout,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF2B171D),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFEF4444).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.logout_rounded,
              color: Color(0xFFFF6B6B),
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              'logout_driver_portal'.tr,
              style: const TextStyle(
                color: Color(0xFFFF6B6B),
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white54,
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
