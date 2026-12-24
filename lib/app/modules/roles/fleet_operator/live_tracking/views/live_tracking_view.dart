import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../controllers/live_tracking_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../data/models/fleet_models.dart';

class LiveTrackingView extends GetView<LiveTrackingController> {
  const LiveTrackingView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Real Interactive Map View (Google Maps Raster / Satellite / Dark)
            Positioned.fill(
              child: _buildRealMapView(p),
            ),

            // 2. Top Header Bar Overlay

            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                color: p.bg.withValues(alpha: 0.92),
                child: Row(
                  children: [
                    // Back Button
                    const CustomBackButton(),

                    const SizedBox(width: 8),

                    // Center Title
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'live_tracking'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 2),

                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: p.green,
                                  shape: BoxShape.circle,
                                ),
                              ),

                              const SizedBox(width: 6),

                              Text(
                                'live'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.greenText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Right Action Buttons
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 40,
                          ),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            Icons.search_rounded,
                            color: p.iconPrimary,
                            size: 22,
                          ),
                          tooltip: 'search_switch_vehicle_tooltip'.tr,
                          onPressed: () => _showVehiclePickerSheet(context, p),
                        ),

                        IconButton(
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 40,
                          ),
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            Icons.swap_horiz_rounded,
                            color: p.iconPrimary,
                            size: 22,
                          ),
                          tooltip: 'select_vehicle_tooltip'.tr,
                          onPressed: () => _showVehiclePickerSheet(context, p),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 3. Floating Top Left Vehicle Specs Card
            Positioned(
              top: 70,
              left: 16,
              child: _buildFloatingVehicleCard(context, p),
            ),

            // 4. Map Style Selector Toggle Pill (Top-Right)
            Positioned(
              top: 70,
              right: 16,
              child: _buildMapStyleToggle(p),
            ),

            // 5. Right Map Controls (+ / - / Target / Route)
            Positioned(
              top: 130,
              right: 16,
              child: _buildMapControlsPanel(p),
            ),

            // 6. Bottom Drawer Panel (Slide up with dynamic stats & trip details)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildBottomDrawer(context, p),
            ),

            // 7. Loading / Switching Indicator
            Positioned(
              top: 130,
              left: 0,
              right: 0,
              child: Obx(() {
                if (!controller.isLoading.value && !controller.isSwitchingVehicle.value) {
                  return const SizedBox.shrink();
                }
                return Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: p.cardBg.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: p.lightBlue.withValues(alpha: 0.45)),
                      boxShadow: p.cardShadows,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(color: p.lightBlue, strokeWidth: 2),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'connecting_realtime_gps'.tr,
                          style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== REAL INTERACTIVE MAP ====================

  Widget _buildRealMapView(FleetOpPalette p) {
    return Obx(() {
      final style = controller.mapStyle.value;
      String tileUrl;
      switch (style) {
        case 'satellite':
          tileUrl = 'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}';
          break;
        case 'dark':
          tileUrl = 'https://cartodb-basemaps-a.global.ssl.fastly.net/dark_all/{z}/{x}/{y}.png';
          break;
        case 'roadmap':
        default:
          tileUrl = 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}';
          break;
      }

      final center = controller.currentPosition.value;
      final points = controller.routePoints;
      final start = controller.startPoint.value;
      final end = controller.endPoint.value;

      return FlutterMap(
        mapController: controller.mapController,
        options: MapOptions(
          initialCenter: center,
          initialZoom: 15.0,
          minZoom: 3.0,
          maxZoom: 19.0,
          onPositionChanged: (pos, hasGesture) {
            if (hasGesture) {
              controller.followVehicle = false;
            }
          },
        ),
        children: [
          // Google Maps Tile Layer
          TileLayer(
            urlTemplate: tileUrl,
            userAgentPackageName: 'com.vmovexa.app',
            maxZoom: 20,
          ),

          // Route Polyline Layer
          if (points.isNotEmpty)
            PolylineLayer(
              polylines: [
                // Outer glow shadow
                Polyline(
                  points: points,
                  color: const Color(0xFF2563EB).withValues(alpha: 0.35),
                  strokeWidth: 9.0,
                  strokeCap: StrokeCap.round,
                  strokeJoin: StrokeJoin.round,
                ),
                // Crisp vibrant blue polyline
                Polyline(
                  points: points,
                  color: const Color(0xFF3B82F6),
                  strokeWidth: 4.5,
                  strokeCap: StrokeCap.round,
                  strokeJoin: StrokeJoin.round,
                ),
              ],
            ),

          // Markers Layer: Start, End & Vehicle Realtime Position
          MarkerLayer(
            markers: [
              // Origin Marker (Green 'A')
              if (start != null)
                Marker(
                  point: start,
                  width: 36,
                  height: 36,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'A',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ),

              // Destination Marker (Red 'B')
              if (end != null)
                Marker(
                  point: end,
                  width: 36,
                  height: 36,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'B',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ),

              // Live Moving Vehicle Marker with Heading & Pulsing Ring
              Marker(
                point: center,
                width: 58,
                height: 58,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer Pulsing Telemetry Glow
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                    ),
                    // Inner Circle Ring
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.lightBlue, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: p.lightBlue.withValues(alpha: 0.5),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Transform.rotate(
                          angle: (controller.heading.value * 3.1415926535 / 180),
                          child: Icon(
                            Icons.navigation_rounded,
                            color: p.lightBlue,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  // ==================== MAP STYLE TOGGLE ====================

  Widget _buildMapStyleToggle(FleetOpPalette p) {
    return Obx(() {
      final current = controller.mapStyle.value;
      return Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: p.cardBg.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStyleButton(p, 'map_style_map'.tr, 'roadmap', current == 'roadmap'),
            _buildStyleButton(p, 'map_style_sat'.tr, 'satellite', current == 'satellite'),
            _buildStyleButton(p, 'map_style_dark'.tr, 'dark', current == 'dark'),
          ],
        ),
      );
    });
  }

  Widget _buildStyleButton(FleetOpPalette p, String label, String style, bool isSelected) {
    return GestureDetector(
      onTap: () => controller.setMapStyle(style),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? p.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : p.textSecondary,
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ==================== FLOATING VEHICLE CARD ====================

  Widget _buildFloatingVehicleCard(BuildContext context, FleetOpPalette p) {
    return Obx(() {
      return GestureDetector(
        onTap: () => _showVehiclePickerSheet(context, p),
        child: Container(
          width: 205,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: p.cardBg.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.cardBorder, width: 1.2),
            boxShadow: p.cardShadows,
          ),
          child: Row(
            children: [
              // Bus image panel thumbnail representation
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: Image.asset(
                    'assets/images/bus1.png',
                    errorBuilder: (_, _, _) => Icon(Icons.directions_bus_rounded, color: p.lightBlue, size: 24),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            controller.vehicleName.value.isEmpty ? 'loading'.tr : controller.vehicleName.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: controller.status.value == 'ON_ROUTE' || controller.status.value == 'ACTIVE'
                                ? p.green
                                : p.amber,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    Text(
                      controller.modelName.value.isEmpty ? 'fleet_vehicle_fallback'.tr : controller.modelName.value,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              SvgPicture.asset(
                                'assets/icons/speed_m.svg',
                                width: 10,
                                height: 10,
                                errorBuilder: (_, _, _) => Icon(Icons.speed, color: p.iconPrimary, size: 10),
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  '${controller.speed.value} ${'km_per_hour'.tr}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: controller.callDriver,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: p.greenPillBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(Icons.phone, color: p.greenText, size: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ==================== MAP CONTROLS PANEL ====================

  Widget _buildMapControlsPanel(FleetOpPalette p) {
    return Column(
      children: [
        // Recenter to live vehicle
        GestureDetector(
          onTap: controller.recenterMap,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: p.cardBg.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.cardBorder, width: 1.2),
              boxShadow: p.cardShadows,
            ),
            child: Icon(Icons.my_location_rounded, color: p.lightBlue, size: 20),
          ),
        ),
        const SizedBox(height: 10),

        // Fit entire route overview
        GestureDetector(
          onTap: controller.fitRouteBounds,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: p.cardBg.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.cardBorder, width: 1.2),
              boxShadow: p.cardShadows,
            ),
            child: Icon(Icons.alt_route_rounded, color: p.iconPrimary, size: 20),
          ),
        ),
        const SizedBox(height: 10),

        // Zoom In / Out Panel
        Container(
          decoration: BoxDecoration(
            color: p.cardBg.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: p.cardBorder, width: 1.2),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            children: [
              GestureDetector(
                onTap: controller.zoomIn,
                child: Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  child: Icon(Icons.add, color: p.iconPrimary, size: 20),
                ),
              ),
              Container(width: 24, height: 1, color: p.divider),
              GestureDetector(
                onTap: controller.zoomOut,
                child: Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  child: Icon(Icons.remove, color: p.iconPrimary, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== BOTTOM DRAWER PANEL ====================


  Widget _buildBottomDrawer(BuildContext context, FleetOpPalette p) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.52,
      ),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
        border: Border(
          top: BorderSide(
            color: p.cardBorder,
            width: 1.5,
          ),
        ),
        boxShadow: p.cardShadows,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 12,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: p.dragHandle,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Current Trip Header
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.alt_route_rounded,
                        color: p.indigo,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'current_trip'.tr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: OutlinedButton.icon(
                    onPressed: controller.fitRouteBounds,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: p.cardBorder,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                    icon: Icon(
                      Icons.map_outlined,
                      color: p.iconPrimary,
                      size: 13,
                    ),
                    label: Text(
                      'view_route'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Dynamic Trip Path Stepper
            Obx(() {
              return Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.fieldBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: p.cardBorder,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Vertical Timeline Indicator
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: p.blue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              Container(
                                width: 1.5,
                                height: 20,
                                color: p.divider,
                              ),
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: p.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(width: 12),

                          // Source and Destination
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.sourceLocation.value.isEmpty
                                      ? 'depot_origin'.tr
                                      : controller.sourceLocation.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  controller.destinationLocation.value.isEmpty
                                      ? 'destination_station'.tr
                                      : controller.destinationLocation.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Remaining Specs Details
                  SizedBox(
                    width: 76,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${controller.distanceRemainingKm.value > 0 ? controller.distanceRemainingKm.value.toStringAsFixed(1) : "0.0"} ${'km_unit'.tr}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          'distance_remaining'.tr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 9,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          '${controller.etaMinutes.value > 0 ? controller.etaMinutes.value : "15"} ${'mins_unit'.tr}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.lightBlue,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          'eta_label'.tr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),

            const SizedBox(height: 10),

            // Last GPS Update
            Obx(() {
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      'last_gps_ping_label'.trParams({'time': controller.lastUpdated.value}),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ),

                  IconButton(
                    icon: Icon(
                      Icons.sync_rounded,
                      color: p.greenText,
                      size: 16,
                    ),
                    tooltip: 'refresh_telemetry_tooltip'.tr,
                    onPressed: controller.initLiveTracking,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
                ],
              );
            }),

            const SizedBox(height: 14),

            // Realtime Stats Row
            Obx(() {
              return Row(
                children: [
                  Expanded(
                    child: _buildRealtimeStatCard(
                      p,
                      '${controller.speed.value} ${'kmh_unit'.tr}',
                      'current_speed_stat'.tr,
                      Icon(
                        Icons.speed,
                        color: p.lightBlue,
                        size: 18,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: _buildRealtimeStatCard(
                      p,
                      '${controller.battery.value}%',
                      'battery_stat'.tr,
                      Icon(
                        Icons.battery_charging_full_rounded,
                        color: controller.battery.value > 20
                            ? p.greenText
                            : p.redText,
                        size: 18,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: _buildRealtimeStatCard(
                      p,
                      controller.gpsSignal.value,
                      'gps_signal_stat'.tr,
                      Icon(
                        Icons.cell_tower_rounded,
                        color: p.indigoText,
                        size: 18,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: _buildRealtimeStatCard(
                      p,
                      controller.ignition.value == 'ON'
                          ? 'status_on_cap'.tr
                          : (controller.ignition.value == 'OFF' ? 'status_off_cap'.tr : controller.ignition.value),
                      'ignition_status_stat'.tr,
                      Icon(
                        Icons.power_settings_new_rounded,
                        color: controller.ignition.value == 'ON'
                            ? p.greenText
                            : p.textMuted,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              );
            }),

            const SizedBox(height: 18),

            // Quick Actions Title
            Row(
              children: [
                Icon(
                  Icons.bolt_rounded,
                  color: p.purpleText,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'quick_actions_title'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Quick Actions Grid Row
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionItem(
                    p,
                    'call_driver_action'.tr,
                    Icon(
                      Icons.phone_in_talk_rounded,
                      color: p.greenText,
                      size: 18,
                    ),
                    controller.callDriver,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: _buildQuickActionItem(
                    p,
                    'navigate_btn'.tr,
                    Icon(
                      Icons.navigation_rounded,
                      color: p.lightBlue,
                      size: 18,
                    ),
                    controller.launchNavigation,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: _buildQuickActionItem(
                    p,
                    'trip_history_btn'.tr,
                    Icon(
                      Icons.history_rounded,
                      color: p.indigoText,
                      size: 18,
                    ),
                    controller.goToTripHistory,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: _buildQuickActionItem(
                    p,
                    'emergency_alert_action'.tr,
                    Icon(
                      Icons.warning_amber_rounded,
                      color: p.redText,
                      size: 18,
                    ),
                    controller.reportEmergency,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }


  Widget _buildRealtimeStatCard(FleetOpPalette p, String value, String label, Widget icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.cardBorder, width: 1),
      ),
      child: Column(
        children: [
          icon,
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 8,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(FleetOpPalette p, String title, Widget icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 65,
        decoration: BoxDecoration(
          color: p.fieldBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.cardBorder, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ==================== VEHICLE SWITCHER MODAL SHEET ====================

  void _showVehiclePickerSheet(BuildContext context, FleetOpPalette p) {
    final searchCtrl = TextEditingController();
    final RxList<VehicleItemModel> filtered = RxList<VehicleItemModel>(controller.vehiclesList);

    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 0.65,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: p.cardBorder, width: 1.5)),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: p.dragHandle,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 14),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.directions_bus_rounded, color: p.lightBlue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'fleet_vehicle_radar'.tr,
                      style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Obx(() => Text(
                      'vehicles_count_label'.trParams({'count': '${filtered.length}'}),
                      style: TextStyle(color: p.textSecondary, fontSize: 11),
                    )),
              ],
            ),
            const SizedBox(height: 12),

            // Search Input
            TextField(
              controller: searchCtrl,
              style: TextStyle(color: p.textPrimary, fontSize: 13),
              onChanged: (q) {
                if (q.trim().isEmpty) {
                  filtered.assignAll(controller.vehiclesList);
                } else {
                  final query = q.toLowerCase().trim();
                  filtered.assignAll(
                    controller.vehiclesList.where((v) {
                      return v.registrationNumber.toLowerCase().contains(query) ||
                          v.make.toLowerCase().contains(query) ||
                          v.model.toLowerCase().contains(query) ||
                          (v.assignedDriverName ?? '').toLowerCase().contains(query);
                    }).toList(),
                  );
                }
              },
              decoration: InputDecoration(
                hintText: 'search_bus_reg_driver_hint'.tr,
                hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                prefixIcon: Icon(Icons.search_rounded, color: p.iconMuted, size: 18),
                filled: true,
                fillColor: p.inputBg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: p.inputBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: p.inputBorder),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Vehicle List
            Expanded(
              child: Obx(() {
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      'no_matching_vehicles'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 13),
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final v = filtered[i];
                    final isSelected = controller.vehicleId == v.id;
                    final isOnline = v.status.toLowerCase() == 'on_route' || v.status.toLowerCase() == 'active';

                    return InkWell(
                      onTap: () {
                        Get.back();
                        controller.selectVehicle(v, recenter: true);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? p.bluePillBg
                              : p.cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? p.blue : p.cardBorder,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: isOnline
                                    ? p.greenPillBg
                                    : p.fieldBg,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.directions_bus_rounded,
                                color: isOnline ? p.greenText : p.iconMuted,
                                size: 20,
                              ),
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
                                          v.registrationNumber,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.textPrimary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isOnline
                                              ? p.greenPillBg
                                              : p.amberPillBg,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          v.status.toUpperCase(),
                                          maxLines: 1,
                                          style: TextStyle(
                                            color: isOnline
                                                ? p.greenText
                                                : p.amberText,
                                            fontSize: 8.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${v.make} ${v.model} • ${'driver_label'.tr}: ${v.assignedDriverName ?? 'unassigned'.tr}',
                                    style: TextStyle(
                                      color: p.textSecondary,
                                      fontSize: 10,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(Icons.check_circle_rounded, color: p.lightBlue, size: 20)
                            else
                              Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 18),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}
