import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/vehicle_slot_model.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controllers/vehicle_slots_controller.dart';

class VehicleSlotsView extends GetView<VehicleSlotsController> {
  const VehicleSlotsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'vehicle_slots_timetable'.tr,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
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
          color: const Color(0xFF6366F1),
          child: Column(
            children: [
              // 4 Stat Strip
              _buildStatsStrip(),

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
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          onChanged: controller.onSearchChanged,
                          decoration: InputDecoration(
                            hintText: 'search_slots_hint'.tr,
                            hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 18),
                            suffixIcon: hasQuery
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 16),
                                    onPressed: controller.clearSearch,
                                  )
                                : null,
                            filled: true,
                            fillColor: const Color(0xFF1E293B),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFF334155)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFF334155)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: Color(0xFF6366F1)),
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
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFF334155)),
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
                                        color: isList ? Colors.white : const Color(0xFF94A3B8),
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
                                        color: isGrid ? Colors.white : const Color(0xFF94A3B8),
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
                                color: isTimetable ? null : const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isTimetable
                                      ? Colors.transparent
                                      : const Color(0xFF334155),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 15,
                                    color: isTimetable ? Colors.white : const Color(0xFF94A3B8),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'timetable_view_btn'.tr,
                                    style: TextStyle(
                                      color: isTimetable ? Colors.white : const Color(0xFFCBD5E1),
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
              _buildFilterTabs(),

              const SizedBox(height: 4),

              // Main Content (List, Grid, or Timetable Matrix)
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(
                      child: CircularProgressIndicator(color: Color(0xFF6366F1)),
                    );
                  }

                  if (controller.viewMode.value == 'timetable') {
                    return _buildTimetableMatrixView();
                  }

                  final list = controller.paginatedSlots;
                  if (list.isEmpty) {
                    return _buildEmptyState();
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
                                  return _buildSlotCard(list[index]);
                                },
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                itemCount: list.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  return _buildSlotTableRowCard(list[index]);
                                },
                              ),
                      ),

                      // Pagination Controls
                      _buildPaginationBar(),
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

  Widget _buildStatsStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFF0F172A),
      child: Obx(() {
        return Row(
          children: [
            _buildStatItem('total_slots'.tr, '${controller.totalCount.value}', const Color(0xFF94A3B8)),
            _buildStatDivider(),
            _buildStatItem('active'.tr, '${controller.activeCount.value}', const Color(0xFF10B981)),
            _buildStatDivider(),
            _buildStatItem('shift_morning_peak'.tr, '${controller.morningPeakCount.value}', const Color(0xFFF59E0B)),
            _buildStatDivider(),
            _buildStatItem('shift_evening_peak'.tr, '${controller.eveningPeakCount.value}', const Color(0xFF6366F1)),
          ],
        );
      }),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.w600),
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

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 24,
      color: const Color(0xFF334155),
    );
  }

  Widget _buildFilterTabs() {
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
                  color: isSelected ? null : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : const Color(0xFF334155),
                  ),
                ),
                child: Text(
                  controller.tabLabel(tab),
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF94A3B8),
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
  Widget _buildSlotTableRowCard(VehicleSlotModel slot) {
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
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isPaused
                  ? const Color(0xFFF59E0B).withValues(alpha: 0.35)
                  : const Color(0xFF334155),
            ),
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
                                style: const TextStyle(
                                  color: Colors.white,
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
                                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${slot.slotName} • ${slot.slotCode}',
                          style: const TextStyle(
                            color: Color(0xFF818CF8),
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
                  _buildStatusPill(slot.status),
                  _buildSlotActionMenu(slot),
                ],
              ),

              const SizedBox(height: 10),

              // Row 2: Transit Corridor Strip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.alt_route_rounded, color: Color(0xFF38BDF8), size: 15),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            routeLabel,
                            style: const TextStyle(
                              color: Colors.white,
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
                              color: const Color(0xFF334155),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              slot.routeCode!,
                              style: const TextStyle(
                                color: Color(0xFFCBD5E1),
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
                              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10.5),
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
                  _buildShiftBadge(slot.shiftType),
                  const SizedBox(width: 8),
                  const Icon(Icons.schedule_rounded, color: Color(0xFF94A3B8), size: 13),
                  const SizedBox(width: 4),
                  Text(
                    '${slot.startTime} - ${slot.endTime}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  _buildOperatingDaysPill(slot),
                ],
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(Icons.person_outline_rounded, color: Color(0xFF94A3B8), size: 14),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      slot.driverName ?? 'unassigned_driver'.tr,
                      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Explicit View Details & Edit Schedule Quick Actions
                  _buildMiniActionChip(
                    icon: Icons.visibility_outlined,
                    label: 'view_details'.tr,
                    useGradient: false,
                    onTap: () => controller.openDetailsPage(slot),
                  ),
                  if (controller.canUpdate) ...[
                    const SizedBox(width: 6),
                    _buildMiniActionChip(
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
  Widget _buildSlotCard(VehicleSlotModel slot) {
    return _buildSlotTableRowCard(slot);
  }

  Widget _buildMiniActionChip({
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
          color: useGradient ? null : const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: useGradient ? Colors.transparent : const Color(0xFF334155),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: useGradient ? Colors.white : const Color(0xFF38BDF8)),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: useGradient ? Colors.white : const Color(0xFFCBD5E1),
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOperatingDaysPill(VehicleSlotModel slot) {
    final isAll = slot.operatingDays.trim().toUpperCase() == 'ALL';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: isAll
            ? const Color(0xFF10B981).withValues(alpha: 0.14)
            : const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isAll
              ? const Color(0xFF10B981).withValues(alpha: 0.3)
              : const Color(0xFF334155),
        ),
      ),
      child: Text(
        isAll ? 'all_7_days'.tr : slot.operatingDays,
        style: TextStyle(
          color: isAll ? const Color(0xFF34D399) : const Color(0xFF94A3B8),
          fontSize: 9.5,
          fontWeight: FontWeight.bold,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildSlotActionMenu(VehicleSlotModel slot) {
    final isPaused = slot.status == 'paused';
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF94A3B8), size: 20),
      color: const Color(0xFF0F172A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF334155)),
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
              const Icon(Icons.visibility_outlined, color: Color(0xFF38BDF8), size: 17),
              const SizedBox(width: 8),
              Text('view_details'.tr, style: const TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
        ),
        if (controller.canUpdate)
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                const Icon(Icons.edit_outlined, color: Color(0xFF818CF8), size: 17),
                const SizedBox(width: 8),
                Text('edit_schedule'.tr, style: const TextStyle(color: Colors.white, fontSize: 12)),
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
                  color: isPaused ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                  size: 17,
                ),
                const SizedBox(width: 8),
                Text(
                  isPaused ? 'mark_active'.tr : 'pause_slot'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
        if (controller.canDelete)
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 17),
                const SizedBox(width: 8),
                Text('delete_slot'.tr, style: const TextStyle(color: Color(0xFFF87171), fontSize: 12)),
              ],
            ),
          ),
      ],
    );
  }

  /// 24-Hour Timetable Matrix View (00:00-24:00, matching VehicleSlotsPage.jsx)
  Widget _buildTimetableMatrixView() {
    final list = controller.filteredSlots;
    if (list.isEmpty) return _buildEmptyState();

    final hours = List<int>.generate(24, (i) => i);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF334155)),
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
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'hourly_transit_timeline'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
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
            const Divider(color: Color(0xFF334155), height: 1),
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
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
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
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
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
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      slot.routeName ?? slot.slotName,
                                      style: const TextStyle(
                                        color: Color(0xFF64748B),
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
                                        color: isActive ? null : const Color(0xFF0F172A),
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

  Widget _buildPaginationBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        border: Border(top: BorderSide(color: Color(0xFF1E293B))),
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
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
            );
          }),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded, color: Colors.white70),
                onPressed: controller.prevPage,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded, color: Colors.white70),
                onPressed: controller.nextPage,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.event_busy_rounded, color: Color(0xFF475569), size: 54),
          const SizedBox(height: 12),
          Text(
            'no_slots_scheduled'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'no_slots_scheduled_sub'.tr,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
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

  Widget _buildShiftBadge(String shift) {
    Color bg;
    Color text;
    final label = controller.shiftLabel(shift);

    switch (shift.toLowerCase()) {
      case 'morning_peak':
        bg = const Color(0xFFF59E0B).withValues(alpha: 0.15);
        text = const Color(0xFFFBBF24);
        break;
      case 'regular_day':
        bg = const Color(0xFF3B82F6).withValues(alpha: 0.15);
        text = const Color(0xFF60A5FA);
        break;
      case 'evening_peak':
        bg = const Color(0xFF6366F1).withValues(alpha: 0.15);
        text = const Color(0xFF818CF8);
        break;
      case 'night_shuttle':
        bg = const Color(0xFFA855F7).withValues(alpha: 0.15);
        text = const Color(0xFFC084FC);
        break;
      default:
        bg = const Color(0xFF64748B).withValues(alpha: 0.15);
        text = const Color(0xFF94A3B8);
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

  Widget _buildStatusPill(String status) {
    final st = status.toLowerCase();
    Color color;
    if (st == 'active') {
      color = const Color(0xFF10B981);
    } else if (st == 'in_transit' || st == 'running') {
      color = const Color(0xFF3B82F6);
    } else if (st == 'paused') {
      color = const Color(0xFFF59E0B);
    } else if (st == 'completed') {
      color = const Color(0xFFA855F7);
    } else {
      color = const Color(0xFF94A3B8);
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
