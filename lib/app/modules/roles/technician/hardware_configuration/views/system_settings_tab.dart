import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/hardware_config_controller.dart';
import '../../utils/tech_palette.dart';
import '../../utils/technician_l10n.dart';
import 'shared_widgets.dart';

class SystemSettingsTab extends GetView<HardwareConfigController> {
  const SystemSettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        _buildDeviceHardwareInfoCard(p),
        const SizedBox(height: 16),
        _buildRemoteDeviceOperationsCard(p),
      ],
    );
  }

  // ---------------- Device Hardware Information Card ----------------
  Widget _buildDeviceHardwareInfoCard(TechPalette p) {
    return Obx(() {
      final dev = controller.selectedDevice.value;

      return SectionCard(
        icon: Icons.memory_outlined,
        title: 'hw_info_title'.tr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'hw_info_desc'.tr,
              style: TextStyle(color: p.textSubtle, fontSize: 11),
            ),
            const SizedBox(height: 14),
            GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 2.1,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _infoTile(p, 'mac_address_label'.tr, (dev != null && dev.mac.isNotEmpty) ? dev.mac : '—', isMonospace: true),
                _infoTile(p, 'box_id_label'.tr, (dev != null && dev.boxId.isNotEmpty) ? dev.boxId : (dev?.id?.toString() ?? '—')),
                _infoTile(
                  p,
                  'status'.tr,
                  TechnicianL10n.displayConnectivityStatus(dev?.status ?? 'offline').toUpperCase(),
                  isStatus: true,
                  status: dev?.status ?? 'offline',
                ),
                _infoTile(
                  p,
                  'edge_agent_engine'.tr,
                  '${(dev != null && dev.agentVersion.isNotEmpty) ? dev.agentVersion : "—"} · ${(dev != null && dev.simNetwork.isNotEmpty) ? dev.simNetwork : "—"}',
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _infoTile(TechPalette p, String label, String value, {bool isMonospace = false, bool isStatus = false, String status = ''}) {
    Color valueColor = p.textPrimary;
    if (isStatus) {
      final st = status.toLowerCase();
      if (st == 'online') {
        valueColor = p.greenText;
      } else if (st == 'warning') {
        valueColor = p.amberText;
      } else {
        valueColor = p.redText;
      }
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: TextStyle(color: p.textSubtle, fontSize: 10)),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              fontFamily: isMonospace ? 'monospace' : null,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ---------------- Remote Device Operations Card ----------------
  Widget _buildRemoteDeviceOperationsCard(TechPalette p) {
    return SectionCard(
      icon: Icons.settings_remote_outlined,
      title: 'remote_ops'.tr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'remote_ops_desc'.tr,
            style: TextStyle(color: p.textSubtle, fontSize: 11),
          ),
          const SizedBox(height: 16),

          // Reboot Button
          Obx(
            () => SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: controller.isRebooting.value ? null : controller.onRebootController,
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.fieldBg,
                  foregroundColor: p.textPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: p.inputBorder),
                  ),
                ),
                icon: controller.isRebooting.value
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(color: p.textPrimary, strokeWidth: 2),
                      )
                    : Icon(Icons.refresh_rounded, size: 18, color: p.iconSecondary),
                label: Text(
                  'reboot_ctrl'.tr,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Factory Reset Button
          Obx(
            () => SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: controller.isResetting.value ? null : controller.onFactoryReset,
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.redPillBg,
                  foregroundColor: p.redText,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: p.red.withValues(alpha: 0.3)),
                  ),
                ),
                icon: controller.isResetting.value
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(color: p.redText, strokeWidth: 2),
                      )
                    : Icon(Icons.warning_amber_rounded, size: 18, color: p.redText),
                label: Text(
                  'factory_reset'.tr,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
