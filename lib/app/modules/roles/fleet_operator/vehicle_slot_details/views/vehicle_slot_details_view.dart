import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_l10n_helper.dart';
import 'package:vmovexa/app/data/models/vehicle_slot_model.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Get.back(result: controller.hasMutated);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F172A),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Get.back(result: controller.hasMutated),
          ),
          title: Text(
            'slot_details_title'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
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
                    const CircularProgressIndicator(color: Color(0xFF6366F1)),
                    const SizedBox(height: 14),
                    Text(
                      'loading_slot_details'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'loading_slot_details_desc'.tr,
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                  ],
                ),
              );
            }

            final s = controller.slot.value;
            if (s == null) {
              return _buildNotFound();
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
              color: const Color(0xFF6366F1),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Header Card + Action Controls
                    _buildHeaderCard(s, isPaused),
                    const SizedBox(height: 14),

                    // 2. Shift Window & Headway Fact Card
                    if (s.startTime.isNotEmpty || s.endTime.isNotEmpty) ...[
                      _buildShiftWindowCard(s),
                      const SizedBox(height: 14),
                    ],

                    // 3. CARD A: Vehicle / Bus Details
                    if (hasVehicleDetails) ...[
                      _buildVehicleCard(s),
                      const SizedBox(height: 14),
                    ],

                    // 4. CARD B: Transit Route Corridor
                    if (hasRouteDetails) ...[
                      _buildRouteCard(s),
                      const SizedBox(height: 14),
                    ],

                    // 5. CARD C: Assigned Driver & Staff
                    if (hasDriverDetails) ...[
                      _buildDriverCard(s),
                      const SizedBox(height: 14),
                    ],

                    // 6. CARD D: Fleet & Bus Depot Base
                    if (hasDepotOrFleet) ...[
                      _buildFleetDepotCard(s),
                      const SizedBox(height: 14),
                    ],

                    // 7. Operating Days & Recurrence Schedule
                    if (s.operatingDays.isNotEmpty ||
                        s.effectiveFrom != null ||
                        s.effectiveUntil != null) ...[
                      _buildOperatingDaysCard(s),
                      const SizedBox(height: 14),
                    ],

                    // 8. Dispatch Notes & Audit Footprint
                    if (s.notes != null ||
                        s.createdAt != null ||
                        s.updatedAt != null) ...[
                      _buildDispatchAuditCard(s),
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

  Widget _buildNotFound() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.schedule_rounded, color: Color(0xFF475569), size: 56),
            const SizedBox(height: 12),
            Text(
              'slot_not_found'.tr,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'slot_not_found_desc'.tr,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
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

  Widget _buildHeaderCard(VehicleSlotModel s, bool isPaused) {
    final busLabel = s.displayVehicleNumber;
    final routeLabel = s.routeName;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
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
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s.slotCode,
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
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
                                ? const Color(0xFF10B981)
                                : const Color(0xFF94A3B8),
                          ),
                        ],
                      ),
                    ),
                  )),
              _buildStatusPill(s.status),
              _buildShiftPill(s.shiftType),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            s.slotName,
            style: const TextStyle(
              color: Colors.white,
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
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],

          const SizedBox(height: 14),
          const Divider(color: Color(0xFF334155), height: 1),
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
                              ? const Color(0xFF10B981).withValues(alpha: 0.14)
                              : const Color(0xFFF59E0B).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isPaused
                                ? const Color(0xFF10B981).withValues(alpha: 0.4)
                                : const Color(0xFFF59E0B).withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (controller.togglingStatus.value)
                              const SizedBox(
                                width: 13,
                                height: 13,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            else
                              Icon(
                                isPaused ? Icons.check_circle_outline_rounded : Icons.schedule_rounded,
                                size: 15,
                                color: isPaused ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
                              ),
                            const SizedBox(width: 6),
                            Text(
                              isPaused ? 'resume_slot'.tr : 'pause_slot'.tr,
                              style: TextStyle(
                                color: isPaused ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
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
                          color: const Color(0xFFEF4444).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFEF4444).withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.delete_outline_rounded, size: 15, color: Color(0xFFF87171)),
                            const SizedBox(width: 5),
                            Text(
                              'delete'.tr,
                              style: const TextStyle(
                                color: Color(0xFFF87171),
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

  Widget _buildShiftWindowCard(VehicleSlotModel s) {
    final duration = VehicleSlotModel.calculateDuration(s.startTime, s.endTime);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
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
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${VehicleSlotModel.formatTime12h(s.startTime)} – ${VehicleSlotModel.formatTime12h(s.endTime)}',
                  style: const TextStyle(
                    color: Colors.white,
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
                        style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    Text(
                      'every_x_mins'.trParams({'mins': '${s.headwayMinutes}'}),
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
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

  Widget _buildVehicleCard(VehicleSlotModel s) {
    return _buildSectionCard(
      icon: Icons.directions_bus_rounded,
      accentColor: const Color(0xFF3B82F6),
      title: 'vehicle_bus_details'.tr,
      actionLabel: s.vehicleId.isNotEmpty ? 'view_bus'.tr : null,
      onActionTap: s.vehicleId.isNotEmpty ? controller.goToVehicleDetails : null,
      child: Wrap(
        spacing: 16,
        runSpacing: 14,
        children: [
          if (s.displayVehicleNumber != '—')
            _buildKeyVal('bus_number_plate'.tr, s.displayVehicleNumber, mono: true, bold: true),
          if (s.vehicleModel != null)
            _buildKeyVal('bus_model_make'.tr, s.vehicleModel!),
          if (s.vehicleType != null)
            _buildKeyVal('vehicle_type'.tr, s.vehicleType!),
          if (s.vehicleCapacity != null)
            _buildKeyVal('passenger_capacity'.tr, '${s.vehicleCapacity} ${'seats_label'.tr}'),
          if (s.vehicleStatus != null)
            _buildKeyVal('status'.tr, s.vehicleStatus!.toUpperCase()),
        ],
      ),
    );
  }

  Widget _buildRouteCard(VehicleSlotModel s) {
    return _buildSectionCard(
      icon: Icons.alt_route_rounded,
      accentColor: const Color(0xFFA855F7),
      title: 'transit_route_corridor'.tr,
      actionLabel: s.routeId.isNotEmpty ? 'view_route'.tr : null,
      onActionTap: s.routeId.isNotEmpty ? controller.goToRouteDetails : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (s.routeName != null || s.routeCode != null) ...[
            _buildKeyVal(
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
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Column(
                children: [
                  if (s.routeStartPoint != null)
                    Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.routeStartPoint!,
                            style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          'departure_label'.tr,
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 10.5, fontFamily: 'monospace'),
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
                          decoration: const BoxDecoration(color: Color(0xFFF43F5E), shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.routeEndPoint!,
                            style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          'arrival_label'.tr,
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 10.5, fontFamily: 'monospace'),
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

  Widget _buildDriverCard(VehicleSlotModel s) {
    return _buildSectionCard(
      icon: Icons.person_outline_rounded,
      accentColor: const Color(0xFFF59E0B),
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
            _buildKeyVal('full_name_label'.tr, s.driverName!, bold: true),
          if (s.driverEmpId != null)
            _buildKeyVal('employee_id'.tr, s.driverEmpId!, mono: true),
          if (s.driverPhone != null)
            GestureDetector(
              onTap: () => controller.callDriver(s.driverPhone!),
              child: _buildKeyVal(
                'phone_contact'.tr,
                s.driverPhone!,
                mono: true,
                valueColor: const Color(0xFF38BDF8),
              ),
            ),
          if (s.driverStatus != null)
            _buildKeyVal('duty_status'.tr, s.driverStatus!.toUpperCase()),
        ],
      ),
    );
  }

  Widget _buildFleetDepotCard(VehicleSlotModel s) {
    final locationParts = [
      if (s.depotCity != null) s.depotCity!,
      if (s.depotAddress != null) s.depotAddress!,
    ].join(', ');

    return _buildSectionCard(
      icon: Icons.warehouse_outlined,
      accentColor: const Color(0xFF10B981),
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
              'fleet_operator_label'.tr,
              s.fleetName ?? '—',
              subText: s.fleetCode != null ? '${'code_prefix'.tr} ${s.fleetCode}' : null,
              bold: true,
            ),
          if (s.depotName != null || s.depotCode != null)
            _buildKeyVal(
              'depot_base'.tr,
              s.depotName ?? '—',
              subText: s.depotCode != null ? '${'depot_code_prefix'.tr} ${s.depotCode}' : null,
              bold: true,
            ),
          if (locationParts.isNotEmpty)
            _buildKeyVal('depot_location'.tr, locationParts, fullWidth: true),
        ],
      ),
    );
  }

  Widget _buildOperatingDaysCard(VehicleSlotModel s) {
    final isAll = s.operatingDays.trim().toUpperCase() == 'ALL';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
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
                    decoration: const BoxDecoration(color: Color(0xFF6366F1), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'operating_days'.tr.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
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
                    color: const Color(0xFF6366F1).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    isAll ? 'all_7_days'.tr : s.operatingDays,
                    style: const TextStyle(
                      color: Color(0xFFA5B4FC),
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
                    color: active ? null : const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: active ? Colors.transparent : const Color(0xFF334155),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        day['trKey']!.tr,
                        style: TextStyle(
                          color: active ? Colors.white : const Color(0xFF64748B),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: active ? Colors.white : const Color(0xFF334155),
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
                    child: _buildKeyVal('effective_from'.tr, s.effectiveFrom!),
                  ),
                if (s.effectiveUntil != null)
                  Expanded(
                    child: _buildKeyVal('effective_until'.tr, s.effectiveUntil!),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDispatchAuditCard(VehicleSlotModel s) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: Color(0xFF94A3B8), shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                (s.notes != null
                        ? 'dispatch_notes_record_audit'.tr
                        : 'record_audit'.tr)
                    .toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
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
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Text(
                s.notes!,
                style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5, height: 1.45),
              ),
            ),
          ],
          if (s.createdAt != null || s.updatedAt != null) ...[
            const SizedBox(height: 12),
            const Divider(color: Color(0xFF334155), height: 1),
            const SizedBox(height: 10),
            if (s.createdAt != null)
              Text(
                '${'created_label'.tr} ${_formatDate(s.createdAt!)}${s.createdByName != null ? ' ${'by_word'.tr} ${s.createdByName}' : ''}',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
              ),
            if (s.updatedAt != null) ...[
              const SizedBox(height: 4),
              Text(
                '${'last_modified_label'.tr} ${_formatDate(s.updatedAt!)}${s.updatedByName != null ? ' ${'by_word'.tr} ${s.updatedByName}' : ''}',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSectionCard({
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
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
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
                  style: const TextStyle(
                    color: Colors.white,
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
          const Divider(color: Color(0xFF334155), height: 1),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildKeyVal(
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
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.white,
              fontSize: 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              fontFamily: mono ? 'monospace' : null,
            ),
          ),
          if (subText != null) ...[
            const SizedBox(height: 2),
            Text(
              subText,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10.5, fontFamily: 'monospace'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    final st = status.toLowerCase();
    Color color;
    if (st == 'active') {
      color = const Color(0xFF10B981);
    } else if (st == 'paused') {
      color = const Color(0xFFF59E0B);
    } else if (st == 'in_transit' || st == 'running') {
      color = const Color(0xFF3B82F6);
    } else if (st == 'completed') {
      color = const Color(0xFF94A3B8);
    } else {
      color = const Color(0xFFF43F5E);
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

  Widget _buildShiftPill(String shift) {
    final s = shift.toLowerCase();
    Color color = const Color(0xFF3B82F6);
    if (s.contains('morning')) {
      color = const Color(0xFFF59E0B);
    } else if (s.contains('evening')) {
      color = const Color(0xFFA855F7);
    } else if (s.contains('night') || s.contains('shuttle')) {
      color = const Color(0xFF6366F1);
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
