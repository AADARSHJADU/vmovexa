import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../../utils/tech_palette.dart';
import '../../utils/technician_l10n.dart';
import '../controllers/hardware_config_controller.dart';

/// Shown when the technician taps "Save Config" / "Save Configuration" on
/// the Hardware Configuration screen — a final read-only review before the
/// settings are actually persisted. Shares `HardwareConfigController`.
class ReviewAndSaveConfigView extends GetView<HardwareConfigController> {
  const ReviewAndSaveConfigView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: _buildHeader(p),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _buildDeviceSummaryCard(p),
                  const SizedBox(height: 14),
                  _buildSectionCard(
                    p: p,
                    icon: Icons.directions_bus_filled_outlined,
                    title: 'assigned_vehicle_section'.tr,
                    tabIndexToEdit: null,
                    child: Obx(
                          () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kv(p, 'vehicle'.tr, controller.assignedVehicle.value),
                          _kv(p, 'organization'.tr, controller.organizationFleet.value),
                          _kv(p, 'depot'.tr, controller.depotLocation.value),
                          _kv(p, 'installation_position'.tr, controller.installationPosition.value),
                          _kv(p, 'power_source'.tr, controller.vehiclePowerSource.value),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildSectionCard(
                    p: p,
                    icon: Icons.tv_outlined,
                    title: 'display_settings_section'.tr,
                    tabIndexToEdit: 0,
                    child: Obx(
                          () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kv(p, 'screen_brightness_label'.tr, '${controller.screenBrightness.value.round()}%'),
                          _kv(p, 'screen_timeout_label'.tr, TechnicianL10n.displayHardwareOption(controller.screenTimeout.value)),
                          _kv(p, 'auto_brightness_label'.tr, controller.autoBrightness.value ? 'enabled_status'.tr : 'disabled_status'.tr),
                          _kv(p, 'screen_orientation_label'.tr, TechnicianL10n.displayHardwareOption(controller.screenOrientation.value)),
                          _kv(p, 'display_mode_label'.tr, TechnicianL10n.displayHardwareOption(controller.displayMode.value)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildSectionCard(
                    p: p,
                    icon: Icons.wifi,
                    title: 'network_settings_section'.tr,
                    tabIndexToEdit: 1,
                    child: Obx(
                          () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kv(p, 'connection_type_label'.tr, TechnicianL10n.displayHardwareOption(controller.connectionType.value)),
                          _kv(p, 'ssid_label'.tr, controller.wifiSsid.value),
                          _kv(p, 'ip_config_label'.tr, 'DHCP'),
                          _kv(p, 'ip_address'.tr, controller.ipAddress.value),
                          _kvSignal(p, 'signal_strength_label'.tr, controller.signalStrengthPercent.value),
                          _kv(p, 'proxy_label'.tr, controller.useProxy.value ? 'enabled_status'.tr : 'disabled_status'.tr),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildSectionCard(
                    p: p,
                    icon: Icons.settings_outlined,
                    title: 'system_settings_section'.tr,
                    tabIndexToEdit: 2,
                    child: Obx(
                          () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kv(p, 'device_datetime_label'.tr, controller.deviceDateTime.value),
                          _kv(p, 'timezone_label'.tr, controller.timeZoneLabel.value),
                          _kv(p, 'auto_time_sync_label'.tr, controller.autoTimeSync.value ? 'enabled_status'.tr : 'disabled_status'.tr),
                          _kv(p, 'firmware_version_label'.tr, controller.firmwareVersion.value),
                          _kv(p, 'edge_agent_version_label'.tr, controller.edgeAgentVersion.value),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildSectionCard(
                    p: p,
                    icon: Icons.volume_up_outlined,
                    title: 'audio_settings_section'.tr,
                    tabIndexToEdit: 0,
                    child: Obx(
                          () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kv(p, 'volume_level_label'.tr, '${controller.volumeLevel.value.round()}%'),
                          _kv(p, 'mute_label'.tr, controller.isMuted.value ? 'enabled_status'.tr : 'disabled_status'.tr),
                          _kv(p, 'audio_output_label'.tr, TechnicianL10n.displayHardwareOption(controller.audioOutput.value)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildSectionCard(
                    p: p,
                    icon: Icons.bolt_outlined,
                    title: 'power_settings_section'.tr,
                    tabIndexToEdit: 0,
                    child: Obx(
                          () => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _kv(p, 'power_mode_label'.tr, TechnicianL10n.displayHardwareOption(controller.powerMode.value)),
                          _kv(p, 'auto_power_on_label'.tr, TechnicianL10n.formatTime12Text(controller.autoPowerOn.value)),
                          _kv(p, 'auto_power_off_label'.tr, TechnicianL10n.formatTime12Text(controller.autoPowerOff.value)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildFooter(p),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader(TechPalette p) {
    return Row(
      children: [
        GestureDetector(
          onTap: controller.onBackPressed,
          child: Icon(Icons.arrow_back, color: p.iconPrimary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('review_and_save_title'.tr, style: TextStyle(color: p.textPrimary, fontSize: 16.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(
                'review_and_save_subtitle'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 11.5),
              ),
            ],
          ),
        ),
        Obx(
              () => GestureDetector(
            onTap: controller.isSaving.value ? null : controller.onConfirmSaveConfig,
            child: Column(
              children: [
                Icon(Icons.save_outlined, color: p.indigoText, size: 20),
                const SizedBox(height: 2),
                Text('save_config_action'.tr, style: TextStyle(color: p.indigoText, fontSize: 10, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Device summary strip ----------------
  Widget _buildDeviceSummaryCard(TechPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: p.indigoPillBg, borderRadius: BorderRadius.circular(9)),
            child: Icon(Icons.desktop_windows_outlined, color: p.indigoText, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Obx(
                  () => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${'device_colon'.tr} ${controller.deviceId.value}',
                      style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text('${controller.vehicleNumber.value} · ${controller.depotLocation.value}',
                      style: TextStyle(color: p.textSubtle, fontSize: 10.5)),
                ],
              ),
            ),
          ),
          Obx(
                () => Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: controller.isDeviceOnline.value ? p.greenText : p.redText,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  controller.isDeviceOnline.value ? 'online'.tr : 'offline'.tr,
                  style: TextStyle(
                    color: controller.isDeviceOnline.value ? p.greenText : p.redText,
                    fontSize: 11,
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

  // ---------------- Shared section card with Edit link ----------------
  Widget _buildSectionCard({
    required TechPalette p,
    required IconData icon,
    required String title,
    required int? tabIndexToEdit,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(icon, color: p.indigoText, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              if (tabIndexToEdit != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => controller.onEditSection(tabIndexToEdit),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'edit'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.indigoText, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 3),
                      Icon(Icons.edit_outlined, color: p.indigoText, size: 13),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _kv(TechPalette p, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textMuted, fontSize: 11.5),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kvSignal(TechPalette p, String label, int percent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(color: p.textMuted, fontSize: 11.5))),
          Icon(Icons.signal_cellular_alt, color: p.greenText, size: 13),
          const SizedBox(width: 4),
          Text('${'good_signal'.tr} ($percent%)',
              style: TextStyle(color: p.greenText, fontSize: 11.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ---------------- Footer (Back + Save Configuration + info note) ----------------
  Widget _buildFooter(TechPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: controller.onBackPressed,
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.indigo.withValues(alpha: 0.4)),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    children: [
                      Icon(Icons.chevron_left, color: p.indigoText, size: 18),
                      Text(
                        'back'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.indigoText, fontSize: 13.5, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Obx(
                      () => GestureDetector(
                    onTap: controller.isSaving.value ? null : controller.onConfirmSaveConfig,
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: controller.isSaving.value
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4),
                      )
                          : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.save_outlined, color: Colors.white, size: 17),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'save_configuration'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.info_outline, color: p.textSubtle, size: 13),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'review_and_save_subtitle'.tr,
                  style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}