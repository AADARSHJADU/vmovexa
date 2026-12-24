import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/setup_complete_controller.dart';
import '../../../../../widgets/custom_button.dart';
import '../../utils/fleet_op_palette.dart';

class SetupCompleteView extends GetView<SetupCompleteController> {
  const SetupCompleteView({super.key});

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
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: p.iconPrimary, size: 26),
                    onPressed: controller.backToFleet,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'setup_complete_title'.tr,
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
                  const SizedBox(width: 48), // Balancing spacing
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    // Illustration Layout card
                    _buildIllustrationCard(),
                    const SizedBox(height: 24),

                    // Headings
                    Text(
                      'vehicle_successfully_configured'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'all_steps_completed_sub'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Setup parameters details list
                    _buildParameterDetailsList(p),
                    const SizedBox(height: 28),

                    // Steps Checklist timeline
                    _buildTimelineSteps(p),
                    const SizedBox(height: 40),

                    // Bottom Action buttons
                    CustomButton(
                      text: 'view_vehicle_details_btn'.tr,
                      onTap: controller.viewVehicleDetails,
                    ),
                    const SizedBox(height: 14),
                    CustomButton(
                      text: 'back_to_fleet_btn'.tr,
                      isOutlined: true,
                      onTap: controller.backToFleet,
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIllustrationCard() {
    return Image.asset('assets/images/device_bus.png');
  }

  Widget _buildParameterDetailsList(FleetOpPalette p) {
    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          _buildDetailRow(p, 'fleet_label'.tr, controller.fleetName, Icons.apartment_outlined),
          Divider(color: p.divider, height: 1),
          _buildDetailRow(p, 'vehicle_label'.tr, controller.vehicleName, Icons.directions_bus_rounded),
          Divider(color: p.divider, height: 1),
          _buildDetailRow(p, 'driver'.tr, controller.driverName, Icons.person_outline_rounded),
          Divider(color: p.divider, height: 1),
          _buildDetailRow(p, 'gps_device_label'.tr, controller.gpsName, Icons.wifi_tethering_rounded),
          Divider(color: p.divider, height: 1),
          _buildDetailRow(p, 'status'.tr, 'active'.tr, Icons.shield_outlined, isStatus: true),
        ],
      ),
    );
  }

  Widget _buildDetailRow(FleetOpPalette p, String label, String value, IconData icon, {bool isStatus = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: p.indigo, size: 20),
          const SizedBox(width: 14),
          Text(
            label,
            style: TextStyle(color: p.textSecondary, fontSize: 13),
          ),
          const Spacer(),
          if (isStatus)
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: p.green, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text(
                  'active'.tr,
                  style: TextStyle(color: p.green, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            )
          else
            Text(
              value,
              style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          const SizedBox(width: 10),
          Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 16),
        ],
      ),
    );
  }

  Widget _buildTimelineSteps(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTimelineItem(
            p,
            'fleet_created_title'.tr,
            'fleet_created_sub'.trParams({'fleet': controller.fleetName}),
            true,
          ),
          _buildTimelineItem(
            p,
            'vehicle_added_title'.tr,
            'vehicle_added_sub'.trParams({'vehicle': controller.vehicleName}),
            true,
          ),
          _buildTimelineItem(
            p,
            'driver_assigned_title'.tr,
            'driver_assigned_sub'.trParams({'driver': controller.driverName}),
            true,
          ),
          _buildTimelineItem(
            p,
            'gps_connected_title'.tr,
            'gps_connected_sub'.trParams({'gps': controller.gpsName}),
            false,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(FleetOpPalette p, String title, String subtitle, bool showLine) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            // Hexagon checkmark indicator representation
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: p.green.withValues(alpha: 0.08),
                shape: BoxShape.circle,
                border: Border.all(color: p.green, width: 1.5),
              ),
              child: Center(
                child: Icon(Icons.check, color: p.green, size: 14),
              ),
            ),
            if (showLine)
              Container(
                width: 1.5,
                height: 38,
                color: p.green,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }
}
