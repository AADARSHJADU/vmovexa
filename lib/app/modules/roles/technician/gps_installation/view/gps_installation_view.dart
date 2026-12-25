import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/tech_palette.dart';
import '../../utils/technician_l10n.dart';
import '../controller/gps_installation_controller.dart';

class GpsInstallationView extends GetView<GpsInstallationController> {
  const GpsInstallationView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: _buildHeader(p),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                children: [
                  _buildVehicleSelectionCard(p),
                  const SizedBox(height: 16),
                  _buildGpsDetailsCard(p),
                  const SizedBox(height: 16),
                  _buildCalibrationProtocolCard(p),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            _buildFooterActions(p),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // Header with Back, Title & Quick Telematics Status Link
  // ==========================================================
  Widget _buildHeader(TechPalette p) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: controller.onBackPressed,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.cardBorder),
              boxShadow: p.cardShadows,
            ),
            child: Icon(Icons.arrow_back_ios_new_rounded, color: p.iconPrimary, size: 16),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'gps_installation'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 3),
              Text(
                'gps_installation_desc'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 11.5, height: 1.3),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: controller.onViewHardwareStatus,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.borderStrong),
              boxShadow: p.cardShadows,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sensors, color: p.indigoText, size: 14),
                const SizedBox(width: 5),
                Text(
                  'telematics_status'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // Step 1: Target Vehicle Selection Card
  // ==========================================================
  Widget _buildVehicleSelectionCard(TechPalette p) {
    return _cardContainer(
      p: p,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            p: p,
            stepNumber: '1',
            icon: Icons.directions_bus_filled_outlined,
            title: 'gps_install_step1_title'.tr,
            subtitle: 'gps_install_step1_desc'.tr,
          ),
          const SizedBox(height: 14),
          Text(
            'select_vehicle_required'.tr,
            style: TextStyle(color: p.textBody, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Obx(() {
            if (controller.isLoadingVehicles.value) {
              return Container(
                height: 48,
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.inputBorder),
                ),
                alignment: Alignment.center,
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(color: p.indigoText, strokeWidth: 2),
                ),
              );
            }

            final list = controller.vehicleList;
            final selectedId = controller.selectedVehicleId.value;

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: controller.vehicleError.value != null
                      ? p.red
                      : p.inputBorder,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: list.any((v) => v.id == selectedId) ? selectedId : (list.isNotEmpty ? list.first.id : null),
                  isExpanded: true,
                  dropdownColor: p.cardBg,
                  icon: Icon(Icons.arrow_drop_down, color: p.iconSecondary),
                  style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
                  hint: Text('select_a_vehicle'.tr, style: TextStyle(color: p.textSubtle, fontSize: 12)),
                  items: list.map((VehicleItemModel v) {
                    final depotStr = v.depotName != null && v.depotName!.isNotEmpty
                        ? v.depotName!
                        : (v.depotId != null ? 'depot_numbered'.trParams({'id': '${v.depotId}'}) : '—');
                    return DropdownMenuItem<String>(
                      value: v.id,
                      child: Text(
                        '${v.registrationNumber} — ${TechnicianL10n.displayVehicleType(v.vehicleType)} ($depotStr)',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: controller.setSelectedVehicle,
                ),
              ),
            );
          }),
          Obx(() {
            final err = controller.vehicleError.value;
            if (err == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 4, left: 2),
              child: Text(err, style: TextStyle(color: p.redText, fontSize: 11)),
            );
          }),
          const SizedBox(height: 14),

          // Dynamic Vehicle Information Box
          Obx(() {
            final veh = controller.selectedVehicle.value;
            if (veh == null) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: p.inputBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder),
                ),
                alignment: Alignment.center,
                child: Text(
                  'gps_select_vehicle_view_details'.tr,
                  style: TextStyle(color: p.textSubtle, fontSize: 12),
                ),
              );
            }

            final depot = veh.depotName != null && veh.depotName!.isNotEmpty
                ? veh.depotName!
                : (veh.depotId != null ? 'depot_numbered'.trParams({'id': '${veh.depotId}'}) : '—');
            final code = veh.code.isNotEmpty ? veh.code : '—';
            final org = veh.fleetId != null ? veh.fleetId.toString() : '—';

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.inputBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          veh.registrationNumber,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: p.subtleOverlay,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: p.subtleBorder),
                        ),
                        child: Text(
                          '${'vehicle_hash_prefix'.tr}${veh.id}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textBody, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${TechnicianL10n.displayVehicleType(veh.vehicleType)} · $depot',
                    style: TextStyle(color: p.textMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text('${'code_colon'.tr} $code', style: TextStyle(color: p.textSubtle, fontSize: 11)),
                      Text('·', style: TextStyle(color: p.textFaint, fontSize: 11)),
                      Text('${'org_colon'.tr} $org', style: TextStyle(color: p.textSubtle, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ==========================================================
  // Step 2: GPS Telematics Box ID Card + 3 Hardware Dropdowns
  // ==========================================================
  Widget _buildGpsDetailsCard(TechPalette p) {
    return _cardContainer(
      p: p,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            p: p,
            stepNumber: '2',
            icon: Icons.memory,
            title: 'gps_install_step2_title'.tr,
            subtitle: 'gps_install_step2_desc'.tr,
          ),
          const SizedBox(height: 14),

          // GPS Device ID with Scan QR button
          Text(
            'gps_device_id_required'.tr,
            style: TextStyle(color: p.textBody, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller.gpsDeviceIdCtrl,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    hintText: 'gps_device_id_hint'.tr,
                    hintStyle: TextStyle(color: p.textSubtle, fontSize: 12.5),
                    filled: true,
                    fillColor: p.fieldBg,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: p.inputBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: p.inputBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: p.indigo, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: controller.onScanQr,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.borderStrong),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.qr_code_scanner, color: p.indigoText, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'scan_qr_btn'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Obx(() {
            final err = controller.gpsDeviceIdError.value;
            if (err == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 4, left: 2),
              child: Text(err, style: TextStyle(color: p.redText, fontSize: 11)),
            );
          }),
          const SizedBox(height: 16),

          // 3 Hardware Dropdowns (Matching Admin Panel)
          _buildDropdownField(
            p: p,
            label: 'gps_mounting_position'.tr,
            valueRx: controller.mountingPosition,
            options: controller.mountingOptions,
          ),
          const SizedBox(height: 12),

          _buildDropdownField(
            p: p,
            label: 'gps_power_conn'.tr,
            valueRx: controller.powerWire,
            options: controller.powerOptions,
          ),
          const SizedBox(height: 12),

          _buildDropdownField(
            p: p,
            label: 'gps_sim_cellular'.tr,
            valueRx: controller.simCardProvider,
            options: controller.simOptions,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required TechPalette p,
    required String label,
    required RxString valueRx,
    required List<String> options,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: p.textBody, fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Obx(
          () => Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.inputBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: options.contains(valueRx.value) ? valueRx.value : options.first,
                isExpanded: true,
                dropdownColor: p.cardBg,
                icon: Icon(Icons.arrow_drop_down, color: p.iconSecondary),
                style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w600),
                items: options.map((opt) {
                  return DropdownMenuItem<String>(
                    value: opt,
                    child: Text(TechnicianL10n.displayGpsOption(opt), overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) valueRx.value = v;
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // Step 3: Hardware Calibration Protocol Card
  // ==========================================================
  Widget _buildCalibrationProtocolCard(TechPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.indigoPillBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.indigo.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.gps_fixed, color: p.amberText, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'gps_calibration_protocol'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  'gps_calibration_protocol_desc'.tr,
                  style: TextStyle(color: p.textBody, fontSize: 11.5, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // Footer: Cancel & Primary CTA Button
  // ==========================================================
  Widget _buildFooterActions(TechPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: p.bg,
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: controller.onBackPressed,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.borderStrong),
              ),
              alignment: Alignment.center,
              child: Text(
                'cancel'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textBody, fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Obx(
              () => InkWell(
                onTap: controller.isInstalling.value ? null : controller.onInstallAssignPressed,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.gradientPink.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: controller.isInstalling.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'install_assign_telematics_btn'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // Reusable Container & Section Header
  // ==========================================================
  Widget _cardContainer({required TechPalette p, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: child,
    );
  }

  Widget _sectionTitle({
    required TechPalette p,
    required String stepNumber,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: p.indigoPillBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: p.indigoText, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$stepNumber. $title',
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 33),
          child: Text(
            subtitle,
            style: TextStyle(color: p.textSubtle, fontSize: 11),
          ),
        ),
      ],
    );
  }
}
