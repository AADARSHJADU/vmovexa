import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../data/models/gps_device_model.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../controllers/gps_list_controller.dart';

class GpsListView extends GetView<GpsListController> {
  const GpsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(p),

            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.fetchDevices,
                color: p.green,
                backgroundColor: p.dialogBg,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. 3 Stat KPI Cards (Total Edge Units, Assigned to Bus, Spare Units)
                      _buildStatsBanner(p),
                      const SizedBox(height: 16),

                      // 2. Search & View Mode Switcher
                      _buildSearchAndToolbar(p),
                      const SizedBox(height: 12),

                      // 3. Status Filter Tabs (All, Assigned, Spare)
                      _buildFilterTabs(p),
                      const SizedBox(height: 16),

                      // 4. Main Device List / Grid Display
                      _buildDeviceList(p),
                      const SizedBox(height: 30),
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

  // --- Top Bar ---
  Widget _buildTopBar(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(color: p.cardBorder, width: 1.2)),
      ),
      child: Row(
        children: [
          const CustomBackButton(),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'edge_gps_iot_devices'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'edge_gps_iot_sub'.tr,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: controller.fetchDevices,
            icon: Icon(Icons.refresh_rounded, size: 14, color: p.iconSecondary),
            label: Text('refresh'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              side: BorderSide(color: p.cardBorder, width: 1.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              backgroundColor: p.cardBg,
            ),
          ),
        ],
      ),
    );
  }

  // --- 3 Stat KPI Cards (Total Edge Units, Assigned to Bus, Spare Units) ---
  Widget _buildStatsBanner(FleetOpPalette p) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 360;
        return Obx(() {
          // Explicitly touch controller.devices so GetX registers reactive dependency immediately
          final devList = controller.devices;
          final total = devList.length;
          final assigned = devList.where((g) => g.isAssigned).length;
          final spare = devList.where((g) => !g.isAssigned).length;

          return Row(
            children: [
              // Card 1: Total Edge Devices
              Expanded(
                child: _buildStatCard(
                  p: p,
                  title: 'total_edge_devices_cap'.tr,
                  value: total.toString(),
                  sub: 'edge_boxes_allocated_sub'.tr,
                  icon: Icons.memory_rounded,
                  iconColor: p.cyanText,
                  bgTint: p.bluePillBg,
                  borderColor: p.blue.withValues(alpha: 0.3),
                  isNarrow: isNarrow,
                ),
              ),
              const SizedBox(width: 8),

              // Card 2: Connected to Buses
              Expanded(
                child: _buildStatCard(
                  p: p,
                  title: 'connected_to_buses_cap'.tr,
                  value: assigned.toString(),
                  sub: 'active_buses_edge_link_sub'.tr,
                  icon: Icons.directions_bus_rounded,
                  iconColor: p.greenText,
                  bgTint: p.greenPillBg,
                  borderColor: p.green.withValues(alpha: 0.3),
                  isNarrow: isNarrow,
                ),
              ),
              const SizedBox(width: 8),

              // Card 3: Available (Spare)
              Expanded(
                child: _buildStatCard(
                  p: p,
                  title: 'available_spare_cap'.tr,
                  value: spare.toString(),
                  sub: 'spare_edge_ready_sub'.tr,
                  icon: Icons.sync_rounded,
                  iconColor: p.amberText,
                  bgTint: p.amberPillBg,
                  borderColor: p.amber.withValues(alpha: 0.3),
                  isNarrow: isNarrow,
                ),
              ),
            ],
          );
        });
      },
    );
  }

  Widget _buildStatCard({
    required FleetOpPalette p,
    required String title,
    required String value,
    required String sub,
    required IconData icon,
    required Color iconColor,
    required Color bgTint,
    required Color borderColor,
    bool isNarrow = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isNarrow ? 8 : 10, vertical: 10),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1.2),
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
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: bgTint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 14),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: iconColor,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 9,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // --- Search & View Mode Switcher ---
  Widget _buildSearchAndToolbar(FleetOpPalette p) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.inputBorder, width: 1.2),
            ),
            child: TextField(
              controller: controller.searchController,
              style: TextStyle(color: p.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                icon: Icon(Icons.search_rounded, color: p.textSecondary, size: 18),
                hintText: 'search_edge_devices_hint'.tr,
                hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Obx(() {
          final isTable = controller.viewMode.value == 'table';
          return Container(
            height: 44,
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.inputBorder, width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.view_list_rounded,
                    color: isTable ? p.indigo : p.textMuted,
                    size: 20,
                  ),
                  onPressed: () => controller.setViewMode('table'),
                  tooltip: 'list_view_tooltip'.tr,
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(),
                ),
                Container(width: 1, height: 20, color: p.cardBorder),
                IconButton(
                  icon: Icon(
                    Icons.grid_view_rounded,
                    color: !isTable ? p.indigo : p.textMuted,
                    size: 18,
                  ),
                  onPressed: () => controller.setViewMode('grid'),
                  tooltip: 'grid_view_tooltip'.tr,
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // --- Filter Tabs (Matching Web Admin: All Edge Units, Assigned to Bus, Spare Units) ---
  Widget _buildFilterTabs(FleetOpPalette p) {
    final tabs = [
      {'id': 'All', 'label': 'all_edge_units_tab'.tr},
      {'id': 'Assigned', 'label': 'assigned_to_bus_tab'.tr},
      {'id': 'Spare', 'label': 'spare_units_tab'.tr},
    ];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tabId = tabs[index]['id']!;
          final tabLabel = tabs[index]['label']!;

          return Obx(() {
            final isSelected = controller.activeTab.value == tabId;
            final count = controller.countForTab(tabId);

            return InkWell(
              onTap: () => controller.setActiveTab(tabId),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.primaryGradient : null,
                  color: isSelected ? null : p.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : p.cardBorder,
                    width: 1.2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppTheme.gradientPink.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : p.cardShadows,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tabLabel,
                      style: TextStyle(
                        color: isSelected ? Colors.white : p.textSecondary,
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.25)
                            : p.fieldBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        count.toString(),
                        style: TextStyle(
                          color: isSelected ? Colors.white : p.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          });
        },
      ),
    );
  }

  // --- Main Device List / Grid Display ---
  Widget _buildDeviceList(FleetOpPalette p) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: CircularProgressIndicator(color: p.indigo),
          ),
        );
      }

      final list = controller.filteredDevices;
      if (list.isEmpty) {
        return _buildEmptyState(p);
      }

      final isTable = controller.viewMode.value == 'table';
      if (isTable) {
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildEdgeDeviceRow(p, list[index]);
          },
        );
      } else {
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            return _buildEdgeDeviceCard(p, list[index]);
          },
        );
      }
    });
  }

  // --- Empty State ---
  Widget _buildEmptyState(FleetOpPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.bluePillBg,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.memory_rounded, color: p.cyanText, size: 36),
          ),
          const SizedBox(height: 16),
          Text(
            'no_edge_devices_found'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            controller.searchQuery.isNotEmpty
                ? 'no_edge_devices_filter_match'.tr
                : 'no_edge_devices_in_cat'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // --- 1. Edge Device Row (Table / List Mode) ---
  Widget _buildEdgeDeviceRow(FleetOpPalette p, GpsDeviceModel g) {
    final isAssigned = g.isAssigned;
    final busLabel = g.vehicle != null && g.vehicle!.busNumber.isNotEmpty
        ? g.vehicle!.busNumber
        : (g.vehicleId != null ? 'Bus #${g.vehicleId}' : null);

    return InkWell(
      onTap: () => controller.goToDetails(g),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isAssigned ? p.green.withValues(alpha: 0.35) : p.cardBorder,
            width: 1.2,
          ),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Box ID, Status badge & Assignment badge
            Row(
              children: [
                // Edge Device Box Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: p.bluePillBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                  ),
                  child: Center(
                    child: Icon(Icons.memory_rounded, color: p.cyanText, size: 22),
                  ),
                ),
                const SizedBox(width: 10),

                // Box ID & Hardware Model
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              g.displayCode,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _buildOnlineStatusBadge(p, g.status),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${g.model} • ${'mac_address_short'.tr} ${g.displayMacOrImei}',
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Assignment badge
                _buildAssignmentBadge(p, isAssigned),

                const SizedBox(width: 4),
                IconButton(
                  icon: Icon(Icons.more_vert_rounded, color: p.iconSecondary, size: 20),
                  onPressed: () => _showActionSheet(p, g),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Divider(height: 1, color: p.divider),
            const SizedBox(height: 10),

            // Middle Section: Assigned Vehicle Context
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: isAssigned ? p.green.withValues(alpha: 0.08) : p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isAssigned ? p.green.withValues(alpha: 0.25) : p.border,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.directions_bus_rounded,
                    size: 16,
                    color: isAssigned ? p.green : p.amberText,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: isAssigned && (g.vehicleId != null || g.vehicle != null)
                              ? () => controller.goToVehicleDetails(g.vehicleId ?? g.vehicle?.id)
                              : null,
                          child: Text(
                            isAssigned
                                ? (busLabel ?? 'bound_vehicle'.tr)
                                : 'spare_unit_ready_install'.tr,
                            style: TextStyle(
                              color: isAssigned ? p.textPrimary : p.amberText,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              decoration: isAssigned ? TextDecoration.underline : null,
                              decorationColor: p.textSubtle,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isAssigned && g.vehicle != null && g.vehicle!.model.isNotEmpty)
                          Text(
                            '${g.vehicle!.model}${g.vehicle!.depotName.isNotEmpty ? ' • ${g.vehicle!.depotName}' : ''}',
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 10,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (isAssigned)
                    TextButton(
                      onPressed: () => controller.handleUnlink(g),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'unlink_btn'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.amberText, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed: () => controller.goToAssign(g),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.indigo,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: Text('assign_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Footer strip: SIM, Storage & Agent Version
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.sim_card_outlined, size: 12, color: p.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      g.sim.isNotEmpty ? g.sim : (g.network.isNotEmpty ? g.network : '4g_lte_iot'.tr),
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.sd_storage_outlined, size: 12, color: p.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      '${g.storageUsedGb}/${g.storageTotalGb} ${'gb_unit'.tr}',
                      style: TextStyle(color: p.textMuted, fontSize: 11),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'v${g.agentVersion}',
                      style: TextStyle(
                        color: p.indigoText,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- 2. Edge Device Card (Grid Mode - Matching Web Admin Grid Cards) ---
  Widget _buildEdgeDeviceCard(FleetOpPalette p, GpsDeviceModel g) {
    final isAssigned = g.isAssigned;
    final busLabel = g.vehicle != null && g.vehicle!.busNumber.isNotEmpty
        ? g.vehicle!.busNumber
        : (g.vehicleId != null ? 'bus_numbered'.trParams({'id': '${g.vehicleId}'}) : null);

    final orgName = g.vehicle?.orgName.isNotEmpty == true ? g.vehicle!.orgName : 'tenant_organization'.tr;
    final fleetName = g.vehicle?.fleetName.isNotEmpty == true ? g.vehicle!.fleetName : (isAssigned ? 'general_fleet'.tr : '—');
    final depotName = g.vehicle?.depotName;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isAssigned ? p.green.withValues(alpha: 0.35) : p.cardBorder,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: p.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Card Header: Bus & Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isAssigned ? p.bluePillBg : p.elevatedBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isAssigned ? p.blue.withValues(alpha: 0.4) : p.border,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.directions_bus_rounded,
                    color: isAssigned ? p.blueText : p.textSecondary,
                    size: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: isAssigned && (g.vehicleId != null || g.vehicle != null)
                          ? () => controller.goToVehicleDetails(g.vehicleId ?? g.vehicle?.id)
                          : null,
                      child: Text(
                        isAssigned ? (busLabel ?? 'bound_vehicle'.tr) : 'unassigned_to_any_bus'.tr,
                        style: TextStyle(
                          color: isAssigned ? p.textPrimary : p.textSecondary,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontStyle: isAssigned ? FontStyle.normal : FontStyle.italic,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      g.vehicle?.model.isNotEmpty == true
                          ? g.vehicle!.model
                          : (isAssigned ? 'linked_fleet_vehicle'.tr : 'spare_edge_hardware'.tr),
                      style: TextStyle(color: p.textMuted, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _buildAssignmentBadge(p, isAssigned),
            ],
          ),
          const SizedBox(height: 12),

          // 2. Tenant, Fleet & Depot Context Block (matching web light blue container)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.bluePillBg.withValues(alpha: p.isDark ? 0.5 : 0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.blue.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'tenant_org_cap'.tr,
                      style: TextStyle(
                        color: p.cyanText,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        orgName,
                        style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'fleet_cap'.tr,
                      style: TextStyle(
                        color: p.cyanText,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Flexible(
                      child: Text(
                        fleetName,
                        style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (depotName != null && depotName.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'depot_cap'.tr,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          depotName,
                          style: TextStyle(color: p.textMono, fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. Hardware Specs Box (matching web card hardware specs)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.border),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('box_id_cap'.tr, style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          g.displayCode,
                          style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                        ),
                        const SizedBox(width: 6),
                        _buildOnlineStatusBadge(p, g.status),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('mac_imei_cap'.tr, style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                    Text(
                      g.displayMacOrImei,
                      style: TextStyle(color: p.textMono, fontSize: 11, fontFamily: 'monospace'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('model_cap'.tr, style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                    Text(
                      '${g.model} (v${g.agentVersion})',
                      style: TextStyle(color: p.textMono, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('sim_4g_cap'.tr, style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                    Text(
                      g.sim.isNotEmpty ? g.sim : (g.network.isNotEmpty ? g.network : '4g_iot'.tr),
                      style: TextStyle(color: p.textMono, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(height: 1, color: p.divider),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('connected_gps_cap'.tr, style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Icon(Icons.gps_fixed_rounded, color: p.amberText, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          isAssigned ? 'streaming_telemetry'.tr : 'receiver_linked'.tr,
                          style: TextStyle(color: p.amberText, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 4. Card Footer Action Controls (matching web grid card footer)
          Row(
            children: [
              if (isAssigned) ...[
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.goToAssign(g),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: p.bluePillBg,
                      foregroundColor: p.blueText,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: p.blue.withValues(alpha: 0.3)),
                      ),
                    ),
                    child: Text('reassign_bus'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => controller.handleUnlink(g),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.amberPillBg,
                    foregroundColor: p.amberText,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: p.amber),
                    ),
                  ),
                  child: Text('unlink_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: p.greenPillBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.green.withValues(alpha: 0.4)),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.map_rounded, color: p.greenText, size: 18),
                    onPressed: () => controller.goToLiveTracking(g.vehicleId ?? g.vehicle?.id, g.vehicle?.busNumber),
                    tooltip: 'live_track'.tr,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                  ),
                ),
              ] else ...[
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ElevatedButton(
                      onPressed: () => controller.goToAssign(g),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('assign_to_bus'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.more_vert_rounded, color: p.iconSecondary, size: 20),
                onPressed: () => _showActionSheet(p, g),
                padding: const EdgeInsets.all(6),
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Status & Badges ---
  Widget _buildOnlineStatusBadge(FleetOpPalette p, String status) {
    final s = status.toLowerCase();
    final isOnline = s == 'online' || s == 'active';
    final isMaint = s == 'maintenance';

    if (isOnline) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
        decoration: BoxDecoration(
          color: p.greenPillBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: p.green.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 3, backgroundColor: p.green),
            const SizedBox(width: 4),
            Text(
              'online'.tr,
              style: TextStyle(color: p.greenText, fontSize: 9, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    } else if (isMaint) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
        decoration: BoxDecoration(
          color: p.amberPillBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: p.amber.withValues(alpha: 0.4)),
        ),
        child: Text(
          'maintenance'.tr,
          style: TextStyle(color: p.amberText, fontSize: 9, fontWeight: FontWeight.bold),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
      decoration: BoxDecoration(
        color: p.elevatedBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.border),
      ),
      child: Text(
        'standby'.tr,
        style: TextStyle(color: p.textSecondary, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildAssignmentBadge(FleetOpPalette p, bool isAssigned) {
    if (isAssigned) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: p.greenPillBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.green.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline_rounded, color: p.greenText, size: 12),
            const SizedBox(width: 4),
            Text(
              'assigned'.tr,
              style: TextStyle(color: p.greenText, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: p.amberPillBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.amber.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, color: p.amberText, size: 12),
          const SizedBox(width: 4),
          Text(
            'spare_unit'.tr,
            style: TextStyle(color: p.amberText, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // --- Action Sheet (Matching Web Frontend Admin Options) ---
  void _showActionSheet(FleetOpPalette p, GpsDeviceModel g) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: p.border, width: 1.2)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        g.displayCode,
                        style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${g.model} • ${'mac_address_short'.tr} ${g.displayMacOrImei}',
                        style: TextStyle(color: p.textMuted, fontSize: 11, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: p.iconSecondary),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: p.divider),
              const SizedBox(height: 10),

              // 1. View Details
              _buildSheetAction(
                p: p,
                icon: Icons.visibility_outlined,
                iconColor: p.indigoText,
                title: 'view_device_details'.tr,
                onTap: () {
                  Get.back();
                  controller.goToDetails(g);
                },
              ),

              // 1b. View Bus Profile (if vehicle assigned)
              if (g.isAssigned && (g.vehicleId != null || g.vehicle != null))
                _buildSheetAction(
                  p: p,
                  icon: Icons.directions_bus_rounded,
                  iconColor: p.blueText,
                  title: 'view_bus_profile'.tr,
                  onTap: () {
                    Get.back();
                    controller.goToVehicleDetails(g.vehicleId ?? g.vehicle?.id);
                  },
                ),

              // 1c. Live Telematics Track (if vehicle assigned)
              if (g.isAssigned && (g.vehicleId != null || g.vehicle != null))
                _buildSheetAction(
                  p: p,
                  icon: Icons.map_rounded,
                  iconColor: p.greenText,
                  title: 'live_telematics_track'.tr,
                  onTap: () {
                    Get.back();
                    controller.goToLiveTracking(g.vehicleId ?? g.vehicle?.id, g.vehicle?.busNumber);
                  },
                ),

              // 2. Assign / Reassign
              _buildSheetAction(
                p: p,
                icon: Icons.directions_bus_rounded,
                iconColor: p.cyanText,
                title: g.isAssigned ? 'reassign_another_bus'.tr : 'assign_to_bus'.tr,
                onTap: () {
                  Get.back();
                  controller.goToAssign(g);
                },
              ),

              // 3. Unlink (if assigned)
              if (g.isAssigned)
                _buildSheetAction(
                  p: p,
                  icon: Icons.link_off_rounded,
                  iconColor: p.amberText,
                  title: 'unlink_from_vehicle'.tr,
                  onTap: () {
                    Get.back();
                    controller.handleUnlink(g);
                  },
                ),

              // 4. Reboot Device
              _buildSheetAction(
                p: p,
                icon: Icons.restart_alt_rounded,
                iconColor: p.greenText,
                title: 'reboot_edge_hardware'.tr,
                onTap: () {
                  Get.back();
                  controller.handleReboot(g);
                },
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildSheetAction({
    required FleetOpPalette p,
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 14),
            Text(
              title,
              style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded, color: p.textMuted, size: 12),
          ],
        ),
      ),
    );
  }
}
