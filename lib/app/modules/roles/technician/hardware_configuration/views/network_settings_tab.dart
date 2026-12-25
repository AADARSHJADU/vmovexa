import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/tech_palette.dart';
import '../../utils/technician_l10n.dart';
import '../controllers/hardware_config_controller.dart';
import 'shared_widgets.dart';

class NetworkSettingsTab extends GetView<HardwareConfigController> {
  const NetworkSettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        _buildCurrentNetworkStatusCard(p),
        const SizedBox(height: 16),
        _buildPrivacyProxyCard(p),
      ],
    );
  }

  // ---------------- Current Network Status Card ----------------
  Widget _buildCurrentNetworkStatusCard(TechPalette p) {
    return Obx(() {
      final dev = controller.selectedDevice.value;
      final isOnline = dev?.isOnline ?? true;
      final badgeColor = isOnline ? p.greenText : p.redText;

      return SectionCard(
        icon: Icons.wifi,
        title: 'current_net_status'.tr,
        trailingBadge: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: (isOnline ? p.green : p.red).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: (isOnline ? p.green : p.red).withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: badgeColor,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                isOnline ? 'connected_status'.tr : 'disconnected_status'.tr,
                style: TextStyle(
                  color: badgeColor,
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'current_net_desc'.tr,
              style: TextStyle(color: p.textSubtle, fontSize: 11),
            ),
            const SizedBox(height: 14),

            // 4 Telemetry Pills
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.inputBorder),
              ),
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 2.3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _telemetryItem(
                    p,
                    'connection_type_label'.tr,
                    TechnicianL10n.displayHardwareOption(controller.networkType.value),
                    p.textPrimary,
                  ),
                  _telemetryItem(
                    p,
                    'ssid_network_label'.tr,
                    controller.ssidCtrl.text.isNotEmpty
                        ? controller.ssidCtrl.text
                        : (dev?.simNetwork ?? '—'),
                    p.textPrimary,
                  ),
                  _telemetryItem(
                    p,
                    'local_ip_label'.tr,
                    controller.ipAddress.value.isNotEmpty
                        ? controller.ipAddress.value
                        : ((dev != null && dev.ipAddress.isNotEmpty) ? dev.ipAddress : '—'),
                    p.blueText,
                  ),
                  _telemetryItem(
                    p,
                    'sim_network_label'.tr,
                    dev?.simNetwork ?? '—',
                    p.greenText,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Network Interface Dropdown
            SettingDropdownRow(
              icon: Icons.settings_ethernet,
              label: 'net_interface'.tr,
              value: controller.networkType.value,
              items: controller.networkTypeOptions,
              labelBuilder: TechnicianL10n.displayHardwareOption,
              onChanged: controller.setNetworkType,
            ),
            const SizedBox(height: 14),

            // Wi-Fi SSID input
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'wifi_ssid_label'.tr,
                  style: TextStyle(color: p.textBody, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.inputBorder),
                  ),
                  child: TextField(
                    controller: controller.ssidCtrl,
                    style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      hintText: 'enter_wifi_ssid'.tr,
                      hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _telemetryItem(TechPalette p, String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label, style: TextStyle(color: p.textSubtle, fontSize: 10.5)),
        const SizedBox(height: 2),
        Text(
          value.isNotEmpty ? value : '—',
          style: TextStyle(color: valueColor, fontSize: 12, fontWeight: FontWeight.w700),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ---------------- Privacy & Enterprise Proxy Card ----------------
  Widget _buildPrivacyProxyCard(TechPalette p) {
    return Obx(
      () => SectionCard(
        icon: Icons.shield_outlined,
        title: 'proxy_vpn_settings'.tr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'proxy_vpn_desc'.tr,
              style: TextStyle(color: p.textSubtle, fontSize: 11),
            ),
            const SizedBox(height: 14),
            SettingToggleRow(
              icon: Icons.vpn_lock_outlined,
              label: 'enable_peer_proxy'.tr,
              subtitle: 'vpn_tunnel_desc'.tr,
              value: controller.peerProxy.value,
              onChanged: controller.togglePeerProxy,
            ),
            if (controller.peerProxy.value) ...[
              const SizedBox(height: 14),
              SettingDropdownRow(
                icon: Icons.alt_route,
                label: 'proxy_protocol'.tr,
                value: controller.proxyType.value,
                items: controller.proxyTypeOptions,
                onChanged: controller.setProxyType,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildTextInput(
                      p: p,
                      label: 'proxy_host'.tr,
                      hint: 'proxy_host_hint'.tr,
                      controller: controller.proxyHostCtrl,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 1,
                    child: _buildTextInput(
                      p: p,
                      label: 'proxy_port'.tr,
                      hint: '8080',
                      controller: controller.proxyPortCtrl,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTextInput({
    required TechPalette p,
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: p.textBody, fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: p.fieldBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.inputBorder),
          ),
          child: TextField(
            controller: controller,
            style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              hintText: hint,
              hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }
}
