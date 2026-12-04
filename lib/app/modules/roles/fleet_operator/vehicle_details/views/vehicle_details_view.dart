import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../../../../data/constants/api_constants.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../widgets/custom_button.dart';
import '../controllers/vehicle_details_controller.dart';

class VehicleDetailsView extends GetView<VehicleDetailsController> {
  const VehicleDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
                      'vehicle_details_title'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Obx(() {
                    final v = controller.vehicle.value;
                    if (!controller.canView || v == null) {
                      return const SizedBox(width: 40);
                    }
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (controller.canUpdate)
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, color: Colors.white70, size: 22),
                            tooltip: 'edit_vehicle'.tr,
                            onPressed: controller.goToEditVehicle,
                          ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 24),
                          color: const Color(0xFF1E293B),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          onSelected: (value) {
                            if (value == 'edit') {
                              controller.goToEditVehicle();
                            } else if (value == 'tracking') {
                              controller.startLiveTracking();
                            } else if (value == 'approve') {
                              controller.approveVehicle();
                            } else if (value == 'reject') {
                              controller.openRejectModal();
                            } else if (value == 'delete') {
                              controller.confirmDeleteVehicle();
                            }
                          },
                          itemBuilder: (context) => [
                            if (controller.canUpdate)
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    const Icon(Icons.edit_rounded, color: Color(0xFF60A5FA), size: 18),
                                    const SizedBox(width: 10),
                                    Text('edit_specs'.tr, style: const TextStyle(color: Colors.white, fontSize: 13)),
                                  ],
                                ),
                              ),
                            PopupMenuItem(
                              value: 'tracking',
                              child: Row(
                                children: [
                                  const Icon(Icons.radar_rounded, color: Color(0xFF10B981), size: 18),
                                  const SizedBox(width: 10),
                                  Text('live_radar_tracking'.tr, style: const TextStyle(color: Colors.white, fontSize: 13)),
                                ],
                              ),
                            ),
                            if (controller.canApprove && controller.isPending) ...[
                              const PopupMenuDivider(height: 1),
                              PopupMenuItem(
                                value: 'approve',
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF10B981), size: 18),
                                    const SizedBox(width: 10),
                                    Text('approve_vehicle'.tr, style: const TextStyle(color: Color(0xFF34D399), fontSize: 13, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'reject',
                                child: Row(
                                  children: [
                                    const Icon(Icons.cancel_outlined, color: Color(0xFFF43F5E), size: 18),
                                    const SizedBox(width: 10),
                                    Text('reject_vehicle_title'.tr, style: const TextStyle(color: Color(0xFFF43F5E), fontSize: 13, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                            if (controller.canDelete) ...[
                              const PopupMenuDivider(height: 1),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18),
                                    const SizedBox(width: 10),
                                    Text('delete_vehicle'.tr, style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),

            // Main Content Area
            Expanded(
              child: Obx(() {
                if (!controller.canView) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.shield_outlined, color: Color(0xFFF43F5E), size: 42),
                            const SizedBox(height: 12),
                            Text(
                              'access_restricted_title'.tr,
                              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'vehicles_permission_revoked_msg'.tr,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            CustomButton(
                              text: 'vehicles'.tr,
                              onTap: () => Get.back(),
                              width: 140,
                              height: 40,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                if (controller.isLoading.value && controller.vehicle.value == null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(color: AppTheme.gradientBlue),
                          const SizedBox(height: 14),
                          Text(
                            'loading_vehicle_specs'.tr,
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (controller.vehicle.value == null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.directions_bus_filled_outlined, size: 56, color: Colors.white24),
                        const SizedBox(height: 12),
                        Text('vehicle_not_found'.tr, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 16),
                        CustomButton(
                          text: 'retry_btn'.tr,
                          prefixIcon: const Icon(Icons.refresh, size: 16, color: Colors.white),
                          onTap: controller.loadVehicleDetails,
                          width: 140,
                          height: 42,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.loadVehicleDetails,
                  color: AppTheme.gradientBlue,
                  backgroundColor: AppColors.cardBg,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Header Banner Card (Reg No, Status, Live Telemetry, Fleet • Type)
                        _buildBusBannerCard(),
                        const SizedBox(height: 14),

                        // 2. Status Warning Banners (Pending Fleet / Pending Admin / Rejected Reason)
                        if (controller.isPending && !controller.canApprove) ...[
                          _buildPendingFleetBanner(),
                          const SizedBox(height: 14),
                        ],
                        if (controller.isPending && controller.canApprove) ...[
                          _buildPendingAdminBanner(),
                          const SizedBox(height: 14),
                        ],
                        if (controller.isRejected) ...[
                          _buildRejectedBanner(),
                          const SizedBox(height: 14),
                        ],

                        // 3. Top 3 Stat Gauges (Assigned Fleet, Assigned Driver, GPS Device Serial / ID)
                        _buildTopGaugesSection(),
                        const SizedBox(height: 12),

                        // Live Speed / Fuel Telemetry Row
                        _buildTelemetryRow(),
                        const SizedBox(height: 18),

                        // 4. Assigned Route & Corridor Card
                        _buildRouteCorridorCard(),
                        const SizedBox(height: 18),

                        // 5. Vehicle Specification Sheet
                        _buildVehicleSpecSheetCard(),
                        const SizedBox(height: 18),

                        // 6. Display Screen Configuration (IoT Matrix)
                        _buildDisplayScreenConfigCard(),
                        const SizedBox(height: 18),

                        // 7. Driver & GPS Actions
                        _buildSectionHeader('driver_info_title'.tr),
                        const SizedBox(height: 10),
                        _buildDriverInfoCard(),
                        const SizedBox(height: 18),

                        _buildSectionHeader('gps_device_info_title'.tr),
                        const SizedBox(height: 10),
                        _buildGpsDeviceCard(),
                        const SizedBox(height: 18),

                        // 8. Vehicle Compliance Documents (Filtered — excludes bus_photo to match Admin Panel)
                        _buildComplianceDocsCard(),
                        const SizedBox(height: 18),

                        // 9. Vehicle Exterior & Interior Photos Gallery
                        if (controller.photos.isNotEmpty) ...[
                          _buildPhotosGalleryCard(),
                          const SizedBox(height: 18),
                        ],

                        // 10. Quick Actions
                        _buildSectionHeader('quick_actions'.tr),
                        const SizedBox(height: 12),
                        _buildQuickActionsGrid(),
                        const SizedBox(height: 30),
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

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildBusBannerCard() {
    final sLower = controller.status.toLowerCase();
    Color statusColor;
    String statusText;

    if (sLower == 'pending_approval' || sLower == 'pending') {
      statusColor = const Color(0xFFF59E0B);
      statusText = 'pending_approval'.tr;
    } else if (sLower == 'rejected') {
      statusColor = const Color(0xFFF43F5E);
      statusText = 'rejected'.tr;
    } else if (sLower == 'on_route' || sLower == 'active' || sLower == 'moving') {
      statusColor = const Color(0xFF10B981);
      statusText = sLower == 'moving' ? 'tab_moving'.tr : 'status_active_on_route'.tr;
    } else if (sLower == 'in_depot' || sLower == 'idle') {
      statusColor = const Color(0xFF38BDF8);
      statusText = sLower == 'idle' ? 'tab_idle'.tr : 'status_in_depot'.tr;
    } else {
      statusColor = const Color(0xFF94A3B8);
      statusText = sLower == 'maintenance' ? 'status_maintenance'.tr : 'tab_offline'.tr;
    }

    final hasPhotos = controller.photos.isNotEmpty;
    final photoUrl = hasPhotos ? ApiConstants.resolveFileUrl(controller.photos.first) : '';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bus photo on left
            SizedBox(
              width: 132,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (hasPhotos && photoUrl.isNotEmpty)
                    Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Image.asset('assets/images/bus1.png', fit: BoxFit.cover),
                    )
                  else
                    Image.asset('assets/images/bus1.png', fit: BoxFit.cover),
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    width: 36,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [AppColors.cardBg.withValues(alpha: 0.0), AppColors.cardBg],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Specs summary on right
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 14, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(width: 6, height: 6, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    statusText,
                                    style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.wifi_rounded, color: Colors.white, size: 10),
                              const SizedBox(width: 3),
                              Text(
                                'live_telemetry_pill'.tr,
                                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${'vehicle_prefix'.tr} ${controller.registrationNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.4,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${controller.fleetName} • ${controller.vehicleType} • ${'continuous_iot_diagnostics'.tr}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingFleetBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.schedule_rounded, color: Color(0xFFF59E0B), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'awaiting_admin_approval'.tr,
                  style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 3),
                Text(
                  'awaiting_approval_desc'.tr,
                  style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingAdminBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFA855F7).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.notifications_active_outlined, color: Color(0xFFC084FC), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'approval_pending_desc'.tr,
                      style: const TextStyle(color: Color(0xFFE9D5FF), fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'approval_action_hint'.tr,
                      style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11),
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
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: busy ? null : controller.approveVehicle,
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'approve_vehicle'.tr,
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : controller.openRejectModal,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFF43F5E),
                      side: const BorderSide(color: Color(0xFFF43F5E)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: Text(
                      'reject_vehicle_title'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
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

  Widget _buildRejectedBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF43F5E).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF43F5E).withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFFF43F5E), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'rejected_by_admin'.tr,
                  style: const TextStyle(color: Color(0xFFFDA4AF), fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 3),
                Text(
                  '${'reason_prefix'.tr} ${controller.rejectionReason}',
                  style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 11.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Admin Panel Top 3 Stat Gauges: Assigned Fleet, Assigned Driver, GPS Device Serial / ID
  Widget _buildTopGaugesSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildGaugeCard(
                label: 'assigned_fleet_kpi'.tr,
                value: controller.fleetName,
                icon: Icons.directions_bus_rounded,
                gradientIcon: true,
                accentColor: const Color(0xFF60A5FA),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildGaugeCard(
                label: 'assigned_driver_kpi'.tr,
                value: controller.driverName,
                icon: Icons.badge_outlined,
                accentColor: const Color(0xFF10B981),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildGaugeCard(
          label: 'gps_device_serial_kpi'.tr,
          value: controller.gpsDeviceId,
          icon: Icons.sensors_rounded,
          accentColor: const Color(0xFFF59E0B),
          isMono: true,
        ),
      ],
    );
  }

  Widget _buildGaugeCard({
    required String label,
    required String value,
    required IconData icon,
    required Color accentColor,
    bool gradientIcon = false,
    bool isMono = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: gradientIcon ? AppTheme.primaryGradient : null,
              color: gradientIcon ? null : accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: gradientIcon ? null : Border.all(color: accentColor.withValues(alpha: 0.3)),
            ),
            child: Icon(icon, color: gradientIcon ? Colors.white : accentColor, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: isMono ? 'monospace' : null,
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

  Widget _buildTelemetryRow() {
    final speed = controller.speedKmh != null
        ? '${controller.speedKmh!.toStringAsFixed(1)} ${'km_per_hour'.tr}'
        : '0.0 ${'km_per_hour'.tr}';
    final isElectric = controller.fuelType.toLowerCase() == 'electric';
    final batteryOrFuel = isElectric && controller.batterySocPct != null
        ? '${controller.batterySocPct}%'
        : controller.fuelType.toUpperCase();

    return Row(
      children: [
        Expanded(
          child: _buildSummaryStatItem('speed_label'.tr, speed, svgPath: 'assets/icons/speed_m.svg'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildSummaryStatItem(
            isElectric ? 'battery_label'.tr : 'fuel_label'.tr,
            batteryOrFuel,
            icon: isElectric ? Icons.battery_charging_full_rounded : Icons.local_gas_station_rounded,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryStatItem(String label, String value, {IconData? icon, String? svgPath}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Row(
        children: [
          if (svgPath != null)
            SvgPicture.asset(svgPath, width: 18, height: 18)
          else if (icon != null)
            Icon(icon, color: const Color(0xFF10B981), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCorridorCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset('assets/icons/location.svg', width: 16, height: 16),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'assigned_route_corridor'.tr,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.assignedRoute,
                        style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.circle, size: 8, color: Color(0xFF60A5FA)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${'from_prefix'.tr}${controller.source}',
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 10, color: Color(0xFF10B981)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${'to_prefix'.tr}${controller.destination}',
                              style: const TextStyle(color: Colors.white70, fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: controller.startLiveTracking,
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        child: Text(
                          'live_radar_tracking'.tr,
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 54,
            width: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
              color: Color(0xFF0F172A),
            ),
            child: CustomPaint(painter: MiniMapPainter()),
          ),
        ],
      ),
    );
  }

  /// Admin Panel Vehicle Specification Sheet (8 fields + type pill)
  Widget _buildVehicleSpecSheetCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.description_outlined, color: Colors.white, size: 15),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'vehicle_spec_sheet'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  controller.vehicleType,
                  style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Divider(color: AppColors.cardBorder, height: 22),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.55,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              _buildInfoParam('registration_no_label'.tr, controller.registrationNumber, isMono: true),
              _buildInfoParam('chassis_vin_label'.tr, controller.vin, isMono: true),
              _buildInfoParam('model_label'.tr, controller.modelName),
              _buildInfoParam('fuel_type_label'.tr, controller.fuelType.toUpperCase()),
              _buildInfoParam('capacity_label'.tr, '${controller.capacity} ${'seats_suffix'.tr}'),
              _buildInfoParam('depot_location_label'.tr, controller.depotName),
              _buildInfoParam('assigned_fleet_kpi'.tr, controller.fleetName),
              _buildInfoParam('status_label'.tr, controller.status.replaceAll('_', ' ').toUpperCase()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoParam(String label, String value, {bool isMono = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 9, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              fontFamily: isMono ? 'monospace' : null,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDisplayScreenConfigCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
          width: 1.2,
        ),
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
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.tv_rounded, color: Colors.white, size: 15),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'display_screen_config_title'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${controller.totalDisplays} ${'screens_suffix'.tr}',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildScreenConfigRow(
            'left_side_displays'.tr,
            '${controller.leftDisplays} ${'units_suffix'.tr}',
            const Color(0xFF8B5CF6),
            const Color(0xFFC084FC),
          ),
          const SizedBox(height: 8),
          _buildScreenConfigRow(
            'right_side_displays'.tr,
            '${controller.rightDisplays} ${'units_suffix'.tr}',
            const Color(0xFF8B5CF6),
            const Color(0xFFC084FC),
          ),
          const SizedBox(height: 8),
          _buildScreenConfigRow(
            'rear_display'.tr,
            '${controller.rearDisplays} ${'unit_suffix'.tr}',
            const Color(0xFFEC4899),
            const Color(0xFFF472B6),
          ),
          const SizedBox(height: 8),
          _buildScreenConfigRow(
            'emergency_exit_display'.tr,
            '${controller.emergencyDisplays} ${'unit_suffix'.tr}',
            const Color(0xFF06B6D4),
            const Color(0xFF22D3EE),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenConfigRow(String label, String value, Color dotColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: dotColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDriverInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(gradient: AppTheme.primaryGradient, shape: BoxShape.circle),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: SvgPicture.asset(
                  'assets/icons/profile.svg',
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() => Text(
                      controller.driverName,
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )),
                const SizedBox(height: 4),
                Obx(() {
                  final phone = controller.driverPhone;
                  final emp = controller.driverEmpId;
                  final parts = <String>[];
                  if (emp != null && emp.isNotEmpty) parts.add(emp);
                  if (phone != null && phone.isNotEmpty) parts.add(phone);
                  final sub = parts.isNotEmpty ? parts.join(' · ') : 'assigned_transit_pilot'.tr;
                  return Text(
                    sub,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  );
                }),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: () async {
                  final result = await Get.toNamed(Routes.ASSIGN_DRIVER, arguments: {
                    'vehicleId': controller.vehicleId ?? '',
                    'vehicleName': controller.registrationNumber,
                    'fleetName': controller.fleetName,
                    'vehicleType': controller.vehicleType,
                    'fromDetails': true,
                  });
                  if (result == true) {
                    controller.loadVehicleDetails();
                  }
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                ),
                child: Text('change_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ),
              const SizedBox(width: 6),
              Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: controller.callDriver,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.call_outlined, color: Colors.white, size: 13),
                          const SizedBox(width: 4),
                          Text('call_btn'.tr, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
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

  Widget _buildGpsDeviceCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildGpsParam('device_id_label'.tr, controller.gpsDeviceId)),
              const SizedBox(width: 8),
              Expanded(child: _buildGpsParam('network_status_label'.tr, 'active_4g_lte'.tr)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildGpsParam('signal_strength_label'.tr, 'strong_signal_label'.tr)),
              const SizedBox(width: 8),
              Expanded(child: _buildGpsParam('live_ping_label'.tr, 'realtime_sync'.tr)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () {
                  Get.toNamed(Routes.ASSIGN_GPS, arguments: {
                    'vehicleId': controller.vehicleId ?? '',
                    'vehicleName': controller.registrationNumber,
                  });
                },
                icon: const Icon(Icons.link_rounded, size: 14, color: Color(0xFF818CF8)),
                label: Text(
                  'change_link_gps'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF818CF8), fontSize: 11, fontWeight: FontWeight.bold),
                ),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGpsParam(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5), maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }

  /// Compliance Documents Card — Admin Panel parity (excludes bus_photo)
  Widget _buildComplianceDocsCard() {
    final docs = controller.documents;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.verified_user_outlined, color: Colors.white, size: 15),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${'compliance_docs_title'.tr} (${docs.length})',
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Divider(color: AppColors.cardBorder, height: 22),

          if (docs.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Center(
                child: Text(
                  'no_compliance_docs_uploaded'.tr,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            Column(
              children: docs.map((doc) => _buildComplianceDocItem(doc)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildComplianceDocItem(FleetDocumentModel doc) {
    final docType = (doc.docType ?? doc.category).replaceAll('_', ' ').toUpperCase();
    final rawStatus = (doc.approvalStatus ?? 'pending').toLowerCase();

    Color statusColor;
    String statusText;
    if (rawStatus == 'approved') {
      statusColor = const Color(0xFF10B981);
      statusText = 'approved_status'.tr;
    } else if (rawStatus == 'rejected') {
      statusColor = const Color(0xFFF43F5E);
      statusText = 'rejected'.tr;
    } else {
      statusColor = const Color(0xFFF59E0B);
      statusText = 'pending'.tr;
    }

    final uploadedText = doc.hasServerUploadDate && doc.uploadedAt.isNotEmpty
        ? doc.uploadedAt.split('T').first
        : 'recent_label'.tr;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description_outlined, color: Color(0xFF60A5FA), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      docType,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${'uploaded_prefix'.tr}$uploadedText',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  statusText.toUpperCase(),
                  style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          if (doc.url.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showDocDialog(doc),
                  borderRadius: BorderRadius.circular(9),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.remove_red_eye_outlined, color: Colors.white, size: 15),
                        const SizedBox(width: 6),
                        Text(
                          'view_document_btn'.tr,
                          style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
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
    );
  }

  void _showDocDialog(FleetDocumentModel doc) {
    final fullUrl = ApiConstants.resolveFileUrl(doc.url);
    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      (doc.docType ?? doc.category).replaceAll('_', ' ').toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  fullUrl,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(Icons.insert_drive_file_outlined, color: Colors.white38, size: 48),
                        const SizedBox(height: 8),
                        Text(
                          'document_preview_unavailable'.tr,
                          style: const TextStyle(color: Colors.white60, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => controller.openDocumentExternal(doc.url),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF60A5FA),
                    side: const BorderSide(color: Color(0xFF3B82F6)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: Text('view_full'.tr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Admin Panel Exterior & Interior Photos Gallery
  Widget _buildPhotosGalleryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.photo_camera_outlined, color: Color(0xFFC084FC), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${'bus_photos_gallery'.tr} (${controller.photos.length})',
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'click_photo_view'.tr,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final resolved = ApiConstants.resolveFileUrl(controller.photos[index]);
                return GestureDetector(
                  onTap: () {
                    Get.dialog(
                      Dialog(
                        backgroundColor: Colors.transparent,
                        child: Stack(
                          alignment: Alignment.topRight,
                          children: [
                            InteractiveViewer(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(resolved, fit: BoxFit.contain),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.white, size: 28),
                              onPressed: () => Get.back(),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      resolved,
                      width: 92,
                      height: 92,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 92,
                        height: 92,
                        color: const Color(0xFF0F172A),
                        child: const Icon(Icons.broken_image_rounded, color: Colors.white38),
                      ),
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

  Widget _buildQuickActionsGrid() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 0.9,
      children: [
        _buildQuickActionItem(
          'live_tracking'.tr,
          const Color(0xFF3B82F6),
          controller.startLiveTracking,
          svgPath: 'assets/icons/live_map.svg',
        ),
        if (controller.canUpdate)
          _buildQuickActionItem(
            'edit_specs'.tr,
            Colors.amber,
            controller.goToEditVehicle,
            svgPath: 'assets/icons/edit.svg',
          ),
        _buildQuickActionItem(
          'call_driver'.tr,
          const Color(0xFF10B981),
          controller.callDriver,
          icon: Icons.phone_forwarded_rounded,
        ),
        if (controller.canDelete)
          _buildQuickActionItem(
            'delete_bus'.tr,
            Colors.redAccent,
            controller.confirmDeleteVehicle,
            icon: Icons.delete_forever_rounded,
          ),
      ],
    );
  }

  Widget _buildQuickActionItem(
    String title,
    Color color,
    VoidCallback onTap, {
    IconData? icon,
    String? svgPath,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (svgPath != null)
              SvgPicture.asset(svgPath, width: 18, height: 18)
            else if (icon != null)
              Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class MiniMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFF1E293B)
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

    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.8), 4, Paint()..color = const Color(0xFF8B5CF6));
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.2), 5, Paint()..color = Colors.redAccent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
