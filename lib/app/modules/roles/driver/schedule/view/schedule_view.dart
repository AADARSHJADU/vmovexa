import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/driver_models.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/custom_button.dart';
import '../../utils/driver_colors.dart';
import '../../utils/driver_l10n.dart';
import '../controller/schedule_controller.dart';

class ScheduleView extends GetView<ScheduleController> {
  const ScheduleView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header with Refresh and Active Corridor CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: _buildHeader(p),
            ),
            const SizedBox(height: 12),

            // Main Tab Switcher (Today / Upcoming / All) with AppTheme.primaryGradient
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildTabSwitcher(p),
            ),
            const SizedBox(height: 10),

            // Scrollable Content
            Expanded(
              child: RefreshIndicator(
                color: AppTheme.gradientBlue,
                backgroundColor: p.cardBg,
                onRefresh: controller.onRefresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search and Filter Bar
                      _buildSearchAndFilters(p),
                      const SizedBox(height: 14),

                      // KPI Metrics Summary Card
                      _buildKpiSummaryCard(p),
                      const SizedBox(height: 16),

                      // Shift Cards List
                      _buildShiftList(p),
                      const SizedBox(height: 24),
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

  // ---------------- Header ----------------
  Widget _buildHeader(DriverPalette p) {
    final canPop = Navigator.canPop(Get.context!);
    return Row(
      children: [
        if (canPop) ...[
          IconButton(
            icon: Icon(Icons.arrow_back, color: p.iconPrimary, size: 22),
            onPressed: controller.onBackPressed,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'shift_schedule_timetable'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'shift_schedule_sub'.tr,
                style: TextStyle(
                  color: p.textMuted,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(Icons.refresh_rounded, color: p.iconPrimary, size: 22),
          onPressed: controller.onRefresh,
          tooltip: 'refresh'.tr,
        ),
        const SizedBox(width: 4),
        InkWell(
          onTap: controller.openLiveCockpit,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.gradientBlue.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.speed_rounded, color: Colors.white, size: 14),
                const SizedBox(width: 4),
                Text(
                  'cockpit'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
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
  }

  // ---------------- Tab Switcher with Primary Gradient ----------------
  Widget _buildTabSwitcher(DriverPalette p) {
    return Obx(() {
      final selected = controller.selectedTabIndex.value;
      final tabs = [
        {'index': 0, 'label': '${'todays_shifts_tab'.tr} (${controller.todayCount.value})'},
        {'index': 1, 'label': '${'upcoming_duty_tab'.tr} (${controller.upcomingCount.value})'},
        {'index': 2, 'label': 'all_shifts_tab'.tr},
      ];

      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.border),
        ),
        child: Row(
          children: tabs.map((t) {
            final idx = t['index'] as int;
            final isSelected = selected == idx;
            return Expanded(
              child: InkWell(
                onTap: () => controller.selectTab(idx),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        t['label'] as String,
                        style: TextStyle(
                          color: isSelected ? Colors.white : p.textSecondary,
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (isSelected) ...[
                        const SizedBox(height: 3),
                        Container(
                          width: 20,
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  // ---------------- Search & Filter Section ----------------
  Widget _buildSearchAndFilters(DriverPalette p) {
    return Column(
      children: [
        // Search Input
        Container(
          height: 44,
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.border),
          ),
          child: TextField(
            controller: controller.searchController,
            style: TextStyle(color: p.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'search_shifts_hint'.tr,
              hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
              prefixIcon: Icon(Icons.search_rounded, color: p.iconMuted, size: 18),
              suffixIcon: Obx(() {
                if (controller.searchQuery.value.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  icon: Icon(Icons.close_rounded, color: p.iconMuted, size: 16),
                  onPressed: () {
                    controller.searchController.clear();
                    controller.searchQuery.value = '';
                  },
                );
              }),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 11),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Shift Type Filters (Horizontal Chips)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Obx(() {
            final activeType = controller.shiftTypeFilter.value;
            final typeOptions = [
              {'key': 'ALL', 'label': 'all_shift_types'.tr},
              {'key': 'morning', 'label': 'morning_peak'.tr},
              {'key': 'evening', 'label': 'evening_peak'.tr},
              {'key': 'night', 'label': 'night_shuttle'.tr},
            ];

            return Row(
              children: typeOptions.map((opt) {
                final isSelected = activeType == opt['key'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => controller.setShiftTypeFilter(opt['key']!),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: isSelected ? AppTheme.primaryGradient : null,
                        color: isSelected ? null : p.cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? Colors.transparent : p.border,
                        ),
                      ),
                      child: Text(
                        opt['label']!,
                        style: TextStyle(
                          color: isSelected ? Colors.white : p.textSecondary,
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          }),
        ),
      ],
    );
  }

  // ---------------- KPI Summary Card ----------------
  Widget _buildKpiSummaryCard(DriverPalette p) {
    return Obx(() {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
          boxShadow: [
            BoxShadow(color: p.cardShadow, blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _buildMetricCol(
                p: p,
                title: 'shifts'.tr,
                value: '${controller.currentFilteredShifts.length}',
                icon: Icons.event_note_rounded,
                color: p.indigo,
              ),
            ),
            Container(width: 1, height: 36, color: p.divider),
            Expanded(
              child: _buildMetricCol(
                p: p,
                title: 'corridor_distance'.tr,
                value: DriverL10n.formatDistanceKm(controller.todayTotalDistanceKm.toStringAsFixed(1)),
                icon: Icons.route_outlined,
                color: p.cyan,
              ),
            ),
            Container(width: 1, height: 36, color: p.divider),
            Expanded(
              child: _buildMetricCol(
                p: p,
                title: 'timetable_shift'.tr,
                value: controller.todayTotalDuration.value,
                icon: Icons.access_time_rounded,
                color: p.green,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildMetricCol({
    required DriverPalette p,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w900,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: TextStyle(
            color: p.textMuted,
            fontSize: 9.5,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ---------------- Shift List ----------------
  Widget _buildShiftList(DriverPalette p) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.gradientBlue),
            ),
          ),
        );
      }

      final shifts = controller.currentFilteredShifts;
      if (shifts.isEmpty) {
        return _buildEmptyState(p);
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: shifts.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final shift = shifts[index];
          return _buildShiftCard(p, shift);
        },
      );
    });
  }

  Widget _buildEmptyState(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.subtleOverlay,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calendar_month_outlined,
              size: 44,
              color: p.iconMuted,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'no_scheduled_shifts'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            controller.searchQuery.value.isNotEmpty
                ? 'no_shifts_matched_filter'.tr
                : 'no_trips_scheduled_today'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 18),
          if (controller.searchQuery.value.isNotEmpty)
            CustomButton(
              text: 'clear_all_filters'.tr,
              onTap: controller.clearFilters,
              width: 170,
              height: 40,
            )
          else
            CustomButton(
              text: 'active_corridor_cockpit'.tr,
              prefixIcon: const Icon(Icons.speed_rounded, size: 16, color: Colors.white),
              onTap: controller.openLiveCockpit,
              width: 220,
              height: 42,
            ),
        ],
      ),
    );
  }

  // ---------------- Shift Card Matching Web Admin Panel ----------------
  Widget _buildShiftCard(DriverPalette p, DriverShiftItem shift) {
    final isCompleted = shift.isCompleted || (shift.status ?? '').toLowerCase() == 'completed';
    final isInTransit = shift.isInTransit || (shift.status ?? '').toLowerCase().contains('transit');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isInTransit
              ? AppTheme.gradientBlue.withValues(alpha: 0.6)
              : isCompleted
                  ? p.green.withValues(alpha: 0.45)
                  : p.border,
          width: isInTransit ? 1.4 : 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: isInTransit ? AppTheme.gradientBlue.withValues(alpha: 0.14) : p.cardShadow,
            blurRadius: isInTransit ? 10 : 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Route Number, Bus, Slot Code, Date, Shift Type, Status
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: p.indigo.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: p.indigo.withValues(alpha: 0.35)),
                ),
                child: Text(
                  shift.routeNumber ?? '—',
                  style: TextStyle(
                    color: p.indigoText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shift.busNumber ?? '—',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  if (shift.slotCode != null && shift.slotCode!.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.amberPillBg,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: p.amber.withValues(alpha: 0.35)),
                      ),
                      child: Text(
                        shift.slotCode!,
                        style: TextStyle(
                          color: p.amberText,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ]
                ],
              ),

            ],
          ),
          const SizedBox(height: 8),

          // Date & Shift Type subtitle
          Row(
            children: [
              Flexible(
                child: Text(
                  shift.date ?? 'today'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (shift.shiftTypeLabel != null && shift.shiftTypeLabel!.isNotEmpty) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: p.amberPillBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      DriverL10n.localizeShiftType(shift.shiftTypeLabel),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.amberText,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 5),
              _buildStatusPill(p, isCompleted, isInTransit, DriverL10n.localizeLabel(shift.status ?? 'Scheduled')),
            ],
          ),
          const SizedBox(height: 10),

          // Corridor Title
          Text(
            shift.routeName ?? '${DriverL10n.localizeLabel(shift.startDepot ?? 'Depot')} ➔ ${DriverL10n.localizeLabel(shift.endDepot ?? 'Terminus')}',
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            '${DriverL10n.localizeLabel(shift.startDepot ?? 'Origin')} → ${DriverL10n.localizeLabel(shift.endDepot ?? 'Destination')}',
            style: TextStyle(
              color: p.textMuted,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),

          // 4-Item Telemetry Matrix (Web Admin Panel Exact Replica)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildTelemetryCell(
                    p: p,
                    label: 'timetable_shift'.tr,
                    value: '${shift.startTime ?? '—'} – ${shift.endTime ?? '—'}',
                    sub: shift.duration != null ? '${'duration'.tr}: ${shift.duration}' : null,
                  ),
                ),
                Container(width: 1, height: 28, color: p.divider),
                Expanded(
                  child: _buildTelemetryCell(
                    p: p,
                    label: 'corridor_distance'.tr,
                    value: DriverL10n.localizeDistanceString(shift.distance),
                    sub: 'commercial_corridor'.tr,
                  ),
                ),
                Container(width: 1, height: 28, color: p.divider),
                Expanded(
                  child: _buildTelemetryCell(
                    p: p,
                    label: 'headway_frequency'.tr,
                    value: DriverL10n.localizeLabel(shift.frequency ?? '15 mins'),
                    hasPulse: true,
                  ),
                ),
                Container(width: 1, height: 28, color: p.divider),
                Expanded(
                  child: _buildTelemetryCell(
                    p: p,
                    label: 'vehicle_bus'.tr,
                    value: shift.busNumber ?? '—',
                    sub: 'assigned'.tr,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Dual Action Row: "View Details" & "Dispatch / Cockpit"
          Row(
            children: [
              // View Details Button (Outline)
              Expanded(
                child: InkWell(
                  onTap: () => _showShiftDetailsModal(p, shift),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: p.fieldBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.borderStrong),
                    ),
                    child: Center(
                      child: Text(
                        'view_shift_details'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Primary Action Button (AppTheme.primaryGradient)
              Expanded(
                child: InkWell(
                  onTap: () => controller.onDispatchRoute(shift),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: isCompleted ? null : AppTheme.primaryGradient,
                      color: isCompleted ? p.fieldBg : null,
                      borderRadius: BorderRadius.circular(10),
                      border: isCompleted ? Border.all(color: p.borderStrong) : null,
                      boxShadow: isCompleted
                          ? null
                          : [
                              BoxShadow(
                                color: AppTheme.gradientBlue.withValues(alpha: 0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isCompleted
                              ? Icons.check_circle_outline_rounded
                              : isInTransit
                                  ? Icons.speed_rounded
                                  : Icons.play_arrow_rounded,
                          size: 16,
                          color: isCompleted ? p.textPrimary : Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            isCompleted
                                ? 'view_shift_summary'.tr
                                : isInTransit
                                    ? 'open_live_cockpit'.tr
                                    : 'dispatch_this_route'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isCompleted ? p.textPrimary : Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(DriverPalette p, bool isCompleted, bool isInTransit, String status) {
    if (isCompleted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
        decoration: BoxDecoration(
          color: p.greenPillBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: p.green.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_rounded, color: p.green, size: 12),
            const SizedBox(width: 4),
            Text(
              'completed'.tr,
              style: TextStyle(
                color: p.greenText,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    } else if (isInTransit) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
        decoration: BoxDecoration(
          color: p.greenPillBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: p.green.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: p.green,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              'live_in_transit'.tr,
              style: TextStyle(
                color: p.greenText,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: p.bluePillBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: p.blue.withValues(alpha: 0.35)),
      ),
      child: Text(
        'scheduled_ready'.tr,
        style: TextStyle(
          color: p.blueText,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTelemetryCell({
    required DriverPalette p,
    required String label,
    required String value,
    String? sub,
    bool hasPulse = false,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: p.textMuted,
            fontSize: 8.5,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasPulse) ...[
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: p.green,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 3),
            ],
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        if (sub != null) ...[
          const SizedBox(height: 1),
          Text(
            sub,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 8,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  // ---------------- Shift Details BottomSheet ----------------
  void _showShiftDetailsModal(DriverPalette p, DriverShiftItem shift) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: p.borderStrong, width: 1.5)),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle Bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.dragHandle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Modal Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shift.routeName ?? 'drv_corridor_route'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${DriverL10n.localizeLabel(shift.startDepot ?? 'Depot')} ➔ ${DriverL10n.localizeLabel(shift.endDepot ?? 'Terminus')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.indigo.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: p.indigo.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      shift.routeNumber ?? '—',
                      style: TextStyle(
                        color: p.indigoText,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: p.divider, height: 1),
              const SizedBox(height: 14),

              // Info Grid
              _buildModalRow(p, 'date'.tr, DriverL10n.localizeLabel(shift.date ?? 'Today')),
              _buildModalRow(p, 'timetable_shift'.tr, '${shift.startTime ?? '—'} – ${shift.endTime ?? '—'}'),
              _buildModalRow(p, 'vehicle_assigned'.tr, shift.busNumber ?? '—'),
              if (shift.slotCode != null) _buildModalRow(p, 'slot_code'.tr, shift.slotCode!),
              if (shift.shiftTypeLabel != null) _buildModalRow(p, 'shift_type'.tr, DriverL10n.localizeShiftType(shift.shiftTypeLabel)),
              if (shift.distance != null) _buildModalRow(p, 'corridor_distance'.tr, DriverL10n.localizeDistanceString(shift.distance)),
              _buildModalRow(p, 'headway_frequency'.tr, DriverL10n.localizeLabel(shift.frequency ?? '15 mins')),

              const SizedBox(height: 20),
              CustomButton(
                text: 'dispatch_this_route'.tr,
                prefixIcon: const Icon(Icons.speed_rounded, size: 16, color: Colors.white),
                onTap: () {
                  Get.back();
                  controller.onDispatchRoute(shift);
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildModalRow(DriverPalette p, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
