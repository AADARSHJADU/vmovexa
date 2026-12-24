import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../controllers/trip_report_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../widgets/custom_button.dart';

class TripReportView extends GetView<TripReportController> {
  const TripReportView({super.key});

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
                      'trip_report_title'.tr,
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
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.share_outlined, color: p.iconPrimary, size: 22),
                        onPressed: controller.shareReport,
                      ),
                      IconButton(
                        icon: Icon(Icons.file_download_outlined, color: p.iconPrimary, size: 24),
                        onPressed: controller.downloadReport,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Main Bus Card Header
                    _buildBusCardHeader(p),
                    const SizedBox(height: 20),

                    // Route Overview
                    _buildSectionTitle(p, Icons.navigation_outlined, 'route_overview'.tr),
                    const SizedBox(height: 12),
                    _buildRouteOverviewCard(p),
                    const SizedBox(height: 24),

                    // Trip Analytics
                    _buildSectionTitle(p, Icons.analytics_outlined, 'trip_analytics'.tr),
                    const SizedBox(height: 12),
                    _buildTripAnalyticsRow(p),
                    const SizedBox(height: 24),

                    // Trip Timeline
                    _buildSectionTitle(p, Icons.history_toggle_off_rounded, 'trip_details_title'.tr),
                    const SizedBox(height: 12),
                    _buildTimelineCard(p),
                    const SizedBox(height: 24),

                    // Driver Information
                    _buildSectionTitle(p, Icons.person_outline_rounded, 'driver_information'.tr),
                    const SizedBox(height: 12),
                    _buildDriverInfoCard(p),
                    const SizedBox(height: 32),

                    // Bottom Buttons
                    CustomButton(
                      text: 'export_pdf_btn'.tr,
                      onTap: controller.exportPdf,
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: 'share_report_btn'.tr,
                      isOutlined: true,
                      onTap: controller.shareReport,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(FleetOpPalette p, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: p.purpleText, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildBusCardHeader(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Graphic Bus Image
          Container(
            width: 100,
            height: 90,
            decoration: BoxDecoration(
              color: p.bluePillBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.directions_bus_rounded,
              color: p.blueText,
              size: 48,
            ),
          ),
          const SizedBox(width: 16),

          // Details List
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('trip_id_label'.tr, style: TextStyle(color: p.textMuted, fontSize: 9)),
                        const SizedBox(height: 2),
                        Text(
                          controller.tripId,
                          style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.copy_rounded, color: p.textSecondary, size: 14),
                      onPressed: controller.copyTripId,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildCardSpec(p, 'vehicle'.tr, controller.vehicleName, Icons.directions_bus_outlined, p.blueText),
                    _buildCardSpec(p, 'driver'.tr, controller.driverName, Icons.person_outline_rounded, p.purpleText),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildCardSpec(p, 'date'.tr, controller.date, Icons.calendar_today_outlined, p.greenText),
                    Row(
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(color: p.purpleText, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'completed'.tr,
                          style: TextStyle(color: p.purpleText, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardSpec(FleetOpPalette p, String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 13),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: p.textMuted, fontSize: 8)),
            Text(value, style: TextStyle(color: p.textPrimary, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildRouteOverviewCard(FleetOpPalette p) {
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
            children: [
              // Start & End details
              Expanded(
                flex: 11,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRouteStep(p, 'origin_station_name'.tr, 'MG Road', 'Indiranagar, Bengaluru', p.purpleText),
                    const SizedBox(height: 20),
                    _buildRouteStep(p, 'dest_terminal_req'.tr.replaceAll('*', '').trim(), 'Kempegowda Bus Station', 'Bengaluru', p.redText, isPin: true),
                  ],
                ),
              ),

              // Vertical divider
              Container(width: 1, height: 100, color: p.divider, margin: const EdgeInsets.symmetric(horizontal: 14)),

              // Map path view
              Expanded(
                flex: 13,
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: p.fieldBg,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CustomPaint(
                      painter: MiniMapPainter(gridColor: p.divider),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 14),

          // Horizontal stats list
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildOverviewStat(p, '18.6 ${'km_unit'.tr}', 'total_distance'.tr, Icons.swap_calls_rounded),
              _buildOverviewStat(p, '1${'h_short'.tr} 15${'m_short'.tr}', 'total_duration'.tr, Icons.access_time_rounded),
              _buildOverviewStat(p, '38 ${'kmh_unit'.tr}', 'average_speed'.tr, Icons.speed_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRouteStep(FleetOpPalette p, String label, String station, String city, Color pointColor, {bool isPin = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: isPin
              ? Icon(Icons.location_on_rounded, color: pointColor, size: 14)
              : Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: pointColor, width: 2),
                  ),
                ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: p.textMuted, fontSize: 8)),
              const SizedBox(height: 2),
              Text(station, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(city, style: TextStyle(color: p.textSecondary, fontSize: 9)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewStat(FleetOpPalette p, String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: p.indigo, size: 16),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: p.textMuted, fontSize: 8)),
      ],
    );
  }

  Widget _buildTripAnalyticsRow(FleetOpPalette p) {
    return Row(
      children: [
        Expanded(child: _buildAnalyticCard(p, '18.6 ${'km_unit'.tr}', 'total_distance'.tr, Icons.timeline_rounded)),
        const SizedBox(width: 8),
        Expanded(child: _buildAnalyticCard(p, '1${'h_short'.tr} 02${'m_short'.tr}', 'duration'.tr, Icons.drive_eta_rounded)),
        const SizedBox(width: 8),
        Expanded(child: _buildAnalyticCard(p, '13${'m_short'.tr}', 'time'.tr, Icons.hourglass_empty_rounded)),
        const SizedBox(width: 8),
        Expanded(child: _buildAnalyticCard(p, '68 ${'kmh_unit'.tr}', 'speed'.tr, Icons.speed_rounded)),
      ],
    );
  }

  Widget _buildAnalyticCard(FleetOpPalette p, String value, String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          Icon(icon, color: p.purpleText, size: 16),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: p.textMuted, fontSize: 8), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildTimelineCard(FleetOpPalette p) {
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
          _buildTimelineStep(p, '08:10 ${'am_label'.tr}', 'trip_started'.tr, 'sample_loc_mg_road'.tr, p.purple, isFirst: true),
          _buildTimelineStep(p, '08:25 ${'am_label'.tr}', 'sample_loc_commercial_st'.tr, 'city_bengaluru'.tr, p.purple),
          _buildTimelineStep(p, '08:40 ${'am_label'.tr}', 'sample_loc_indiranagar'.tr, 'city_bengaluru'.tr, p.purple),
          _buildTimelineStep(p, '09:25 ${'am_label'.tr}', 'trip_completed'.tr, 'sample_loc_kempegowda'.tr, p.red, isLast: true),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(FleetOpPalette p, String time, String title, String subtitle, Color color, {bool isFirst = false, bool isLast = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            if (isLast)
              Icon(Icons.flag_rounded, color: p.greenText, size: 14)
            else
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
            if (!isLast)
              Container(
                width: 1.5,
                height: 40,
                color: p.divider,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    time,
                    style: TextStyle(color: p.textMuted, fontSize: 10),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(color: p.textSecondary, fontSize: 10),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDriverInfoCard(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: p.purple, shape: BoxShape.circle),
            child: const Center(
              child: Icon(Icons.person_rounded, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(controller.driverName, style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('+91 98765 43210', style: TextStyle(color: p.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.phone_outlined, color: p.greenText, size: 20),
            onPressed: () {},
          ),
        ],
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
