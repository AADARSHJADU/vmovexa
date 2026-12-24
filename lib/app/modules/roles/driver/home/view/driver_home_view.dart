import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/driver_models.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/theme_toggle_button.dart';
import '../../utils/driver_colors.dart';
import '../../utils/driver_l10n.dart';
import '../controller/driver_home_controller.dart';

class DriverHomeView extends GetView<DriverHomeController> {
  const DriverHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: _buildHeader(p),
            ),
            Expanded(
              child: Obx(
                () => controller.isLoading.value &&
                        controller.shiftSchedules.isEmpty &&
                        !controller.hasActiveRoute
                    ? const Center(child: CircularProgressIndicator(color: AppTheme.gradientBlue))
                    : RefreshIndicator(
                        color: AppTheme.gradientBlue,
                        backgroundColor: p.cardBg,
                        onRefresh: controller.onRefresh,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            const SizedBox(height: 8),
                            _buildGreeting(p),
                            const SizedBox(height: 14),
                            _buildVerificationBanner(p),
                            const SizedBox(height: 4),
                            _buildActiveRouteCockpitCard(p),
                            const SizedBox(height: 16),
                            _buildShiftScheduleCard(p),
                            const SizedBox(height: 16),
                            _buildQuickActionsCard(p),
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

  // ---------------- Header (Menu + Theme Toggle + Bell) ----------------
  Widget _buildHeader(DriverPalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: controller.onMenuTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(Icons.menu_rounded, color: p.iconPrimary, size: 26),
          ),
        ),
        Row(
          children: [
            const ThemeToggleButton(),
            const SizedBox(width: 10),
            // Notification Bell
            Obx(
              () => GestureDetector(
                onTap: controller.onNotificationBellTap,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.border),
                      ),
                      child: SvgPicture.asset(
                        'assets/icons/notification.svg',
                        width: 20,
                        height: 20,
                      ),
                    ),
                    if (controller.notificationCount.value > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Text(
                            '${controller.notificationCount.value}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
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

  // ---------------- Greeting with Verification Badge ----------------
  Widget _buildGreeting(DriverPalette p) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${'good_morning'.tr} ${DriverL10n.localizeLabel(controller.driverName.value)}!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // KYC Verified / Pending Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: controller.isDocumentsVerified.value
                      ? p.greenPillBg
                      : p.amberPillBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (controller.isDocumentsVerified.value ? p.green : p.amber)
                        .withValues(alpha: 0.6),
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      controller.isDocumentsVerified.value
                          ? Icons.check_circle_rounded
                          : Icons.access_time_rounded,
                      color: controller.isDocumentsVerified.value
                          ? p.green
                          : p.amber,
                      size: 13,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        controller.isDocumentsVerified.value
                            ? 'kyc_verified'.tr
                            : 'verification_pending'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: controller.isDocumentsVerified.value
                              ? p.greenText
                              : p.amberText,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Flexible(
                child: Text(
                  'safe_corridor_transit'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textMuted, fontSize: 11.5),
                ),
              ),
              const SizedBox(width: 4),
              Text('·', style: TextStyle(color: p.textSubtle, fontSize: 12)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  controller.orgName.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text('·', style: TextStyle(color: p.textSubtle, fontSize: 12)),
              const SizedBox(width: 4),
              Text(
                '${'badge_label'.tr} ${controller.badgeId.value}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textMono,
                  fontSize: 11,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- Document Verification Pending Banner ----------------
  Widget _buildVerificationBanner(DriverPalette p) {
    return Obx(() {
      if (controller.isDocumentsVerified.value) return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.amberBannerBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.amber.withValues(alpha: 0.45)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.amber.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.hourglass_top_rounded, color: p.amber, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'doc_verification_pending'.tr,
                    style: TextStyle(
                      color: p.amberText,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'doc_verification_pending_sub'.tr,
                    style: TextStyle(color: p.amberBannerSub, fontSize: 11.5, height: 1.3),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: controller.onUploadDocumentsTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'upload_view_docs'.tr,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // ---------------- 1. Active Route Dispatch Cockpit Card ----------------
  Widget _buildActiveRouteCockpitCard(DriverPalette p) {
    return Obx(() {
      if (!controller.isDocumentsVerified.value) {
        return const SizedBox.shrink();
      }

      if (!controller.hasActiveRoute) {
        return _buildNoActiveRouteCard(p);
      }

      final active = controller.activeRouteData.value;
      final isCompleted = (active?.rawStatus ?? active?.status ?? '').toLowerCase() == 'completed';
      final isInTransit = (active?.rawStatus ?? active?.status ?? '').toLowerCase() == 'in_progress' ||
          controller.isOnDuty.value;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.border),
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
            // Top Row (Avatar, Route Title, Shift Pill, Status)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1C68FD), Color(0xFFDA29F4)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1C68FD).withValues(alpha: 0.3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'active_shift_route'.tr.toUpperCase(),
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              DriverL10n.localizeLabel(controller.routeName.value),
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '(${DriverL10n.localizeLabel(controller.busNumber.value)})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 11,
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Status Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (isInTransit || isCompleted) ? p.greenPillBg : p.bluePillBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: (isInTransit || isCompleted) ? p.green : p.blue,
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isInTransit)
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(right: 5),
                          decoration: BoxDecoration(
                            color: p.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                      if (isCompleted)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(Icons.check, color: p.green, size: 12),
                        ),
                      Text(
                        isCompleted
                            ? 'completed'.tr
                            : isInTransit
                                ? 'live_in_transit'.tr
                                : 'scheduled_ready'.tr,
                        style: TextStyle(
                          color: (isInTransit || isCompleted) ? p.greenText : p.blueSoftText,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Corridor Info Pill Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${controller.routeFrom.value} ➔ ${controller.routeTo.value}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          DriverL10n.localizeLabel(controller.busNumber.value),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textMono,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text('·', style: TextStyle(color: p.textSubtle)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          DriverL10n.localizeLabel(controller.vehicleType.value),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textMuted, fontSize: 11),
                        ),
                      ),
                      if (controller.shiftTypeLabel.value.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Text('·', style: TextStyle(color: p.textSubtle)),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            DriverL10n.localizeShiftType(controller.shiftTypeLabel.value),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.amberText,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3 Telemetry Metrics (Departure, Next Stop, End of Route)
            Row(
              children: [
                Expanded(
                  child: _buildTelemetryColumn(
                    p: p,
                    label: isCompleted ? 'departure'.tr : 'departure'.tr,
                    value: controller.departureTime.value,
                    subtext: isCompleted
                        ? 'logged_in_dispatch'.tr
                        : 'scheduled_departure'.tr,
                    isBlue: false,
                  ),
                ),
                Container(width: 1, height: 36, color: p.divider),
                Expanded(
                  child: _buildTelemetryColumn(
                    p: p,
                    label: 'next_stop'.tr,
                    value: controller.nextStopName.value,
                    subtext: '${'eta'.tr} ${controller.nextStopEta.value}',
                    isBlue: true,
                  ),
                ),
                Container(width: 1, height: 36, color: p.divider),
                Expanded(
                  child: _buildTelemetryColumn(
                    p: p,
                    label: isCompleted ? 'completed'.tr : 'end_of_route'.tr,
                    value: controller.endOfRouteTime.value,
                    subtext: 'corridor_terminus'.tr,
                    isBlue: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Launch Route Cockpit Primary Button
            GestureDetector(
              onTap: controller.onViewRouteDetails,
              child: Container(
                width: double.infinity,
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1C68FD), Color(0xFFDA29F4)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1C68FD).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.speed_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        isCompleted
                            ? 'view_completed_summary'.tr
                            : isInTransit
                                ? 'open_live_cockpit'.tr
                                : 'launch_route_cockpit'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTelemetryColumn({
    required DriverPalette p,
    required String label,
    required String value,
    required String subtext,
    required bool isBlue,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: isBlue ? p.blueText : p.textSubtle,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: isBlue ? p.blueSoftText : p.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              fontFamily: 'monospace',
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
            style: TextStyle(color: p.textSubtle, fontSize: 9.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ---------------- No Active Route Assigned Fallback ----------------
  Widget _buildNoActiveRouteCard(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(
            color: p.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1C68FD).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.directions_bus_outlined, color: p.blueText, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            'no_active_route_assigned'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'no_trip_scheduled_desc'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.textMuted, fontSize: 11.5, height: 1.3),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: controller.onViewFullSchedule,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1C68FD), Color(0xFFDA29F4)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.calendar_month_outlined, color: Colors.white, size: 14),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'view_timetable_schedule'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- 2. Shift Schedule & Timetable (Latest Shifts) ----------------
  Widget _buildShiftScheduleCard(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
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
          // Section Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.access_time_filled_rounded, color: p.blueText, size: 16),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'shift_schedule_timetable'.tr.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Obx(
                          () => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: p.bluePillBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              '${'latest'.tr} ${controller.shiftSchedules.length}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.blueSoftText,
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'shift_schedule_desc'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 10),

          // Shift List
          Obx(() {
            if (controller.shiftSchedules.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'no_scheduled_shifts'.tr,
                    style: TextStyle(color: p.textSubtle, fontSize: 12),
                  ),
                ),
              );
            }

            return Column(
              children: List.generate(controller.shiftSchedules.length, (index) {
                final shift = controller.shiftSchedules[index];
                final isLast = index == controller.shiftSchedules.length - 1;
                return _buildShiftRow(p, shift, isLast);
              }),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildShiftRow(DriverPalette p, DriverShiftItem shift, bool isLast) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : p.divider,
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Time
          SizedBox(
            width: 68,
            child: Text(
              shift.startTime ?? '--:--',
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Route, Bus, Depots
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        DriverL10n.localizeLabel(shift.routeNumber ?? 'ROUTE'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (shift.shiftTypeLabel != null && shift.shiftTypeLabel!.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: p.fieldBg,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: p.border),
                        ),
                        child: Text(
                          DriverL10n.localizeShiftType(shift.shiftTypeLabel),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textSecondary, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  shift.busNumber ?? '—',
                  style: TextStyle(
                    overflow: TextOverflow.ellipsis,
                    color: p.textMono,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${shift.startDepot ?? 'depot'.tr} → ${shift.endDepot ?? 'driver_routes.terminus'.tr}',
                  style: TextStyle(color: p.textMuted, fontSize: 10.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Status & Action
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                decoration: BoxDecoration(
                  color: shift.isCompleted
                      ? p.greenPillBg
                      : shift.isInTransit
                          ? p.bluePillBg
                          : p.fieldBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: shift.isCompleted
                        ? p.green
                        : shift.isInTransit
                            ? p.blue
                            : p.borderStrong,
                    width: 0.6,
                  ),
                ),
                child: Text(
                  DriverL10n.localizeLabel(shift.status ?? 'Scheduled'),
                  style: TextStyle(
                    color: shift.isCompleted
                        ? p.greenText
                        : shift.isInTransit
                            ? p.blueSoftText
                            : p.textSecondary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------- 3. Quick Actions Grid ----------------
  Widget _buildQuickActionsCard(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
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
          Text(
            'quick_actions'.tr.toUpperCase(),
            style: TextStyle(
              color: p.textMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 14),
          Obx(
            () => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.1,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: controller.quickActions.length,
              itemBuilder: (context, index) {
                final act = controller.quickActions[index];
                final isLocked = act.requiresVerification && !controller.isDocumentsVerified.value;

                return GestureDetector(
                  onTap: () => controller.onQuickActionTap(act),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isLocked ? p.fieldBg.withValues(alpha: 0.6) : p.fieldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isLocked ? p.amber.withValues(alpha: 0.35) : p.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: isLocked
                                ? null
                                : AppTheme.primaryGradient,
                            color: isLocked ? p.amber.withValues(alpha: 0.15) : null,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: isLocked
                                ? Icon(Icons.lock_rounded, color: p.amber, size: 16)
                                : SvgPicture.asset(
                                    act.icon,
                                    width: 17,
                                    height: 17,
                                    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                act.title.tr,
                                style: TextStyle(
                                  color: isLocked ? p.textSecondary : p.textPrimary,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isLocked
                                    ? 'verification_pending'.tr
                                    : (act.subtitle?.tr ?? ''),
                                style: TextStyle(
                                  color: isLocked ? p.amberText : p.textSubtle,
                                  fontSize: 9.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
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
}
