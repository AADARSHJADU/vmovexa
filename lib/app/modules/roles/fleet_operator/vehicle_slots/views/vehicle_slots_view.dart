import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/vehicle_slot_model.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controllers/vehicle_slots_controller.dart';

class VehicleSlotsView extends GetView<VehicleSlotsController> {
  const VehicleSlotsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: p.cardBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.iconPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'vehicle_slots_timetable'.tr,
          style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: p.iconSecondary),
            tooltip: 'refresh_slots'.tr,
            onPressed: () => controller.loadSlots(),
          ),
          if (controller.canCreate)
            Padding(
              padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
              child: GestureDetector(
                onTap: controller.openSchedulePage,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        'schedule'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.loadSlots,
          color: p.indigo,
          backgroundColor: p.cardBg,
          child: Column(
            children: [
              // 4 Stat Strip
              _buildStatsStrip(p),

              // Search & View / Timetable Filter Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    // Search Bar
                    Expanded(
                      child: Obx(() {
                        final hasQuery = controller.searchQuery.value.isNotEmpty;
                        return TextField(
                          controller: controller.searchController,
                          style: TextStyle(color: p.textPrimary, fontSize: 13),
                          onChanged: controller.onSearchChanged,
                          decoration: InputDecoration(
                            hintText: 'search_slots_hint'.tr,
                            hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                            prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                            suffixIcon: hasQuery
                                ? IconButton(
                                    icon: Icon(Icons.close_rounded, color: p.textMuted, size: 16),
                                    onPressed: controller.clearSearch,
                                  )
                                : null,
                            filled: true,
                            fillColor: p.inputBg,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: p.inputBorder),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: p.inputBorder),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: p.indigo),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(width: 8),

                    // View Toggle (Table/Compact vs Card Grid) + Dedicated Timetable View Filter Button
                    Obx(() {
                      final mode = controller.viewMode.value;
                      final isTimetable = mode == 'timetable';
                      final isList = mode == 'list';
                      final isGrid = mode == 'grid';

                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: p.cardBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: p.cardBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () => controller.setViewMode('list'),
                                  child: Tooltip(
                                    message: 'list_view_label'.tr,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                      decoration: BoxDecoration(
                                        gradient: isList ? AppTheme.primaryGradient : null,
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Icon(
                                        Icons.view_agenda_outlined,
                                        color: isList ? Colors.white : p.iconMuted,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => controller.setViewMode('grid'),
                                  child: Tooltip(
                                    message: 'grid_view_label'.tr,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                      decoration: BoxDecoration(
                                        gradient: isGrid ? AppTheme.primaryGradient : null,
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Icon(
                                        Icons.grid_view_rounded,
                                        color: isGrid ? Colors.white : p.iconMuted,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => controller.setViewMode(
                              isTimetable ? 'list' : 'timetable',
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: isTimetable ? AppTheme.primaryGradient : null,
                                color: isTimetable ? null : p.cardBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isTimetable
                                      ? Colors.transparent
                                      : p.cardBorder,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 15,
                                    color: isTimetable ? Colors.white : p.iconMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'timetable_view_btn'.tr,
                                    style: TextStyle(
                                      color: isTimetable ? Colors.white : p.textBody,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),

              // Filter Tabs
              _buildFilterTabs(p),

              const SizedBox(height: 4),

              // Main Content (List, Grid, or Timetable Matrix)
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return Center(
                      child: CircularProgressIndicator(color: p.indigo),
                    );
                  }

                  if (controller.viewMode.value == 'timetable') {
                    return _buildTimetableMatrixView(p);
                  }

                  final list = controller.paginatedSlots;
                  if (list.isEmpty) {
                    return _buildEmptyState(p);
                  }

                  final isGrid = controller.viewMode.value == 'grid';

                  return Column(
                    children: [
                      Expanded(
                        child: isGrid
                            ? ListView.separated(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                itemCount: list.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  return _buildSlotCard(p, list[index]);
                                },
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                itemCount: list.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  return _buildSlotTableRowCard(p, list[index]);
                                },
                              ),
                      ),

                      // Pagination Controls
                      _buildPaginationBar(p),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsStrip(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: p.bg,
      child: Obx(() {
        return Row(
          children: [
            _buildStatItem(p, 'total_slots'.tr, '${controller.totalCount.value}', p.textSecondary),
            _buildStatDivider(p),
            _buildStatItem(p, 'active'.tr, '${controller.activeCount.value}', p.greenText),
            _buildStatDivider(p),
            _buildStatItem(p, 'shift_morning_peak'.tr, '${controller.morningPeakCount.value}', p.amberText),
            _buildStatDivider(p),
            _buildStatItem(p, 'shift_evening_peak'.tr, '${controller.eveningPeakCount.value}', p.indigoText),
          ],
        );
      }),
    );
  }

  Widget _buildStatItem(FleetOpPalette p, String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider(FleetOpPalette p) {
    return Container(
      width: 1,
      height: 24,
      color: p.divider,
    );
  }

  Widget _buildFilterTabs(FleetOpPalette p) {
    return Obx(() {
      final active = controller.activeTab.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: controller.filterTabs.map((tab) {
            final isSelected = active == tab;

            return GestureDetector(
              onTap: () => controller.setTab(tab),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.primaryGradient : null,
                  color: isSelected ? null : p.cardBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : p.cardBorder,
                  ),
                ),
                child: Text(
                  controller.tabLabel(tab),
                  style: TextStyle(
                    color: isSelected ? Colors.white : p.textSecondary,
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  /// Table-aligned Detailed Row Card (View Mode: 'list')
  Widget _buildSlotTableRowCard(FleetOpPalette p, VehicleSlotModel slot) {
    final isPaused = slot.status == 'paused';
    final busLabel = slot.displayVehicleNumber;
    final routeLabel = slot.routeName ?? '${'corridor_route_prefix'.tr}${slot.routeId}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => controller.openDetailsPage(slot),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isPaused
                  ? p.amber.withValues(alpha: 0.4)
                  : p.cardBorder,
            ),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: Bus icon + Vehicle/Model + Slot code + Status + Actions Menu
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 19),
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
                                busLabel,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (slot.vehicleModel != null) ...[
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '(${slot.vehicleModel})',
                                  style: TextStyle(color: p.textSecondary, fontSize: 11),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${slot.slotName} • ${slot.slotCode}',
                          style: TextStyle(
                            color: p.indigoText,
                            fontSize: 10.5,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  _buildStatusPill(p, slot.status),
                  _buildSlotActionMenu(p, slot),
                ],
              ),

              const SizedBox(height: 10),

              // Row 2: Transit Corridor Strip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.alt_route_rounded, color: p.lightBlue, size: 15),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            routeLabel,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (slot.routeCode != null && slot.routeCode!.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: p.elevatedBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              slot.routeCode!,
                              style: TextStyle(
                                color: p.textBody,
                                fontSize: 10,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (slot.routeStartPoint != null || slot.routeEndPoint != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const SizedBox(width: 22),
                          Expanded(
                            child: Text(
                              '${slot.routeStartPoint ?? '—'} → ${slot.routeEndPoint ?? '—'}',
                              style: TextStyle(color: p.textSecondary, fontSize: 10.5),
                              maxLines: 1,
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

              // Row 3: Shift Badge + Timings + Driver + Quick Action Links
              Row(
                children: [
                  _buildShiftBadge(p, slot.shiftType),
                  const SizedBox(width: 8),
                  Icon(Icons.schedule_rounded, color: p.iconMuted, size: 13),
                  const SizedBox(width: 4),
                  Text(
                    '${slot.startTime} - ${slot.endTime}',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 12,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  _buildOperatingDaysPill(p, slot),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(Icons.person_outline_rounded, color: p.iconMuted, size: 14),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      slot.driverName ?? 'unassigned_driver'.tr,
                      style: TextStyle(color: p.textBody, fontSize: 11.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Explicit View Details & Edit Schedule Quick Actions
                  _buildMiniActionChip(
                    p,
                    icon: Icons.visibility_outlined,
                    label: 'view_details'.tr,
                    useGradient: false,
                    onTap: () => controller.openDetailsPage(slot),
                  ),
                  if (controller.canUpdate) ...[
                    const SizedBox(width: 6),
                    _buildMiniActionChip(
                      p,
                      icon: Icons.edit_outlined,
                      label: 'edit_label'.tr,
                      useGradient: true,
                      onTap: () => controller.openEditPage(slot),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Compact Grid Card (View Mode: 'grid')
  Widget _buildSlotCard(FleetOpPalette p, VehicleSlotModel slot) {
    return _buildSlotTableRowCard(p, slot);
  }

  Widget _buildMiniActionChip(
    FleetOpPalette p, {
    required IconData icon,
    required String label,
    required bool useGradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          gradient: useGradient ? AppTheme.primaryGradient : null,
          color: useGradient ? null : p.fieldBg,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: useGradient ? Colors.transparent : p.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: useGradient ? Colors.white : p.lightBlue),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: useGradient ? Colors.white : p.textBody,
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOperatingDaysPill(FleetOpPalette p, VehicleSlotModel slot) {
    final isAll = slot.operatingDays.trim().toUpperCase() == 'ALL';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: isAll
            ? p.greenPillBg
            : p.fieldBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isAll
              ? p.green.withValues(alpha: 0.35)
              : p.cardBorder,
        ),
      ),
      child: Text(
        isAll ? 'all_7_days'.tr : slot.operatingDays,
        style: TextStyle(
          color: isAll ? p.greenText : p.textSecondary,
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildSlotActionMenu(FleetOpPalette p, VehicleSlotModel slot) {
    final isPaused = slot.status == 'paused';
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert_rounded, color: p.iconMuted, size: 20),
      color: p.dialogBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: p.cardBorder),
      ),
      onSelected: (value) {
        if (value == 'view') {
          controller.openDetailsPage(slot);
        } else if (value == 'edit') {
          controller.openEditPage(slot);
        } else if (value == 'toggle') {
          controller.toggleStatus(slot);
        } else if (value == 'delete') {
          controller.confirmDeleteSlot(slot);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'view',
          child: Row(
            children: [
              Icon(Icons.visibility_outlined, color: p.lightBlue, size: 17),
              const SizedBox(width: 8),
              Text('view_details'.tr, style: TextStyle(color: p.textPrimary, fontSize: 12)),
            ],
          ),
        ),
        if (controller.canUpdate)
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined, color: p.indigoText, size: 17),
                const SizedBox(width: 8),
                Text('edit_schedule'.tr, style: TextStyle(color: p.textPrimary, fontSize: 12)),
              ],
            ),
          ),
        if (controller.canUpdate)
          PopupMenuItem(
            value: 'toggle',
            child: Row(
              children: [
                Icon(
                  isPaused ? Icons.check_circle_outline_rounded : Icons.pause_circle_outline_rounded,
                  color: isPaused ? p.greenText : p.amberText,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Text(
                  isPaused ? 'mark_active'.tr : 'pause_slot'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 12),
                ),
              ],
            ),
          ),
        if (controller.canDelete)
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline_rounded, color: p.redText, size: 17),
                const SizedBox(width: 8),
                Text('delete_slot'.tr, style: TextStyle(color: p.redText, fontSize: 12)),
              ],
            ),
          ),
      ],
    );
  }

  /// 24-Hour Timetable Matrix View (00:00-24:00, matching VehicleSlotsPage.jsx)
  Widget _buildTimetableMatrixView(FleetOpPalette p) {
    final list = controller.filteredSlots;
    if (list.isEmpty) return _buildEmptyState(p);

    final hours = List<int>.generate(24, (i) => i);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${'timetable_view_label'.tr} (00:00–24:00)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'hourly_transit_timeline'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${list.length} ${'slots_count_suffix'.tr}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(color: p.divider, height: 1),
            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 1160,
                child: Column(
                  children: [
                    // 24 Hour Header Row (00:00 - 23:00)
                    Row(
                      children: [
                        SizedBox(
                          width: 165,
                          child: Text(
                            'vehicle_corridor_col'.tr,
                            style: TextStyle(
                              color: p.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        ...hours.map(
                          (h) => Expanded(
                            child: Center(
                              child: Text(
                                '${h.toString().padLeft(2, '0')}:00',
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 9,
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Rows
                    ...list.map((slot) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => controller.openDetailsPage(slot),
                              child: SizedBox(
                                width: 165,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      slot.busNumber ??
                                          slot.vehiclePlate ??
                                          '${'bus_hash_prefix'.tr}${slot.vehicleId}',
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      slot.routeName ?? slot.slotName,
                                      style: TextStyle(
                                        color: p.textMuted,
                                        fontSize: 10,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ...hours.map((h) {
                              final isActive = slot.overlapsHour(h);

                              return Expanded(
                                child: GestureDetector(
                                  onTap: isActive
                                      ? () => controller.openDetailsPage(slot)
                                      : null,
                                  child: Tooltip(
                                    message: isActive
                                        ? '${slot.slotName}: ${slot.startTime} - ${slot.endTime}'
                                        : '',
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                      height: 24,
                                      decoration: BoxDecoration(
                                        gradient: isActive ? AppTheme.primaryGradient : null,
                                        color: isActive ? null : p.fieldBg,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: isActive
                                          ? const Center(
                                              child: Text(
                                                '•',
                                                style: TextStyle(color: Colors.white, fontSize: 11),
                                              ),
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaginationBar(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Obx(() {
            final page = controller.currentPage.value;
            final total = controller.totalPages;
            final count = controller.filteredSlots.length;
            return Text(
              'showing_page_slots'.trParams({
                'page': '$page',
                'total': '$total',
                'count': '$count',
              }),
              style: TextStyle(color: p.textSecondary, fontSize: 11),
            );
          }),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left_rounded, color: p.iconSecondary),
                onPressed: controller.prevPage,
              ),
              IconButton(
                icon: Icon(Icons.chevron_right_rounded, color: p.iconSecondary),
                onPressed: controller.nextPage,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(FleetOpPalette p) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy_rounded, color: p.textMuted, size: 54),
          const SizedBox(height: 12),
          Text(
            'no_slots_scheduled'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'no_slots_scheduled_sub'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
          ),
          if (controller.canCreate) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: controller.openSchedulePage,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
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
                    const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      'add_schedule_slot'.tr,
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
          ],
        ],
      ),
    );
  }

  Widget _buildShiftBadge(FleetOpPalette p, String shift) {
    Color bg;
    Color text;
    final label = controller.shiftLabel(shift);

    switch (shift.toLowerCase()) {
      case 'morning_peak':
        bg = p.amberPillBg;
        text = p.amberText;
        break;
      case 'regular_day':
        bg = p.bluePillBg;
        text = p.blueText;
        break;
      case 'evening_peak':
        bg = p.indigoPillBg;
        text = p.indigoText;
        break;
      case 'night_shuttle':
        bg = p.purplePillBg;
        text = p.purpleText;
        break;
      default:
        bg = p.fieldBg;
        text = p.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style: TextStyle(color: text, fontSize: 9.5, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusPill(FleetOpPalette p, String status) {
    final st = status.toLowerCase();
    Color color;
    if (st == 'active') {
      color = p.greenText;
    } else if (st == 'in_transit' || st == 'running') {
      color = p.blueText;
    } else if (st == 'paused') {
      color = p.amberText;
    } else if (st == 'completed') {
      color = p.purpleText;
    } else {
      color = p.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            controller.statusLabel(status).toUpperCase(),
            style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
