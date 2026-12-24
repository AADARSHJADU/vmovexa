import 'package:vmovexa/app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../utils/fleet_op_palette.dart';
import '../controllers/depot_details_controller.dart';

class DepotDetailsView extends GetView<DepotDetailsController> {
  const DepotDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(p),

            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.depot.value == null) {
                  return Center(
                    child: CircularProgressIndicator(color: p.green),
                  );
                }

                final d = controller.depot.value;
                if (d == null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline_rounded, size: 40, color: p.textSubtle),
                        const SizedBox(height: 12),
                        Text('depot_not_found'.tr, style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        CustomButton(
                          text: 'back_to_depots'.tr,
                          onTap: () => Get.back(),
                          width: 160,
                          height: 42,
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Facility Card with quick actions
                      _buildHeaderCard(p, d),
                      const SizedBox(height: 16),

                      // 4 KPI Metric Cards
                      _buildKpiMetrics(p, d),
                      const SizedBox(height: 16),

                      // Parking Capacity Meter Card
                      _buildCapacityMeterCard(p, d),
                      const SizedBox(height: 16),

                      // Geospatial & Geofence Card
                      _buildGeospatialCard(p, d),
                      const SizedBox(height: 16),

                      // Energy & Amenities Card
                      _buildEnergyAndAmenitiesCard(p, d),
                      const SizedBox(height: 16),

                      // Personnel & Contact Helplines Card
                      _buildPersonnelCard(p, d),
                      const SizedBox(height: 24),

                      // Bottom Action Buttons
                      _buildBottomActions(p, d),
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

  Widget _buildTopBar(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(color: p.cardBorder, width: 1.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          Obx(() {
            final name = controller.depot.value?.name ?? 'depot_dossier'.tr;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  name,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }),
          IconButton(
            icon: Icon(Icons.edit_outlined, color: p.green, size: 22),
            tooltip: 'edit_facility'.tr,
            onPressed: controller.goToEdit,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(FleetOpPalette p, DepotItemModel d) {
    final statusColor = d.isOperational
        ? p.green
        : d.isMaintenance
            ? p.amber
            : p.red;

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
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: p.cyan.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: p.cyan.withValues(alpha: 0.4)),
                ),
                child: Text(
                  d.displayCode,
                  style: TextStyle(
                    color: p.cyanText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  d.status.toUpperCase(),
                  style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            d.name,
            style: TextStyle(color: p.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (d.address.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 14, color: p.textMuted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    d.address,
                    style: TextStyle(color: p.textMuted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildKpiMetrics(FleetOpPalette p, DepotItemModel d) {
    return Row(
      children: [
        Expanded(
          child: _buildKpiBox(
            p: p,
            title: 'total_bays_kpi'.tr,
            value: '${d.capacity}',
            subtitle: 'max_capacity_sub'.tr,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildKpiBox(
            p: p,
            title: 'ev_chargers_kpi'.tr,
            value: '${d.evChargers}',
            subtitle: 'dc_fast_ports_sub'.tr,
            color: p.cyanText,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildKpiBox(
            p: p,
            title: 'maint_pits_kpi'.tr,
            value: '${d.maintenanceBays}',
            subtitle: 'inspection_bays_sub'.tr,
            color: p.amberText,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildKpiBox(
            p: p,
            title: 'wash_bays_kpi'.tr,
            value: '${d.washingBays}',
            subtitle: 'cleaning_units_sub'.tr,
            color: p.purpleText,
          ),
        ),
      ],
    );
  }

  Widget _buildKpiBox({
    required FleetOpPalette p,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: p.textMuted, fontSize: 8, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            subtitle,
            style: TextStyle(color: p.textSecondary, fontSize: 9),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCapacityMeterCard(FleetOpPalette p, DepotItemModel d) {
    final fillPct = d.fillPercentage;
    final fillBarColor = fillPct > 90
        ? p.red
        : fillPct > 70
            ? p.amber
            : p.green;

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
              Row(
                children: [
                  Icon(Icons.directions_bus_filled_rounded, color: p.cyanText, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'yard_occupancy_title'.tr,
                    style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Text(
                '$fillPct%',
                style: TextStyle(color: fillBarColor, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: d.capacity > 0 ? (d.currentParked / d.capacity).clamp(0.0, 1.0) : 0.0,
              minHeight: 8,
              backgroundColor: p.elevatedBg,
              valueColor: AlwaysStoppedAnimation<Color>(fillBarColor),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${'stationed_buses_prefix'.tr}${d.currentParked}',
                style: TextStyle(color: p.textMuted, fontSize: 11),
              ),
              Text(
                '${'total_capacity_prefix'.tr}${d.capacity} ${'bays_suffix'.tr}',
                style: TextStyle(color: p.textMuted, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGeospatialCard(FleetOpPalette p, DepotItemModel d) {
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
              Row(
                children: [
                  Icon(Icons.pin_drop_rounded, color: p.purpleText, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'geospatial_perimeter_title'.tr,
                    style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: p.purplePillBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: p.purple.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '${'radius_prefix'.tr}${d.geofenceRadius}m',
                  style: TextStyle(color: p.purpleText, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          Divider(color: p.divider, height: 22),

          _buildDetailRow(p, 'complete_address_label'.tr, d.address.isNotEmpty ? d.address : 'address_not_specified'.tr),
          const SizedBox(height: 8),
          _buildDetailRow(p, 'city_state_label'.tr, '${d.city.isNotEmpty ? d.city : '—'}, ${d.state.isNotEmpty ? d.state : '—'} ${d.pincode.isNotEmpty ? "(${d.pincode})" : ""}'),
          const SizedBox(height: 8),
          _buildDetailRow(
            p,
            'gps_coords_label'.tr,
            d.latitude != null && d.longitude != null
                ? '${d.latitude!.toStringAsFixed(6)}, ${d.longitude!.toStringAsFixed(6)}'
                : 'not_specified'.tr,
          ),
        ],
      ),
    );
  }

  Widget _buildEnergyAndAmenitiesCard(FleetOpPalette p, DepotItemModel d) {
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
            children: [
              Icon(Icons.bolt_rounded, color: p.amberText, size: 18),
              const SizedBox(width: 8),
              Text(
                'energy_amenities_title'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Divider(color: p.divider, height: 22),

          // Fuel types
          Text('supported_fuel_energy_caps'.tr, style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (d.fuelTypes.isEmpty)
            Text('ev_charging_diesel_fallback'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12))
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: d.fuelTypes.map((fuel) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.cyan.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.cyan.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('⛽', style: TextStyle(fontSize: 11)),
                      const SizedBox(width: 5),
                      Text(_getFuelLabel(fuel), style: TextStyle(color: p.cyanText, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 14),

          // Amenities
          Text('onsite_yard_amenities_caps'.tr, style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (d.amenities.isEmpty)
            Text('driver_lounge_security_fallback'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12))
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: d.amenities.map((a) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.greenPillBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.green.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded, color: p.greenText, size: 12),
                      const SizedBox(width: 5),
                      Text(_getAmenityLabel(a), style: TextStyle(color: p.greenText, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildPersonnelCard(FleetOpPalette p, DepotItemModel d) {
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
            children: [
              const Icon(Icons.support_agent_rounded, color: Color(0xFFEC4899), size: 18),
              const SizedBox(width: 8),
              Text(
                'personnel_helplines_title'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          Divider(color: p.divider, height: 22),

          _buildDetailRow(p, 'facility_incharge_label'.tr, d.contactPerson.isNotEmpty ? d.contactPerson : 'not_assigned'.tr),
          const SizedBox(height: 8),
          _buildDetailRow(p, 'helpline_phone_label'.tr, d.contactPhone.isNotEmpty ? d.contactPhone : '—'),
          const SizedBox(height: 8),
          _buildDetailRow(p, 'emergency_desk_label'.tr, d.emergencyPhone.isNotEmpty ? d.emergencyPhone : '—'),
          const SizedBox(height: 8),
          _buildDetailRow(p, 'official_email_label'.tr, d.email.isNotEmpty ? d.email : '—'),
          const SizedBox(height: 8),
          _buildDetailRow(p, 'operating_hours_label'.tr, d.operatingHours.isNotEmpty ? d.operatingHours : '24x7'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(FleetOpPalette p, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: TextStyle(color: p.textMuted, fontSize: 12),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions(FleetOpPalette p, DepotItemModel d) {
    return Obx(() {
      final isUpdating = controller.isUpdatingStatus.value;
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isUpdating ? null : controller.toggleStatus,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.amberPillBg,
                    foregroundColor: p.amberText,
                    elevation: 0,
                    side: BorderSide(color: p.amber),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: isUpdating
                      ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: p.amberText))
                      : Icon(d.isOperational ? Icons.cancel_outlined : Icons.check_circle_outline_rounded, size: 18),
                  label: Text(
                    d.isOperational ? 'close_facility_btn'.tr : 'reopen_facility_btn'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CustomButton(
                  text: 'edit_facility'.tr,
                  prefixIcon: const Icon(Icons.edit_outlined, size: 18, color: Colors.white),
                  onTap: controller.goToEdit,
                  height: 44,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: controller.confirmDelete,
            style: OutlinedButton.styleFrom(
              foregroundColor: p.red,
              side: BorderSide(color: p.red.withValues(alpha: 0.5)),
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: Text('delete_depot_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      );
    });
  }

  String _getFuelLabel(String fuel) {
    switch (fuel) {
      case 'EV Charging (DC Fast)':
        return 'ev_charging_dc_fast'.tr;
      case 'Diesel':
        return 'diesel_label'.tr;
      case 'CNG (Compressed Natural Gas)':
        return 'cng_compressed_natural_gas'.tr;
      case 'Hydrogen / LNG':
        return 'hydrogen_lng'.tr;
      default:
        return fuel;
    }
  }

  String _getAmenityLabel(String amenity) {
    switch (amenity) {
      case 'Driver Rest Lounge':
        return 'driver_rest_lounge'.tr;
      case '24/7 CCTV & Security Gate':
        return 'cctv_security_gate'.tr;
      case 'Canteen / Cafeteria':
        return 'canteen_cafeteria'.tr;
      case 'Spare Parts & Tool Store':
        return 'spare_parts_store'.tr;
      case 'First Aid / Medical Desk':
        return 'first_aid_medical_desk'.tr;
      case 'Automated Washing Station':
        return 'automated_washing_station'.tr;
      case 'Solar PV Rooftop Generation':
        return 'solar_pv_rooftop'.tr;
      default:
        return amenity;
    }
  }
}
