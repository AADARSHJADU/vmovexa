import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../widgets/custom_text_field.dart';
import '../../../../../widgets/custom_button.dart';
import '../../utils/fleet_op_palette.dart';
import '../controllers/add_depot_controller.dart';

class AddDepotView extends GetView<AddDepotController> {
  const AddDepotView({super.key});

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
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Context Card
                      _buildHeaderContextCard(p),
                      const SizedBox(height: 18),

                      // Section 1: Facility Identification & Classification
                      _buildSectionCard(
                        p: p,
                        icon: Icons.warehouse_rounded,
                        iconColor: p.green,
                        title: 'facility_id_type'.tr,
                        subtitle: 'facility_id_type_desc'.tr,
                        children: [
                          _buildLabel(p, 'facility_name_req'.tr),
                          CustomTextField(
                            hintText: 'facility_name_hint'.tr,
                            prefixSvg: 'assets/icons/building.svg',
                            controller: controller.nameController,
                          ),
                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'depot_code'.tr),
                                    CustomTextField(
                                      hintText: 'DEP-VN-01',
                                      prefixAsset: 'assets/icons/fleet_operator_icons/id.png',
                                      prefixWidth: 20,
                                      prefixHeight: 20,
                                      useGradientIcon: true,
                                      controller: controller.codeController,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'operating_status'.tr),
                                    Obx(
                                      () => CustomTextField(
                                        hintText: 'select_status'.tr,
                                        prefixSvg: 'assets/icons/shield.svg',
                                        isDropdown: true,
                                        dropdownValue: controller.selectedStatus.value,
                                        dropdownItems: controller.statuses,
                                        dropdownLabelBuilder: _getDepotStatusLabel,
                                        onDropdownChanged: (val) {
                                          if (val != null) controller.selectedStatus.value = val;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Depot Type Dropdown
                          _buildLabel(p, 'facility_classification_req'.tr),
                          Obx(
                            () => Container(
                              height: 52,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: p.inputBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: p.inputBorder, width: 1.2),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: controller.selectedDepotType.value,
                                  isExpanded: true,
                                  dropdownColor: p.cardBg,
                                  icon: Icon(Icons.arrow_drop_down, color: p.textMuted),
                                  items: controller.depotTypes.map((item) {
                                    return DropdownMenuItem<String>(
                                      value: item['value'],
                                      child: Text(
                                        _getDepotTypeLabel(item['value'] ?? ''),
                                        style: TextStyle(color: p.textPrimary, fontSize: 13),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) controller.selectedDepotType.value = val;
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Section 2: Capacity & Bay Infrastructure
                      _buildSectionCard(
                        p: p,
                        icon: Icons.local_parking_rounded,
                        iconColor: p.cyanText,
                        title: 'capacity_bay_infra'.tr,
                        subtitle: 'capacity_bay_infra_desc'.tr,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'total_parking_bays_req'.tr),
                                    CustomTextField(
                                      hintText: '35',
                                      prefixSvg: 'assets/icons/bus.svg',
                                      keyboardType: TextInputType.number,
                                      controller: controller.capacityController,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'ev_fast_chargers'.tr),
                                    CustomTextField(
                                      hintText: '6',
                                      prefixSvg: 'assets/icons/droplet.svg',
                                      keyboardType: TextInputType.number,
                                      controller: controller.evChargersController,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'maintenance_pits_bays'.tr),
                                    CustomTextField(
                                      hintText: '2',
                                      prefixSvg: 'assets/icons/license.svg',
                                      keyboardType: TextInputType.number,
                                      controller: controller.maintenanceBaysController,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'automated_wash_bays'.tr),
                                    CustomTextField(
                                      hintText: '1',
                                      prefixSvg: 'assets/icons/calendar.svg',
                                      keyboardType: TextInputType.number,
                                      controller: controller.washingBaysController,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Section 3: Energy & Supported Amenities
                      _buildSectionCard(
                        p: p,
                        icon: Icons.electric_bolt_rounded,
                        iconColor: p.amberText,
                        title: 'energy_onsite_amenities'.tr,
                        subtitle: 'energy_onsite_amenities_desc'.tr,
                        children: [
                          _buildLabel(p, 'supported_fuel_energy'.tr),
                          Obx(
                            () => Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: controller.availableFuelTypes.map((fuel) {
                                final isSelected = controller.selectedFuelTypes.contains(fuel);
                                return FilterChip(
                                  label: Text(_getFuelTypeLabel(fuel)),
                                  selected: isSelected,
                                  onSelected: (_) => controller.toggleFuelType(fuel),
                                  backgroundColor: p.inputBg,
                                  selectedColor: p.cyan.withValues(alpha: 0.18),
                                  side: BorderSide(
                                    color: isSelected ? p.cyan : p.inputBorder,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                  labelStyle: TextStyle(
                                    color: isSelected ? p.cyanText : p.textMuted,
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                  avatar: isSelected
                                      ? Icon(Icons.check_circle_rounded, color: p.cyanText, size: 16)
                                      : null,
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 16),

                          _buildLabel(p, 'onsite_yard_amenities'.tr),
                          Obx(
                            () => Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: controller.availableAmenities.map((amenity) {
                                final isSelected = controller.selectedAmenities.contains(amenity);
                                return FilterChip(
                                  label: Text(_getAmenityLabel(amenity)),
                                  selected: isSelected,
                                  onSelected: (_) => controller.toggleAmenity(amenity),
                                  backgroundColor: p.inputBg,
                                  selectedColor: p.greenPillBg,
                                  side: BorderSide(
                                    color: isSelected ? p.green : p.inputBorder,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                  labelStyle: TextStyle(
                                    color: isSelected ? p.greenText : p.textMuted,
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                  avatar: isSelected
                                      ? Icon(Icons.check_circle_rounded, color: p.greenText, size: 16)
                                      : null,
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Section 4: Location & Geospatial
                      _buildSectionCard(
                        p: p,
                        icon: Icons.location_on_outlined,
                        iconColor: p.purpleText,
                        title: 'geospatial_loc_geofence'.tr,
                        subtitle: 'geospatial_loc_geofence_desc'.tr,
                        children: [
                          _buildLabel(p, 'full_street_address_req'.tr),
                          CustomTextField(
                            hintText: 'street_address_hint'.tr,
                            prefixSvg: 'assets/icons/location.svg',
                            controller: controller.addressController,
                          ),
                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'city_district'.tr),
                                    CustomTextField(
                                      hintText: 'fleet_hint_city'.tr,
                                      prefixSvg: 'assets/icons/building.svg',
                                      controller: controller.cityController,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'state_label'.tr),
                                    CustomTextField(
                                      hintText: 'fleet_hint_state'.tr,
                                      prefixSvg: 'assets/icons/building.svg',
                                      controller: controller.stateController,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'postal_pin_code_req'.tr),
                                    CustomTextField(
                                      hintText: '452010',
                                      prefixSvg: 'assets/icons/location.svg',
                                      keyboardType: TextInputType.number,
                                      controller: controller.pincodeController,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'geofence_radius_meters'.tr),
                                    CustomTextField(
                                      hintText: '300',
                                      prefixSvg: 'assets/icons/shield.svg',
                                      keyboardType: TextInputType.number,
                                      controller: controller.geofenceRadiusController,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // GPS Coordinates
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'latitude_label'.tr),
                                    CustomTextField(
                                      hintText: '22.7533',
                                      prefixSvg: 'assets/icons/location.svg',
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      controller: controller.latitudeController,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'longitude_label'.tr),
                                    CustomTextField(
                                      hintText: '75.8937',
                                      prefixSvg: 'assets/icons/location.svg',
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      controller: controller.longitudeController,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Section 5: Personnel & Helplines
                      _buildSectionCard(
                        p: p,
                        icon: Icons.contact_phone_outlined,
                        iconColor: const Color(0xFFEC4899),
                        title: 'personnel_operating_helplines'.tr,
                        subtitle: 'personnel_helplines_desc'.tr,
                        children: [
                          _buildLabel(p, 'facility_incharge_supervisor'.tr),
                          CustomTextField(
                            hintText: 'incharge_supervisor_hint'.tr,
                            prefixSvg: 'assets/icons/profile.svg',
                            prefixHeight: 18,
                            prefixWidth: 18,
                            controller: controller.contactPersonController,
                          ),
                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'helpline_phone_digits'.tr),
                                    CustomTextField(
                                      hintText: '9827011223',
                                      prefixAsset: 'assets/icons/phone.png',
                                      prefixWidth: 20,
                                      prefixHeight: 20,
                                      useGradientIcon: true,
                                      keyboardType: TextInputType.phone,
                                      controller: controller.contactPhoneController,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'emergency_desk_phone'.tr),
                                    CustomTextField(
                                      hintText: '9827099887',
                                      prefixAsset: 'assets/icons/phone.png',
                                      prefixWidth: 20,
                                      prefixHeight: 20,
                                      useGradientIcon: true,
                                      keyboardType: TextInputType.phone,
                                      controller: controller.emergencyPhoneController,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'facility_email'.tr),
                                    CustomTextField(
                                      hintText: 'depot.north@transit.in',
                                      prefixSvg: 'assets/icons/gmail.svg',
                                      prefixWidth: 16,
                                      prefixHeight: 16,
                                      keyboardType: TextInputType.emailAddress,
                                      controller: controller.emailController,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel(p, 'operating_hours'.tr),
                                    CustomTextField(
                                      hintText: '24x7',
                                      prefixSvg: 'assets/icons/calendar.svg',
                                      controller: controller.operatingHoursController,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),

                      // Action Buttons
                      Obx(
                        () => CustomButton(
                          text: controller.isSubmitting.value
                              ? 'saving_depot_facility'.tr
                              : (controller.isEditMode.value
                                  ? 'update_depot_facility'.tr
                                  : 'register_depot_facility'.tr),
                          isLoading: controller.isSubmitting.value,
                          prefixIcon: const Icon(Icons.check_rounded, color: Colors.white, size: 20),
                          onTap: () {
                            if (!controller.isSubmitting.value) {
                              controller.saveDepot();
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      CustomButton(
                        text: 'cancel'.tr,
                        isOutlined: true,
                        onTap: () => Get.back(),
                      ),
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

  Widget _buildTopBar(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(
            color: p.cardBorder, width: 1.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CustomBackButton(),
          const SizedBox(width: 8),
          Expanded(
            child: Obx(
              () => Text(
                controller.isEditMode.value ? 'edit_depot_title'.tr : 'add_depot_title'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildHeaderContextCard(FleetOpPalette p) {
    return Obx(() {
      final isEdit = controller.isEditMode.value;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.greenPillBg,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.warehouse_rounded, color: p.green, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEdit ? 'depot_mod_title'.tr : 'depot_reg_title'.tr,
                    style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isEdit
                        ? 'depot_mod_desc'.tr
                        : 'depot_reg_desc'.tr,
                    style: TextStyle(color: p.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSectionCard({
    required FleetOpPalette p,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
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
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 3),
          Text(subtitle, style: TextStyle(color: p.textSecondary, fontSize: 11)),
          Divider(color: p.divider, height: 22),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(FleetOpPalette p, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  String _getDepotStatusLabel(String val) {
    switch (val) {
      case 'operational':
        return 'operational'.tr;
      case 'maintenance':
        return 'maintenance'.tr;
      case 'closed':
        return 'closed_label'.tr;
      default:
        return val;
    }
  }

  String _getDepotTypeLabel(String value) {
    switch (value) {
      case 'main_terminal':
        return 'main_operating_terminal'.tr;
      case 'sub_depot':
        return 'sub_depot_outstation'.tr;
      case 'maintenance_yard':
        return 'heavy_maintenance_yard'.tr;
      case 'parking_lot':
        return 'night_stabling_lot'.tr;
      default:
        return value;
    }
  }

  String _getFuelTypeLabel(String fuel) {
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
