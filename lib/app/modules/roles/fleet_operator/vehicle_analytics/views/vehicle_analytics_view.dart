import 'package:vmovexa/app/theme/app_theme.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/widgets/custom_back_button.dart';
import '../controllers/vehicle_analytics_controller.dart';

class VehicleAnalyticsView extends GetView<VehicleAnalyticsController> {
  const VehicleAnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar with Timeframe & Export Action
            _buildTopAppBar(),

            // Scrollable Content
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFF2563EB),
                backgroundColor: AppColors.cardBg,
                onRefresh: () => controller.fetchReportData(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Banner
                      _buildHeaderBanner(),
                      const SizedBox(height: 16),

                      // 4 Interactive Report Type Cards
                      _buildReportTypeSelectorCards(),
                      const SizedBox(height: 16),

                      // 4 Summary KPI Stat Strip
                      _buildSummaryKpiStrip(),
                      const SizedBox(height: 20),

                      // Visual Analytics Section: Donut Efficiency Gauge
                      _buildEfficiencyScoreCard(),
                      const SizedBox(height: 16),

                      // Weekly Gradient Bar Chart with Metric Switchers
                      _buildWeeklyBarChartCard(),
                      const SizedBox(height: 24),

                      // Dynamic Report Data Cards Header & Filters
                      _buildReportDataFilterBar(),
                      const SizedBox(height: 12),

                      // Dynamic Report List View
                      _buildDynamicReportList(),
                      const SizedBox(height: 60),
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

  // ==========================================
  // TOP APP BAR
  // ==========================================
  Widget _buildTopAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CustomBackButton(),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'reports_and_analytics_title'.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              const SizedBox(width: 32),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Timeframe dropdown
              Expanded(
                child: Obx(() {
                  return Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.timeframe.value,
                        isExpanded: true,
                        dropdownColor: AppColors.cardBg,
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        items: [
                          DropdownMenuItem(value: 'today', child: Text('timeframe_today'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'week', child: Text('timeframe_this_week'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'month', child: Text('timeframe_this_month'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                          DropdownMenuItem(value: 'quarter', child: Text('timeframe_this_quarter'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.timeframe.value = val;
                        },
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(width: 8),
              // Export Button
              Obx(() {
                return Container(
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.gradientPink.withValues(alpha: 0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    icon: controller.isExporting.value
                        ? const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 1.5))
                        : const Icon(Icons.file_download_outlined, color: Colors.white, size: 15),
                    label: Text('export_csv_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    onPressed: controller.isExporting.value ? null : () => controller.exportReport(),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HEADER BANNER
  // ==========================================
  Widget _buildHeaderBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2563EB).withValues(alpha: 0.3), width: 1.2),
        gradient: LinearGradient(
          colors: [
            const Color(0xFF2563EB).withValues(alpha: 0.15),
            AppColors.cardBg,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.analytics_rounded, color: Color(0xFF38BDF8), size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'live_telematics_engine'.tr,
                        style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'reports_and_analytics_title'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'reports_telematics_sub'.tr,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 11, height: 1.3),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 4 INTERACTIVE REPORT TYPE CARDS
  // ==========================================
  Widget _buildReportTypeSelectorCards() {
    return Obx(() {
      final reports = [
        {
          'id': 'vehicle',
          'title': 'vehicle_telematics_card'.tr,
          'desc': 'vehicle_telematics_desc'.tr,
          'count': 'registered_count'.trParams({'count': controller.totalVehiclesCount.toString()}),
          'sub': 'currently_active_count'.trParams({'count': controller.onRouteCount.toString()}),
          'icon': Icons.directions_bus_rounded,
          'colors': [const Color(0xFF2563EB), const Color(0xFF4F46E5)],
        },
        {
          'id': 'driver',
          'title': 'driver_rosters_card'.tr,
          'desc': 'driver_rosters_desc'.tr,
          'count': 'drivers_count'.trParams({'count': controller.drivers.length.toString()}),
          'sub': 'active_on_roster_count'.trParams({'count': controller.activeDriversCount.toString()}),
          'icon': Icons.badge_outlined,
          'colors': [const Color(0xFF059669), const Color(0xFF0D9488)],
        },
        {
          'id': 'trip',
          'title': 'trip_dispatch_card'.tr,
          'desc': 'trip_dispatch_desc'.tr,
          'count': 'logged_trips_count'.trParams({'count': controller.trips.length.toString()}),
          'sub': 'active_dispatches_count'.trParams({'count': controller.activeTripsCount.toString()}),
          'icon': Icons.explore_rounded,
          'colors': [const Color(0xFF7C3AED), const Color(0xFFDB2777)],
        },
        {
          'id': 'fuel',
          'title': 'fuel_ev_health_card'.tr,
          'desc': 'fuel_ev_health_desc'.tr,
          'count': controller.fleetEfficiencyScore != null
              ? 'fleet_health_pct_stat'.trParams({'pct': controller.fleetEfficiencyScore.toString()})
              : '—',
          'sub': 'telemetry_units_online_sub'.trParams({
            'online': controller.telemetryUnitsOnline.toString(),
            'total': controller.totalVehiclesCount.toString(),
          }),
          'icon': Icons.battery_charging_full_rounded,
          'colors': [const Color(0xFFD97706), const Color(0xFFEA580C)],
        },
      ];

      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.1,
        children: reports.map((r) {
          final id = r['id'] as String;
          final isSelected = controller.selectedReportType.value == id;
          final colors = r['colors'] as List<Color>;

          return GestureDetector(
            onTap: () => controller.selectedReportType.value = id,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? const Color(0xFF38BDF8) : AppColors.cardBorder,
                  width: isSelected ? 1.8 : 1.0,
                ),
                boxShadow: isSelected
                    ? [BoxShadow(color: const Color(0xFF38BDF8).withValues(alpha: 0.18), blurRadius: 8, offset: const Offset(0, 2))]
                    : [],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: colors),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(r['icon'] as IconData, color: Colors.white, size: 16),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF38BDF8).withValues(alpha: 0.15) : AppColors.background,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isSelected ? 'card_action_active'.tr : 'card_action_select'.tr,
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF38BDF8) : Colors.grey.shade500,
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r['title'] as String,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        r['desc'] as String,
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 9.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r['count'] as String,
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              r['sub'] as String,
                              style: const TextStyle(color: Color(0xFF10B981), fontSize: 9, fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right_rounded, size: 16, color: isSelected ? const Color(0xFF38BDF8) : Colors.grey),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  // ==========================================
  // 4 SUMMARY KPI STRIP
  // ==========================================
  Widget _buildSummaryKpiStrip() {
    return Obx(() {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.1,
        children: [
          _buildKpiBox(
            title: 'utilization_kpi'.tr,
            value: '${controller.fleetUtilizationRate}%',
            sub: 'on_route_in_depot_sub'.trParams({
              'onRoute': controller.onRouteCount.toString(),
              'inDepot': controller.inDepotCount.toString(),
            }),
            color: const Color(0xFF38BDF8),
          ),
          _buildKpiBox(
            title: 'distance_kpi'.tr,
            value: '${controller.totalDistanceKm.toStringAsFixed(1)} ${'km_unit'.tr}',
            sub: 'transit_routes_sub'.tr,
            color: const Color(0xFF10B981),
          ),
          _buildKpiBox(
            title: 'dispatches_kpi'.tr,
            value: '${controller.trips.length}',
            sub: 'active_completed_trips_sub'.trParams({
              'active': controller.activeTripsCount.toString(),
              'completed': controller.completedTripsCount.toString(),
            }),
            color: const Color(0xFFA855F7),
          ),
          _buildKpiBox(
            title: 'telemetry_kpi'.tr,
            value: '${controller.telemetryUnitsOnline}',
            sub: 'live_mqtt_units_sub'.tr,
            color: const Color(0xFFF59E0B),
          ),
        ],
      );
    });
  }

  Widget _buildKpiBox({required String title, required String value, required String sub, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.grey, fontSize: 9.5, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(color: color, fontSize: 13.5, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          Text(
            sub,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 8.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CHART 1: CIRCULAR FLEET EFFICIENCY SCORE GAUGE
  // ==========================================
  Widget _buildEfficiencyScoreCard() {
    return Obx(() {
      final score = controller.fleetEfficiencyScore;
      final hasData = score != null;
      final badgeColor = hasData ? const Color(0xFF10B981) : Colors.grey.shade400;
      final onTime = controller.onTimeRate;
      final gpsOnline = controller.pingReliability;
      final avgSpd = controller.averageSpeed;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'fleet_efficiency_score'.tr,
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'composite_telematics'.tr,
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Donut Gauge Canvas
            SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(150, 150),
                    painter: _DonutEfficiencyPainter(
                      scorePercentage: ((score ?? 0) / 100.0).clamp(0.0, 1.0),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hasData ? '$score%' : '—',
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(width: 5, height: 5, decoration: BoxDecoration(color: badgeColor, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text(
                            (hasData ? 'reported'.tr : 'no_data_label'.tr).toUpperCase(),
                            style: TextStyle(color: badgeColor, fontSize: 9.5, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 12),
            // Sub-metrics
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildEfficiencySubItem('on_time_dispatch'.tr, onTime != null ? '$onTime%' : '—', const Color(0xFF38BDF8)),
                _buildEfficiencySubItem('gps_devices_online_label'.tr, gpsOnline != null ? '$gpsOnline%' : '—', const Color(0xFF10B981)),
                _buildEfficiencySubItem('avg_speed_tab'.tr, avgSpd != null ? '${avgSpd.toStringAsFixed(1)} km/h' : '—', const Color(0xFFA855F7)),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildEfficiencySubItem(String label, String val, Color valColor) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(val, style: TextStyle(color: valColor, fontSize: 13, fontWeight: FontWeight.bold), maxLines: 1),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 9.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CHART 2: WEEKLY GRADIENT BAR CHART (LIVE ENGINE)
  // ==========================================
  Widget _buildWeeklyBarChartCard() {
    return Obx(() {
      final points = controller.chartData;
      final maxVal = controller.maxChartValue;
      final selectedIdx = points.isEmpty
          ? 0
          : controller.selectedDayIndex.value.clamp(0, points.length - 1);
      final selectedPoint = points[selectedIdx];

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'weekly_performance_trend'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'tap_bar_inspect_telematics'.tr,
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF2563EB).withValues(alpha: 0.4)),
              ),
              child: Text(
                'live_visualizer'.tr,
                style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 14),

            // 4 Metric Filter Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildMetricTab('distance', 'distance_km_tab'.tr),
                  const SizedBox(width: 6),
                  _buildMetricTab('speed', 'avg_speed_tab'.tr),
                  const SizedBox(width: 6),
                  _buildMetricTab('trips', 'trips_count_tab'.tr),
                  const SizedBox(width: 6),
                  _buildMetricTab('efficiency', 'efficiency_pct_tab'.tr),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Active Selected Point Callout
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'telematics_reading'.trParams({'day': selectedPoint.label}),
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    selectedPoint.value == null
                        ? 'no_data_label'.tr
                        : '${selectedPoint.value} ${selectedPoint.unit}${selectedPoint.isPeak ? " ${"reading_peak".tr}" : ""}',
                    style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11.5, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Vertical Gradient Bars Visualization
            SizedBox(
              height: 160,
              child: points.length <= 7
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(points.length, (i) {
                        return Expanded(
                          child: _buildChartBarColumn(points[i], i, selectedIdx == i, maxVal),
                        );
                      }),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(points.length, (i) {
                          return SizedBox(
                            width: 44,
                            child: _buildChartBarColumn(points[i], i, selectedIdx == i, maxVal),
                          );
                        }),
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF22D3EE)],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          controller.tripsError.value
                              ? 'analytics.trip_load_failed'.tr
                              : (controller.tripsLoading.value
                                  ? 'analytics.loading_trips'.tr
                                  : 'analytics.based_on_started_trips'.tr),
                          style: TextStyle(color: Colors.grey.shade400, fontSize: 10.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  controller.hasChartTelemetry
                      ? 'peak_summary'.trParams({
                          'val': maxVal.toStringAsFixed(1),
                          'unit': selectedPoint.unit,
                        })
                      : 'analytics.peak_none'.tr,
                  style: const TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildChartBarColumn(DailyMetricPoint p, int i, bool isSelected, double maxVal) {
    final val = p.value;
    final double barHeight = (maxVal > 0 && val != null && val > 0)
        ? (100 * (val / maxVal).clamp(0.02, 1.0))
        : 0.0;
    return GestureDetector(
      onTap: () => controller.selectedDayIndex.value = i,
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (p.isPeak)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text('peak_badge_caps'.tr, style: const TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.bold)),
              )
            else
              const SizedBox(height: 14),

            // The Bar
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: isSelected ? 24 : 18,
              height: barHeight,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: p.gradientColors,
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                border: isSelected && barHeight > 0 ? Border.all(color: Colors.white, width: 1.5) : null,
                boxShadow: isSelected && barHeight > 0
                    ? [BoxShadow(color: p.gradientColors.last.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, -2))]
                    : [],
              ),
              child: (val != null && val > 0)
                  ? Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.5),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 6),
            Text(
              p.label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey.shade400,
                fontSize: 9.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTab(String key, String label) {
    final isSelected = controller.chartMetric.value == key;
    return GestureDetector(
      onTap: () => controller.chartMetric.value = key,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF2563EB) : AppColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade400,
            fontSize: 10.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // DYNAMIC REPORT TABLE / REGISTRY VIEW
  // ==========================================
  Widget _buildReportDataFilterBar() {
    return Obx(() {
      final repType = controller.selectedReportType.value;
      String title = 'vehicle_telematics_registry'.tr;
      if (repType == 'driver') title = 'driver_shift_safety_roster'.tr;
      if (repType == 'trip') title = 'trip_dispatch_corridor_logs'.tr;
      if (repType == 'fuel') title = 'ev_battery_telematics_health'.tr;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _getRecordCountText(),
                style: TextStyle(color: Colors.grey.shade400, fontSize: 10.5),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Filter Row
          Row(
            children: [
              // Fleet division filter
              Expanded(
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: controller.selectedFleetId.value,
                      dropdownColor: AppColors.cardBg,
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                      items: [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text(
                            'all_divisions_count'.trParams({'count': controller.fleets.length.toString()}),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ...controller.fleets.map((f) => DropdownMenuItem(
                          value: f.id.toString(),
                          child: Text(
                            f.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )),
                      ],
                      onChanged: (val) {
                        if (val != null) controller.selectedFleetId.value = val;
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Status Filter
              Expanded(
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: controller.selectedStatus.value,
                      dropdownColor: AppColors.cardBg,
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                      items: [
                        DropdownMenuItem(value: 'all', child: Text('all_statuses'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'on_route', child: Text('on_route_active'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'in_depot', child: Text('status_in_depot'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'active', child: Text('active'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        DropdownMenuItem(value: 'maintenance', child: Text('status_maintenance'.tr, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                      onChanged: (val) {
                        if (val != null) controller.selectedStatus.value = val;
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  String _getRecordCountText() {
    switch (controller.selectedReportType.value) {
      case 'driver':
        return 'showing_drivers_count'.trParams({'count': controller.filteredDrivers.length.toString()});
      case 'trip':
        return 'showing_trips_count'.trParams({'count': controller.filteredTrips.length.toString()});
      case 'fuel':
        return 'showing_units_count'.trParams({'count': controller.filteredVehicles.length.toString()});
      case 'vehicle':
      default:
        return 'showing_vehicles_count'.trParams({'count': controller.filteredVehicles.length.toString()});
    }
  }

  Widget _buildDynamicReportList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(child: CircularProgressIndicator(color: Color(0xFF2563EB))),
        );
      }

      switch (controller.selectedReportType.value) {
        case 'driver':
          return _buildDriverReportList();
        case 'trip':
          return _buildTripReportList();
        case 'fuel':
          return _buildFuelReportList();
        case 'vehicle':
        default:
          return _buildVehicleReportList();
      }
    });
  }

  // 1. VEHICLE REPORT LIST
  Widget _buildVehicleReportList() {
    final list = controller.filteredVehicles;
    if (list.isEmpty) return _buildEmptyState('no_vehicles_match_filters'.tr);

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final v = list[index];
        final isGpsOnline = (v.gpsStatus?.toLowerCase() == 'online') || v.status.toLowerCase() == 'on_route';
        final isActive = v.status.toLowerCase() == 'on_route' || v.status.toLowerCase() == 'active';
        final modelParts = <String>[
          if (v.model.isNotEmpty) v.model else if (v.make.isNotEmpty) v.make,
          if (v.year != null) '${v.year}',
        ];
        final modelYearText = modelParts.isNotEmpty ? modelParts.join(' · ') : '—';
        final depotPart = (v.depotName != null && v.depotName!.isNotEmpty) ? ' • ${'depot_label'.tr}: ${v.depotName}' : '';

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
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
                        const Icon(Icons.directions_bus_rounded, color: Color(0xFF38BDF8), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            v.registrationNumber,
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFF10B981).withValues(alpha: 0.15)
                          : Colors.grey.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      v.status.toUpperCase(),
                      style: TextStyle(
                        color: isActive
                            ? const Color(0xFF10B981)
                            : Colors.grey.shade400,
                        fontSize: 9.5,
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
                '$modelYearText$depotPart',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.wifi, size: 13, color: isGpsOnline ? const Color(0xFF10B981) : Colors.grey.shade400),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            isGpsOnline ? 'gps_online'.tr : 'standby'.tr,
                            style: TextStyle(color: isGpsOnline ? const Color(0xFF10B981) : Colors.grey.shade400, fontSize: 10.5, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${'speed'.tr}: ${v.speedKmh != null ? '${v.speedKmh!.toStringAsFixed(0)} km/h' : '—'}',
                    style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // 2. DRIVER REPORT LIST
  Widget _buildDriverReportList() {
    final list = controller.filteredDrivers;
    if (list.isEmpty) return _buildEmptyState('no_drivers_match_filters'.tr);

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final d = list[index];

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Color(0xFF10B981), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.name,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${'lic_short'.tr}: ${d.licenseNumber.isNotEmpty ? d.licenseNumber : d.badgeId} • ${'bus_short'.tr}: ${d.assignedVehicleReg ?? 'none'.tr}',
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 10.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${'status'.tr}: ${d.status.toUpperCase()}',
                      style: const TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (d.phone.isNotEmpty) ...[
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.phone, color: Color(0xFF10B981), size: 18),
                  onPressed: () async {
                    final uri = Uri.parse('tel:${d.phone}');
                    if (await canLaunchUrl(uri)) await launchUrl(uri);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // 3. TRIP REPORT LIST
  Widget _buildTripReportList() {
    final list = controller.filteredTrips;
    if (list.isEmpty) return _buildEmptyState('no_trips_match_filters'.tr);

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final t = list[index];
        final isCompleted = t.status.toLowerCase() == 'completed';

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      t.code.isNotEmpty ? t.code : 'trip_num_hash'.trParams({'id': t.id}),
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFF10B981).withValues(alpha: 0.15)
                          : const Color(0xFF7C3AED).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      t.status.toUpperCase(),
                      style: TextStyle(
                        color: isCompleted
                            ? const Color(0xFF10B981)
                            : const Color(0xFFC084FC),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${'route'.tr}: ${t.route?.name ?? '—'} • ${'vehicle'.tr}: ${t.vehicle?.busNumber ?? t.vehicleId ?? '—'}',
                style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${t.origin} ➔ ${t.destination}',
                      style: TextStyle(color: Colors.grey.shade300, fontSize: 10.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${t.distanceKm.toStringAsFixed(1)} ${'km_unit'.tr}',
                    style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // 4. FUEL / EV REPORT LIST
  Widget _buildFuelReportList() {
    final list = controller.filteredVehicles;
    if (list.isEmpty) return _buildEmptyState('no_fleet_units_fuel'.tr);

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final v = list[index];
        final battery = v.batterySocPct;
        final effStr = v.efficiency != null
            ? '${v.efficiency!.toStringAsFixed(v.efficiency! % 1 == 0 ? 0 : 1)}%'
            : '—';
        final healthStr = (v.telematicsHealth != null && v.telematicsHealth!.isNotEmpty)
            ? v.telematicsHealth!
            : '—';

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      v.registrationNumber,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    v.fuelType.isNotEmpty ? v.fuelType.toUpperCase() : '—',
                    style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 10.5, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'battery_soc_energy_health'.tr,
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    battery != null ? '$battery%' : '—',
                    style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: battery != null ? (battery / 100).clamp(0.0, 1.0) : 0.0,
                  backgroundColor: AppColors.background,
                  color: (battery ?? 0) > 20 || battery == null ? const Color(0xFF10B981) : Colors.redAccent,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'efficiency_value_label'.trParams({'val': effStr}),
                      style: const TextStyle(color: Colors.grey, fontSize: 10.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'telematics_status_label'.trParams({'status': healthStr}),
                      style: const TextStyle(color: Color(0xFF10B981), fontSize: 10.5, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(String msg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Center(
        child: Text(msg, style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
      ),
    );
  }
}

// ==========================================
// CUSTOM DONUT EFFICIENCY PAINTER
// ==========================================
class _DonutEfficiencyPainter extends CustomPainter {
  final double scorePercentage;

  _DonutEfficiencyPainter({required this.scorePercentage});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 10;
    const strokeWidth = 14.0;

    // Track Background Circle
    final bgPaint = Paint()
      ..color = const Color(0xFF1C1F2E)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, bgPaint);

    // Progress Arc with Gradient
    final rect = Rect.fromCircle(center: center, radius: radius);
    const gradient = SweepGradient(
      startAngle: -pi / 2,
      endAngle: 3 * pi / 2,
      colors: [
        Color(0xFF3B82F6),
        Color(0xFF6366F1),
        Color(0xFF10B981),
      ],
    );

    final progressPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    const startAngle = -pi / 2;
    final sweepAngle = 2 * pi * scorePercentage;

    canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _DonutEfficiencyPainter oldDelegate) {
    return oldDelegate.scorePercentage != scorePercentage;
  }
}
