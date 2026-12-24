import 'package:vmovexa/app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../utils/fleet_op_palette.dart';
import '../controllers/depots_list_controller.dart';

class DepotsListView extends GetView<DepotsListController> {
  const DepotsListView({super.key});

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
                onRefresh: controller.fetchDepots,
                color: p.green,
                backgroundColor: p.cardBg,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 3 Stat Metrics Strip
                      _buildStatsStrip(p),
                      const SizedBox(height: 16),

                      // Search & Status Filter
                      _buildSearchAndFilters(p),
                      const SizedBox(height: 16),

                      // Depots List
                      _buildDepotsList(p),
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

  Widget _buildTopBar(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(color: p.cardBorder, width: 1.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'depots_maintenance_yards'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9333EA).withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: controller.goToAddDepot,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, color: Colors.white, size: 20),
                      const SizedBox(width: 6),
                      Text(
                        'add_depot'.tr,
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
            ),
          ),
          // ElevatedButton.icon(
          //   onPressed: controller.goToAddDepot,
          //   style: ElevatedButton.styleFrom(
          //     backgroundColor: const Color(0xFF10B981),
          //     foregroundColor: Colors.white,
          //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          //     elevation: 0,
          //   ),
          //   icon: const Icon(Icons.add_rounded, size: 16),
          //   label: const Text(
          //     'Add Depot',
          //     style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildStatsStrip(FleetOpPalette p) {
    return Obx(() {
      final total = controller.totalDepotsCount;
      final operational = controller.operationalCount;
      final chargers = controller.totalEvChargers;

      return Row(
        children: [
          Expanded(
            child: _buildStatCard(
              p: p,
              title: 'total_depots_caps'.tr,
              value: '$total',
              subtitle: 'facilities_subtitle'.tr,
              valueColor: p.textPrimary,
              borderColor: p.cardBorder,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatCard(
              p: p,
              title: 'operational_caps'.tr,
              value: '$operational',
              subtitle: 'active_bases_subtitle'.tr,
              valueColor: p.green,
              borderColor: p.green.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatCard(
              p: p,
              title: 'ev_chargers_caps'.tr,
              value: '$chargers',
              subtitle: 'fast_ports_subtitle'.tr,
              valueColor: p.cyanText,
              borderColor: p.cyan.withValues(alpha: 0.3),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStatCard({
    required FleetOpPalette p,
    required String title,
    required String value,
    required String subtitle,
    required Color valueColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(FleetOpPalette p) {
    return Column(
      children: [
        // Search Bar
        Container(
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.cardBorder),
            boxShadow: p.cardShadows,
          ),
          child: TextField(
            controller: controller.searchController,
            onChanged: controller.onSearchChanged,
            style: TextStyle(color: p.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'search_depot_hint'.tr,
              hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
              prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 20),
              suffixIcon: Obx(() {
                if (controller.searchQuery.value.isNotEmpty) {
                  return IconButton(
                    icon: Icon(Icons.clear_rounded, color: p.textMuted, size: 18),
                    onPressed: () {
                      controller.searchController.clear();
                      controller.onSearchChanged('');
                    },
                  );
                }
                return const SizedBox.shrink();
              }),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Status Filter Chips
        Obx(() {
          final current = controller.statusFilter.value;
          return Row(
            children: [
              _buildFilterChip(p, 'all_facilities_tab'.tr, 'all', current),
              const SizedBox(width: 8),
              _buildFilterChip(p, 'operational_only_tab'.tr, 'operational', current),
              const SizedBox(width: 8),
              _buildFilterChip(p, 'closed_label'.tr, 'closed', current),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildFilterChip(FleetOpPalette p, String label, String value, String current) {
    final isSelected = current == value;
    return Expanded(
      child: InkWell(
        onTap: () => controller.setStatusFilter(value),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? p.greenPillBg : p.cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? p.green : p.cardBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? p.greenText : p.textMuted,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  Widget _buildDepotsList(FleetOpPalette p) {
    return Obx(() {
      if (controller.isLoading.value && controller.depots.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 60),
            child: CircularProgressIndicator(color: p.green),
          ),
        );
      }

      final list = controller.filteredDepots;
      if (list.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.amberPillBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.warehouse_rounded, color: p.amberText, size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                'no_depot_facilities_found'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'no_depot_match_criteria'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'add_first_depot_btn'.tr,
                prefixIcon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                onTap: controller.goToAddDepot,
                width: 200,
                height: 42,
              ),
            ],
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final dep = list[index];
          return _buildDepotCard(p, dep);
        },
      );
    });
  }

  Widget _buildDepotCard(FleetOpPalette p, DepotItemModel dep) {
    final statusColor = dep.isOperational
        ? p.green
        : dep.isMaintenance
            ? p.amber
            : p.red;

    final fillPct = dep.fillPercentage;
    final fillBarColor = fillPct > 90
        ? p.red
        : fillPct > 70
            ? p.amber
            : p.green;

    return InkWell(
      onTap: () => controller.goToDepotDetails(dep),
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
            // Top Row: Code, City, Type & Status
            Row(
              children: [
                // Code Tag
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: p.cyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: p.cyan.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    dep.displayCode,
                    style: TextStyle(
                      color: p.cyanText,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const Spacer(),
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    dep.status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Facility Name
            Text(
              dep.name,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (dep.address.isNotEmpty) ...[
              const SizedBox(height: 3),
              Row(
                children: [
                  Icon(Icons.location_on_outlined, color: p.textMuted, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      dep.address,
                      style: TextStyle(color: p.textMuted, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),

            // Capacity Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'parking_bays_occupancy'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      'bays_occupancy_ratio'.trParams({
                        'parked': '${dep.currentParked}',
                        'capacity': '${dep.capacity}',
                        'pct': '$fillPct',
                      }),
                      style: TextStyle(color: fillBarColor, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: dep.capacity > 0 ? (dep.currentParked / dep.capacity).clamp(0.0, 1.0) : 0.0,
                    minHeight: 6,
                    backgroundColor: p.elevatedBg,
                    valueColor: AlwaysStoppedAnimation<Color>(fillBarColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 3 KPI Strip: Total Bays, Stationed Buses, EV Chargers
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.inputBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('total_bays_caps'.tr, style: TextStyle(color: p.textMuted, fontSize: 9, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text('${dep.capacity}', style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Container(width: 1, height: 24, color: p.divider),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('parked_buses_caps'.tr, style: TextStyle(color: p.textMuted, fontSize: 9, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text('${dep.currentParked}', style: TextStyle(color: p.cyanText, fontSize: 13, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  Container(width: 1, height: 24, color: p.divider),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ev_chargers_caps'.tr, style: TextStyle(color: p.textMuted, fontSize: 9, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text('${dep.evChargers}', style: TextStyle(color: p.greenText, fontSize: 13, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Bottom Bar: Contact & 3-Dot Action Menu
            Row(
              children: [
                if (dep.contactPhone.isNotEmpty) ...[
                  Icon(Icons.phone_outlined, size: 13, color: p.textMuted),
                  const SizedBox(width: 5),
                  Text(
                    dep.contactPhone,
                    style: TextStyle(color: p.textSecondary, fontSize: 11, fontFamily: 'monospace'),
                  ),
                ] else
                  Text('no_phone_listed'.tr, style: TextStyle(color: p.textMuted, fontSize: 11)),
                const Spacer(),

                // 3-Dot Action Menu
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded, color: p.iconSecondary, size: 20),
                  color: p.cardBg,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onSelected: (val) {
                    switch (val) {
                      case 'view':
                        controller.goToDepotDetails(dep);
                        break;
                      case 'edit':
                        controller.goToEditDepot(dep);
                        break;
                      case 'toggle_status':
                        controller.toggleDepotStatus(dep);
                        break;
                      case 'delete':
                        controller.confirmDeleteDepot(dep);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          Icon(Icons.visibility_outlined, size: 16, color: p.cyanText),
                          const SizedBox(width: 10),
                          Text('view_facility_dossier'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 12)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 16, color: p.green),
                          const SizedBox(width: 10),
                          Text('edit_facility_details'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 12)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'toggle_status',
                      child: Row(
                        children: [
                          Icon(
                            dep.isOperational ? Icons.cancel_outlined : Icons.check_circle_outline_rounded,
                            size: 16,
                            color: p.amber,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            dep.isOperational ? 'close_facility'.tr : 'reopen_facility'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.textPrimary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(height: 1),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 16, color: p.red),
                          const SizedBox(width: 10),
                          Text('delete_facility'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.red, fontSize: 12)),
                        ],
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
}
