import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_l10n_helper.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../data/models/trip_models.dart';
import '../controllers/trips_list_controller.dart';

class TripsListView extends GetView<TripsListController> {
  const TripsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation & Action Bar
            _buildTopAppBar(p),

            // Scrollable Content
            Expanded(
              child: RefreshIndicator(
                color: p.indigo,
                backgroundColor: p.cardBg,
                onRefresh: () => controller.fetchTrips(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card with Live Radar shortcut
                      _buildHeaderBanner(p),
                      const SizedBox(height: 16),

                      // 4 Top KPI Metric Cards
                      _buildKpiMetricsGrid(p),
                      const SizedBox(height: 16),

                      // Search and Filter Tabs
                      _buildSearchAndFilterTabs(p),
                      const SizedBox(height: 16),

                      // Trips List
                      _buildTripsList(p),
                      const SizedBox(height: 20),

                      // Pagination Controls
                      _buildPaginationFooter(p),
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

  Widget _buildTopAppBar(FleetOpPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'trips_daily_schedules'.tr,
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
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: p.iconPrimary, size: 22),
            onPressed: () => controller.fetchTrips(),
            tooltip: 'refresh'.tr,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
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
                    Flexible(
                      child: Text(
                        'trips_voyages_dispatch'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Obx(() => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.bluePillBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            '${controller.totalItems.value} ${'recorded'.tr}',
                            style: TextStyle(
                              color: p.blueText,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'trips_dispatch_sub'.tr,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 11,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.openLiveRadar,
                  icon: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  label: Text(
                    'live_tracking_radar'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF059669),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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

  Widget _buildKpiMetricsGrid(FleetOpPalette p) {
    return Obx(() {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.7,
        children: [
          _buildKpiCard(
            p,
            title: 'total_active_records'.tr,
            value: '${controller.totalRecordedCount} ${'fleet_trips_unit'.tr}',
            subtitle: 'assigned_tracked'.tr,
            icon: Icons.directions_bus_rounded,
            iconColor: p.blueText,
            valColor: p.textPrimary,
          ),
          _buildKpiCard(
            p,
            title: 'in_progress'.tr,
            value: '${controller.inProgressCount} ${'fleet_moving_suffix'.tr}',
            subtitle: 'live_gnss_streaming'.tr,
            icon: Icons.speed_rounded,
            iconColor: p.greenText,
            valColor: p.greenText,
          ),
          _buildKpiCard(
            p,
            title: 'completed'.tr,
            value: '${controller.completedCount} ${'fleet_logged_suffix'.tr}',
            subtitle: 'verified_log'.tr,
            icon: Icons.check_circle_outline_rounded,
            iconColor: p.blueText,
            valColor: p.blueText,
          ),
          _buildKpiCard(
            p,
            title: 'scheduled_tab'.tr,
            value: '${controller.scheduledCount} ${'fleet_upcoming_suffix'.tr}',
            subtitle: 'queued_dispatch'.tr,
            icon: Icons.access_time_rounded,
            iconColor: p.amberText,
            valColor: p.amberText,
          ),
        ],
      );
    });
  }

  Widget _buildKpiCard(
    FleetOpPalette p, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color valColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: iconColor.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    color: valColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 9,
                  ),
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

  Widget _buildSearchAndFilterTabs(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          // Search TextField
          Container(
            height: 42,
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.inputBorder),
            ),
            child: TextField(
              controller: controller.searchController,
              style: TextStyle(color: p.textPrimary, fontSize: 12),
              decoration: InputDecoration(
                hintText: 'search_trips_hint'.tr,
                hintStyle: TextStyle(color: p.textMuted, fontSize: 11),
                prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded, color: p.textMuted, size: 16),
                        onPressed: () {
                          controller.searchController.clear();
                        },
                      )
                    : const SizedBox.shrink()),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // 4 Status Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterTab(p, 'All', 'all_trips'.tr),
                const SizedBox(width: 8),
                _buildFilterTab(p, 'in_progress', 'in_progress'.tr),
                const SizedBox(width: 8),
                _buildFilterTab(p, 'completed', 'completed'.tr),
                const SizedBox(width: 8),
                _buildFilterTab(p, 'scheduled', 'scheduled_tab'.tr),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(FleetOpPalette p, String id, String label) {
    return Obx(() {
      final isSelected = controller.activeTab.value == id;
      return GestureDetector(
        onTap: () => controller.setActiveTab(id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            color: isSelected ? null : p.fieldBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? Colors.transparent : p.cardBorder,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.gradientPink.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : p.textSecondary,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildTripsList(FleetOpPalette p) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 40),
          alignment: Alignment.center,
          child: Column(
            children: [
              CircularProgressIndicator(color: p.blue),
              const SizedBox(height: 12),
              Text(
                'fetching_dispatch_records'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 11),
              ),
            ],
          ),
        );
      }

      if (controller.trips.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.directions_bus_outlined, size: 44, color: p.textMuted),
              const SizedBox(height: 10),
              Text(
                'no_trips_dispatched'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'no_trips_recorded'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'no_trips_sub'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 11),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: () {
                  controller.searchController.clear();
                  controller.setActiveTab('All');
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: p.blue),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text('clear'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.blueText, fontSize: 11)),
              ),
            ],
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: controller.trips.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final trip = controller.trips[index];
          return _buildTripCard(p, trip);
        },
      );
    });
  }

  Widget _buildTripCard(FleetOpPalette p, TripItemModel trip) {
    final vehicleNumber = trip.vehicle?.busNumber ?? 'unassigned_bus_label'.tr;
    final driverName = trip.driver?.name ?? 'unassigned_driver_label'.tr;
    final progress = trip.progressPercent;

    return GestureDetector(
      onTap: () => controller.openTripDetails(trip),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Code, Bus Number & Status Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            trip.code,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('•', style: TextStyle(color: p.textMuted)),
                          const SizedBox(width: 6),
                          Text(
                            vehicleNumber,
                            style: TextStyle(
                              color: p.blueText,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${trip.vehicle?.vehicleType ?? 'transit_vehicle_fallback'.tr}${trip.vehicle?.model.isNotEmpty == true ? ' — ${trip.vehicle!.model}' : ''}',
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusPill(p, trip.status),
              ],
            ),
            const SizedBox(height: 12),

            // Route Waypoints Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Column(
                children: [
                  // Origin
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.gps_fixed_rounded, color: p.greenText, size: 14),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              trip.origin,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              trip.startedAt != null
                                  ? '${'started_prefix'.tr} ${_formatTime(trip.startedAt!)}'
                                  : '${'started_prefix'.tr} ${'scheduled'.tr}',
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 9.5,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Dashed connector
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 1.5,
                        height: 14,
                        color: p.divider,
                      ),
                    ),
                  ),

                  // Destination
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.location_on_rounded, color: p.blueText, size: 14),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              trip.destination,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              trip.endedAt != null
                                  ? '${'ended_prefix'.tr} ${_formatTime(trip.endedAt!)}'
                                  : '${'eta_prefix'.tr} ${trip.eta}',
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 9.5,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Progress Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'trip_progress_km_label'.trParams({
                      'pct': '$progress',
                      'covered': trip.coveredKm.toStringAsFixed(1),
                      'total': trip.distanceKm.toStringAsFixed(1),
                    }),
                    style: TextStyle(color: p.textSecondary, fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${'eta_label'.tr}: ${trip.eta}',
                  style: TextStyle(color: p.textPrimary, fontSize: 10, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (progress / 100.0).clamp(0.0, 1.0),
                backgroundColor: p.elevatedBg,
                valueColor: AlwaysStoppedAnimation<Color>(
                  trip.status == 'in_progress'
                      ? p.green
                      : (trip.status == 'completed' ? p.blue : p.amber),
                ),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 12),

            // 3 Metric Pills (Driver, Avg Speed, Live Speed)
            Row(
              children: [
                Expanded(
                  child: _buildMetricPill(
                    p,
                    'driver'.tr.toUpperCase(),
                    driverName,
                    isHighlight: false,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _buildMetricPill(
                    p,
                    'avg_speed_cap'.tr,
                    trip.avgSpeed != null ? '${trip.avgSpeed!.toStringAsFixed(0)} ${'kmh_unit'.tr}' : '—',
                    isHighlight: false,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _buildMetricPill(
                    p,
                    'live_speed_cap'.tr,
                    trip.currentSpeed != null
                        ? '${trip.currentSpeed!.toStringAsFixed(0)} ${'kmh_unit'.tr}'
                        : (trip.status == 'completed' ? '0 ${'kmh_unit'.tr}' : '—'),
                    isHighlight: trip.status == 'in_progress',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Divider & Footer Action
            Container(height: 1, color: p.divider),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.gps_fixed_rounded, size: 12, color: p.textMuted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          trip.punctualityStatus,
                          style: TextStyle(color: p.textSecondary, fontSize: 10),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  children: [
                    Text(
                      'view_voyage_specs_btn'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.blueText,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, color: p.blueText, size: 14),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricPill(FleetOpPalette p, String title, String val, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 8,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            val,
            style: TextStyle(
              color: isHighlight ? p.greenText : p.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusPill(FleetOpPalette p, String status) {
    Color bg;
    Color border;
    Color text;
    String label;
    bool showPulse = false;

    switch (status) {
      case 'in_progress':
        bg = p.greenPillBg;
        border = p.green;
        text = p.greenText;
        label = 'in_progress'.tr;
        showPulse = true;
        break;
      case 'completed':
        bg = p.bluePillBg;
        border = p.blue;
        text = p.blueText;
        label = 'completed'.tr;
        break;
      case 'scheduled':
      default:
        bg = p.amberPillBg;
        border = p.amber;
        text = p.amberText;
        label = 'scheduled'.tr;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showPulse) ...[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: text,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: text,
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationFooter(FleetOpPalette p) {
    return Obx(() {
      if (controller.trips.isEmpty) return const SizedBox.shrink();

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'page_x_of_y'.trParams({
              'current': '${controller.currentPage.value}',
              'total': '${controller.totalPages.value}',
            }),
            style: TextStyle(color: p.textSecondary, fontSize: 11),
          ),
          Row(
            children: [
              IconButton(
                onPressed: controller.currentPage.value > 1
                    ? () => controller.goToPage(controller.currentPage.value - 1)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
                color: p.iconPrimary,
                disabledColor: p.textMuted,
              ),
              IconButton(
                onPressed: controller.currentPage.value < controller.totalPages.value
                    ? () => controller.goToPage(controller.currentPage.value + 1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
                color: p.iconPrimary,
                disabledColor: p.textMuted,
              ),
            ],
          ),
        ],
      );
    });
  }

  String _formatTime(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      return FleetL10n.formatClock12(dt);
    } catch (_) {
      return raw;
    }
  }
}
