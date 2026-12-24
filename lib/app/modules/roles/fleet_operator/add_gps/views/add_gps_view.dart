import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../data/constants/api_constants.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../controllers/add_gps_controller.dart';

class AddGpsView extends GetView<AddGpsController> {
  const AddGpsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return Center(child: CircularProgressIndicator(color: p.indigo));
          }

          final isEdit = controller.isEditMode.value;

          return Column(
            children: [
              // Top Bar
              _buildTopBar(p, isEdit),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image Picker Card
                        _buildPhotoPickerCard(p),
                        const SizedBox(height: 16),

                        // Section 1: Device Identity
                        _buildSectionHeader(p, 'fleet_gps_sec1_identity'.tr, Icons.memory_rounded, p.amber),
                        const SizedBox(height: 12),
                        _buildIdentityFields(p),
                        const SizedBox(height: 20),

                        // Section 2: SIM & Network Connectivity
                        _buildSectionHeader(p, 'fleet_gps_sec2_connectivity'.tr, Icons.sim_card_outlined, p.purple),
                        const SizedBox(height: 12),
                        _buildConnectivityFields(p),
                        const SizedBox(height: 20),

                        // Section 3: Vehicle & Mounting
                        _buildSectionHeader(p, 'fleet_gps_sec3_mounting'.tr, Icons.directions_bus_rounded, p.blue),
                        const SizedBox(height: 12),
                        _buildMountingFields(context, p),
                        const SizedBox(height: 20),

                        // Section 4: Diagnostics & Notes
                        _buildSectionHeader(p, 'fleet_gps_sec4_notes'.tr, Icons.notes_rounded, p.green),
                        const SizedBox(height: 12),
                        _buildNotesFields(p),
                        const SizedBox(height: 24),

                        // Submit Button
                        _buildSubmitButton(isEdit),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // --- Top Bar ---
  Widget _buildTopBar(FleetOpPalette p, bool isEdit) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(bottom: BorderSide(color: p.cardBorder, width: 1.2)),
      ),
      child: Row(
        children: [
          const CustomBackButton(),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isEdit ? 'fleet_gps_edit_title'.tr : 'fleet_gps_register_title'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Obx(() {
            return Container(
              height: 36,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.gradientPink.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: controller.isSubmitting.value ? null : controller.submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: controller.isSubmitting.value
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(isEdit ? 'update'.tr : 'save'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(FleetOpPalette p, String title, IconData icon, Color iconColor) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // --- Photo Picker Card ---
  Widget _buildPhotoPickerCard(FleetOpPalette p) {
    return Obx(() {
      final file = controller.selectedImageFile.value;
      final url = controller.imageUrl.value;
      final fullUrl = ApiConstants.resolveFileUrl(url);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            if (file != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(file, height: 140, width: double.infinity, fit: BoxFit.cover),
              )
            else if (fullUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  fullUrl,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => _buildUploadPlaceholder(p),
                ),
              )
            else
              _buildUploadPlaceholder(p),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => controller.pickImage(ImageSource.camera),
                  icon: Icon(Icons.camera_alt_rounded, size: 14, color: p.indigoText),
                  label: Text('camera'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.indigoText, fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: p.indigo),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => controller.pickImage(ImageSource.gallery),
                  icon: Icon(Icons.photo_library_rounded, size: 14, color: p.iconSecondary),
                  label: Text('gallery'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textSecondary, fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: p.cardBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildUploadPlaceholder(FleetOpPalette p) {
    return Container(
      height: 110,
      width: double.infinity,
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border, strokeAlign: BorderSide.strokeAlignInside),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_a_photo_outlined, color: p.textMuted, size: 30),
          const SizedBox(height: 6),
          Text(
            'upload_edge_photo'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // --- Section 1: Device Identity Fields ---
  Widget _buildIdentityFields(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          _buildTextField(
            p: p,
            label: 'box_id_hardware_code_req'.tr,
            controller: controller.codeController,
            hint: 'fleet_gps_hint_code'.tr,
          ),
          const SizedBox(height: 12),

          // IMEI / MAC with Scan button
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'mac_address_imei_req'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: p.inputBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.inputBorder, width: 1.2),
                      ),
                      child: TextField(
                        controller: controller.imeiController,
                        style: TextStyle(color: p.textPrimary, fontSize: 13, fontFamily: 'monospace'),
                        decoration: InputDecoration(
                          hintText: 'fleet_gps_hint_imei'.tr,
                          hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: controller.scanImeiCode,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: p.indigoPillBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.indigo),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.qr_code_scanner_rounded, color: p.indigoText, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            'scan_btn'.tr,
                            style: TextStyle(color: p.indigoText, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Vendor & Model Dropdowns
          Row(
            children: [
              Expanded(
                child: Obx(() {
                  return _buildDropdown(
                    p: p,
                    label: 'vendor_label'.tr,
                    value: controller.selectedVendor.value,
                    items: controller.vendors,
                    onChanged: (val) {
                      if (val != null) controller.selectedVendor.value = val;
                    },
                  );
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Obx(() {
                  return _buildDropdown(
                    p: p,
                    label: 'model_label'.tr,
                    value: controller.selectedModel.value,
                    items: controller.models,
                    onChanged: (val) {
                      if (val != null) controller.selectedModel.value = val;
                    },
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),

          _buildTextField(
            p: p,
            label: 'hardware_serial_sn'.tr,
            controller: controller.serialNoController,
            hint: 'fleet_gps_hint_serial'.tr,
          ),
          const SizedBox(height: 12),

          _buildTextField(
            p: p,
            label: 'alias_unit_label'.tr,
            controller: controller.aliasController,
            hint: 'fleet_gps_hint_alias'.tr,
          ),
        ],
      ),
    );
  }

  // --- Section 2: SIM & Network Fields ---
  Widget _buildConnectivityFields(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          _buildTextField(
            p: p,
            label: 'sim_card_phone_msisdn'.tr,
            controller: controller.simNoController,
            hint: 'e.g. +91 98765 43210',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Obx(() {
                  return _buildDropdown(
                    p: p,
                    label: 'sim_provider'.tr,
                    value: controller.selectedProvider.value,
                    items: controller.providers,
                    labelBuilder: _providerLabel,
                    onChanged: (val) {
                      if (val != null) controller.selectedProvider.value = val;
                    },
                  );
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Obx(() {
                  return _buildDropdown(
                    p: p,
                    label: 'network_type'.tr,
                    value: controller.selectedNetworkType.value,
                    items: controller.networkTypes,
                    labelBuilder: _networkTypeLabel,
                    onChanged: (val) {
                      if (val != null) controller.selectedNetworkType.value = val;
                    },
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  p: p,
                  label: 'battery_capacity'.tr,
                  controller: controller.batteryController,
                  hint: '1200 mAh',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildTextField(
                  p: p,
                  label: 'firmware_version'.tr,
                  controller: controller.firmwareController,
                  hint: 'v3.2.14-PROD',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Section 3: Vehicle Assignment & Mounting ---
  Widget _buildMountingFields(BuildContext context, FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          // Vehicle Dropdown
          Obx(() {
            final vehicles = controller.vehiclesList;
            final selected = controller.selectedVehicleId.value;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'assign_to_fleet_vehicle'.tr,
                  style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.inputBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.inputBorder, width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: selected,
                      isExpanded: true,
                      dropdownColor: p.dialogBg,
                      icon: Icon(Icons.arrow_drop_down_rounded, color: p.iconSecondary),
                      style: TextStyle(color: p.textPrimary, fontSize: 13),
                      hint: Text(
                        'unassigned_in_stock'.tr,
                        style: TextStyle(color: p.textMuted, fontSize: 12),
                      ),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text('unassigned_in_stock'.tr, style: TextStyle(color: p.textMuted)),
                        ),
                        ...vehicles.map((v) {
                          return DropdownMenuItem<String?>(
                            value: v.id.toString(),
                            child: Text(
                              '${v.busNumber} • ${v.model}',
                              style: TextStyle(color: p.textPrimary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        controller.selectedVehicleId.value = val;
                      },
                    ),
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 12),

          // Mounting Position Dropdown
          Obx(() {
            return _buildDropdown(
              p: p,
              label: 'mounting_position'.tr,
              value: controller.selectedMountingPosition.value,
              items: controller.mountingPositions,
              labelBuilder: _mountingLabel,
              onChanged: (val) {
                if (val != null) controller.selectedMountingPosition.value = val;
              },
            );
          }),
          const SizedBox(height: 12),

          // Power Wire Dropdown
          Obx(() {
            return _buildDropdown(
              p: p,
              label: 'power_wiring_source'.tr,
              value: controller.selectedPowerWire.value,
              items: controller.powerWires,
              labelBuilder: _powerWireLabel,
              onChanged: (val) {
                if (val != null) controller.selectedPowerWire.value = val;
              },
            );
          }),
          const SizedBox(height: 12),

          // Installation Date with DatePicker
          InkWell(
            onTap: () => controller.selectDate(context),
            child: AbsorbPointer(
              child: _buildTextField(
                p: p,
                label: 'installation_date'.tr,
                controller: controller.dateController,
                hint: 'YYYY-MM-DD',
                suffixIcon: Icons.calendar_today_rounded,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Section 4: Diagnostics & Notes ---
  Widget _buildNotesFields(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'install_tech_notes_label'.tr,
            style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: p.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.inputBorder, width: 1.2),
            ),
            child: TextField(
              controller: controller.notesController,
              maxLines: 3,
              style: TextStyle(color: p.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'wiring_remarks_hint'.tr,
                hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Submit Button ---
  Widget _buildSubmitButton(bool isEdit) {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;

      return Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9333EA).withValues(alpha: 0.3),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: isSubmitting ? null : controller.submitForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(isEdit ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      isEdit ? 'fleet_gps_update_btn'.tr : 'fleet_gps_register_btn'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
        ),
      );
    });
  }

  Widget _buildTextField({
    required FleetOpPalette p,
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    IconData? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: p.inputBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.inputBorder, width: 1.2),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  style: TextStyle(color: p.textPrimary, fontSize: 13),
                  keyboardType: keyboardType,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (suffixIcon != null) Icon(suffixIcon, color: p.textMuted, size: 18),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required FleetOpPalette p,
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String Function(String)? labelBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: p.inputBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.inputBorder, width: 1.2),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : items.first,
              isExpanded: true,
              dropdownColor: p.dialogBg,
              icon: Icon(Icons.arrow_drop_down_rounded, color: p.iconSecondary),
              style: TextStyle(color: p.textPrimary, fontSize: 13),
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(labelBuilder?.call(item) ?? item, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  String _providerLabel(String val) {
    if (val == 'International') return 'provider_international'.tr;
    return val;
  }

  String _networkTypeLabel(String val) {
    if (val == '2G/GPRS Legacy') return 'network_2g_legacy'.tr;
    return val;
  }

  String _mountingLabel(String val) {
    switch (val) {
      case 'Behind Driver Dashboard':
        return 'mount_behind_dash'.tr;
      case 'Under Glove Compartment':
        return 'mount_under_glove'.tr;
      case 'Under Front Bumper':
        return 'mount_front_bumper'.tr;
      case 'Roof Box':
        return 'mount_roof_box'.tr;
      default:
        return val;
    }
  }

  String _powerWireLabel(String val) {
    switch (val) {
      case 'Direct Battery Constant (+12V/24V)':
        return 'power_direct_battery'.tr;
      case 'Switched Ignition ACC':
        return 'power_switched_acc'.tr;
      case 'OBD-II Port Passthrough':
        return 'power_obd_passthrough'.tr;
      case 'Solar Trickle Charger':
        return 'power_solar_trickle'.tr;
      default:
        return val;
    }
  }
}
