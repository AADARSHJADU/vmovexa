import 'package:vmovexa/app/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../data/models/gps_device_model.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../controllers/assign_gps_controller.dart';

class AssignGpsView extends GetView<AssignGpsController> {
  const AssignGpsView({super.key});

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

          if (controller.isVehicleOnboardingFlow) {
            return _buildOnboardingFlowView(p);
          }

          return _buildAdminAssignFlowView(p);
        }),
      ),
    );
  }

  // ==================== 1. ADMIN ASSIGN FLOW (Matching AssignGpsPage.jsx) ====================
  Widget _buildAdminAssignFlowView(FleetOpPalette p) {
    final d = controller.device.value;

    return Column(
      children: [
        // Top Bar
        _buildTopBar(p, 'assign_edge_device_gps'.tr),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Target GPS Unit Card
                if (d != null) _buildGpsUnitBanner(p, d),
                const SizedBox(height: 16),

                // 2. Search Field
                _buildSearchField(p, 'search_fleet_buses_hint'.tr),
                const SizedBox(height: 14),

                // 3. Vehicle Selection Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'select_bus_edge_install'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Obx(() {
                      return Text(
                        'buses_count_label'.trParams({'count': '${controller.filteredVehicles.length}'}),
                        style: TextStyle(color: p.textMuted, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 10),

                // 4. Vehicles List
                _buildVehiclesList(p),
                const SizedBox(height: 24),

                // 5. Submit Button
                _buildAssignSubmitButton(p),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar(FleetOpPalette p, String title) {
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
              title,
              style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGpsUnitBanner(FleetOpPalette p, GpsDeviceModel d) {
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: p.indigoPillBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.memory_rounded, color: p.indigoText, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.displayCode,
                      style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${d.model} • ${'mac_address_short'.tr} ${d.displayMacOrImei}',
                      style: TextStyle(color: p.textMuted, fontSize: 11, fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
              _buildStatusBadge(p, d.status),
            ],
          ),

          if (d.isAssigned) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.bluePillBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.blue.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.link_rounded, color: p.blueText, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${'currently_assigned_label'.tr} ${d.vehicle?.busNumber ?? 'Bus #${d.vehicleId}'}',
                            style: TextStyle(color: p.blueSoftText, fontSize: 12, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: controller.handleUnassign,
                    child: Text(
                      'unassign'.tr,
                      style: TextStyle(color: p.redText, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchField(FleetOpPalette p, String hint) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.inputBorder, width: 1.2),
      ),
      child: TextField(
        controller: controller.searchController,
        style: TextStyle(color: p.textPrimary, fontSize: 13),
        decoration: InputDecoration(
          icon: Icon(Icons.search_rounded, color: p.textSecondary, size: 18),
          hintText: hint,
          hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildVehiclesList(FleetOpPalette p) {
    return Obx(() {
      final list = controller.filteredVehicles;
      final selectedId = controller.selectedVehicleId.value;

      if (list.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.cardBorder),
          ),
          child: Center(
            child: Text(
              'no_vehicles_matching_criteria'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final v = list[index];
          final isSelected = selectedId == v.id.toString();
          final isCurrentlyBound = controller.device.value?.vehicleId?.toString() == v.id.toString() ||
              controller.device.value?.vehicle?.id?.toString() == v.id.toString();

          return InkWell(
            onTap: () => controller.selectVehicle(v),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? (p.isDark ? const Color(0xFF1E293B) : p.indigoPillBg)
                    : isCurrentlyBound
                        ? p.blue.withValues(alpha: 0.08)
                        : p.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? p.indigo
                      : isCurrentlyBound
                          ? p.blue.withValues(alpha: 0.35)
                          : p.cardBorder,
                  width: isSelected ? 1.8 : 1.2,
                ),
                boxShadow: p.cardShadows,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? p.indigo.withValues(alpha: 0.2)
                          : isCurrentlyBound
                              ? p.bluePillBg
                              : p.fieldBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.directions_bus_rounded,
                      color: isSelected
                          ? p.indigoText
                          : isCurrentlyBound
                              ? p.blueText
                              : p.textSecondary,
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
                            Flexible(
                              child: Text(
                                v.busNumber,
                                style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isCurrentlyBound) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: p.bluePillBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: p.blue.withValues(alpha: 0.4)),
                                ),
                                child: Text(
                                  'current_bus_badge'.tr,
                                  style: TextStyle(color: p.blueText, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${v.model}${v.depotName?.isNotEmpty == true ? ' • ${'depot_label'.tr}: ${v.depotName}' : ''}',
                          style: TextStyle(color: p.textMuted, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? p.indigo : p.cardBorder,
                        width: 2,
                      ),
                      color: isSelected ? p.indigo : Colors.transparent,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildAssignSubmitButton(FleetOpPalette p) {
    return Obx(() {
      final isSubmitting = controller.isSubmitting.value;
      final isAssigned = controller.device.value?.isAssigned == true;

      if (isAssigned) {
        return Row(
          children: [
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: isSubmitting ? null : controller.handleUnassign,
                  icon: const Icon(Icons.link_off_rounded, size: 16),
                  label: Text('unbind_bus_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: p.redText,
                    side: BorderSide(color: p.red, width: 1.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF9333EA).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : controller.handleAssign,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.link_rounded, color: Colors.white, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'reassign_bus'.tr,
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        );
      }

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
          onPressed: isSubmitting ? null : controller.handleAssign,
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
                    const Icon(Icons.link_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'assign_edge_gps_bus_btn'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
        ),
      );
    });
  }

  // ==================== 2. VEHICLE ONBOARDING FLOW ====================
  Widget _buildOnboardingFlowView(FleetOpPalette p) {
    return Column(
      children: [
        _buildTopBar(p, 'assign_gps_device'.tr),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Vehicle context
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.cardBorder, width: 1.2),
                    boxShadow: p.cardShadows,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.directions_bus_rounded, color: p.blueText, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.vehicleName,
                              style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${'fleet'.tr}: ${controller.fleetName} • ${'driver'.tr}: ${controller.driverName}',
                              style: TextStyle(color: p.textMuted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                _buildSearchField(p, 'search_gps_hint'.tr),
                const SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'available_gps_devices'.tr,
                      style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                _buildOnboardingGpsList(p),
                const SizedBox(height: 24),

                // Confirm & Skip Buttons
                CustomButton(
                  text: 'confirm_assignment'.tr,
                  onTap: controller.confirmAssignment,
                  height: 48,
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: controller.skipForNow,
                    child: Text('skip_for_now'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOnboardingGpsList(FleetOpPalette p) {
    return Obx(() {
      final list = controller.filteredDevices;
      final selected = controller.selectedGps.value;

      if (list.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.cardBorder),
          ),
          child: Center(
            child: Text('no_gps_in_inventory'.tr, style: TextStyle(color: p.textMuted, fontSize: 12)),
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final g = list[index];
          final isSelected = selected?.id == g.id;

          return InkWell(
            onTap: () => controller.selectGps(g),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? (p.isDark ? const Color(0xFF1E293B) : p.indigoPillBg)
                    : p.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? p.indigo : p.cardBorder,
                  width: isSelected ? 1.8 : 1.2,
                ),
                boxShadow: p.cardShadows,
              ),
              child: Row(
                children: [
                  Icon(Icons.memory_rounded, color: p.amber, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.displayCode, style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                        Text('${g.vendor} ${g.model} • ${'fleet_sim_prefix'.tr} ${g.sim}', style: TextStyle(color: p.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                  _buildStatusBadge(p, g.status),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildStatusBadge(FleetOpPalette p, String status) {
    final s = status.toLowerCase();
    Color bg = p.elevatedBg;
    Color fg = p.textSecondary;

    if (s == 'available' || s == 'online') {
      bg = p.greenPillBg;
      fg = p.greenText;
    } else if (s == 'assigned') {
      bg = p.bluePillBg;
      fg = p.blueText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: fg, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }
}