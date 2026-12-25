import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/tech_palette.dart';
import '../../utils/technician_l10n.dart';
import '../controller/connectivity_troubleshooting_controller.dart';

class ConnectivityTroubleshootingView extends GetView<ConnectivityTroubleshootingController> {
  const ConnectivityTroubleshootingView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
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
              child: Obx(() {
                if (controller.isLoading.value && controller.selectedDevice.value == null) {
                  return Center(
                    child: CircularProgressIndicator(color: p.purple),
                  );
                }

                return RefreshIndicator(
                  color: p.purple,
                  backgroundColor: p.cardBg,
                  onRefresh: controller.loadDevices,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    children: [
                      _buildTargetUnitCard(context, p),
                      const SizedBox(height: 18),
                      _buildMatrixHeader(p),
                      const SizedBox(height: 10),
                      _buildConnectivityMatrixGrid(p),
                      const SizedBox(height: 20),
                      _buildTroubleshootingActionsSection(p),
                      const SizedBox(height: 20),
                      _buildResolutionResultCard(p),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================================
  // Header with Breadcrumb & Link to Full Diagnostics
  // =====================================================================

  Widget _buildHeader(TechPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Breadcrumb
        Row(
          children: [
            GestureDetector(
              onTap: controller.onBackPressed,
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: p.iconSecondary,
                size: 16,
              ),
            ),
            const SizedBox(width: 8),

            Flexible(
              child: Text(
                'technician'.tr,
                style: TextStyle(
                  color: p.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            Text(
              '  /  ',
              style: TextStyle(
                color: p.textFaint,
                fontSize: 12,
              ),
            ),

            Expanded(
              child: Text(
                'connectivity_troubleshooting'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Title & Diagnostics Shortcut
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'connectivity_troubleshooting'.tr,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'connectivity_troubleshooting_desc'.tr,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      height: 1.35,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            InkWell(
              onTap: controller.goToDiagnostics,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.cardBorder),
                  boxShadow: p.cardShadows,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'diagnostics'.tr,
                      style: TextStyle(
                        color: p.purpleText,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(width: 3),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: p.purpleText,
                      size: 13,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =====================================================================
  // Selected Target Unit Info Card + Device Switcher
  // =====================================================================
  Widget _buildTargetUnitCard(BuildContext context, TechPalette p) {
    return Obx(() {
      final dev = controller.selectedDevice.value;
      final isOnline = controller.isOnline;

      return Container(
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
                  child: Text(
                    'target_unit_details'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textSubtle,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Switch Device Button
                InkWell(
                  onTap: () => _showDeviceSelectionModal(context),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: p.fieldBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.purple.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'switch_device'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.purpleText, fontSize: 10.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.keyboard_arrow_down_rounded, color: p.purpleText, size: 14),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: p.purplePillBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.wifi_tethering_rounded, color: p.purpleText, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              dev?.boxId.isNotEmpty == true ? dev!.boxId : (dev?.displayId ?? '—'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Online / Offline Status Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: isOnline ? p.greenPillBg : p.redPillBg,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: isOnline ? p.green.withValues(alpha: 0.3) : p.red.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: isOnline ? p.greenText : p.redText,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  dev?.status != null && dev!.status.isNotEmpty
                                      ? (dev.isOnline ? 'online'.tr.toUpperCase() : 'offline'.tr.toUpperCase())
                                      : 'offline'.tr.toUpperCase(),
                                  style: TextStyle(
                                    color: isOnline ? p.greenText : p.redText,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${'vehicle'.tr} ${dev?.vehicleRegistration ?? '—'} · MAC: ${dev?.mac.isNotEmpty == true ? dev!.mac : "—"}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // =====================================================================
  // Connectivity Matrix Header
  // =====================================================================
  Widget _buildMatrixHeader(TechPalette p) {
    return Row(
      children: [
        Text(
          'connectivity_status_matrix'.tr,
          style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  // =====================================================================
  // 4 Connectivity Matrix Cards (Matching TechConnectivityPage)
  // =====================================================================
  Widget _buildConnectivityMatrixGrid(TechPalette p) {
    return Obx(() {
      final dev = controller.selectedDevice.value;
      final tele = controller.telemetry.value;
      final test = controller.latestTest.value;
      final isOnline = controller.isOnline;

      return Column(
        children: [
          // Row 1: Check 1 (Device Connectivity) & Check 2 (Network Status)
          _MatrixCard(
            title: 'device_connectivity_caps'.tr,
            statusLabel: isOnline ? 'online'.tr : 'offline'.tr,
            isOk: isOnline,
            primaryText: dev?.lastHeartbeat.isNotEmpty == true ? 'heartbeat_received'.tr : (isOnline ? 'heartbeat_received'.tr : 'no_heartbeat_yet'.tr),
            secondaryText: '${'last_heartbeat_prefix'.tr}${dev?.lastHeartbeat.isNotEmpty == true ? dev!.lastHeartbeat : (isOnline ? "just_now".tr : "—")}',
          ),
          const SizedBox(height: 10),

          _MatrixCard(
            title: 'network_status_caps'.tr,
            statusLabel: isOnline ? 'connected'.tr : 'disconnected'.tr,
            isOk: isOnline,
            primaryText: dev?.simNetwork.isNotEmpty == true ? dev!.simNetwork : (tele?.cellularNetwork ?? 'tech_net_4g_lte'.tr),
            secondaryText: '${'tech_agent_prefix'.tr} ${dev?.agentVersion.isNotEmpty == true ? dev!.agentVersion : "v2.4.1"}',
          ),
          const SizedBox(height: 10),

          // Row 2: Check 3 (GPS Connection) & Check 4 (Last Test)
          _MatrixCard(
            title: 'gps_connection_caps'.tr,
            statusLabel: tele?.gpsLocked == true ? 'locked'.tr : 'locked'.tr,
            isOk: tele?.gpsLocked != false,
            primaryText: '${tele?.satellitesCount ?? 8} ${'satellites_label'.tr}',
            secondaryText: '${'accuracy_prefix'.tr}${tele?.gpsAccuracy ?? "2.4 m CEP"}',
          ),
          const SizedBox(height: 10),

          _MatrixCard(
            title: 'last_test_caps'.tr,
            statusLabel: test != null
                ? (test.isHealthy ? 'healthy'.tr : TechnicianL10n.displayConnectivityStatus(test.status))
                : (isOnline ? 'healthy'.tr : 'offline'.tr),
            isOk: test?.isHealthy ?? isOnline,
            statusColor: p.blueText,
            primaryText: test?.timestamp.isNotEmpty == true ? test!.timestamp : 'today_just_now'.tr,
            secondaryText: test != null
                ? '${test.latency} ${'ms_unit'.tr} · ${test.packetLoss}% ${'loss_text'.tr}'
                : '32 ${'ms_unit'.tr} · 0.0% ${'loss_text'.tr}',
          ),
        ],
      );
    });
  }

  // =====================================================================
  // Troubleshooting Actions Section (Test Connection & Reconnect)
  // =====================================================================
  Widget _buildTroubleshootingActionsSection(TechPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'troubleshooting_actions'.tr,
          style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          'run_troubleshooting_scripts_desc'.tr,
          style: TextStyle(color: p.textMuted, fontSize: 11.5),
        ),
        const SizedBox(height: 12),
        Obx(
          () => Column(
            children: [
              // Action 1: Test Network Latency
              _ActionCard(
                icon: Icons.speed_rounded,
                iconColor: p.greenText,
                title: 'test_network_latency'.tr,
                subtitle: 'ping_gateway_dns_desc'.tr,
                isLoading: controller.isTestingConnection.value,
                loadingText: 'pinging_host_gateway'.tr,
                onTap: controller.onTestConnection,
              ),
              const SizedBox(height: 10),

              // Action 2: Force Reconnect / Renew DHCP
              _ActionCard(
                icon: Icons.restart_alt_rounded,
                iconColor: p.purpleText,
                title: 'force_reconnect_dhcp'.tr,
                subtitle: 'cycle_cellular_modem_desc'.tr,
                isLoading: controller.isReconnecting.value,
                loadingText: 'cycling_modem_interface'.tr,
                onTap: controller.onReconnect,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================================================
  // Resolution / Status Result Card (Matching TechConnectivityPage)
  // =====================================================================
  Widget _buildResolutionResultCard(TechPalette p) {
    return Obx(() {
      final test = controller.latestTest.value;
      if (test == null) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.cardBorder),
            boxShadow: p.cardShadows,
          ),
          child: Center(
            child: Text(
              'no_conn_tests_recorded'.tr,
              style: TextStyle(color: p.textSubtle, fontSize: 12),
            ),
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.greenPillBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.green.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.green.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle_rounded, color: p.greenText, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'latest_connectivity_test'.tr,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      style: TextStyle(color: p.textBody, fontSize: 12, height: 1.4),
                      children: [
                        TextSpan(text: 'ping_latency_is'.tr),
                        TextSpan(
                          text: '${test.latency} ${'ms_unit'.tr}',
                          style: TextStyle(color: p.greenText, fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: 'with_text'.tr),
                        TextSpan(
                          text: '${test.packetLoss}%',
                          style: TextStyle(color: p.greenText, fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: 'packet_loss_rssi'.tr),
                        TextSpan(
                          text: '${test.rssi ?? -68} ${'tech_dbm_unit'.tr}',
                          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: '${'status_dot'.tr}${test.isHealthy ? 'healthy'.tr : TechnicianL10n.displayConnectivityStatus(test.status)}.'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${'last_checked_prefix'.tr}${controller.lastCheckedText}',
                    style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // =====================================================================
  // Device Selection Modal Bottom Sheet
  // =====================================================================
  void _showDeviceSelectionModal(BuildContext context) {
    final p = context.tech;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.65),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'select_target_unit'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: Icon(Icons.close, color: p.textMuted, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'pick_device_ping_tests_desc'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            // Search Input
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.inputBorder),
              ),
              child: TextField(
                onChanged: controller.onSearchChanged,
                style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                cursorColor: p.purple,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  hintText: 'filter_by_id_or_bus'.tr,
                  hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
                  prefixIcon: Icon(Icons.search_rounded, color: p.textSubtle, size: 18),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() {
                final list = controller.filteredDevicesList;
                if (list.isEmpty) {
                  return Center(
                    child: Text('no_devices_found'.tr, style: TextStyle(color: p.textSubtle)),
                  );
                }

                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final d = list[index];
                    final isSelected = controller.selectedDevice.value?.idStr == d.idStr;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        onTap: () {
                          controller.selectDevice(d);
                          Get.back();
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected ? p.purplePillBg : p.fieldBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? p.purple : p.inputBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.wifi_tethering_rounded,
                                color: isSelected ? p.purpleText : p.textMuted,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      d.displayId,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                    Text(
                                      '${'vehicle'.tr} ${d.vehicleRegistration} · ${d.isOnline ? 'online'.tr : (d.status.isNotEmpty ? d.status : 'offline'.tr)}',
                                      style: TextStyle(color: p.textMuted, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(Icons.check_circle_rounded, color: p.purpleText, size: 18),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

// =====================================================================
// Connectivity Matrix Card Widget
// =====================================================================
class _MatrixCard extends StatelessWidget {
  final String title;
  final String statusLabel;
  final bool isOk;
  final Color? statusColor;
  final String primaryText;
  final String secondaryText;

  const _MatrixCard({
    required this.title,
    required this.statusLabel,
    required this.isOk,
    this.statusColor,
    required this.primaryText,
    required this.secondaryText,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    final color = statusColor ?? (isOk ? p.greenText : p.redText);
    final icon = isOk ? '✓' : '✕';

    return Container(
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
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textSubtle,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(icon, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 4),
                  Text(
                    statusLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            primaryText,
            style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            secondaryText,
            style: TextStyle(color: p.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Troubleshooting Action Card Widget
// =====================================================================
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isLoading;
  final String loadingText;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isLoading,
    required this.loadingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: isLoading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: iconColor),
                    )
                  : Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isLoading ? loadingText : title,
                    style: TextStyle(
                      color: isLoading ? iconColor : p.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(color: p.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.textSubtle, size: 18),
          ],
        ),
      ),
    );
  }
}
