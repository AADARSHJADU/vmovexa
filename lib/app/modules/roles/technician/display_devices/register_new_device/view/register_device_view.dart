import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../../theme/app_theme.dart';
import '../../../utils/tech_palette.dart';
import '../../../utils/technician_l10n.dart';
import '../controller/register_device_controller.dart';

class RegisterDeviceView extends GetView<RegisterDeviceController> {
  const RegisterDeviceView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildHeader(p),
            ),

            Divider(color: p.divider, height: 1),

            // Form Content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  // Section 1: Device Information
                  _buildSectionHeader(
                    p: p,
                    number: '1',
                    title: 'device_info_section'.tr,
                    desc: 'device_info_desc'.tr,
                    color: p.blueText,
                  ),
                  const SizedBox(height: 12),
                  _buildDeviceInfoCard(p),

                  const SizedBox(height: 24),

                  // Section 2: Cascading Vehicle & Location Assignment (Admin Parity)
                  _buildSectionHeader(
                    p: p,
                    number: '2',
                    title: 'vehicle_assignment_section'.tr,
                    desc: 'vehicle_assignment_desc'.tr,
                    color: p.purpleText,
                  ),
                  const SizedBox(height: 12),
                  _buildVehicleAssignmentCard(p),

                  const SizedBox(height: 24),

                  // Section 3: Device Status
                  _buildSectionHeader(
                    p: p,
                    number: '3',
                    title: 'device_status_section'.tr,
                    desc: 'device_status_desc'.tr,
                    color: p.greenText,
                  ),
                  const SizedBox(height: 12),
                  _buildDeviceStatusCard(p),
                ],
              ),
            ),

            // Bottom Buttons Bar
            _buildBottomActionBar(context, p),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader(TechPalette p) {
    return Row(
      children: [
        InkWell(
          onTap: controller.onBackPressed,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.borderStrong),
            ),
            child: Icon(Icons.arrow_back_rounded, color: p.iconPrimary, size: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Obx(() {
            final isEdit = controller.isEditMode.value;
            final boxId = controller.boxIdCtrl.text.trim();

            final title = isEdit
                ? 'edit_edge_device'.tr
                : 'register_edge_device'.tr;

            final subtitle = isEdit
                ? (boxId.isNotEmpty
                ? '${'update_details_for_box'.tr}$boxId'
                : 'edit_edge_device_subtitle'.tr)
                : 'register_edge_device_subtitle'.tr;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            );
          }),
        ),
        const SizedBox(width: 8),
        Obx(() {
          if (controller.isEditMode.value) return const SizedBox.shrink();
          return InkWell(
            onTap: controller.onScanQr,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: p.purplePillBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.purple.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.qr_code_scanner_rounded, color: p.purpleText, size: 16),
                  const SizedBox(width: 5),
                  Text(
                    'scan_qr'.tr,
                    style: TextStyle(color: p.purpleText, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ---------------- Section Header ----------------
  Widget _buildSectionHeader({
    required TechPalette p,
    required String number,
    required String title,
    required String desc,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Text(
            number,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: p.textPrimary, fontSize: 13.5, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(color: p.textMuted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Section 1: Device Info Card ----------------
  Widget _buildDeviceInfoCard(TechPalette p) {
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
          // Box ID / Serial Number
          Row(
            children: [
              Text(
                'box_id_label'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 4),
              Obx(() => controller.isEditMode.value
                  ? const SizedBox.shrink()
                  : Text('*', style: TextStyle(color: p.redText, fontSize: 13, fontWeight: FontWeight.bold))),
            ],
          ),
          const SizedBox(height: 6),
          Obx(() {
            final error = controller.boxIdError.value;
            final isEdit = controller.isEditMode.value;

            return TextField(
              controller: controller.boxIdCtrl,
              readOnly: isEdit,
              style: TextStyle(
                color: isEdit ? p.textSecondary : p.textPrimary,
                fontSize: 12.5,
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                hintText: 'box_id_ph'.tr,
                hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
                filled: true,
                fillColor: isEdit ? p.elevatedBg.withValues(alpha: 0.5) : p.fieldBg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                errorText: error,
                errorStyle: TextStyle(color: p.redText, fontSize: 11),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.borderStrong)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: error != null ? p.red : p.borderStrong)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isEdit ? p.borderStrong : p.blue, width: 1.5)),
                prefixIcon: Icon(isEdit ? Icons.lock_outline_rounded : Icons.qr_code_2_rounded, color: isEdit ? p.textSubtle : p.textMuted, size: 18),
              ),
            );
          }),
          const SizedBox(height: 4),
          Obx(() {
            return Text(
              controller.isEditMode.value ? 'box_id_locked_desc'.tr : 'box_id_desc'.tr,
              style: TextStyle(color: p.textSubtle, fontSize: 10.5),
            );
          }),

          const SizedBox(height: 16),

          // MAC Address (Optional)
          Text(
            'mac_address_label'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller.macCtrl,
            style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontFamily: 'monospace'),
            decoration: InputDecoration(
              hintText: 'mac_address_ph'.tr,
              hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
              filled: true,
              fillColor: p.fieldBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.borderStrong)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.borderStrong)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.blue, width: 1.5)),
              prefixIcon: Icon(Icons.settings_ethernet_rounded, color: p.textMuted, size: 18),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'mac_address_desc'.tr,
            style: TextStyle(color: p.textSubtle, fontSize: 10.5),
          ),

          const SizedBox(height: 16),

          // Agent / Firmware Version
          Text(
            'agent_version_label'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller.agentVersionCtrl,
            style: TextStyle(color: p.textPrimary, fontSize: 12.5),
            decoration: InputDecoration(
              hintText: 'agent_version_ph'.tr,
              hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
              filled: true,
              fillColor: p.fieldBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.borderStrong)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.borderStrong)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.blue, width: 1.5)),
              prefixIcon: Icon(Icons.memory_rounded, color: p.textMuted, size: 18),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'agent_version_desc'.tr,
            style: TextStyle(color: p.textSubtle, fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  // ---------------- Section 2: Cascading Vehicle & Assignment Card ----------------
  Widget _buildVehicleAssignmentCard(TechPalette p) {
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
          // Step Flow Indicator Banner (Web Parity)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: p.fieldBg.withValues(alpha: p.isDark ? 0.7 : 1.0),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.borderStrong),
            ),
            child: Row(
              children: [
                Text(
                  'flow_label'.tr,
                  style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Text('flow_step1_org'.tr, style: TextStyle(color: p.textBody, fontSize: 11, fontWeight: FontWeight.w600)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Icon(Icons.arrow_forward_ios_rounded, size: 10, color: p.textSubtle),
                        ),
                        Text('flow_step2_fleet'.tr, style: TextStyle(color: p.textBody, fontSize: 11, fontWeight: FontWeight.w600)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Icon(Icons.arrow_forward_ios_rounded, size: 10, color: p.textSubtle),
                        ),
                        Text('flow_step3_bus'.tr, style: TextStyle(color: p.textBody, fontSize: 11, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 1. Organization / Company Select (Required)
          Row(
            children: [
              Text(
                'select_org_label'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 4),
              Text('*', style: TextStyle(color: p.redText, fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Obx(() {
            if (controller.isLoadingLookups.value) {
              return _buildLoadingDropdown(p, 'tech_loading_orgs'.tr);
            }

            final currentOrgId = controller.selectedOrganizationId.value?.toString();
            final items = controller.organizations.map((org) {
              final codeStr = org.code.isNotEmpty ? ' (${org.code})' : '';
              return DropdownMenuItem<String>(
                value: org.id,
                child: Text(
                  '${org.name}$codeStr',
                  style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList();

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: controller.orgError.value != null ? p.red : p.borderStrong,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: currentOrgId,
                  isExpanded: true,
                  dropdownColor: p.cardBg,
                  hint: Text('select_org_ph'.tr, style: TextStyle(color: p.textSubtle, fontSize: 12)),
                  icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.textMuted),
                  items: [
                    DropdownMenuItem<String>(
                      value: '',
                      child: Text('select_org_ph'.tr, style: TextStyle(color: p.textMuted, fontSize: 12.5)),
                    ),
                    ...items,
                  ],
                  onChanged: (val) => controller.onOrganizationChanged(val),
                ),
              ),
            );
          }),
          const SizedBox(height: 4),
          Text('select_org_desc'.tr, style: TextStyle(color: p.textSubtle, fontSize: 10.5)),

          const SizedBox(height: 16),

          // 2. Fleet Select (Cascading: Filtered by Organization)
          Obx(() {
            final hasOrg = controller.selectedOrganizationId.value != null && controller.selectedOrganizationId.value.toString().isNotEmpty;
            final availableCount = controller.availableFleets.length;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'select_fleet_label'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                if (hasOrg) ...[
                  const SizedBox(width: 8),
                  Text(
                    '($availableCount ${'available_count_fmt'.tr})',
                    style: TextStyle(color: p.blueText, fontSize: 10.5, fontWeight: FontWeight.bold),
                  ),
                ],
              ],
            );
          }),
          const SizedBox(height: 6),
          Obx(() {
            final hasOrg = controller.selectedOrganizationId.value != null && controller.selectedOrganizationId.value.toString().isNotEmpty;
            final availableList = controller.availableFleets;
            final isEnabled = hasOrg && availableList.isNotEmpty;

            final placeholder = !hasOrg
                ? 'select_org_first'.tr
                : availableList.isEmpty
                    ? 'no_fleets_org'.tr
                    : 'select_fleet_ph'.tr;

            final currentFleetId = controller.selectedFleetId.value?.toString();
            final items = availableList.map((fl) {
              final typeStr = fl.fleetType.isNotEmpty ? ' (${fl.fleetType})' : '';
              return DropdownMenuItem<String>(
                value: fl.id,
                child: Text(
                  '${fl.name}$typeStr',
                  style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList();

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isEnabled ? p.fieldBg : p.elevatedBg.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isEnabled ? p.borderStrong : p.cardBorder),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: currentFleetId,
                  isExpanded: true,
                  disabledHint: Text(placeholder, style: TextStyle(color: p.textSubtle, fontSize: 12)),
                  dropdownColor: p.cardBg,
                  hint: Text(placeholder, style: TextStyle(color: isEnabled ? p.textSubtle : p.textFaint, fontSize: 12)),
                  icon: Icon(Icons.keyboard_arrow_down_rounded, color: isEnabled ? p.textMuted : p.textFaint),
                  items: isEnabled
                      ? [
                          DropdownMenuItem<String>(
                            value: '',
                            child: Text('select_fleet_ph'.tr, style: TextStyle(color: p.textMuted, fontSize: 12.5)),
                          ),
                          ...items,
                        ]
                      : null,
                  onChanged: isEnabled ? (val) => controller.onFleetChanged(val) : null,
                ),
              ),
            );
          }),
          const SizedBox(height: 4),
          Text('select_fleet_desc'.tr, style: TextStyle(color: p.textSubtle, fontSize: 10.5)),

          const SizedBox(height: 16),

          // 3. Bus / Vehicle Select (Cascading: Filtered by Organization + Fleet)
          Obx(() {
            final hasOrg = controller.selectedOrganizationId.value != null && controller.selectedOrganizationId.value.toString().isNotEmpty;
            final hasFleet = controller.selectedFleetId.value != null && controller.selectedFleetId.value.toString().isNotEmpty;
            final availableCount = controller.availableVehicles.length;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'select_bus_label'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                if (hasOrg && hasFleet) ...[
                  const SizedBox(width: 8),
                  Text(
                    '($availableCount ${'buses_count_fmt'.tr})',
                    style: TextStyle(color: p.blueText, fontSize: 10.5, fontWeight: FontWeight.bold),
                  ),
                ],
              ],
            );
          }),
          const SizedBox(height: 6),
          Obx(() {
            final hasOrg = controller.selectedOrganizationId.value != null && controller.selectedOrganizationId.value.toString().isNotEmpty;
            final hasFleet = controller.selectedFleetId.value != null && controller.selectedFleetId.value.toString().isNotEmpty;
            final availableList = controller.availableVehicles;
            final isEnabled = hasOrg && hasFleet && availableList.isNotEmpty;

            final placeholder = !hasOrg
                ? 'select_org_first'.tr
                : !hasFleet
                    ? 'select_fleet_first'.tr
                    : availableList.isEmpty
                        ? 'no_vehicles_fleet'.tr
                        : 'select_bus_ph'.tr;

            final currentVehicleId = controller.selectedVehicleId.value?.toString();
            final items = availableList.map((v) {
              final label = v.registrationNumber.isNotEmpty ? '${'bus_prefix'.tr}${v.registrationNumber}' : '${'bus_prefix'.tr}${v.id}';
              final sub = v.model.isNotEmpty
                  ? ' (${v.model})'
                  : (v.vehicleType.isNotEmpty ? ' (${TechnicianL10n.displayVehicleType(v.vehicleType)})' : '');
              return DropdownMenuItem<String>(
                value: v.id,
                child: Text(
                  '$label$sub',
                  style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList();

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isEnabled ? p.fieldBg : p.elevatedBg.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isEnabled ? p.borderStrong : p.cardBorder),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: currentVehicleId,
                  isExpanded: true,
                  disabledHint: Text(placeholder, style: TextStyle(color: p.textSubtle, fontSize: 12)),
                  dropdownColor: p.cardBg,
                  hint: Text(placeholder, style: TextStyle(color: isEnabled ? p.textSubtle : p.textFaint, fontSize: 12)),
                  icon: Icon(Icons.keyboard_arrow_down_rounded, color: isEnabled ? p.textMuted : p.textFaint),
                  items: isEnabled
                      ? [
                          DropdownMenuItem<String>(
                            value: '',
                            child: Text('select_bus_ph'.tr, style: TextStyle(color: p.textMuted, fontSize: 12.5)),
                          ),
                          ...items,
                        ]
                      : null,
                  onChanged: isEnabled ? (val) => controller.onVehicleChanged(val) : null,
                ),
              ),
            );
          }),
          const SizedBox(height: 4),
          Text('select_bus_desc'.tr, style: TextStyle(color: p.textSubtle, fontSize: 10.5)),

          const SizedBox(height: 16),

          // Auto-Assigned Depot / Garage Display Card (Web Parity)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'depot_garage'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: p.greenPillBg,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: p.green.withValues(alpha: 0.3)),
                ),
                child: Text(
                  'auto_assigned_from_fleet'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.greenText, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Obx(() {
            final depotName = controller.assignedDepotName;
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              child: Row(
                children: [
                  Icon(Icons.warehouse_rounded, color: p.blueText, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      depotName ?? 'select_fleet_depot_ph'.tr,
                      style: TextStyle(
                        color: depotName != null ? p.textPrimary : p.textSubtle,
                        fontSize: 12,
                        fontWeight: depotName != null ? FontWeight.bold : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 4),
          Text('depot_inherited_desc'.tr, style: TextStyle(color: p.textSubtle, fontSize: 10.5)),

          const SizedBox(height: 16),

          // Internet / SIM Network Provider
          Text(
            'sim_network_provider'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller.simNetworkCtrl,
            style: TextStyle(color: p.textPrimary, fontSize: 12.5),
            decoration: InputDecoration(
              hintText: 'sim_network_ph'.tr,
              hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
              filled: true,
              fillColor: p.fieldBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.borderStrong)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.borderStrong)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.blue, width: 1.5)),
              prefixIcon: Icon(Icons.sim_card_rounded, color: p.textMuted, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingDropdown(TechPalette p, String msg) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.borderStrong),
      ),
      child: Row(
        children: [
          SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: p.textMuted)),
          const SizedBox(width: 10),
          Text(msg, style: TextStyle(color: p.textMuted, fontSize: 12)),
        ],
      ),
    );
  }

  // ---------------- Section 3: Device Status Card ----------------
  Widget _buildDeviceStatusCard(TechPalette p) {
    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Obx(() {
        return SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          title: Text(
            'enable_device_title'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'enable_device_desc'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 11),
            ),
          ),
          value: controller.isActive.value,
          activeThumbColor: p.green,
          onChanged: (val) => controller.isActive.value = val,
        );
      }),
    );
  }

  // ---------------- Bottom Action Bar ----------------
  Widget _buildBottomActionBar(BuildContext context, TechPalette p) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border(top: BorderSide(color: p.cardBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: controller.onBackPressed,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: p.borderStrong),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'cancel'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textBody, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Obx(() {
              final isSaving = controller.isSaving.value;
              final isEdit = controller.isEditMode.value;
              final btnLabel = isEdit ? 'save_changes'.tr : 'register_device_btn'.tr;

              return InkWell(
                onTap: isSaving ? null : controller.onRegisterDevice,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: isSaving ? null : AppTheme.primaryGradient,
                    color: isSaving ? p.elevatedBg : null,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.gradientPink.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_rounded, color: Colors.white, size: 18),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  btnLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
