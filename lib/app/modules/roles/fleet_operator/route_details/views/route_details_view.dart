import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/widgets/route_map_viewer_widget.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../theme/app_theme.dart';
import '../controllers/route_details_controller.dart';

class RouteDetailsView extends GetView<RouteDetailsController> {
  const RouteDetailsView({super.key});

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
        title: Obx(() {
          final r = controller.route.value;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                r != null ? r.name : 'route_details_title'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                r != null ? r.displayCode : 'corridor_dossier_schedules'.tr,
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 11,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );
        }),
        actions: [
          if (controller.canUpdate)
            IconButton(
              icon: Icon(Icons.edit_outlined, color: p.amberText, size: 20),
              onPressed: controller.goToEdit,
              tooltip: 'edit_route'.tr,
            ),
          if (controller.canDelete)
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: p.redText, size: 20),
              onPressed: controller.confirmDelete,
              tooltip: 'delete_route'.tr,
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: p.indigo),
                const SizedBox(height: 12),
                Text(
                  'loading_route_details'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 12),
                ),
              ],
            ),
          );
        }

        final r = controller.route.value;
        if (r == null) {
          return Center(
            child: Text(
              'route_details_not_found'.tr,
              style: TextStyle(color: p.textBody),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadData(),
          color: AppTheme.gradientBlue,
          backgroundColor: p.cardBg,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header / Dossier Summary Banner (Code, Status, Creator)
                _buildHeroBanner(p, r),
                const SizedBox(height: 14),

                // 2. Admin Approval Banner if Pending & User has Approve Permission
                if (r.isPending && controller.canApprove) ...[
                  _buildPendingApprovalBanner(p, r),
                  const SizedBox(height: 14),
                ],

                // 3. Summary KPI Strip (Origin Terminal, Dest Terminal, Corridor Length, Allocated Buses)
                _buildMetricsStrip(p, r),
                const SizedBox(height: 16),

                // 4. 3-Tab Switcher (Interactive Route Map | Stops Timeline | Assigned Vehicles)
                _buildTabSwitcher(p, r),
                const SizedBox(height: 14),

                // 5. Active Tab Content
                Obx(() {
                  switch (controller.activeTab.value) {
                    case 0:
                      return _buildInteractiveMapTab(p, r);
                    case 1:
                      return _buildStopsTimelineTab(p, r);
                    case 2:
                    default:
                      return _buildAssignedVehiclesTab(p);
                  }
                }),
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildHeroBanner(FleetOpPalette p, RouteItemModel r) {
    Color statusColor;
    Color statusBg;
    String statusLabel;

    if (r.isActive) {
      statusColor = p.greenText;
      statusBg = p.greenPillBg;
      statusLabel = 'active'.tr;
    } else if (r.isPending) {
      statusColor = p.amberText;
      statusBg = p.amberPillBg;
      statusLabel = 'pending_approval_tab'.tr;
    } else if (r.isRejected) {
      statusColor = p.redText;
      statusBg = p.redPillBg;
      statusLabel = 'rejected'.tr;
    } else {
      statusColor = p.textSecondary;
      statusBg = p.elevatedBg;
      statusLabel = r.status;
    }

    final creatorText = (r.creatorName?.isNotEmpty == true)
        ? r.creatorName!
        : (r.creatorEmail?.isNotEmpty == true ? r.creatorEmail! : '');

    return Container(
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
          // Top Row: Code Badge (gradient accent) + Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.gradientPink.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '${'code_label'.tr} ${r.displayCode}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: statusColor.withValues(alpha: 0.35)),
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
                    const SizedBox(width: 6),
                    Text(
                      statusLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Route Name
          Text(
            r.name,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),

          if (creatorText.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.person_outline_rounded, size: 13, color: p.textSecondary),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    '${'created_by_label'.tr} $creatorText',
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPendingApprovalBanner(FleetOpPalette p, RouteItemModel r) {
    final submitter = (r.creatorName?.isNotEmpty == true)
        ? r.creatorName!
        : 'fleet_operator_role'.tr;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.amberPillBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.amber.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: p.amber,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'action_required_route_approval'.tr,
                      style: TextStyle(
                        color: p.amberText,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${'submitted_by_label'.tr} $submitter. ${'pending_route_review_desc'.tr}',
                      style: TextStyle(color: p.textBody, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Obx(() {
            final busy = controller.actionLoading.value;
            return Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : controller.openRejectDialog,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.redText,
                      side: BorderSide(color: p.red),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: Text(
                      'reject_with_reason'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.gradientPink.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: busy ? null : controller.approveRoute,
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'approve_activate_btn'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  /// 4-Card Summary KPI Strip matching Admin Panel (`RouteDetailsPage.jsx`)
  Widget _buildMetricsStrip(FleetOpPalette p, RouteItemModel r) {
    return Obx(() {
      final vehiclesCount = controller.routeVehicles.length;
      return Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildTerminalKpiCard(
                    p,
                    title: 'origin_terminal'.tr,
                    value: r.startPoint.isNotEmpty ? r.startPoint : 'not_specified'.tr,
                    city: r.startCity,
                    state: r.startState,
                    pincode: r.startPincode,
                    lat: r.startLatitude,
                    lng: r.startLongitude,
                    accentColor: p.greenText,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTerminalKpiCard(
                    p,
                    title: 'dest_terminal'.tr,
                    value: r.endPoint.isNotEmpty ? r.endPoint : 'not_specified'.tr,
                    city: r.endCity,
                    state: r.endState,
                    pincode: r.endPincode,
                    lat: r.endLatitude,
                    lng: r.endLongitude,
                    accentColor: p.redText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildStatKpiCard(
                    p,
                    title: 'corridor_length_label'.tr,
                    value: r.totalDistanceKm > 0 ? '${r.totalDistanceKm} ${'km_short'.tr}' : '—',
                    subtitle: r.totalDurationMin > 0
                        ? '${'duration_approx_prefix'.tr} ~${r.totalDurationMin} ${'min_short'.tr}'
                        : 'duration_unestimated'.tr,
                    valueColor: p.textPrimary,
                    icon: Icons.straighten_rounded,
                    accentColor: p.lightBlue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatKpiCard(
                    p,
                    title: 'allocated_buses_kpi'.tr,
                    value: '$vehiclesCount ${'vehicles_suffix'.tr}',
                    subtitle: '${r.stops.length} ${'intermediate_stops_suffix'.tr}',
                    valueColor: p.purpleText,
                    icon: Icons.directions_bus_rounded,
                    accentColor: p.purpleText,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildTerminalKpiCard(
    FleetOpPalette p, {
    required String title,
    required String value,
    String? city,
    String? state,
    String? pincode,
    double? lat,
    double? lng,
    required Color accentColor,
  }) {
    final hasChips = (city?.isNotEmpty == true) ||
        (state?.isNotEmpty == true) ||
        (pincode?.isNotEmpty == true);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (hasChips) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                if (city?.isNotEmpty == true)
                  _buildTinyLocationChip(city!, accentColor),
                if (state?.isNotEmpty == true)
                  _buildTinyLocationChip(state!, p.blueText),
                if (pincode?.isNotEmpty == true)
                  _buildTinyLocationChip(pincode!, p.purpleText, isMono: true),
              ],
            ),
          ],
          if (lat != null && lng != null) ...[
            const SizedBox(height: 6),
            Text(
              '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}',
              style: TextStyle(
                color: accentColor,
                fontSize: 10,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatKpiCard(
    FleetOpPalette p, {
    required String title,
    required String value,
    required String subtitle,
    required Color valueColor,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: accentColor, size: 15),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTinyLocationChip(String label, Color color, {bool isMono = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          fontFamily: isMono ? 'monospace' : null,
        ),
      ),
    );
  }

  /// 3-Tab Switcher matching Admin Panel:
  /// 0 -> Interactive Route Map | 1 -> Stops Timeline (N) | 2 -> Assigned Vehicles (M)
  Widget _buildTabSwitcher(FleetOpPalette p, RouteItemModel r) {
    return Obx(() {
      final tab = controller.activeTab.value;
      final vehiclesCount = controller.routeVehicles.length;

      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildTabPill(
                p,
                index: 0,
                isActive: tab == 0,
                icon: Icons.map_rounded,
                label: 'interactive_route_map'.tr,
              ),
              const SizedBox(width: 4),
              _buildTabPill(
                p,
                index: 1,
                isActive: tab == 1,
                icon: Icons.timeline_rounded,
                label: '${'stops_timeline'.tr} (${r.stops.length})',
              ),
              const SizedBox(width: 4),
              _buildTabPill(
                p,
                index: 2,
                isActive: tab == 2,
                icon: Icons.directions_bus_rounded,
                label: '${'assigned_vehicles_tab'.tr} ($vehiclesCount)',
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildTabPill(
    FleetOpPalette p, {
    required int index,
    required bool isActive,
    required IconData icon,
    required String label,
  }) {
    return InkWell(
      onTap: () => controller.activeTab.value = index,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          gradient: isActive ? AppTheme.primaryGradient : null,
          color: isActive ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppTheme.gradientPink.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: isActive ? Colors.white : p.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : p.textSecondary,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Tab 1: Interactive Route Map (Admin Panel Tab 1 parity)
  Widget _buildInteractiveMapTab(FleetOpPalette p, RouteItemModel r) {
    final List<Map<String, dynamic>> stopsList = [];
    for (final s in r.stops) {
      if (s.latitude != null && s.longitude != null) {
        stopsList.add({
          'latitude': s.latitude,
          'longitude': s.longitude,
          'name': s.name,
        });
      }
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RouteMapViewerWidget(
            startLat: r.startLatitude,
            startLng: r.startLongitude,
            endLat: r.endLatitude,
            endLng: r.endLongitude,
            stops: stopsList,
            polyline: r.polyline,
            distanceKm: r.totalDistanceKm > 0 ? r.totalDistanceKm : null,
            durationMinutes: r.totalDurationMin > 0 ? r.totalDurationMin : null,
            height: 380,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _buildMapLegendItem(p, p.green, 'origin_label'.tr),
              _buildMapLegendItem(p, p.indigo, '${'waypoints'.tr} (${stopsList.length})'),
              _buildMapLegendItem(p, p.red, 'destination_label'.tr),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapLegendItem(FleetOpPalette p, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: p.cardBg, width: 1.5),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(color: p.textBody, fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  /// Tab 2: Stops Timeline (Admin Panel Tab 2 parity — Origin -> Intermediate Stops -> Destination)
  Widget _buildStopsTimelineTab(FleetOpPalette p, RouteItemModel r) {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'stations_sequence_title'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${r.stops.length} ${'stations_suffix'.tr}',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Origin Node
          _buildTimelineEndpointNode(
            p,
            dotColor: p.green,
            title: '${'origin_label'.tr}: ${r.startPoint.isNotEmpty ? r.startPoint : 'start_point_fallback'.tr}',
            address: r.startFullAddress,
            lat: r.startLatitude,
            lng: r.startLongitude,
            showConnectorBelow: true,
          ),

          // Empty intermediate stops info banner (still preserving Origin -> Destination timeline)
          if (r.stops.isEmpty)
            _buildEmptyStopsTimelineRow(p)
          else
            ...List.generate(r.stops.length, (idx) {
              return _buildTimelineIntermediateStopRow(p, r.stops[idx], idx);
            }),

          // Destination Node
          _buildTimelineEndpointNode(
            p,
            dotColor: p.red,
            title: '${'destination_label'.tr}: ${r.endPoint.isNotEmpty ? r.endPoint : 'destination_point_fallback'.tr}',
            address: r.endFullAddress,
            lat: r.endLatitude,
            lng: r.endLongitude,
            showConnectorBelow: false,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineEndpointNode(
    FleetOpPalette p, {
    required Color dotColor,
    required String title,
    String? address,
    double? lat,
    double? lng,
    required bool showConnectorBelow,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.cardBg, width: 2.5),
                    boxShadow: [
                      BoxShadow(color: dotColor.withValues(alpha: 0.4), blurRadius: 6),
                    ],
                  ),
                ),
                if (showConnectorBelow)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: p.divider,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showConnectorBelow ? 16 : 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  if (address?.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(
                      address!,
                      style: TextStyle(color: p.textSecondary, fontSize: 11),
                    ),
                  ],
                  if (lat != null && lng != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      '${'lat_label'.tr}: ${lat.toStringAsFixed(6)}, ${'lng_label'.tr}: ${lng.toStringAsFixed(6)}',
                      style: TextStyle(color: p.textMuted, fontSize: 11, fontFamily: 'monospace'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStopsTimelineRow(FleetOpPalette p) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Center(
              child: Container(width: 2, color: p.divider),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: p.textSecondary, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'no_intermediate_stops_hint'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11),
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

  Widget _buildTimelineIntermediateStopRow(FleetOpPalette p, RouteStopModel stop, int idx) {
    final seqNumber = stop.sequence > 0 ? stop.sequence : idx + 1;
    final displayAddress = stop.fullAddress.isNotEmpty ? stop.fullAddress : stop.address;
    final hasAddressChips = (stop.city?.isNotEmpty == true) ||
        (stop.state?.isNotEmpty == true) ||
        (stop.pincode?.isNotEmpty == true);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  margin: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.cardBg, width: 2.5),
                  ),
                ),
                Expanded(
                  child: Container(width: 2, color: p.divider),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${'stop_hash'.tr}$seqNumber: ${stop.name}',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (stop.eta.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          '${'eta_label'.tr}: ${stop.eta}',
                          style: TextStyle(
                            color: p.blueText,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (displayAddress.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      displayAddress,
                      style: TextStyle(color: p.textSecondary, fontSize: 11),
                    ),
                  ],
                  if (hasAddressChips) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        if (stop.city?.isNotEmpty == true)
                          _buildTinyLocationChip(stop.city!, p.indigoText),
                        if (stop.state?.isNotEmpty == true)
                          _buildTinyLocationChip(stop.state!, p.blueText),
                        if (stop.pincode?.isNotEmpty == true)
                          _buildTinyLocationChip(stop.pincode!, p.purpleText, isMono: true),
                      ],
                    ),
                  ],
                  if (stop.haltReason.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.blue.withValues(alpha: 0.35)),
                      ),
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(color: p.blueSoftText, fontSize: 11),
                          children: [
                            TextSpan(
                              text: '${'halt_reason_label'.tr} ',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(text: stop.haltReason),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      if (stop.latitude != null && stop.longitude != null)
                        _buildStopMetaText(
                          p,
                          '${'gps_label'.tr} ${stop.latitude!.toStringAsFixed(5)}, ${stop.longitude!.toStringAsFixed(5)}',
                        ),
                      if (stop.distanceKm > 0)
                        _buildStopMetaText(p, '${'distance_label'.tr} ${stop.distanceKm} ${'km_short'.tr}'),
                      if (stop.geofenceRadius > 0)
                        _buildStopMetaText(p, '${'geofence_label'.tr} ${stop.geofenceRadius}${'unit_m'.tr}'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopMetaText(FleetOpPalette p, String text) {
    return Text(
      text,
      style: TextStyle(
        color: p.textMuted,
        fontSize: 10.5,
        fontFamily: 'monospace',
      ),
    );
  }

  /// Tab 3: Assigned Vehicles (Admin Panel Tab 3 parity)
  Widget _buildAssignedVehiclesTab(FleetOpPalette p) {
    return Obx(() {
      final list = controller.routeVehicles;

      return Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'vehicles_allocated_title'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'vehicles_allocated_desc'.tr,
                        style: TextStyle(color: p.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                if (controller.canAssign) ...[
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.gradientPink.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: controller.openAssignVehicleModal,
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.add_rounded, color: Colors.white, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'allocate_vehicle_btn'.tr,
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
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),

            if (list.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Icon(Icons.compare_arrows_rounded, color: p.textMuted, size: 22),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'no_vehicles_assigned'.tr,
                      style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'no_vehicles_assigned_desc'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  return _buildAssignmentCard(p, list[idx]);
                },
              ),
          ],
        ),
      );
    });
  }

  Widget _buildAssignmentCard(FleetOpPalette p, RouteAssignmentModel assign) {
    final modelText = assign.vehicleModel.isNotEmpty ? assign.vehicleModel : 'standard_bus_fallback'.tr;
    final shiftText = assign.shift.isNotEmpty ? assign.shift : 'full_day_fallback'.tr;

    final Color statusColor;
    final String statusLabel;
    if (assign.isActive) {
      statusColor = p.greenText;
      statusLabel = 'active'.tr;
    } else if (assign.isPendingApproval) {
      statusColor = p.amberText;
      statusLabel = 'pending_review'.tr;
    } else {
      statusColor = p.textSecondary;
      statusLabel = assign.status;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            assign.vehicleRegNo,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              statusLabel,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            modelText,
                            style: TextStyle(color: p.textSecondary, fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.cardBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: p.cardBorder),
                          ),
                          child: Text(
                            shiftText,
                            style: TextStyle(
                              color: p.purpleText,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (assign.notes.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        '${'notes_prefix'.tr}: ${assign.notes}',
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 10.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (controller.canAssign)
                IconButton(
                  icon: Icon(Icons.delete_outline_rounded, color: p.redText, size: 20),
                  onPressed: () => controller.removeAssignment(assign),
                  tooltip: 'remove_assignment'.tr,
                ),
            ],
          ),
          if (controller.canApprove && assign.isPendingApproval) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => controller.approveAssignment(assign),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Center(
                            child: Text(
                              'approve_btn'.tr,
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => controller.rejectAssignment(assign),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.redText,
                      side: BorderSide(color: p.red),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(
                      'reject_btn'.tr,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
