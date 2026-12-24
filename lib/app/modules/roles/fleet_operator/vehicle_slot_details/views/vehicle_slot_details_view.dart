import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_l10n_helper.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/data/models/vehicle_slot_model.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controllers/vehicle_slot_details_controller.dart';

class VehicleSlotDetailsView extends GetView<VehicleSlotDetailsController> {
  const VehicleSlotDetailsView({super.key});

  static const List<Map<String, String>> _weekDays = [
    {'key': 'Mon', 'trKey': 'day_mon'},
    {'key': 'Tue', 'trKey': 'day_tue'},
    {'key': 'Wed', 'trKey': 'day_wed'},
    {'key': 'Thu', 'trKey': 'day_thu'},
    {'key': 'Fri', 'trKey': 'day_fri'},
    {'key': 'Sat', 'trKey': 'day_sat'},
    {'key': 'Sun', 'trKey': 'day_sun'},
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Get.back(result: controller.hasMutated);
        }
      },
      child: Scaffold(
        backgroundColor: p.bg,
        appBar: AppBar(
          backgroundColor: p.cardBg,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.iconPrimary, size: 20),
            onPressed: () => Get.back(result: controller.hasMutated),
          ),
          title: Text(
            'slot_details_title'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh_rounded, color: p.iconSecondary),
              tooltip: 'refresh_slots'.tr,
              onPressed: controller.fetchSlotDetails,
            ),
          ],
        ),
        body: SafeArea(
          child: Obx(() {
            if (controller.isLoading.value && controller.slot.value == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: p.indigo),
                    const SizedBox(height: 14),
                    Text(
                      'loading_slot_details'.tr,
                      style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'loading_slot_details_desc'.tr,
                      style: TextStyle(color: p.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              );
            }

            final s = controller.slot.value;
            if (s == null) {
              return _buildNotFound(p);
            }

            final isPaused = s.status.toLowerCase() == 'paused';
            final hasVehicleDetails = s.busNumber != null ||
                s.vehiclePlate != null ||
                s.vehicleModel != null ||
                s.vehicleType != null ||
                s.vehicleCapacity != null ||
                s.vehicleStatus != null;
            final hasRouteDetails = s.routeName != null ||
                s.routeCode != null ||
                s.routeStartPoint != null ||
                s.routeEndPoint != null ||
                s.routeDistanceKm != null;
            final hasDriverDetails = s.driverName != null ||
                s.driverPhone != null ||
                s.driverEmpId != null ||
                s.driverStatus != null;
            final hasDepotOrFleet = s.fleetName != null ||
                s.fleetCode != null ||
                s.depotName != null ||
                s.depotCode != null ||
                s.depotCity != null ||
                s.depotAddress != null;

            return RefreshIndicator(
              onRefresh: controller.fetchSlotDetails,
              color: p.indigo,
              backgroundColor: p.cardBg,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Header Card + Action Controls
                    _buildHeaderCard(p, s, isPaused),
                    const SizedBox(height: 14),

                    // 2. Shift Window & Headway Fact Card
                    if (s.startTime.isNotEmpty || s.endTime.isNotEmpty) ...[
                      _buildShiftWindowCard(p, s),
                      const SizedBox(height: 14),
                    ],

                    // 3. CARD A: Vehicle / Bus Details
                    if (hasVehicleDetails) ...[
                      _buildVehicleCard(p, s),
                      const SizedBox(height: 14),
                    ],

                    // 4. CARD B: Transit Route Corridor
                    if (hasRouteDetails) ...[
                      _buildRouteCard(p, s),
                      const SizedBox(height: 14),
                    ],

                    // 5. CARD C: Assigned Driver & Staff
                    if (hasDriverDetails) ...[
                      _buildDriverCard(p, s),
                      const SizedBox(height: 14),
                    ],

                    // 6. CARD D: Fleet & Bus Depot Base
                    if (hasDepotOrFleet) ...[
                      _buildFleetDepotCard(p, s),
                      const SizedBox(height: 14),
                    ],

                    // 7. Operating Days & Recurrence Schedule
                    if (s.operatingDays.isNotEmpty ||
                        s.effectiveFrom != null ||
                        s.effectiveUntil != null) ...[
                      _buildOperatingDaysCard(p, s),
                      const SizedBox(height: 14),
                    ],

                    // 8. Dispatch Notes & Audit Footprint
                    if (s.notes != null ||
                        s.createdAt != null ||
                        s.updatedAt != null) ...[
                      _buildDispatchAuditCard(p, s),
                      const SizedBox(height: 24),
                    ],
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildNotFound(FleetOpPalette p) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.schedule_rounded, color: p.textMuted, size: 56),
            const SizedBox(height: 12),
            Text(
              'slot_not_found'.tr,
              style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'slot_not_found_desc'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: () => Get.back(result: controller.hasMutated),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'return_to_slots'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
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

  Widget _buildHeaderCard(FleetOpPalette p, VehicleSlotModel s, bool isPaused) {
    final busLabel = s.displayVehicleNumber;
    final routeLabel = s.routeName;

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
          // Code + Status + Shift pills
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Obx(() => GestureDetector(
                    onTap: controller.copySlotCode,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: p.fieldBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s.slotCode,
                            style: TextStyle(
                              color: p.textBody,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            controller.copied.value ? Icons.check_rounded : Icons.copy_rounded,
                            size: 13,
                            color: controller.copied.value
                                ? p.greenText
                                : p.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  )),
              _buildStatusPill(p, s.status),
              _buildShiftPill(p, s.shiftType),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            s.slotName,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),

          if (busLabel != '—' || routeLabel != null) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (busLabel != '—') busLabel,
                if (busLabel != '—' && routeLabel != null) 'along_word'.tr,
                ?routeLabel,
              ].join(' '),
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const SizedBox(height: 14),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 12),

          // Action Controls Row (Pause/Resume, Edit Schedule gradient CTA, Delete)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (controller.canUpdate)
                Obx(() => GestureDetector(
                      onTap: controller.togglingStatus.value
                          ? null
                          : controller.handleToggleStatus,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: isPaused
                              ? p.greenPillBg
                              : p.amberPillBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isPaused
                                ? p.green.withValues(alpha: 0.4)
                                : p.amber.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (controller.togglingStatus.value)
                              SizedBox(
                                width: 13,
                                height: 13,
                                child: CircularProgressIndicator(strokeWidth: 2, color: p.textPrimary),
                              )
                            else
                              Icon(
                                isPaused ? Icons.check_circle_outline_rounded : Icons.schedule_rounded,
                                size: 15,
                                color: isPaused ? p.greenText : p.amberText,
                              ),
                            const SizedBox(width: 6),
                            Text(
                              isPaused ? 'resume_slot'.tr : 'pause_slot'.tr,
                              style: TextStyle(
                                color: isPaused ? p.greenText : p.amberText,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
              if (controller.canUpdate)
                GestureDetector(
                  onTap: controller.goToEditSchedule,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6366F1).withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.edit_outlined, size: 15, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          'edit_schedule'.tr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (controller.canDelete)
                Obx(() => GestureDetector(
                      onTap: controller.isDeleting.value
                          ? null
                          : controller.confirmDeleteSlot,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(
                          color: p.redPillBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: p.red.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.delete_outline_rounded, size: 15, color: p.redText),
                            const SizedBox(width: 5),
                            Text(
                              'delete'.tr,
                              style: TextStyle(
                                color: p.redText,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShiftWindowCard(FleetOpPalette p, VehicleSlotModel s) {
    final duration = VehicleSlotModel.calculateDuration(s.startTime, s.endTime);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.schedule_rounded, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'shift_window'.tr.toUpperCase(),
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${VehicleSlotModel.formatTime12h(s.startTime)} – ${VehicleSlotModel.formatTime12h(s.endTime)}',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (duration != '—')
                      Text(
                        '${'shift_duration'.tr}: $duration',
                        style: TextStyle(color: p.lightBlue, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    Text(
                      'every_x_mins'.trParams({'mins': '${s.headwayMinutes}'}),
                      style: TextStyle(color: p.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(FleetOpPalette p, VehicleSlotModel s) {
    return _buildSectionCard(
      p,
      icon: Icons.directions_bus_rounded,
      accentColor: p.blueText,
      title: 'vehicle_bus_details'.tr,
      actionLabel: s.vehicleId.isNotEmpty ? 'view_bus'.tr : null,
      onActionTap: s.vehicleId.isNotEmpty ? controller.goToVehicleDetails : null,
      child: Wrap(
        spacing: 16,
        runSpacing: 14,
        children: [
          if (s.displayVehicleNumber != '—')
            _buildKeyVal(p, 'bus_number_plate'.tr, s.displayVehicleNumber, mono: true, bold: true),
          if (s.vehicleModel != null)
            _buildKeyVal(p, 'bus_model_make'.tr, s.vehicleModel!),
          if (s.vehicleType != null)
            _buildKeyVal(p, 'vehicle_type'.tr, s.vehicleType!),
          if (s.vehicleCapacity != null)
            _buildKeyVal(p, 'passenger_capacity'.tr, '${s.vehicleCapacity} ${'seats_label'.tr}'),
          if (s.vehicleStatus != null)
            _buildKeyVal(p, 'status'.tr, s.vehicleStatus!.toUpperCase()),
        ],
      ),
    );
  }

  Widget _buildRouteCard(FleetOpPalette p, VehicleSlotModel s) {
    return _buildSectionCard(
      p,
      icon: Icons.alt_route_rounded,
      accentColor: p.purpleText,
      title: 'transit_route_corridor'.tr,
      actionLabel: s.routeId.isNotEmpty ? 'view_route'.tr : null,
      onActionTap: s.routeId.isNotEmpty ? controller.goToRouteDetails : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (s.routeName != null || s.routeCode != null) ...[
            _buildKeyVal(
              p,
              'corridor_name'.tr,
              '${s.routeName ?? ''} ${s.routeCode != null ? '(${s.routeCode})' : ''}'.trim(),
              bold: true,
              fullWidth: true,
            ),
            const SizedBox(height: 12),
          ],
          if (s.routeStartPoint != null || s.routeEndPoint != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.cardBorder),
              ),
              child: Column(
                children: [
                  if (s.routeStartPoint != null)
                    Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(color: p.green, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.routeStartPoint!,
                            style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          'departure_label'.tr,
                          style: TextStyle(color: p.textMuted, fontSize: 10.5, fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                  if (s.routeStartPoint != null && s.routeEndPoint != null)
                    const SizedBox(height: 8),
                  if (s.routeEndPoint != null)
                    Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(color: p.red, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.routeEndPoint!,
                            style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          'arrival_label'.tr,
                          style: TextStyle(color: p.textMuted, fontSize: 10.5, fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
          if (s.routeDistanceKm != null) ...[
            const SizedBox(height: 12),
            _buildKeyVal(
              p,
              'total_corridor_distance'.tr,
              '${s.routeDistanceKm} ${'kilometers_label'.tr}',
              bold: true,
              fullWidth: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDriverCard(FleetOpPalette p, VehicleSlotModel s) {
    return _buildSectionCard(
      p,
      icon: Icons.person_outline_rounded,
      accentColor: p.amberText,
      title: 'assigned_driver_staff'.tr,
      actionLabel: (s.driverId != null && s.driverId!.isNotEmpty) ? 'view_driver'.tr : null,
      onActionTap: (s.driverId != null && s.driverId!.isNotEmpty)
          ? controller.goToDriverDetails
          : null,
      child: Wrap(
        spacing: 16,
        runSpacing: 14,
        children: [
          if (s.driverName != null)
            _buildKeyVal(p, 'full_name_label'.tr, s.driverName!, bold: true),
          if (s.driverEmpId != null)
            _buildKeyVal(p, 'employee_id'.tr, s.driverEmpId!, mono: true),
          if (s.driverPhone != null)
            GestureDetector(
              onTap: () => controller.callDriver(s.driverPhone!),
              child: _buildKeyVal(
                p,
                'phone_contact'.tr,
                s.driverPhone!,
                mono: true,
                valueColor: p.lightBlue,
              ),
            ),
          if (s.driverStatus != null)
            _buildKeyVal(p, 'duty_status'.tr, s.driverStatus!.toUpperCase()),
        ],
      ),
    );
  }

  Widget _buildFleetDepotCard(FleetOpPalette p, VehicleSlotModel s) {
    final locationParts = [
      if (s.depotCity != null) s.depotCity!,
      if (s.depotAddress != null) s.depotAddress!,
    ].join(', ');

    return _buildSectionCard(
      p,
      icon: Icons.warehouse_outlined,
      accentColor: p.greenText,
      title: 'fleet_bus_depot_base'.tr,
      actionLabel: (s.depotId != null && s.depotId!.isNotEmpty) ? 'view_depot'.tr : null,
      onActionTap: (s.depotId != null && s.depotId!.isNotEmpty)
          ? controller.goToDepotDetails
          : null,
      child: Wrap(
        spacing: 16,
        runSpacing: 14,
        children: [
          if (s.fleetName != null || s.fleetCode != null)
            _buildKeyVal(
              p,
              'fleet_operator_label'.tr,
              s.fleetName ?? '—',
              subText: s.fleetCode != null ? '${'code_prefix'.tr} ${s.fleetCode}' : null,
              bold: true,
            ),
          if (s.depotName != null || s.depotCode != null)
            _buildKeyVal(
              p,
              'depot_base'.tr,
              s.depotName ?? '—',
              subText: s.depotCode != null ? '${'depot_code_prefix'.tr} ${s.depotCode}' : null,
              bold: true,
            ),
          if (locationParts.isNotEmpty)
            _buildKeyVal(p, 'depot_location'.tr, locationParts, fullWidth: true),
        ],
      ),
    );
  }

  Widget _buildOperatingDaysCard(FleetOpPalette p, VehicleSlotModel s) {
    final isAll = s.operatingDays.trim().toUpperCase() == 'ALL';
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
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: p.indigo, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'operating_days'.tr.toUpperCase(),
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
              if (s.operatingDays.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.indigoPillBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.indigo.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    isAll ? 'all_7_days'.tr : s.operatingDays,
                    style: TextStyle(
                      color: p.indigoText,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (s.operatingDays.isNotEmpty)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: 0.9,
              ),
              itemCount: _weekDays.length,
              itemBuilder: (context, idx) {
                final day = _weekDays[idx];
                final active = s.isDayActive(day['key']!);
                return Container(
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
                          color: active ? Colors.white : p.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: active ? Colors.white : p.borderStrong,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          if (s.effectiveFrom != null || s.effectiveUntil != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (s.effectiveFrom != null)
                  Expanded(
                    child: _buildKeyVal(p, 'effective_from'.tr, s.effectiveFrom!),
                  ),
                if (s.effectiveUntil != null)
                  Expanded(
                    child: _buildKeyVal(p, 'effective_until'.tr, s.effectiveUntil!),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDispatchAuditCard(FleetOpPalette p, VehicleSlotModel s) {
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
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: p.textSecondary, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                (s.notes != null
                        ? 'dispatch_notes_record_audit'.tr
                        : 'record_audit'.tr)
                    .toUpperCase(),
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          if (s.notes != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder),
              ),
              child: Text(
                s.notes!,
                style: TextStyle(color: p.textBody, fontSize: 12.5, height: 1.45),
              ),
            ),
          ],
          if (s.createdAt != null || s.updatedAt != null) ...[
            const SizedBox(height: 12),
            Divider(color: p.divider, height: 1),
            const SizedBox(height: 10),
            if (s.createdAt != null)
              Text(
                '${'created_label'.tr} ${_formatDate(s.createdAt!)}${s.createdByName != null ? ' ${'by_word'.tr} ${s.createdByName}' : ''}',
                style: TextStyle(color: p.textSecondary, fontSize: 11),
              ),
            if (s.updatedAt != null) ...[
              const SizedBox(height: 4),
              Text(
                '${'last_modified_label'.tr} ${_formatDate(s.updatedAt!)}${s.updatedByName != null ? ' ${'by_word'.tr} ${s.updatedByName}' : ''}',
                style: TextStyle(color: p.textSecondary, fontSize: 11),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSectionCard(
    FleetOpPalette p, {
    required IconData icon,
    required Color accentColor,
    required String title,
    required Widget child,
    String? actionLabel,
    VoidCallback? onActionTap,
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
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: accentColor.withValues(alpha: 0.35)),
                ),
                child: Icon(icon, color: accentColor, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (actionLabel != null && onActionTap != null)
                GestureDetector(
                  onTap: onActionTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        actionLabel,
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.visibility_outlined, color: accentColor, size: 14),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildKeyVal(
    FleetOpPalette p,
    String label,
    String value, {
    String? subText,
    bool mono = false,
    bool bold = false,
    bool fullWidth = false,
    Color? valueColor,
  }) {
    return SizedBox(
      width: fullWidth ? double.infinity : 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: p.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? p.textPrimary,
              fontSize: 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              fontFamily: mono ? 'monospace' : null,
            ),
          ),
          if (subText != null) ...[
            const SizedBox(height: 2),
            Text(
              subText,
              style: TextStyle(color: p.textSecondary, fontSize: 10.5, fontFamily: 'monospace'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusPill(FleetOpPalette p, String status) {
    final st = status.toLowerCase();
    Color color;
    if (st == 'active') {
      color = p.greenText;
    } else if (st == 'paused') {
      color = p.amberText;
    } else if (st == 'in_transit' || st == 'running') {
      color = p.blueText;
    } else if (st == 'completed') {
      color = p.textSecondary;
    } else {
      color = p.redText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            controller.statusBadgeLabel(status),
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftPill(FleetOpPalette p, String shift) {
    final s = shift.toLowerCase();
    Color color = p.blueText;
    if (s.contains('morning')) {
      color = p.amberText;
    } else if (s.contains('evening')) {
      color = p.purpleText;
    } else if (s.contains('night') || s.contains('shuttle')) {
      color = p.indigoText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            controller.shiftBadgeLabel(shift),
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _formatDate(String raw) {
    try {
      return FleetL10n.formatDateTime(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }
}
