import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../controllers/trip_details_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../widgets/custom_button.dart';

class TripDetailsView extends GetView<TripDetailsController> {
  const TripDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'trip_details_title'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.trip.value == null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: p.blue,
                          strokeWidth: 3,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'loading_trip_telemetry'.tr,
                          style: TextStyle(color: p.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }

                if (!controller.isLoading.value &&
                    controller.trip.value == null &&
                    controller.tripId == '—') {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.info_outline_rounded, color: p.textMuted, size: 48),
                          const SizedBox(height: 14),
                          Text(
                            'trip_details_not_found'.tr,
                            style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'trip_unavailable_desc'.tr,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: p.textSecondary, fontSize: 12),
                          ),
                          const SizedBox(height: 20),
                          CustomButton(
                            text: 'back'.tr,
                            width: 140,
                            height: 42,
                            onTap: () => Get.back(),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Split Card (Info & Mini Map)
                      _buildTopSplitCard(p),
                      const SizedBox(height: 24),

                      // Route Summary Section
                      _buildSectionHeader(p, 'route_overview'.tr),
                      const SizedBox(height: 14),
                      _buildRouteSummaryPanel(p),
                      const SizedBox(height: 24),

                      // Live Statistics Section
                      _buildSectionHeader(p, 'live_telematics'.tr),
                      const SizedBox(height: 14),
                      _buildLiveStatsGrid(p),
                      const SizedBox(height: 24),

                      // Columns: Timeline & Driver/Vehicle specs
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Column: Waypoint Timeline
                          Expanded(
                            flex: 11,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSubHeader(p, 'trip_details_title'.tr),
                                const SizedBox(height: 14),
                                _buildTimelinePanel(p),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Right Column: Driver & Vehicle specs
                          Expanded(
                            flex: 12,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSubHeader(p, 'driver_information'.tr),
                                const SizedBox(height: 12),
                                _buildDriverInfoCard(p),
                                const SizedBox(height: 20),
                                _buildSubHeader(p, 'vehicle_information'.tr),
                                const SizedBox(height: 12),
                                _buildVehicleInfoCard(p),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // Quick Actions Section
                      _buildSectionHeader(p, 'quick_actions'.tr),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _buildQuickActionItem(
                              p,
                              'call'.tr,
                              Icons.call_outlined,
                              p.greenText,
                              controller.callDriver,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildQuickActionItem(
                              p,
                              'navigation'.tr,
                              Icons.navigation_outlined,
                              p.blueText,
                              controller.navigate,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildQuickActionItem(
                              p,
                              'alert'.tr,
                              Icons.warning_amber_rounded,
                              p.amberText,
                              controller.sendAlert,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildQuickActionItem(
                              p,
                              'export_pdf_btn'.tr,
                              Icons.download_rounded,
                              p.purpleText,
                              controller.downloadReport,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),

                      // Complete Trip Action Button
                      if (controller.status == 'completed')
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: p.greenPillBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: p.green.withValues(alpha: 0.4),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle_rounded, color: p.greenText, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'trip_concluded_archived'.tr,
                                style: TextStyle(
                                  color: p.greenText,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        CustomButton(
                          text: controller.isEnding.value
                              ? 'fleet_completing_voyage'.tr
                              : 'fleet_complete_trip_btn'.tr,
                          isLoading: controller.isEnding.value,
                          onTap: controller.completeTrip,
                          isGradient: true,
                        ),
                      const SizedBox(height: 24),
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

  Widget _buildSectionHeader(FleetOpPalette p, String title) {
    return Text(
      title,
      style: TextStyle(
        color: p.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSubHeader(FleetOpPalette p, String title) {
    return Text(
      title,
      style: TextStyle(
        color: p.textPrimary,
        fontSize: 13,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTopSplitCard(FleetOpPalette p) {
    Color statusColor;
    String statusLabel;

    switch (controller.status) {
      case 'in_progress':
      case 'active':
        statusColor = p.greenText;
        statusLabel = 'active'.tr;
        break;
      case 'completed':
        statusColor = p.blueText;
        statusLabel = 'completed'.tr;
        break;
      default:
        statusColor = p.amberText;
        statusLabel = controller.status.toUpperCase();
    }

    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          // Left Info Panel
          Expanded(
            flex: 13,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Trip ID & Copy
                  InkWell(
                    onTap: controller.copyTripId,
                    borderRadius: BorderRadius.circular(6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            '${'trip_id_label'.tr}: ${controller.tripId}',
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          controller.copied.value ? Icons.check_rounded : Icons.copy_rounded,
                          color: controller.copied.value ? p.greenText : p.textMuted,
                          size: 14,
                        ),
                      ],
                    ),
                  ),

                  // Assigned Bus
                  Row(
                    children: [
                      Icon(
                        Icons.directions_bus_rounded,
                        color: p.blueText,
                        size: 15,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          controller.vehicleName,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  // Driver Name & Call
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        color: p.greenText,
                        size: 15,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          controller.driverName,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (controller.driverPhone != '—') ...[
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: controller.callDriver,
                          child: Icon(
                            Icons.phone_rounded,
                            color: p.greenText,
                            size: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Divider vertical line
          Container(width: 1.2, height: double.infinity, color: p.divider),

          // Right Mini Map View Layout representation
          Expanded(
            flex: 11,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                color: p.fieldBg,
              ),
              child: CustomPaint(
                painter: MiniMapPainter(gridColor: p.divider),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteSummaryPanel(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Route path + origin/destination details
              Expanded(
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Vertical path stepper
                      SizedBox(
                        width: 10,
                        child: Column(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: p.purple,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                width: 1.5,
                                color: p.divider,
                              ),
                            ),
                            Icon(
                              Icons.location_on_rounded,
                              color: p.redText,
                              size: 18,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 14),

                      // Origin and destination details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'origin_station_name'.tr,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 9,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.origin,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              controller.originTime,
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 10,
                              ),
                            ),

                            const SizedBox(height: 16),

                            Text(
                              'dest_terminal_req'.tr.replaceAll('*', '').trim(),
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 9,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              controller.destination,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              controller.destinationTime,
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Route statistics
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRouteStatText(
                    p,
                    controller.totalDistanceStr,
                    'total_distance'.tr,
                    color: p.textPrimary,
                  ),
                  const SizedBox(height: 12),
                  _buildRouteStatText(
                    p,
                    controller.coveredDistanceStr,
                    'total_distance'.tr,
                    color: p.blueText,
                  ),
                  const SizedBox(height: 12),
                  _buildRouteStatText(
                    p,
                    controller.remainingDistanceStr,
                    'total_distance'.tr,
                    color: p.amberText,
                  ),
                  const SizedBox(height: 12),
                  _buildRouteStatText(
                    p,
                    controller.etaStr,
                    'duration'.tr,
                    color: p.greenText,
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Progress Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'progress_completed_pct'.trParams({'pct': '${controller.progressPercent}'}),
                    style: TextStyle(color: p.textSecondary, fontSize: 10),
                  ),
                  Text(
                    'covered_of_total_km'.trParams({
                      'covered': controller.coveredDistance.toStringAsFixed(1),
                      'total': controller.totalDistance > 0 ? controller.totalDistance.toStringAsFixed(1) : '—',
                    }),
                    style: TextStyle(color: p.textMuted, fontSize: 10),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (controller.progressPercent / 100).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: p.elevatedBg,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    controller.status == 'completed'
                        ? p.green
                        : p.blue,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRouteStatText(FleetOpPalette p, String value, String label, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(color: color ?? p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(color: p.textMuted, fontSize: 9)),
      ],
    );
  }

  Widget _buildLiveStatsGrid(FleetOpPalette p) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.25,
      children: [
        _buildStatCounter(
          p,
          controller.currentSpeedStr,
          'speed'.tr,
          Icons.speed_rounded,
          p.blueText,
        ),
        _buildStatCounter(
          p,
          controller.avgSpeedStr,
          'average_speed'.tr,
          Icons.bar_chart_rounded,
          p.greenText,
        ),
        _buildStatCounter(
          p,
          controller.punctualityStatus,
          'punctuality'.tr,
          Icons.schedule_rounded,
          p.amberText,
        ),
        _buildStatCounter(
          p,
          controller.originTime,
          'start_time'.tr,
          Icons.access_time_rounded,
          p.amberText,
        ),
        _buildStatCounter(
          p,
          controller.vehicleName,
          'vehicle'.tr,
          Icons.directions_bus_rounded,
          p.indigoText,
        ),
        _buildStatCounter(
          p,
          controller.gpsStatus,
          'gps'.tr,
          Icons.gps_fixed_rounded,
          p.purpleText,
        ),
      ],
    );
  }

  Widget _buildStatCounter(FleetOpPalette p, String value, String label, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: iconColor, size: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(color: p.textMuted, fontSize: 9),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Dynamic 3-stage waypoint timeline derived from actual trip status & telemetry
  Widget _buildTimelinePanel(FleetOpPalette p) {
    final isCompleted = controller.status == 'completed';
    final isInProgress = controller.status == 'in_progress' || controller.status == 'active';

    final originSubtitle = controller.origin != '—' ? controller.origin : 'fleet_dispatch_terminal'.tr;
    final destSubtitle = controller.destination != '—' ? controller.destination : 'fleet_final_depot'.tr;

    final midSubtitle = controller.coveredDistance > 0
        ? 'fleet_covered_speed_fmt'.trParams({
            'dist': controller.coveredDistance.toStringAsFixed(1),
            'speed': controller.currentSpeedStr,
          })
        : 'fleet_live_corridor_telemetry'.tr;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          // Waypoint 1: Origin
          _buildTimelineStep(
            p,
            controller.originTime,
            'fleet_trip_initiated'.tr,
            originSubtitle,
            true,
            isFirst: true,
            isPassed: isInProgress || isCompleted,
          ),
          // Waypoint 2: Mid-way Status
          _buildTimelineStep(
            p,
            'fleet_en_route_pct'.trParams({'pct': '${controller.progressPercent}'}),
            'fleet_corridor_checkpoint'.tr,
            midSubtitle,
            true,
            isActive: isInProgress,
            isPassed: isCompleted || controller.progressPercent >= 50,
          ),
          // Waypoint 3: Destination
          _buildTimelineStep(
            p,
            controller.destinationTime,
            isCompleted ? 'fleet_arrived_concluded'.tr : 'fleet_terminal_arrival'.tr,
            destSubtitle,
            false,
            isLast: true,
            isPassed: isCompleted,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(
    FleetOpPalette p,
    String time,
    String title,
    String subtitle,
    bool showLine, {
    bool isFirst = false,
    bool isLast = false,
    bool isActive = false,
    bool isPassed = false,
  }) {
    Color pointColor;
    if (isPassed) {
      pointColor = p.green; // Emerald
    } else if (isActive) {
      pointColor = p.blue; // Blue pulse
    } else if (isLast) {
      pointColor = p.red;
    } else {
      pointColor = p.textMuted;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: pointColor,
                shape: BoxShape.circle,
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: p.blue.withValues(alpha: 0.5),
                          blurRadius: 6,
                          spreadRadius: 2,
                        )
                      ]
                    : null,
              ),
              child: isPassed
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 8)
                  : null,
            ),
            if (showLine)
              Container(
                width: 1.5,
                height: 52,
                color: isPassed ? p.green : p.divider,
              ),
          ],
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
                      title,
                      style: TextStyle(
                        color: isActive
                            ? p.blueText
                            : (isPassed ? p.greenText : p.textPrimary),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      time,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 10,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDriverInfoCard(FleetOpPalette p) {
    final initial = controller.driverName.isNotEmpty && controller.driverName != 'No Driver Assigned'
        ? controller.driverName[0].toUpperCase()
        : 'D';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: p.purple,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  controller.driverName,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                InkWell(
                  onTap: controller.callDriver,
                  child: Row(
                    children: [
                      Icon(Icons.phone_rounded, color: p.greenText, size: 11),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          controller.driverPhone,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  controller.driverLicense,
                  style: TextStyle(color: p.textMuted, fontSize: 9),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleInfoCard(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          _buildInfoTextRow(p, 'vehicle'.tr, controller.vehicleName),
          _buildInfoTextRow(p, 'fleet'.tr, controller.fleetName),
          _buildInfoTextRow(p, 'classification_label'.tr, controller.vehicleModel),
          _buildInfoTextRow(p, 'gps'.tr, controller.gpsCode),
          _buildInfoTextRow(p, 'fuel_battery'.tr, controller.batteryFuel, suffixColor: p.greenText),
          _buildInfoTextRow(
            p,
            'status'.tr,
            controller.status == 'completed' ? 'status_off_cap'.tr : 'status_on_cap'.tr,
            suffixColor: controller.status == 'completed' ? p.redText : p.greenText,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTextRow(
    FleetOpPalette p,
    String label,
    String value, {
    Color? suffixColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.textMuted,
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: suffixColor ?? p.textPrimary,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(FleetOpPalette p, String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(color: p.textPrimary, fontSize: 8, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class MiniMapPainter extends CustomPainter {
  final Color gridColor;

  const MiniMapPainter({required this.gridColor});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawLine(Offset(0, size.height * 0.3), Offset(size.width, size.height * 0.35), linePaint);
    canvas.drawLine(Offset(0, size.height * 0.7), Offset(size.width, size.height * 0.65), linePaint);
    canvas.drawLine(Offset(size.width * 0.5, 0), Offset(size.width * 0.45, size.height), linePaint);

    final routePaint = Paint()
      ..color = const Color(0xFF8B5CF6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final routePath = Path()
      ..moveTo(size.width * 0.1, size.height * 0.8)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.7, size.width * 0.5, size.height * 0.4)
      ..lineTo(size.width * 0.9, size.height * 0.2);

    canvas.drawPath(routePath, routePaint);

    // Points
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.8), 4, Paint()..color = const Color(0xFF8B5CF6));
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.2), 5, Paint()..color = Colors.redAccent);
  }

  @override
  bool shouldRepaint(covariant MiniMapPainter oldDelegate) => oldDelegate.gridColor != gridColor;
}
