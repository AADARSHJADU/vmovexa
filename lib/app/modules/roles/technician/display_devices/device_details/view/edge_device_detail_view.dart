import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/edge_device_model.dart';
import '../../../utils/tech_palette.dart';
import '../../../utils/technician_l10n.dart';
import '../controller/edge_device_detail_controller.dart';

class EdgeDeviceDetailView extends GetView<EdgeDeviceDetailController> {
  const EdgeDeviceDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bgAlt,
      appBar: AppBar(
        backgroundColor: p.navBg,
        foregroundColor: p.textPrimary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.iconPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Obx(() {
          final dev = controller.device.value;
          return Text(
            dev != null ? (dev.boxId.isNotEmpty ? dev.boxId : dev.displayId) : 'device_details_title'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
          );
        }),
        actions: [
          Obx(
            () => IconButton(
              tooltip: 'refresh'.tr,
              icon: controller.isRefreshing.value
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: p.iconSecondary),
                    )
                  : Icon(Icons.refresh_rounded, color: p.iconSecondary),
              onPressed: controller.onRefresh,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.device.value == null) {
            return Center(
              child: CircularProgressIndicator(color: p.indigo),
            );
          }

          final dev = controller.device.value;
          if (dev == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline_rounded, color: p.redText, size: 46),
                    const SizedBox(height: 12),
                    Text(
                      controller.errorMessage.value ?? 'device_not_found'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.redText, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.fieldBg,
                        foregroundColor: p.textPrimary,
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 16),
                      label: Text('back_to_devices'.tr),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: p.indigo,
            backgroundColor: p.cardBg,
            onRefresh: controller.onRefresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                _buildHeaderCard(context, p, dev),
                const SizedBox(height: 16),
                _buildTelemetrySection(p, dev),
                const SizedBox(height: 16),
                _buildDeviceLogsSection(p),
                const SizedBox(height: 16),
                _buildAttachedDisplaysCard(p, dev),
                const SizedBox(height: 16),
                _buildHardwareParamsCard(p, dev),
                const SizedBox(height: 16),
                _buildVehicleBindingCard(p, dev),
                const SizedBox(height: 16),
                _buildAuditHistoryCard(p, dev),
              ],
            ),
          );
        }),
      ),
    );
  }

  // 1. Header Card + Action Buttons (matching EdgeDeviceDetailsPage.jsx)
  Widget _buildHeaderCard(BuildContext context, TechPalette p, EdgeDeviceModel dev) {
    final isOnline = dev.isOnline;
    final isWarn = dev.status.toLowerCase().contains('warn');
    final isActive = dev.isActive;
    final statusColor = isOnline
        ? p.greenText
        : (isWarn ? p.amberText : p.redText);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.blue.withValues(alpha: 0.35)),
                ),
                child: Icon(Icons.memory_rounded, color: p.blueText, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dev.boxId.isNotEmpty ? dev.boxId : dev.displayId,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${'tech_mac_prefix'.tr}: ${dev.mac.isNotEmpty ? dev.mac : '—'}${dev.agentVersion.isNotEmpty ? ' · ${dev.agentVersion}' : ''}${dev.organizationName.isNotEmpty ? ' · ${dev.organizationName}' : ''}',
                      style: TextStyle(color: p.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 6, height: 6, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Text(
                      dev.status.isNotEmpty ? dev.status : 'offline',
                      style: TextStyle(color: statusColor, fontSize: 10.5, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive ? p.bluePillBg : p.subtleOverlay,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive ? p.blue.withValues(alpha: 0.4) : p.subtleBorder,
                  ),
                ),
                child: Text(
                  isActive ? 'active'.tr : 'inactive'.tr,
                  style: TextStyle(
                    color: isActive ? p.blueText : p.textSecondary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Action Buttons Row (Export Excel, Edit, Reboot, Toggle Active, Delete)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Obx(
                () => ElevatedButton.icon(
                  onPressed: controller.isExporting.value ? null : controller.handleExportReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: controller.isExporting.value
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.download_rounded, size: 15),
                  label: Text(
                    controller.isExporting.value ? 'exporting_text'.tr : 'export_excel_btn'.tr,
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: controller.handleEdit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: Text('edit_edge_device'.tr, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
              ),
              ElevatedButton.icon(
                onPressed: () => controller.handleReboot(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.fieldBg,
                  foregroundColor: p.textPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: p.borderStrong),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.power_settings_new_rounded, size: 15),
                label: Text('reboot_edge_device'.tr, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
              ),
              OutlinedButton(
                onPressed: controller.handleToggleActive,
                style: OutlinedButton.styleFrom(
                  foregroundColor: isActive ? p.amberText : p.greenText,
                  side: BorderSide(
                    color: (isActive ? p.amber : p.green).withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  isActive ? 'deactivate_device'.tr : 'activate_device'.tr,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: () => controller.handleDelete(context),
                tooltip: 'delete_edge_device'.tr,
                style: IconButton.styleFrom(
                  backgroundColor: p.redPillBg,
                  foregroundColor: p.redText,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: p.red.withValues(alpha: 0.35)),
                  ),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Live Telemetry & Health (4 KPI Cards matching EdgeDeviceDetailsPage.jsx)
  Widget _buildTelemetrySection(TechPalette p, EdgeDeviceModel dev) {
    final tele = dev.telemetry;
    final lastTs = (tele?.lastHeartbeat.isNotEmpty == true)
        ? _formatDateTime(tele!.lastHeartbeat)
        : (dev.lastMqttPingAt.isNotEmpty
            ? _formatDateTime(dev.lastMqttPingAt)
            : (dev.lastHeartbeat.isNotEmpty ? _formatDateTime(dev.lastHeartbeat) : '—'));
    final cpuNum = double.tryParse((tele?.cpuUsage ?? '').replaceAll('%', '').trim()) ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'live_telemetry_title'.tr.toUpperCase(),
                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
            ),
            Text(
              '${'last_telemetry_label'.tr} $lastTs',
              style: TextStyle(color: p.textMuted, fontSize: 10, fontFamily: 'monospace'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            _buildTelemetryCard(
              p: p,
              title: 'soc_temp_label'.tr,
              badge: (tele != null && tele.socTemp != '—') ? 'optimal_label'.tr : 'no_data_badge'.tr,
              badgeColor: (tele != null && tele.socTemp != '—') ? p.greenText : p.textMuted,
              value: tele?.socTemp ?? '—',
              subtitle: 'thermal_zone_label'.tr,
              valueColor: p.textPrimary,
            ),
            _buildTelemetryCard(
              p: p,
              title: 'cpu_load_label'.tr,
              badge: 'tech_hw_8core_arm'.tr,
              badgeColor: p.blueText,
              value: tele?.cpuUsage ?? '—',
              subtitle: '4x Cortex-A76 + 4x A55',
              valueColor: p.blueText,
              progress: (cpuNum / 100).clamp(0.0, 1.0),
            ),
            _buildTelemetryCard(
              p: p,
              title: 'ram_storage_label'.tr,
              badge: 'tech_hw_emmc_32gb'.tr,
              badgeColor: p.purpleText,
              value: tele?.ramUsage ?? '—',
              subtitle: (tele != null && tele.storageFree != '—') ? '${tele.storageFree} ${'flash_free_label'.tr}' : '—',
              valueColor: p.purpleText,
            ),
            _buildTelemetryCard(
              p: p,
              title: 'gps_radio_label'.tr,
              badge: tele?.gpsLocked == true ? 'gps_locked_badge'.tr : 'gps_acquiring_badge'.tr,
              badgeColor: tele?.gpsLocked == true ? p.greenText : p.amberText,
              value: tele?.satellitesCount != null ? '${tele!.satellitesCount}' : '—',
              subtitle: '${'signal_colon_label'.tr} ${tele?.signalDbm != null ? '${tele!.signalDbm} ${'tech_dbm_unit'.tr}' : '—'}',
              valueColor: p.textPrimary,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTelemetryCard({
    required TechPalette p,
    required String title,
    required String badge,
    required Color badgeColor,
    required String value,
    required String subtitle,
    required Color valueColor,
    double? progress,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.1),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge,
                  style: TextStyle(color: badgeColor, fontSize: 8.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(color: valueColor, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'monospace'),
          ),
          if (progress != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: p.elevatedBg,
                valueColor: AlwaysStoppedAnimation(p.blue),
              ),
            ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textMuted, fontSize: 10),
          ),
        ],
      ),
    );
  }

  // 3. Device Report Logs Card (GET /edge-devices/:id/report/logs)
  Widget _buildDeviceLogsSection(TechPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, color: p.greenText, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'device_logs_title'.tr,
                      style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'device_logs_desc'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              Obx(
                () => TextButton(
                  onPressed: controller.isLogsLoading.value ? null : () => controller.fetchDeviceLogs(),
                  style: TextButton.styleFrom(
                    backgroundColor: p.fieldBg,
                    foregroundColor: p.textPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('refresh_logs_btn'.tr, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Obx(() {
            if (controller.isLogsLoading.value && controller.deviceLogs.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: p.greenText)),
              );
            }
            if (controller.deviceLogs.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: Text(
                    'no_device_logs'.tr,
                    style: TextStyle(color: p.textMuted, fontSize: 12),
                  ),
                ),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.deviceLogs.length > 25 ? 25 : controller.deviceLogs.length,
              separatorBuilder: (_, _) => Divider(color: p.divider, height: 14),
              itemBuilder: (_, idx) {
                final log = controller.deviceLogs[idx];
                final eventTitle = (log['event'] ?? 'event_label'.tr).toString().replaceAll('_', ' ');
                final msg = (log['message'] ?? 'device_activity_recorded'.tr).toString();
                final gps = log['gps'] is Map ? log['gps'] as Map : null;
                final tel = log['telemetry'] is Map ? log['telemetry'] as Map : null;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            eventTitle,
                            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          _formatDateTime((log['occurred_at'] ?? '').toString()),
                          style: TextStyle(color: p.textSubtle, fontSize: 10, fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(msg, style: TextStyle(color: p.textBody, fontSize: 11.5)),
                    if (gps != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        '${'gps_label'.tr}: ${gps['lat'] ?? '—'}, ${gps['lng'] ?? '—'}${gps['speed'] != null ? ' · ${gps['speed']} ${'kmh_unit'.tr}' : ''}${gps['satellites'] != null ? ' · ${gps['satellites']} ${'tech_sat_short'.tr}' : ''}',
                        style: TextStyle(color: p.greenText, fontSize: 10, fontFamily: 'monospace'),
                      ),
                    ],
                    if (tel != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${'cpu_label'.tr} ${tel['cpu_usage'] ?? '—'} · ${'ram_label'.tr} ${tel['ram_usage'] ?? '—'} · ${tel['soc_temp'] ?? '—'}',
                        style: TextStyle(color: p.textMuted, fontSize: 10, fontFamily: 'monospace'),
                      ),
                    ],
                  ],
                );
              },
            );
          }),
        ],
      ),
    );
  }

  // 4. Attached HDMI Bus Displays Card
  Widget _buildAttachedDisplaysCard(TechPalette p, EdgeDeviceModel dev) {
    final displays = dev.displays;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.tv_rounded, color: p.blueText, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${'hdmi_displays_title'.tr} (${displays.length})',
                  style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (displays.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.bgAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Column(
                children: [
                  Icon(Icons.tv_off_rounded, color: p.textFaint, size: 28),
                  const SizedBox(height: 6),
                  Text(
                    'no_hdmi_displays'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: p.textBody, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displays.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, idx) {
                final disp = displays[idx];
                final isAct = disp.status.toLowerCase() == 'active';
                return Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            disp.name.isNotEmpty ? disp.name : '${'screen_label'.tr} ${idx + 1}',
                            style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: isAct ? p.greenPillBg : p.subtleOverlay,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              disp.status,
                              style: TextStyle(
                                color: isAct ? p.greenText : p.textSecondary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${disp.code.isNotEmpty ? disp.code : '—'} · ${disp.type.isNotEmpty ? disp.type.replaceAll('_', ' ') : 'tech_display_word'.tr} · ${disp.resolution.isNotEmpty ? disp.resolution : '—'}${disp.size.isNotEmpty ? ' (${disp.size})' : ''} · ${disp.port.isNotEmpty ? disp.port : 'HDMI ${idx + 1}'}',
                        style: TextStyle(color: p.textMuted, fontSize: 11, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // 5. Hardware & System Parameters
  Widget _buildHardwareParamsCard(TechPalette p, EdgeDeviceModel dev) {
    return _buildKeyValueCard(
      p: p,
      title: 'hw_sys_params_title'.tr,
      icon: Icons.developer_board_rounded,
      rows: [
        ('soc_box_id_label'.tr, dev.boxId.isNotEmpty ? dev.boxId : dev.idStr),
        ('mac_address'.tr, dev.mac.isNotEmpty ? dev.mac : '—'),
        ('agent_version'.tr, dev.agentVersion.isNotEmpty ? dev.agentVersion : '—'),
        ('sim_network'.tr, dev.simNetwork.isNotEmpty ? dev.simNetwork : '—'),
        ('last_telemetry_ping_label'.tr, _formatDateTime(dev.lastMqttPingAt.isNotEmpty ? dev.lastMqttPingAt : dev.lastHeartbeat)),
        ('config_updated_at_label'.tr, _formatDateTime(dev.configUpdatedAt)),
      ],
    );
  }

  // 6. Vehicle & Organization Binding
  Widget _buildVehicleBindingCard(TechPalette p, EdgeDeviceModel dev) {
    final busLabel = dev.vehicleRegistration != '—' && dev.vehicleRegistration.isNotEmpty
        ? 'tech_bus_reg_numbered'.trParams({'id': dev.vehicleRegistration})
        : (dev.vehicleId != null ? '${'vehicle'.tr} #${dev.vehicleId}' : 'unassigned'.tr);
    final vehSpec = dev.vehicleModel.isNotEmpty
        ? '${dev.vehicleModel}${dev.vehicleVin.isNotEmpty ? ' (${dev.vehicleVin})' : ''}'
        : '—';

    return _buildKeyValueCard(
      p: p,
      title: 'veh_org_binding_title'.tr,
      icon: Icons.directions_bus_rounded,
      rows: [
        ('org_name_label'.tr, dev.organizationName.isNotEmpty ? dev.organizationName : '—'),
        ('org_code_label'.tr, dev.organizationCode.isNotEmpty ? dev.organizationCode : (dev.organizationId != null ? 'ORG #${dev.organizationId}' : '—')),
        ('assigned_bus_no_label'.tr, busLabel),
        ('veh_model_vin_label'.tr, vehSpec),
        ('depot_id_label'.tr, dev.depotName.isNotEmpty && dev.depotName != '—' ? dev.depotName : (dev.depotId != null ? 'depot_numbered'.trParams({'id': '${dev.depotId}'}) : '—')),
      ],
    );
  }

  // 7. Audit Metadata Card
  Widget _buildAuditHistoryCard(TechPalette p, EdgeDeviceModel dev) {
    return _buildKeyValueCard(
      p: p,
      title: 'audit_history_title'.tr,
      icon: Icons.person_outline_rounded,
      rows: [
        ('created_by'.tr, '${dev.createdByName == 'System' ? 'system'.tr : dev.createdByName}${dev.createdByEmail.isNotEmpty ? ' (${dev.createdByEmail})' : ''}'),
        ('created'.tr, _formatDateTime(dev.createdAt)),
        ('updated_by'.tr, dev.updatedByName.isNotEmpty ? '${dev.updatedByName}${dev.updatedByEmail.isNotEmpty ? ' (${dev.updatedByEmail})' : ''}' : '—'),
        ('updated_at_label'.tr, _formatDateTime(dev.updatedAt)),
      ],
    );
  }

  Widget _buildKeyValueCard({
    required TechPalette p,
    required String title,
    required IconData icon,
    required List<(String, String)> rows,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: p.blueText, size: 18),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          ...rows.map((r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(r.$1, style: TextStyle(color: p.textMuted, fontSize: 11.5)),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        r.$2,
                        textAlign: TextAlign.end,
                        style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  String _formatDateTime(String raw) {
    if (raw.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw;
    return TechnicianL10n.formatDateTime(dt, includeSeconds: true);
  }
}
