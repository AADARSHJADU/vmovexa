import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../../data/models/gps_device_model.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../controllers/gps_details_controller.dart';

class GpsDetailsView extends GetView<GpsDetailsController> {
  const GpsDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.device.value == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: p.indigo),
                  const SizedBox(height: 12),
                  Text(
                    'loading_edge_details'.tr,
                    style: TextStyle(color: p.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            );
          }

          final d = controller.device.value;
          if (d == null) {
            return _buildNotFoundState(p);
          }

          return Column(
            children: [
              // 1. Top Header Bar
              _buildTopBar(p, d),

              // 2. Scrollable Body
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.fetchDeviceDetails,
                  color: p.indigo,
                  backgroundColor: p.dialogBg,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Quick Action Controls (Admin Panel Parity)
                        _buildActionButtonsStrip(p, d),
                        const SizedBox(height: 16),

                        // 4 Metric Gauges Grid
                        _buildMetricGaugesGrid(p, d),
                        const SizedBox(height: 16),

                        // Compute Unit Specifications Box
                        _buildHardwareSpecsCard(p, d),
                        const SizedBox(height: 16),

                        // Connected GPS Module & Telemetry Feed
                        _buildConnectedGpsCard(p, d),
                        const SizedBox(height: 16),

                        // Organization, Fleet & Vehicle Hierarchy Card
                        _buildOrgAndVehicleCard(p, d),

                        // Notes (if present from API)
                        if (d.notes.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _buildNotesCard(p, d),
                        ],

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // --- 1. Top Header Bar ---
  Widget _buildTopBar(FleetOpPalette p, GpsDeviceModel d) {
    final modelText = d.model.isNotEmpty ? d.model : '—';
    final fwText = d.agentVersion.isNotEmpty ? 'v${d.agentVersion}' : '—';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(color: p.cardBorder, width: 1.2)),
      ),
      child: Row(
        children: [
          const CustomBackButton(),
          const SizedBox(width: 10),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.memory_rounded, color: Colors.white, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        d.displayCode,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusBadge(p, d.status),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${'mac_address_short'.tr} ${d.displayMacOrImei} • ${'make_model_label'.tr}: $modelText • ${'agent_firmware_label'.tr}: $fwText',
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10.5,
                    fontFamily: 'monospace',
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 22),
            onPressed: controller.fetchDeviceDetails,
            tooltip: 'refresh'.tr,
          ),
        ],
      ),
    );
  }

  // --- Action Buttons Strip (Matches Admin Panel GpsDeviceDetailsPage.jsx) ---
  Widget _buildActionButtonsStrip(FleetOpPalette p, GpsDeviceModel d) {
    final isAssigned = d.isAssigned;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        // 1. Assign / Reassign Vehicle (primaryGradient CTA)
        GestureDetector(
          onTap: controller.goToAssign,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.directions_bus_rounded, size: 15, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  isAssigned ? 'reassign_vehicle'.tr : 'assign_to_vehicle'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        // 2. Unassign (when assigned)
        if (isAssigned)
          GestureDetector(
            onTap: controller.handleUnassign,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              decoration: BoxDecoration(
                color: p.amberPillBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.amber.withValues(alpha: 0.45)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.link_off_rounded, size: 15, color: p.amberText),
                  const SizedBox(width: 6),
                  Text(
                    'unassign_btn'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.amberText,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // 3. Delete (when unassigned)
        if (!isAssigned)
          GestureDetector(
            onTap: controller.handleDelete,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              decoration: BoxDecoration(
                color: p.redPillBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.red.withValues(alpha: 0.45)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.delete_outline_rounded, size: 15, color: p.redText),
                  const SizedBox(width: 5),
                  Text(
                    'delete'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.redText,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // --- 2. 4 Metric Gauges Grid ---
  Widget _buildMetricGaugesGrid(FleetOpPalette p, GpsDeviceModel d) {
    final isAssigned = d.isAssigned;
    final busLabel = d.vehicle?.busNumber.isNotEmpty == true
        ? d.vehicle!.busNumber
        : (d.vehicleId != null && d.vehicleId.toString().isNotEmpty
            ? '${'bus_hash_prefix'.tr}${d.vehicleId}'
            : 'spare_edge_unit'.tr);

    final simText = d.sim.isNotEmpty
        ? d.sim
        : (d.network.isNotEmpty ? d.network : '—');

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.65,
      children: [
        // Gauge 1: Edge Hardware
        _buildGaugeCard(
          p: p,
          title: 'edge_hardware_label'.tr,
          value: d.model.isNotEmpty ? d.model : '—',
          subtitle: '${'agent_v_prefix'.tr}${d.agentVersion.isNotEmpty ? d.agentVersion : '—'}',
          icon: Icons.memory_rounded,
          iconColor: p.cyanText,
        ),

        // Gauge 2: Bound Bus
        _buildGaugeCard(
          p: p,
          title: 'bound_bus_label'.tr,
          value: busLabel,
          subtitle: isAssigned
              ? (d.vehicle?.model.isNotEmpty == true
                  ? d.vehicle!.model
                  : 'live_vehicle_link'.tr)
              : 'ready_for_installation'.tr,
          icon: Icons.directions_bus_rounded,
          iconColor: isAssigned ? p.green : p.amberText,
        ),

        // Gauge 3: Connectivity SIM
        _buildGaugeCard(
          p: p,
          title: 'connectivity_sim_label'.tr,
          value: simText,
          subtitle: 'high_speed_telematics_bus'.tr,
          icon: Icons.network_cell_rounded,
          iconColor: p.purple,
        ),

        // Gauge 4: Local Storage
        _buildGaugeCard(
          p: p,
          title: 'local_storage_label'.tr,
          value: '${d.storageUsedGb} / ${d.storageTotalGb} ${'gb_unit'.tr}',
          subtitle: 'storage_healthy_label'.tr,
          icon: Icons.storage_rounded,
          iconColor: p.green,
        ),
      ],
    );
  }

  Widget _buildGaugeCard({
    required FleetOpPalette p,
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: iconColor, size: 17),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: iconColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // --- 3. Compute Unit Specifications Box ---
  Widget _buildHardwareSpecsCard(FleetOpPalette p, GpsDeviceModel d) {
    final simData = d.network.isNotEmpty
        ? d.network
        : (d.sim.isNotEmpty ? d.sim : '—');

    return Container(
      padding: const EdgeInsets.all(16),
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
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.memory_rounded, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'compute_unit_spec'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: p.border),
                ),
                child: Text(
                  d.displayCode,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 10.5,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'compute_unit_spec_desc'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 14),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.15,
            children: [
              _buildSpecItem(p, 'box_serial_label'.tr, d.displayCode, isMono: true),
              _buildSpecItem(
                p,
                'mac_address_label'.tr,
                d.displayMacOrImei,
                isMono: true,
                onCopy: () => _copyToClipboard(p, d.displayMacOrImei),
              ),
              _buildSpecItem(
                p,
                'hw_arch_label'.tr,
                d.model.isNotEmpty ? d.model : '—',
              ),
              _buildSpecItem(
                p,
                'agent_firmware_label'.tr,
                d.agentVersion.isNotEmpty ? 'v${d.agentVersion}' : '—',
                isMono: true,
              ),
              _buildSpecItem(p, 'sim_mobile_data_label'.tr, simData),
              _buildSpecItem(
                p,
                'storage_allocated_label'.tr,
                '${d.storageUsedGb} / ${d.storageTotalGb} ${'gb_unit'.tr}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpecItem(FleetOpPalette p, String label, String val, {bool isMono = false, VoidCallback? onCopy}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (onCopy != null && val != '—')
                InkWell(
                  onTap: onCopy,
                  child: Icon(Icons.copy_rounded, color: p.iconMuted, size: 12),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            val,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 12,
              fontFamily: isMono ? 'monospace' : null,
              fontWeight: FontWeight.bold,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // --- 4. Connected GPS Module & Telemetry Feed (Real API values only, NO fake coords) ---
  Widget _buildConnectedGpsCard(FleetOpPalette p, GpsDeviceModel d) {
    final hasLat = d.latestLatitude != null;
    final hasLng = d.latestLongitude != null;
    final hasSpd = d.latestSpeed != null;

    final lat = hasLat ? d.latestLatitude!.toStringAsFixed(6) : '—';
    final lng = hasLng ? d.latestLongitude!.toStringAsFixed(6) : '—';
    final spd = hasSpd ? '${d.latestSpeed} ${'kmh_unit'.tr}' : '—';

    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(Icons.gps_fixed_rounded, color: p.amberText, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'connected_gps_telemetry'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 3.5,
                    backgroundColor: d.hasLiveTelemetry ? p.green : p.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    d.hasLiveTelemetry
                        ? 'gps_connected_desc'.tr
                        : 'awaiting_telemetry'.tr,
                    style: TextStyle(
                      color: d.hasLiveTelemetry ? p.greenText : p.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'connected_gps_telemetry_desc'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              _buildTelemetryCell(
                p: p,
                title: 'latest_latitude_label'.tr,
                value: lat,
                sub: hasLat ? 'live_gnss_lock'.tr : 'no_data_label'.tr,
                subColor: hasLat ? p.green : p.textMuted,
              ),
              const SizedBox(width: 8),
              _buildTelemetryCell(
                p: p,
                title: 'latest_longitude_label'.tr,
                value: lng,
                sub: hasLng ? 'transit_zone_label'.tr : 'no_data_label'.tr,
                subColor: hasLng ? p.cyanText : p.textMuted,
              ),
              const SizedBox(width: 8),
              _buildTelemetryCell(
                p: p,
                title: 'gps_speed_label'.tr,
                value: spd,
                sub: hasSpd ? 'active_telemetry_label'.tr : 'no_data_label'.tr,
                subColor: hasSpd ? p.green : p.textMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryCell({
    required FleetOpPalette p,
    required String title,
    required String value,
    required String sub,
    required Color subColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: p.fieldBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: TextStyle(
                color: p.textMuted,
                fontSize: 8.5,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              style: TextStyle(color: subColor, fontSize: 9, fontWeight: FontWeight.w600),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // --- 5. Organization, Fleet & Vehicle Context Card (Admin Panel Exact Parity) ---
  Widget _buildOrgAndVehicleCard(FleetOpPalette p, GpsDeviceModel d) {
    final isAssigned = d.isAssigned;
    final veh = d.vehicle;

    final orgValue = d.effectiveOrgName.isNotEmpty ? d.effectiveOrgName : '—';
    final fleetValue = d.effectiveFleetName.isNotEmpty
        ? d.effectiveFleetName
        : (isAssigned ? 'general_fleet'.tr : 'spare_pool'.tr);
    final depotName = d.effectiveDepotName;
    final depotCity = d.effectiveDepotCity;
    final depotValue = depotCity.isNotEmpty ? '$depotName ($depotCity)' : depotName;

    Widget buildInfoRow(String label, String value) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                color: p.textMuted,
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
              Icon(Icons.hub_rounded, color: p.cyanText, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'org_hierarchy_label'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _buildContextBadge(p, isAssigned),
            ],
          ),

          const SizedBox(height: 12),

          // Hierarchy Details Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildInfoRow('tenant_organization_label'.tr, orgValue),
                const SizedBox(height: 8),
                Divider(height: 1, color: p.divider),
                const SizedBox(height: 8),
                buildInfoRow('fleet_operator_label'.tr, fleetValue),
                if (depotName.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Divider(height: 1, color: p.divider),
                  const SizedBox(height: 8),
                  buildInfoRow('home_depot_label'.tr, depotValue),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Assigned Bus Box vs Spare Installation Prompt (matches Admin Panel L400-L453)
          if (isAssigned)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'installed_on_bus_label'.tr.toUpperCase(),
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    veh?.busNumber.isNotEmpty == true
                        ? veh!.busNumber
                        : '${'bus_hash_prefix'.tr}${d.vehicleId}',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (veh != null && (veh.model.isNotEmpty || veh.vin.isNotEmpty)) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${veh.model.isNotEmpty ? veh.model : 'transit_bus_fallback'.tr}${veh.vin.isNotEmpty ? ' • ${veh.vin}' : ''}',
                      style: TextStyle(color: p.textMuted, fontSize: 11.5),
                    ),
                  ],
                  const SizedBox(height: 12),

                  // 1. View Bus Profile (primaryGradient)
                  GestureDetector(
                    onTap: controller.goToVehicleDetails,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.directions_bus_rounded, size: 15, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            'view_bus_profile'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(Icons.open_in_new_rounded, size: 14, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // 2. Reassign to Another Bus
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: controller.goToAssign,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.textPrimary,
                        side: BorderSide(color: p.borderStrong),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: Text(
                        'reassign_another_bus'.tr,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // 3. Unassign from Bus
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: controller.handleUnassign,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.redText,
                        side: BorderSide(color: p.red.withValues(alpha: 0.45)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: Text(
                        'unassign_from_bus'.tr,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.amberPillBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.amber.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ready_for_installation'.tr,
                    style: TextStyle(
                      color: p.amberText,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'spare_edge_install_desc'.tr,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: controller.goToAssign,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.directions_bus_rounded, size: 15, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            'assign_to_vehicle_now'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNotesCard(FleetOpPalette p, GpsDeviceModel d) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
              Icon(Icons.notes_rounded, color: p.amberText, size: 18),
              const SizedBox(width: 8),
              Text(
                'install_hardware_notes'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            d.notes,
            style: TextStyle(color: p.textSecondary, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildContextBadge(FleetOpPalette p, bool isAssigned) {
    final color = isAssigned ? p.greenText : p.amberText;
    final bg = isAssigned ? p.greenPillBg : p.amberPillBg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        (isAssigned ? 'assigned'.tr : 'spare_hardware'.tr).toUpperCase(),
        style: TextStyle(color: color, fontSize: 9.5, fontWeight: FontWeight.bold),
      ),
    );
  }

  // --- Status Badge (matches Admin Panel GpsDeviceDetailsPage.jsx L11-33) ---
  Widget _buildStatusBadge(FleetOpPalette p, String status) {
    final s = status.toLowerCase();
    Color bg = p.elevatedBg;
    Color fg = p.textSecondary;
    Color border = p.border;
    String label = status.isNotEmpty ? status : 'standby_label'.tr;

    if (s == 'online' || s == 'available' || s == 'active') {
      bg = p.greenPillBg;
      fg = p.greenText;
      border = p.green.withValues(alpha: 0.4);
      label = 'online_active_label'.tr;
    } else if (s == 'offline') {
      bg = p.elevatedBg;
      fg = p.textSecondary;
      border = p.border;
      label = 'offline'.tr;
    } else if (s == 'maintenance') {
      bg = p.amberPillBg;
      fg = p.amberText;
      border = p.amber.withValues(alpha: 0.4);
      label = 'in_maintenance'.tr;
    } else if (s == 'error') {
      bg = p.redPillBg;
      fg = p.redText;
      border = p.red.withValues(alpha: 0.4);
      label = 'hardware_error_label'.tr;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: fg,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildNotFoundState(FleetOpPalette p) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: p.amberText, size: 48),
            const SizedBox(height: 16),
            Text(
              'edge_device_not_found'.tr,
              style: TextStyle(color: p.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'edge_device_not_found_desc'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'back_to_edge_devices'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _copyToClipboard(FleetOpPalette p, String text) {
    if (text.isEmpty || text == '—') return;
    Clipboard.setData(ClipboardData(text: text));
    Get.snackbar(
      'copied'.tr,
      'copied_value_msg'.trParams({'value': text}),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: p.dialogBg,
      colorText: p.textPrimary,
      duration: const Duration(seconds: 1),
    );
  }
}
