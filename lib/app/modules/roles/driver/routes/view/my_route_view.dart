import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../../utils/driver_colors.dart';
import '../../utils/driver_l10n.dart';
import '../controller/my_route_controller.dart';
import 'package:vmovexa/app/data/models/driver_models.dart';

class MyRouteView extends GetView<MyRouteController> {
  const MyRouteView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: _buildHeaderBar(p),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoadingActive.value && controller.rawActiveRoute.value == null) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.gradientBlue));
                }

                return RefreshIndicator(
                  color: AppTheme.gradientBlue,
                  backgroundColor: p.cardBg,
                  onRefresh: controller.onRefresh,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    children: [
                      _buildSectionTabs(p),
                      const SizedBox(height: 16),
                      if (controller.activeTab.value == 'active')
                        _buildActiveCorridorCockpit(p)
                      else
                        _buildCompletedTripsLog(p),
                      const SizedBox(height: 30),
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

  // =========================================================================
  // 1. Header Bar
  // =========================================================================
  Widget _buildHeaderBar(DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'driver_routes.assigned_routes_trips'.tr,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'driver_routes.manage_corridor_runs_sub'.tr,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Column(
              children: [
                InkWell(
                  onTap: controller.onRefresh,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: p.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.border),
                    ),
                    child: Icon(Icons.refresh, color: p.iconPrimary, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  // =========================================================================
  // 2. Dual Tab Selector with AppTheme.primaryGradient
  // =========================================================================
  Widget _buildSectionTabs(DriverPalette p) {
    final active = controller.activeTab.value;
    final inProgress = controller.isTripInProgress;
    final isCompleted = controller.isTripCompleted;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => controller.switchTab('active'),
              child: Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  gradient: active == 'active'
                      ? AppTheme.primaryGradient
                      : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: (inProgress || isCompleted) ? 12 : 0,
                        ),
                        child: Center(
                          child: Text(
                            'driver_routes.active_cockpit'.tr,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: active == 'active'
                                  ? Colors.white
                                  : p.textSecondary,
                              fontSize: 12,
                              fontWeight: active == 'active'
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),

                    if (inProgress || isCompleted)
                      Positioned(
                        right: 0,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: inProgress
                                ? const Color(0xFF34D399)
                                : (active == 'active' ? Colors.white : p.green),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: GestureDetector(
              onTap: () => controller.switchTab('completed'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  gradient: active == 'completed' ? AppTheme.primaryGradient : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'driver_routes.completed_trips_log'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: active == 'completed' ? Colors.white : p.textSecondary,
                          fontSize: 12,
                          fontWeight: active == 'completed' ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: active == 'completed' ? Colors.white.withValues(alpha: 0.25) : p.fieldBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${controller.totalCompleted.value}',
                        style: TextStyle(
                          color: active == 'completed' ? Colors.white : p.textPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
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
    );
  }

  // =========================================================================
  // TAB 1: ACTIVE CORRIDOR COCKPIT
  // =========================================================================
  Widget _buildActiveCorridorCockpit(DriverPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // KYC Warning Banner
        if (!controller.isDocumentsVerified) _buildKycWarningBanner(p),

        // Section A: Today's Assigned Shifts Timetable
        if (controller.todaySlots.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildTodaySlotsSection(p),
        ],

        // Section B: Main Cockpit Card
        const SizedBox(height: 14),
        if (controller.hasNoAssignments)
          _buildNoAssignmentCard(p)
        else
          _buildMainCockpitCard(p),

        // Section C: Waypoints & Stops
        if (!controller.hasNoAssignments) ...[
          const SizedBox(height: 16),
          _buildWaypointsSection(p),
          const SizedBox(height: 16),
          _buildVehicleDepotCard(p),
        ],
      ],
    );
  }

  // ---------------- KYC Warning Banner ----------------
  Widget _buildKycWarningBanner(DriverPalette p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.amberBannerBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.amber.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: p.amber, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(color: p.amberBannerSub, fontSize: 11.5, height: 1.4),
                    children: [
                      TextSpan(
                        text: '${'driver_routes.kyc_verification_required'.tr} ',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: 'driver_routes.kyc_verification_msg'.tr),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: controller.navigateToDocuments,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'driver_routes.upload_documents_btn'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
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

  // ---------------- Section A: Today's Shift Timetable Switcher ----------------
  Widget _buildTodaySlotsSection(DriverPalette p) {
    final slots = controller.todaySlots;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: [BoxShadow(color: p.cardShadow, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${'driver_routes.todays_assigned_shifts'.tr} (${slots.length})',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'driver_routes.select_shift_subtitle'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 10.5),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 124,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: slots.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final s = slots[index];
                final isSelected = controller.selectedSlotId.value == s.id;
                final badge = _getShiftBadge(p, s.shiftType);

                return GestureDetector(
                  onTap: () => controller.selectSlot(s),
                  child: Container(
                    width: 210,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (p.isDark ? const Color(0xFF1E1F30) : const Color(0xFFEFF6FF))
                          : p.fieldBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF1C68FD) : p.border,
                        width: isSelected ? 1.8 : 1,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: const Color(0xFF1C68FD).withValues(alpha: 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              )
                            ]
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [

                        Row(
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: badge['bg'] as Color,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  s.shiftTypeLabel != null && s.shiftTypeLabel!.isNotEmpty
                                      ? DriverL10n.localizeShiftType(s.shiftTypeLabel)
                                      : (badge['label'] as String),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: false,
                                  style: TextStyle(
                                    color: badge['text'] as Color,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            if (s.isInProgress) ...[
                              const SizedBox(width: 6),
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: p.green,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'driver_routes.live_in_transit'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ] else if (s.isCompleted) ...[
                              const SizedBox(width: 6),
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: p.greenPillBg,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: p.green.withValues(alpha: 0.5)),
                                  ),
                                  child: Text(
                                    'common.completed'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                    style: TextStyle(
                                      color: p.greenText,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ] else ...[
                              const SizedBox(width: 6),
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: p.bluePillBg,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: p.blue.withValues(alpha: 0.5)),
                                  ),
                                  child: Text(
                                    'driver_routes.scheduled'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                    style: TextStyle(
                                      color: p.blueText,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.routeName ?? '${s.startPoint ?? "—"} \u2794 ${s.endPoint ?? "—"}',
                              style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${s.busNumber ?? "—"} \u00B7 ${s.timeWindow ?? s.formattedStartTime ?? ""}',
                              style: TextStyle(color: p.amberText, fontSize: 10.5, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                s.isCompleted && s.duration != null && s.duration != '—'
                                    ? '${'driver_routes.duration_label'.tr} ${s.duration}'
                                    : (s.distanceKm != null ? '${s.distanceKm} ${'driver_routes.km'.tr}' : '—'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.textMuted, fontSize: 9.5),
                              ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.check_circle, color: Color(0xFF1C68FD), size: 14),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Section B: Empty State (No Assignment) ----------------
  Widget _buildNoAssignmentCard(DriverPalette p) {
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
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1C68FD).withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.directions_bus, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 16),
          Text(
            'driver_routes.no_active_route_assigned'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'driver_routes.no_active_route_msg'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 11.5, height: 1.4),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: controller.navigateToSchedule,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'driver_routes.view_7day_schedule'.tr,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Section B: Main High-Contrast Cockpit Card ----------------
  Widget _buildMainCockpitCard(DriverPalette p) {
    final r = controller.rawActiveRoute.value;
    final slot = controller.currentSlot;
    final inProgress = controller.isTripInProgress;
    final isCompleted = controller.isTripCompleted;

    final busNumber = r?.busNumber ?? slot?.busNumber ?? r?.vehicle?.busNumber ?? '—';
    final routeCode = r?.routeNumber ?? slot?.routeCode ?? '—';
    final routeName = r?.routeName ?? slot?.routeName ?? '${r?.origin ?? "—"} \u2794 ${r?.destination ?? "—"}';
    final shiftBadge = _getShiftBadge(p, slot?.shiftType);

    final departureTime = (isCompleted || inProgress ? r?.startedAtFormatted : slot?.formattedStartTime) ??
        r?.departureTime ??
        '—';
    final departureSubtitle = isCompleted
        ? 'driver_routes.trip_started_at'.tr
        : (inProgress ? 'driver_routes.departure_live'.tr : 'driver_routes.slot_departure'.tr);

    final endTimeVal = isCompleted
        ? (r?.endedAtFormatted ?? '—')
        : (slot?.formattedEndTime ?? r?.endTime ?? '—');
    final endSubtitle = isCompleted
        ? '${'driver_routes.duration_label'.tr} ${r?.duration ?? "—"}'
        : (slot?.timeWindow != null ? '${'driver_routes.window'.tr} ${slot!.timeWindow}' : 'driver_routes.slot_end_time'.tr);

    final distanceVal = r?.totalDistance != null
        ? DriverL10n.localizeDistanceString(r!.totalDistance)
        : (slot?.distanceKm != null ? '${slot!.distanceKm} ${'driver_routes.km'.tr}' : '—');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
        boxShadow: [BoxShadow(color: p.cardShadow, blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Bus & Route code + Shift badge & Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            busNumber,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          routeCode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.blueText, fontSize: 10, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      routeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.w700),
                    ),
                    if (slot?.slotCode != null) ...[
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.amberPillBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.amber.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          'slot_code_prefix'.trParams({'code': slot!.slotCode!}),
                          style: TextStyle(color: p.amberText, fontSize: 10, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: shiftBadge['bg'] as Color,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      slot?.shiftTypeLabel != null && slot!.shiftTypeLabel!.isNotEmpty
                          ? DriverL10n.localizeShiftType(slot.shiftTypeLabel)
                          : (shiftBadge['label'] as String),
                      style: TextStyle(color: shiftBadge['text'] as Color, fontSize: 9.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (inProgress)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.greenPillBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: p.green.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 5, height: 5, decoration: BoxDecoration(color: p.green, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text('driver_routes.live_in_transit'.tr, style: TextStyle(color: p.greenText, fontSize: 9, fontWeight: FontWeight.w800)),
                        ],
                      ),
                    )
                  else if (isCompleted)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('driver_routes.shift_run_completed'.tr, style: TextStyle(color: p.greenText, fontSize: 9, fontWeight: FontWeight.w800)),
                      ],
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: p.blue.withValues(alpha: 0.5)),
                      ),
                      child: Text('driver_routes.scheduled'.tr, style: TextStyle(color: p.blueText, fontSize: 9, fontWeight: FontWeight.w800)),
                    ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 3-Column Stats Row
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        departureSubtitle.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textSubtle, fontSize: 8.5, fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        departureTime,
                        style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w900, fontFamily: 'monospace'),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 32, color: p.divider),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        isCompleted ? 'driver_routes.trip_ended_at'.tr.toUpperCase() : 'driver_routes.slot_end_time'.tr.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textSubtle, fontSize: 8.5, fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        endTimeVal,
                        style: TextStyle(
                          color: isCompleted ? p.greenText : p.blueText,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'monospace',
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        endSubtitle,
                        style: TextStyle(color: p.textMuted, fontSize: 8.5),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(width: 1, height: 32, color: p.divider),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'driver_routes.corridor_distance'.tr.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textSubtle, fontSize: 8.5, fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        distanceVal,
                        style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w900, fontFamily: 'monospace'),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action Controls: Completed / In Progress / Scheduled
          if (isCompleted)
            _buildCompletedActionControls(p, r)
          else if (inProgress)
            _buildInProgressActionControls(p)
          else
            _buildStartTripButton(),
        ],
      ),
    );
  }

  // ---------------- Completed Action Controls ----------------
  Widget _buildCompletedActionControls(DriverPalette p, DriverActiveRouteData? r) {
    final tripCode = r?.tripCode ?? (r?.tripId != null ? 'TRIP-${r!.tripId}' : '—');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.green.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.green.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: p.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 14),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'driver_routes.shift_completed_success'.tr,
                            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w800),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: p.greenPillBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            tripCode,
                            style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.w800, fontFamily: 'monospace'),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'driver_routes.trip_recorded_history_sub'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 4 summary metric tiles
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text('driver_routes.trip_started_at'.tr.toUpperCase(), style: TextStyle(color: p.textSubtle, fontSize: 7.5, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                      const SizedBox(height: 2),
                      Text(r?.startedAtFormatted ?? '—', style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.w800, fontFamily: 'monospace'), textAlign: TextAlign.center),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text('driver_routes.trip_ended_at'.tr.toUpperCase(), style: TextStyle(color: p.textSubtle, fontSize: 7.5, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                      const SizedBox(height: 2),
                      Text(r?.endedAtFormatted ?? '—', style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.w800, fontFamily: 'monospace'), textAlign: TextAlign.center),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text('driver_routes.voyage_duration'.tr.toUpperCase(), style: TextStyle(color: p.textSubtle, fontSize: 7.5, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                      const SizedBox(height: 2),
                      Text(r?.duration ?? '—', style: TextStyle(color: p.greenText, fontSize: 11, fontWeight: FontWeight.w800, fontFamily: 'monospace'), textAlign: TextAlign.center),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text('driver_routes.distance_covered'.tr.toUpperCase(), style: TextStyle(color: p.textSubtle, fontSize: 7.5, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
                      const SizedBox(height: 2),
                      Text(r?.coveredKm != null ? '${r!.coveredKm} ${'driver_routes.km'.tr}' : '—', style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.w800, fontFamily: 'monospace'), textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => controller.switchTab('completed'),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: p.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.border),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assignment_outlined, color: p.blueText, size: 14),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'driver_routes.view_log'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: controller.isActionLoading.value
                      ? null
                      : () => controller.onStartTrip(forceNew: true),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: controller.isActionLoading.value
                        ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.play_arrow, color: Colors.white, size: 15),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'driver_routes.start_additional_run'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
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

  // ---------------- In Progress Action Controls ----------------
  Widget _buildInProgressActionControls(DriverPalette p) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: p.greenPillBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.green.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: p.green, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'driver_routes.live_voyage_in_progress'.tr,
                  style: TextStyle(color: p.greenText, fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: controller.isActionLoading.value
              ? null
              : () {
                  Get.dialog(
                    AlertDialog(
                      backgroundColor: p.dialogBg,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      title: Text(
                        'end_current_trip_q'.tr,
                        style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      content: Text(
                        'end_current_trip_msg'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 12.5),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Get.back(),
                          child: Text('cancel'.tr, style: TextStyle(color: p.textMuted)),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p.red,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () {
                            Get.back();
                            controller.onEndTrip();
                          },
                          child: Text('driver_routes.end_trip_save_run'.tr, style: const TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE11D48), Color(0xFFDC2626)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: p.red.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: controller.isActionLoading.value
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle_outline, color: Colors.white, size: 17),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'driver_routes.end_trip_save_run'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // ---------------- Scheduled: Start Trip Button ----------------
  Widget _buildStartTripButton() {
    return GestureDetector(
      onTap: controller.isActionLoading.value ? null : () => controller.onStartTrip(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1C68FD).withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: controller.isActionLoading.value
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_arrow, color: Colors.white, size: 19),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'driver_routes.start_trip_btn'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ---------------- Section C: Waypoints & Stops Timeline ----------------
  Widget _buildWaypointsSection(DriverPalette p) {
    final stops = controller.rawActiveRoute.value?.stops ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: [BoxShadow(color: p.cardShadow, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_outlined, color: p.blueText, size: 17),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'driver_routes.route_stations_stops'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${stops.length} ${'driver_routes.designated_stations_sub'.tr}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (stops.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: Text(
                  'driver_routes.no_waypoints_recorded'.tr,
                  style: TextStyle(color: p.textSubtle, fontSize: 11),
                ),
              ),
            )
          else
            Column(
              children: List.generate(stops.length, (idx) {
                final stop = stops[idx];
                final isStart = (stop.type?.toLowerCase() == 'start') || (stop.order == 1) || (idx == 0);
                final isEnd = (stop.type?.toLowerCase() == 'end') || (stop.order == stops.length) || (idx == stops.length - 1);
                final isLast = idx == stops.length - 1;

                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Timeline dot and connecting vertical line
                      Column(
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              gradient: isStart ? AppTheme.primaryGradient : null,
                              color: isEnd ? p.red : (isStart ? null : p.fieldBg),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isStart ? Colors.transparent : (isEnd ? p.red : p.borderStrong),
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${idx + 1}',
                              style: TextStyle(
                                color: (isStart || isEnd) ? Colors.white : p.textPrimary,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 1.5,
                                color: p.divider,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      // Stop details
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            stop.name ?? '—',
                                            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w700),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (isStart) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                            decoration: BoxDecoration(
                                              color: p.bluePillBg,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text('driver_routes.origin_depot'.tr, style: TextStyle(color: p.blueText, fontSize: 8.5, fontWeight: FontWeight.w700)),
                                          ),
                                        ] else if (isEnd) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                            decoration: BoxDecoration(
                                              color: p.redPillBg,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text('driver_routes.terminus'.tr, style: TextStyle(color: p.redText, fontSize: 8.5, fontWeight: FontWeight.w700)),
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (stop.eta != null && stop.eta!.isNotEmpty)
                                      Text(
                                        '${'driver_routes.eta'.tr} ${stop.eta}',
                                        style: TextStyle(color: p.textMuted, fontSize: 10),
                                      ),
                                  ],
                                ),
                              ),
                              if (stop.distance != null && stop.distance!.isNotEmpty)
                                Text(
                                  DriverL10n.localizeDistanceString(stop.distance),
                                  style: TextStyle(color: p.textSecondary, fontSize: 10.5, fontFamily: 'monospace', fontWeight: FontWeight.w700),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  // ---------------- Section C: Assigned Bus & Base Terminal ----------------
  Widget _buildVehicleDepotCard(DriverPalette p) {
    final r = controller.rawActiveRoute.value;
    final slot = controller.currentSlot;
    final v = r?.vehicle ?? r?.assignedBus;
    final depot = r?.depot ?? v?.depot;
    final fleet = r?.fleet ?? v?.fleet;

    final busNumber = r?.busNumber ?? slot?.busNumber ?? v?.busNumber ?? '—';
    final model = v?.model ?? slot?.vehicleModel ?? '—';
    final depotName = depot?.name ?? '—';
    final fleetName = fleet?.name ?? '—';
    final s = slot;
    final timeWindow = s?.timeWindow ??
        (s != null && s.formattedStartTime != null && s.formattedEndTime != null
            ? '${s.formattedStartTime} - ${s.formattedEndTime}'
            : '—');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: [BoxShadow(color: p.cardShadow, blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.directions_bus, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'driver_routes.assigned_bus_depot'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'driver_routes.operational_vehicle_depot_sub'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow(p, 'driver_routes.bus_registration'.tr, busNumber, isBold: true, isMono: true),
          _buildInfoRow(p, 'driver_routes.vehicle_model'.tr, model),
          _buildInfoRow(p, 'driver_routes.home_depot_base'.tr, depotName),
          _buildInfoRow(p, 'driver_routes.operating_fleet'.tr, fleetName),
          _buildInfoRow(p, 'driver_routes.scheduled_window'.tr, timeWindow, color: p.amberText),
          const SizedBox(height: 8),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 8),
          // Collapsible Hardware & Specs Toggle
          GestureDetector(
            onTap: controller.toggleTechDetails,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  controller.showTechDetails.value
                      ? 'driver_routes.hide_hardware_specs'.tr
                      : 'driver_routes.view_hardware_specs'.tr,
                  style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.w700),
                ),
                Icon(Icons.tune, color: p.blueText, size: 14),
              ],
            ),
          ),
          if (controller.showTechDetails.value) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.border),
              ),
              child: Column(
                children: [
                  _buildInfoRow(p, 'driver_routes.vehicle_type'.tr, v?.vehicleType ?? '—'),
                  _buildInfoRow(p, 'driver_routes.seating_capacity'.tr, v?.capacity != null ? 'drv_seats_count'.trParams({'count': '${v!.capacity}'}) : '—'),
                  _buildInfoRow(p, 'driver_routes.unit_code'.tr, v?.code ?? '—', isMono: true),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(DriverPalette p, String label, String value, {bool isBold = false, bool isMono = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textMuted, fontSize: 11),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color ?? p.textPrimary,
                fontSize: 11.5,
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
                fontFamily: isMono ? 'monospace' : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 2: COMPLETED TRIPS LOG
  // =========================================================================
  Widget _buildCompletedTripsLog(DriverPalette p) {
    final trips = controller.completedTrips;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search & Count Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Column(
            children: [
              TextField(
                controller: controller.searchController,
                onChanged: controller.onSearchChanged,
                style: TextStyle(color: p.textPrimary, fontSize: 12),
                decoration: InputDecoration(
                  icon: Icon(Icons.search, color: p.iconMuted, size: 18),
                  hintText: 'driver_routes.search_trips_ph'.tr,
                  hintStyle: TextStyle(color: p.textSubtle, fontSize: 11.5),
                  border: InputBorder.none,
                  isDense: true,
                  suffixIcon: controller.searchQuery.value.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: p.iconMuted, size: 16),
                          onPressed: controller.clearSearch,
                        )
                      : null,
                ),
              ),
              Divider(color: p.divider, height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${'driver_routes.total_completed_trips'.tr} ${controller.totalCompleted.value}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: controller.navigateToSchedule,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'driver_routes.shift_timetable'.tr,
                          style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                        Icon(Icons.chevron_right, color: p.blueText, size: 15),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        if (controller.isLoadingCompleted.value)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: CircularProgressIndicator(color: AppTheme.gradientBlue)),
          )
        else if (trips.isEmpty)
          _buildEmptyCompletedTrips(p)
        else
          Column(
            children: [
              ...trips.map((trip) => _buildTripCard(p, trip)),
              const SizedBox(height: 12),
              _buildPaginationBar(p),
            ],
          ),

        // Trip details modal if selected
        if (controller.selectedTripDetails.value != null)
          _buildTripDetailsModal(p, controller.selectedTripDetails.value!),
      ],
    );
  }

  // ---------------- Empty State for Completed Trips ----------------
  Widget _buildEmptyCompletedTrips(DriverPalette p) {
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
          Icon(Icons.history_toggle_off, color: p.textSubtle, size: 40),
          const SizedBox(height: 12),
          Text(
            'driver_routes.no_completed_trips'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            controller.searchQuery.value.isNotEmpty
                ? 'drv_no_trips_search_match'.trParams({'query': controller.searchQuery.value})
                : 'driver_routes.no_completed_trips_sub'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 11, height: 1.4),
            textAlign: TextAlign.center,
          ),
          if (controller.searchQuery.value.isNotEmpty) ...[
            const SizedBox(height: 14),
            TextButton(
              onPressed: controller.clearSearch,
              child: Text('driver_routes.clear_search'.tr, style: TextStyle(color: p.blueText, fontSize: 11.5, fontWeight: FontWeight.w700)),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------- Completed Trip Card ----------------
  Widget _buildTripCard(DriverPalette p, DriverTripItem trip) {
    final dateStr = _formatDate(trip.startedAt);
    final startTimeStr = _formatTime(trip.startedAt);
    final endTimeStr = _formatTime(trip.endedAt);
    final durationStr = trip.duration ?? _computeDuration(trip.startedAt, trip.endedAt);
    final distanceStr = (trip.coveredKm != null &&
            trip.coveredKm.toString() != '0.00' &&
            trip.coveredKm.toString() != '0')
        ? trip.coveredKm
        : (trip.distanceKm ?? '—');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
        boxShadow: [BoxShadow(color: p.cardShadow, blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Trip Code & Date + Completed Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.tripCode ?? 'TRIP-${trip.id ?? "—"}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'monospace',
                      ),
                    ),
                    Text(
                      dateStr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textSubtle, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: p.greenPillBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.green.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: p.green, size: 11),
                    const SizedBox(width: 4),
                    Text(
                      'common.completed'.tr,
                      style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 8),

          // Row 2: Bus Number & Model
          Row(
            children: [
              Icon(Icons.directions_bus, color: p.blueText, size: 15),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  trip.busNumber ?? '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w800, fontFamily: 'monospace'),
                ),
              ),
              if (trip.vehicleModel != null && trip.vehicleModel!.isNotEmpty) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '\u00B7 ${trip.vehicleModel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textMuted, fontSize: 11),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 4),

          // Route Name
          Text(
            trip.routeName ?? '${trip.origin ?? "—"} \u2794 ${trip.destination ?? "—"}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
          ),

          const SizedBox(height: 8),

          // Row 3: Timings, Duration, Distance & Summary Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$startTimeStr – $endTimeStr',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.w700, fontFamily: 'monospace'),
                    ),
                    Text(
                      '${'driver_routes.duration_label'.tr} $durationStr  \u00B7  ${distanceStr != null ? DriverL10n.formatDistanceKm(distanceStr) : "—"}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.greenText, fontSize: 10, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _showTripDetailsDialog(p, trip),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.visibility_outlined, color: p.blueText, size: 13),
                      const SizedBox(width: 4),
                      Text(
                        'driver_routes.summary'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 10.5, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- Pagination Controls ----------------
  Widget _buildPaginationBar(DriverPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: controller.currentPage.value > 1
                ? () => controller.changePage(controller.currentPage.value - 1)
                : null,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: controller.currentPage.value > 1 ? p.fieldBg : p.subtleOverlay,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('previous'.tr, style: TextStyle(color: controller.currentPage.value > 1 ? p.textPrimary : p.textSubtle, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
          Text(
            '${'gov_billing.page'.tr} ${controller.currentPage.value} ${'gov_billing.of'.tr} ${controller.totalPages.value}',
            style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.w700),
          ),
          InkWell(
            onTap: controller.currentPage.value < controller.totalPages.value
                ? () => controller.changePage(controller.currentPage.value + 1)
                : null,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: controller.currentPage.value < controller.totalPages.value ? p.fieldBg : p.subtleOverlay,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('next'.tr, style: TextStyle(color: controller.currentPage.value < controller.totalPages.value ? p.textPrimary : p.textSubtle, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Completed Trip Details Modal ----------------
  void _showTripDetailsDialog(DriverPalette p, DriverTripItem trip) {
    controller.openTripDetails(trip);
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: SingleChildScrollView(
          child: _buildTripDetailsModal(p, trip),
        ),
      ),
    ).then((_) {
      controller.closeTripDetails();
    });
  }

  Widget _buildTripDetailsModal(DriverPalette p, DriverTripItem trip) {
    final displayDistance = (trip.coveredKm != null &&
            trip.coveredKm.toString() != '0.00' &&
            trip.coveredKm.toString() != '0')
        ? DriverL10n.formatDistanceKm(trip.coveredKm)
        : (trip.distanceKm != null ? DriverL10n.formatDistanceKm(trip.distanceKm) : '—');

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.dialogBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1C68FD).withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(
            color: p.cardShadow,
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.route, color: Colors.white, size: 16),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trip.tripCode ?? 'TRIP-${trip.id ?? "—"}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w900, fontFamily: 'monospace'),
                          ),
                          Text(
                            'driver_routes.trip_summary_title'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.textMuted, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () {
                  controller.closeTripDetails();
                  if (Get.isDialogOpen == true) Get.back();
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.close, color: p.iconSecondary, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 12),
          // Corridor route
          _buildInfoRow(p, 'driver_routes.corridor_route'.tr, trip.routeName ?? '${trip.origin ?? "—"} \u2794 ${trip.destination ?? "—"}'),
          _buildInfoRow(p, 'driver_routes.bus_registration'.tr, trip.busNumber ?? '—', isMono: true),
          _buildInfoRow(p, 'driver_routes.distance_covered'.tr, displayDistance),
          _buildInfoRow(p, 'driver_routes.departure'.tr, _formatTime(trip.startedAt), isMono: true),
          _buildInfoRow(p, 'driver_routes.arrival'.tr, _formatTime(trip.endedAt), isMono: true),
          _buildInfoRow(p, 'driver_routes.run_time'.tr, trip.duration ?? _computeDuration(trip.startedAt, trip.endedAt), color: p.greenText),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () {
                controller.closeTripDetails();
                if (Get.isDialogOpen == true) Get.back();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.border),
                ),
                child: Text('driver_routes.close'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // Helper Functions
  // =========================================================================
  Map<String, dynamic> _getShiftBadge(DriverPalette p, String? shiftType) {
    final type = (shiftType ?? '').toLowerCase();
    if (type.contains('morning')) {
      return {
        'bg': p.amberPillBg,
        'text': p.amberText,
        'label': 'driver_routes.morning_peak'.tr,
      };
    }
    if (type.contains('evening')) {
      return {
        'bg': p.purple.withValues(alpha: p.isDark ? 0.15 : 0.12),
        'text': p.purpleText,
        'label': 'driver_routes.evening_peak'.tr,
      };
    }
    if (type.contains('night')) {
      return {
        'bg': p.indigo.withValues(alpha: p.isDark ? 0.18 : 0.12),
        'text': p.indigoText,
        'label': 'driver_routes.night_shuttle'.tr,
      };
    }
    return {
      'bg': p.bluePillBg,
      'text': p.blueText,
      'label': type == 'regular_day'
          ? 'driver_routes.regular_day'.tr
          : DriverL10n.localizeShiftType(shiftType),
    };
  }

  String _formatDate(String? raw) => DriverL10n.formatDateString(raw);

  String _formatTime(String? raw) => DriverL10n.formatTimeString(raw, padHour: false);

  String _computeDuration(String? startRaw, String? endRaw) =>
      DriverL10n.computeDuration(startRaw, endRaw);
}
