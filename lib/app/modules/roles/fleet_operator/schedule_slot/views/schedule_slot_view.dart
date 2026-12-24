import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/slot_eligibility.dart';
import '../controllers/schedule_slot_controller.dart';

class ScheduleSlotView extends GetView<ScheduleSlotController> {
  const ScheduleSlotView({super.key});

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.isEditMode
                  ? 'edit_vehicle_slot'.tr
                  : 'schedule_vehicle_slot'.tr,
              style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'schedule_slot_subtitle'.tr,
              style: TextStyle(color: p.textSecondary, fontSize: 10.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: p.indigo),
                  const SizedBox(height: 12),
                  Text(
                    'loading_label'.tr,
                    style: TextStyle(color: p.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Transit Corridor & Vehicle Assignment
                _buildSection1(context, p),
                const SizedBox(height: 14),

                // 2. Shift Pattern & Operating Hours
                _buildSection2(context, p),
                const SizedBox(height: 14),

                // 3. Operating Days & Recurrence
                _buildSection3(p),
                const SizedBox(height: 14),

                // 4. Operational Status & Dispatch Notes
                _buildSection4(p),
                const SizedBox(height: 20),

                // Action Footer (Cancel + Gradient Submit)
                _buildFooterActions(p),
                const SizedBox(height: 24),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSection1(BuildContext context, FleetOpPalette p) {
    return Obx(() {
      final selectedVeh = controller.selectedVehicleObj;
      final selectedRoute = controller.selectedRouteObj;
      final hasRoute =
          controller.selectedRouteId.value != null &&
          controller.selectedRouteId.value!.isNotEmpty;
      final loadingRouteVeh = controller.isLoadingRouteVehicles.value;
      final routeVehList = controller.routeVehicles;

      return _buildCardShell(
        p,
        dotColor: p.blue,
        title: 'section1_corridor_vehicle'.tr,
        subtitle: 'section1_corridor_vehicle_desc'.tr,
        trailingBadge: selectedVeh != null
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: p.blue.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  (selectedVeh['bus_number'] ?? '').toString(),
                  style: TextStyle(
                    color: p.blueText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Transit Route Corridor (FIRST)
            _buildFieldLabel(p, 'transit_corridor_route_req'.tr),
            const SizedBox(height: 6),
            _buildDropdown(
              p,
              value: controller.routes.any((r) => r['id'] == controller.selectedRouteId.value)
                  ? controller.selectedRouteId.value
                  : null,
              hint: controller.routes.isEmpty
                  ? 'no_routes_found'.tr
                  : 'select_route_hint'.tr,
              hasError: controller.fieldErrors.containsKey('route_id'),
              enabled: controller.routes.isNotEmpty,
              items: controller.routes
                  .map(
                    (r) => DropdownMenuItem<String>(
                      value: r['id'].toString(),
                      child: Text(
                        r['label'].toString(),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: controller.onRouteChanged,
            ),
            if (controller.routes.isEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: p.amberPillBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: p.amber.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: p.amberText, size: 17),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'eligibility.no_active_routes_sched'.tr,
                        style: TextStyle(color: p.amberText, fontSize: 11.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: controller.goToRoutesList,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          'routes'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (controller.selectedRouteEligibility != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  EligibilityTagPill(
                    label: controller.selectedRouteEligibility!.tag,
                    tone: controller.selectedRouteEligibility!.tone,
                    showDot: true,
                  ),
                  if (!controller.selectedRouteEligibility!.eligible &&
                      controller.selectedRouteEligibility!.reason != null)
                    Text(
                      controller.selectedRouteEligibility!.reason!,
                      style: TextStyle(
                        color: p.redText,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ],
            if (controller.fieldErrors['route_id'] != null)
              _buildErrorText(p, controller.fieldErrors['route_id']!),

            const SizedBox(height: 14),

            // 2. Vehicle / Bus (SECOND - Filtered by selected route)
            _buildFieldLabel(p, 'vehicle_bus_req'.tr),
            const SizedBox(height: 6),
            _buildDropdown(
              p,
              value: routeVehList.any((v) => v['id'] == controller.selectedVehicleId.value)
                  ? controller.selectedVehicleId.value
                  : null,
              hint: !hasRoute
                  ? 'select_corridor_first_hint'.tr
                  : loadingRouteVeh
                      ? 'loading_assigned_buses'.tr
                      : routeVehList.isEmpty
                          ? 'no_buses_assigned_route'.tr
                          : 'select_vehicle_count_hint'.trParams({
                              'count': '${routeVehList.length}',
                            }),
              hasError: controller.fieldErrors.containsKey('vehicle_id'),
              enabled: hasRoute && !loadingRouteVeh && routeVehList.isNotEmpty,
              items: routeVehList
                  .map(
                    (v) {
                      final vElig = v['eligibility'] as VehicleEligibilityResult?;
                      final isEnabled = (vElig?.eligible ?? true) ||
                          v['id'] == controller.selectedVehicleId.value;
                      return DropdownMenuItem<String>(
                        value: v['id'].toString(),
                        enabled: isEnabled,
                        child: Text(
                          v['label'].toString(),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isEnabled ? p.textPrimary : p.textMuted,
                          ),
                        ),
                      );
                    },
                  )
                  .toList(),
              onChanged: controller.onVehicleChanged,
            ),
            if (controller.selectedVehicleEligibility != null) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  EligibilityTagPill(
                    label: controller.selectedVehicleEligibility!.tag,
                    tone: controller.selectedVehicleEligibility!.tone,
                    showDot: true,
                  ),
                  if (!controller.selectedVehicleEligibility!.eligible &&
                      controller.selectedVehicleEligibility!.reason != null)
                    Text(
                      controller.selectedVehicleEligibility!.reason!,
                      style: TextStyle(
                        color: p.redText,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ],
            if (hasRoute && !loadingRouteVeh && controller.unavailableRouteVehicles.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: p.amberPillBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: p.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: p.amberText, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'eligibility.excluded_vehicles_notice'.trParams({
                          'count': '${controller.unavailableRouteVehicles.length}',
                          'list': controller.excludedVehiclesSummary,
                        }),
                        style: TextStyle(color: p.amberText, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (controller.fieldErrors['vehicle_id'] != null)
              _buildErrorText(p, controller.fieldErrors['vehicle_id']!),

            if (hasRoute && !loadingRouteVeh && routeVehList.isEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: p.amberPillBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: p.amber.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: p.amberText, size: 17),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'no_buses_on_this_route'.tr,
                        style: TextStyle(color: p.amberText, fontSize: 11.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: controller.goToAssignBusOnRoute,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          'assign_bus_label'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),

            // 3. Assigned Driver (THIRD)
            _buildFieldLabel(p, 'assigned_driver_req'.tr),
            const SizedBox(height: 6),
            _buildDropdown(
              p,
              value: controller.drivers.any((d) => d['id'] == controller.selectedDriverId.value)
                  ? controller.selectedDriverId.value
                  : null,
              hint: controller.drivers.isEmpty
                  ? 'no_drivers_found'.tr
                  : 'select_assigned_driver_hint'.tr,
              hasError: controller.fieldErrors.containsKey('driver_id'),
              enabled: controller.drivers.isNotEmpty,
              items: controller.drivers
                  .map(
                    (d) {
                      final dElig = d['eligibility'] as DriverEligibilityResult?;
                      final isEnabled = (dElig?.eligible ?? true) ||
                          d['id'] == controller.selectedDriverId.value;
                      return DropdownMenuItem<String>(
                        value: d['id'].toString(),
                        enabled: isEnabled,
                        child: Text(
                          d['label'].toString(),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isEnabled ? p.textPrimary : p.textMuted,
                          ),
                        ),
                      );
                    },
                  )
                  .toList(),
              onChanged: controller.onDriverChanged,
            ),
            if (controller.drivers.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  EligibilityTagPill(
                    label: 'eligibility.count_active_verified'.trParams({
                      'count': '${controller.driverRosterStats.active}',
                    }),
                    tone: EligibilityTone.emerald,
                    kind: EligibilityKind.active,
                  ),
                  if (controller.driverRosterStats.inactive > 0)
                    EligibilityTagPill(
                      label: 'eligibility.count_not_active'.trParams({
                        'count': '${controller.driverRosterStats.inactive}',
                      }),
                      tone: EligibilityTone.rose,
                      kind: EligibilityKind.inactive,
                    ),
                  if (controller.driverRosterStats.docPending > 0)
                    EligibilityTagPill(
                      label: 'eligibility.count_doc_pending'.trParams({
                        'count': '${controller.driverRosterStats.docPending}',
                      }),
                      tone: EligibilityTone.amber,
                      kind: EligibilityKind.docPending,
                    ),
                ],
              ),
            ],
            if (controller.selectedDriverEligibility != null) ...[
              const SizedBox(height: 8),
              DriverEligibilityBadgeRow(eligibility: controller.selectedDriverEligibility!),
              if (!controller.selectedDriverEligibility!.eligible &&
                  controller.selectedDriverEligibility!.reason != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: p.redPillBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.red.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline_rounded, color: p.redText, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          controller.selectedDriverEligibility!.reason!,
                          style: TextStyle(color: p.redText, fontSize: 11),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: controller.goToDriversRoster,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: p.red,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            'eligibility.review'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
            if (controller.skippedDriverNotice.value != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: p.amberPillBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.amber.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: p.amberText, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        controller.skippedDriverNotice.value!,
                        style: TextStyle(color: p.amberText, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (controller.fieldErrors['driver_id'] != null)
              _buildErrorText(p, controller.fieldErrors['driver_id']!),

            // Route Info Pill
            if (selectedRoute != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Row(
                  children: [
                    Icon(Icons.alt_route_rounded, color: p.blueText, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedRoute['name'].toString(),
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${(selectedRoute['start_point'] ?? '').toString().isNotEmpty ? selectedRoute['start_point'] : '—'} → ${(selectedRoute['end_point'] ?? '').toString().isNotEmpty ? selectedRoute['end_point'] : '—'}',
                            style: TextStyle(color: p.textSecondary, fontSize: 10.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if ((selectedRoute['distance_km'] ?? 0) > 0) ...[
                      const SizedBox(width: 8),
                      Text(
                        '${selectedRoute['distance_km']} ${'km_route_suffix'.tr}',
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 11,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildSection2(BuildContext context, FleetOpPalette p) {
    return Obx(() {
      final conflict = controller.conflictWarning.value;
      final checking = controller.isCheckingConflict.value;

      return _buildCardShell(
        p,
        dotColor: p.green,
        title: 'section2_shift_hours'.tr,
        subtitle: 'section2_shift_hours_desc'.tr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel(p, 'operating_shift_type_req'.tr),
            const SizedBox(height: 6),
            _buildDropdown(
              p,
              value: controller.selectedShiftType.value,
              hint: 'operating_shift_type_req'.tr,
              items: ScheduleSlotController.shiftTypes
                  .map(
                    (st) => DropdownMenuItem<String>(
                      value: st,
                      child: Text(controller.shiftLabel(st)),
                    ),
                  )
                  .toList(),
              onChanged: controller.onShiftTypeChanged,
            ),
            const SizedBox(height: 14),

            // Start & End Time Pickers Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(p, 'start_time_req'.tr),
                      const SizedBox(height: 6),
                      _buildTimePickerBox(
                        p,
                        time: controller.startTime.value,
                        hasError: controller.fieldErrors.containsKey('start_time'),
                        onTap: () => controller.pickStartTime(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel(p, 'end_time_req'.tr),
                      const SizedBox(height: 6),
                      _buildTimePickerBox(
                        p,
                        time: controller.endTime.value,
                        hasError: controller.fieldErrors.containsKey('end_time'),
                        onTap: () => controller.pickEndTime(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (controller.fieldErrors['end_time'] != null)
              _buildErrorText(p, controller.fieldErrors['end_time']!),

            const SizedBox(height: 12),

            // Shift Duration & Headway Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.schedule_rounded, color: p.lightBlue, size: 15),
                      const SizedBox(width: 6),
                      Text(
                        '${'shift_duration'.tr}: ${controller.shiftDurationStr}',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller.headwayController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontFamily: 'monospace'),
                    decoration: InputDecoration(
                      labelText: 'headway_mins'.tr,
                      labelStyle: TextStyle(color: p.textSecondary, fontSize: 11),
                      filled: true,
                      fillColor: p.inputBg,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: p.inputBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: p.inputBorder),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Checking collision spinner
            if (checking) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.blue.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(strokeWidth: 2, color: p.blueText),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'checking_timetable_collisions'.tr,
                        style: TextStyle(color: p.blueSoftText, fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Conflict Alert Card
            if (conflict?.hasConflict == true) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.redPillBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.red.withValues(alpha: 0.45)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.error_outline_rounded, color: p.redText, size: 17),
                        const SizedBox(width: 6),
                        Text(
                          'scheduling_conflict_detected'.tr,
                          style: TextStyle(
                            color: p.redText,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    if (conflict?.message != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        conflict!.message!,
                        style: TextStyle(color: p.textBody, fontSize: 11.5),
                      ),
                    ],
                    if (conflict?.conflictingSlot != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: p.fieldBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Builder(
                          builder: (_) {
                            final cs = conflict!.conflictingSlot!;
                            return Text(
                              '${'existing_slot_prefix'.tr} ${cs['slot_name'] ?? ''} (${cs['start_time'] ?? ''} - ${cs['end_time'] ?? ''}) • ${cs['operating_days'] ?? ''}',
                              style: TextStyle(color: p.redText, fontSize: 11),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildSection3(FleetOpPalette p) {
    return Obx(() {
      final daysVal = controller.operatingDays.value;
      return _buildCardShell(
        p,
        dotColor: p.amber,
        title: 'section3_operating_days'.tr,
        subtitle: 'section3_operating_days_desc'.tr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preset Buttons (All 7 Days, Mon - Fri, Weekends)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildPresetChip(
                  p,
                  label: 'all_7_days'.tr,
                  selected: daysVal == 'ALL',
                  onTap: () => controller.setDaysPreset('ALL'),
                ),
                _buildPresetChip(
                  p,
                  label: 'mon_fri_preset'.tr,
                  selected: daysVal == 'Mon,Tue,Wed,Thu,Fri',
                  onTap: () => controller.setDaysPreset('WEEKDAYS'),
                ),
                _buildPresetChip(
                  p,
                  label: 'weekends_preset'.tr,
                  selected: daysVal == 'Sat,Sun',
                  onTap: () => controller.setDaysPreset('WEEKENDS'),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // 7 Day Chips (Mon - Sun)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: 0.9,
              ),
              itemCount: ScheduleSlotController.weekDays.length,
              itemBuilder: (context, idx) {
                final day = ScheduleSlotController.weekDays[idx];
                final active = controller.isDaySelected(day['key']!);
                return GestureDetector(
                  onTap: () => controller.toggleDay(day['key']!),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: active ? AppTheme.primaryGradient : null,
                      color: active ? null : p.fieldBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active ? Colors.transparent : p.cardBorder,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          day['trKey']!.tr,
                          style: TextStyle(
                            color: active ? Colors.white : p.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: active ? Colors.white : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSection4(FleetOpPalette p) {
    return Obx(() {
      return _buildCardShell(
        p,
        dotColor: p.purple,
        title: 'section4_status_notes'.tr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Slot Operational Status
            _buildFieldLabel(p, 'slot_operational_status'.tr),
            const SizedBox(height: 6),
            _buildDropdown(
              p,
              value: controller.selectedStatus.value,
              hint: 'slot_operational_status'.tr,
              items: ScheduleSlotController.statusOptions
                  .map(
                    (st) => DropdownMenuItem<String>(
                      value: st,
                      child: Text(controller.operationalStatusLabel(st)),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) controller.selectedStatus.value = val;
              },
            ),
            const SizedBox(height: 14),

            // Custom Slot Label (Optional / Auto-generated)
            _buildFieldLabel(p, '${'custom_slot_label'.tr} (${'optional_auto_gen'.tr})'),
            const SizedBox(height: 6),
            _buildTextField(
              p,
              controller: controller.slotNameController,
              hint: 'slot_label_hint'.tr,
            ),
            const SizedBox(height: 14),

            // Dispatch & Crew Notes
            _buildFieldLabel(p, 'dispatch_and_crew_notes'.tr),
            const SizedBox(height: 6),
            _buildTextField(
              p,
              controller: controller.notesController,
              hint: 'slot_operational_notes_hint'.tr,
              maxLines: 3,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFooterActions(FleetOpPalette p) {
    return Obx(() {
      final disabled = controller.isSaving.value ||
          controller.isCheckingConflict.value ||
          (controller.conflictWarning.value?.hasConflict == true);

      return Row(
        children: [
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: p.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Center(
                  child: Text(
                    'cancel'.tr,
                    style: TextStyle(
                      color: p.textBody,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: Opacity(
              opacity: disabled ? 0.55 : 1.0,
              child: GestureDetector(
                onTap: disabled ? null : controller.submitForm,
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: disabled
                        ? null
                        : [
                            BoxShadow(
                              color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (controller.isSaving.value) ...[
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'saving_schedule'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ] else ...[
                        const Icon(Icons.check_rounded, color: Colors.white, size: 17),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            controller.isEditMode
                                ? 'update_slot_schedule'.tr
                                : 'confirm_schedule_slot'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildCardShell(
    FleetOpPalette p, {
    required Color dotColor,
    required String title,
    String? subtitle,
    Widget? trailingBadge,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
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
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              ?trailingBadge,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(color: p.textSecondary, fontSize: 11),
            ),
          ],
          const SizedBox(height: 12),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildFieldLabel(FleetOpPalette p, String text) {
    return Text(
      text,
      style: TextStyle(
        color: p.textBody,
        fontSize: 11.5,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildErrorText(FleetOpPalette p, String message) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: p.redText, size: 13),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: p.redText,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    FleetOpPalette p, {
    required String? value,
    required String hint,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
    bool hasError = false,
    bool enabled = true,
  }) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: enabled
            ? p.inputBg
            : p.fieldBg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: hasError ? p.red : p.inputBorder,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: p.dialogBg,
          hint: Text(
            hint,
            style: TextStyle(color: p.textMuted, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
          style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.w500),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: enabled ? p.iconMuted : p.textMuted,
          ),
          items: enabled ? items : const [],
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }

  Widget _buildTimePickerBox(
    FleetOpPalette p, {
    required String time,
    required VoidCallback onTap,
    bool hasError = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: p.inputBg,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: hasError ? p.red : p.inputBorder,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              time,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
            Icon(Icons.access_time_rounded, color: p.iconMuted, size: 17),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChip(
    FleetOpPalette p, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          gradient: selected ? AppTheme.primaryGradient : null,
          color: selected ? null : p.fieldBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? Colors.transparent : p.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : p.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    FleetOpPalette p, {
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(color: p.textPrimary, fontSize: 12.5),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
        filled: true,
        fillColor: p.inputBg,
        contentPadding: const EdgeInsets.all(12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: p.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: p.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: BorderSide(color: p.indigo),
        ),
      ),
    );
  }
}
