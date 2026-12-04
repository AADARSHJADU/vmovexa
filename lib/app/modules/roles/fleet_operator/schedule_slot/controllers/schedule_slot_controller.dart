import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/data/models/vehicle_slot_model.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/routes/app_routes.dart';

class ScheduleSlotController extends GetxController {
  FleetService get _fleetService => FleetService.to;

  String slotId = '';
  bool get isEditMode => slotId.isNotEmpty;

  bool get isFleetPortal {
    final user = Get.isRegistered<AuthService>() ? AuthService.to.currentUser : null;
    final roleUpper = (user?.role ?? '').toUpperCase();
    return roleUpper.contains('FLEET');
  }

  // Loading & Saving State
  final RxBool isLoading = true.obs;
  final RxBool isLoadingRouteVehicles = false.obs;
  final RxBool isCheckingConflict = false.obs;
  final RxBool isSaving = false.obs;

  // Resource Lists
  final RxList<Map<String, dynamic>> allVehicles = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> routeVehicles = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> routes = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> drivers = <Map<String, dynamic>>[].obs;

  // Section 1: Transit Corridor & Vehicle Assignment
  final RxnString selectedRouteId = RxnString();
  final RxnString selectedVehicleId = RxnString();
  final RxnString selectedDriverId = RxnString();

  // Section 2: Shift Pattern & Operating Hours
  final RxString selectedShiftType = 'morning_peak'.obs;
  final RxString startTime = '07:00'.obs;
  final RxString endTime = '11:30'.obs;
  final TextEditingController headwayController = TextEditingController(text: '15');

  // Section 3: Operating Days & Recurrence
  final RxString operatingDays = 'ALL'.obs;

  // Section 4: Operational Status & Dispatch Notes
  final RxString selectedStatus = 'active'.obs;
  final TextEditingController slotNameController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  // Validation & Conflict Warning
  final RxMap<String, String> fieldErrors = <String, String>{}.obs;
  final Rx<SlotConflictResult?> conflictWarning = Rx<SlotConflictResult?>(null);

  Timer? _conflictTimer;

  static const List<Map<String, String>> weekDays = [
    {'key': 'Mon', 'trKey': 'day_mon'},
    {'key': 'Tue', 'trKey': 'day_tue'},
    {'key': 'Wed', 'trKey': 'day_wed'},
    {'key': 'Thu', 'trKey': 'day_thu'},
    {'key': 'Fri', 'trKey': 'day_fri'},
    {'key': 'Sat', 'trKey': 'day_sat'},
    {'key': 'Sun', 'trKey': 'day_sun'},
  ];

  static const List<String> shiftTypes = [
    'morning_peak',
    'regular_day',
    'evening_peak',
    'night_shuttle',
  ];

  static const List<String> statusOptions = [
    'active',
    'paused',
    'in_transit',
    'inactive',
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    VehicleSlotModel? initialSlot;
    if (args is Map) {
      slotId = (args['slotId'] ?? args['id'] ?? '').toString();
      if (args['slot'] is VehicleSlotModel) {
        initialSlot = args['slot'] as VehicleSlotModel;
        if (slotId.isEmpty) slotId = initialSlot.id;
      }
    } else if (args is VehicleSlotModel) {
      initialSlot = args;
      slotId = args.id;
    }

    _initializePage(initialSlot);
  }

  @override
  void onClose() {
    _conflictTimer?.cancel();
    headwayController.dispose();
    slotNameController.dispose();
    notesController.dispose();
    super.onClose();
  }

  Future<void> _initializePage(VehicleSlotModel? initialSlot) async {
    isLoading.value = true;
    try {
      await _fetchResources();

      if (isEditMode) {
        VehicleSlotModel? slotData = initialSlot;
        final res = await _fleetService.getVehicleSlot(slotId);
        if (res.success && res.data is Map) {
          slotData = VehicleSlotModel.fromJson(
            Map<String, dynamic>.from(res.data as Map),
          );
        }

        if (slotData != null) {
          _populateFromSlot(slotData);
          if (selectedRouteId.value != null && selectedRouteId.value!.isNotEmpty) {
            await loadRouteVehicles(selectedRouteId.value!);
          }
          _scheduleConflictCheck();
        } else {
          Get.snackbar(
            'error'.tr,
            'failed_load_slot_details'.tr,
            backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.all(12),
          );
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  void _populateFromSlot(VehicleSlotModel s) {
    slotNameController.text = s.slotName == s.slotCode ? '' : s.slotName;
    selectedRouteId.value = s.routeId.isNotEmpty ? s.routeId : null;
    selectedVehicleId.value = s.vehicleId.isNotEmpty ? s.vehicleId : null;
    selectedDriverId.value = (s.driverId != null && s.driverId!.isNotEmpty)
        ? s.driverId
        : null;
    selectedShiftType.value = shiftTypes.contains(s.shiftType)
        ? s.shiftType
        : 'morning_peak';
    startTime.value = s.startTime;
    endTime.value = s.endTime;
    operatingDays.value = s.operatingDays.isNotEmpty ? s.operatingDays : 'ALL';
    headwayController.text = '${s.headwayMinutes}';
    selectedStatus.value = statusOptions.contains(s.status) ? s.status : 'active';
    notesController.text = s.notes ?? '';
  }

  static const String _excludedStatuses = 'pending_approval,pending,rejected';

  static bool _isAllowedStatus(String rawStatus) {
    final st = rawStatus.trim().toLowerCase();
    return st != 'pending_approval' && st != 'pending' && st != 'rejected';
  }

  Future<void> _fetchResources() async {
    final outcomes = await Future.wait<bool>([
      _fetchVehicles(),
      _fetchRoutes(),
      _fetchDrivers(),
    ]);

    if (outcomes.every((ok) => !ok)) {
      Get.snackbar(
        'error'.tr,
        'failed_load_resources'.tr,
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  Future<bool> _fetchVehicles() async {
    try {
      final vRes = await _fleetService.getVehicles(
        limit: 100,
        excludeStatus: _excludedStatuses,
      );
      if (vRes.success && vRes.data != null) {
        final map = <String, Map<String, dynamic>>{};
        for (final VehicleItemModel v in vRes.data!) {
          if (!_isAllowedStatus(v.status)) continue;
          final idStr = v.id.toString().trim();
          if (idStr.isEmpty) continue;
          map[idStr] = {
            'id': idStr,
            'label': v.busNumber.isNotEmpty
                ? (v.model.isNotEmpty ? '${v.busNumber} (${v.model})' : v.busNumber)
                : (v.registrationNumber.isNotEmpty
                    ? (v.model.isNotEmpty
                        ? '${v.registrationNumber} (${v.model})'
                        : v.registrationNumber)
                    : '${'bus_hash_prefix'.tr}$idStr'),
            'bus_number':
                v.busNumber.isNotEmpty ? v.busNumber : v.registrationNumber,
            'plate': v.registrationNumber,
            'model': v.model,
            'route_id': v.routeId?.toString() ?? '',
            'assigned_driver_id': v.assignedDriverId?.toString() ?? '',
            'status': v.status,
          };
        }
        allVehicles.assignAll(map.values.toList());
        return true;
      }
      return vRes.success;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _fetchRoutes() async {
    try {
      final rRes = await _fleetService.getRoutes(
        limit: 100,
        excludeStatus: _excludedStatuses,
      );
      if (rRes.success && rRes.data != null) {
        final map = <String, Map<String, dynamic>>{};
        for (final RouteItemModel r in rRes.data!) {
          if (!_isAllowedStatus(r.status)) continue;
          final idStr = (r.id ?? '').toString().trim();
          if (idStr.isEmpty) continue;
          map[idStr] = {
            'id': idStr,
            'label': r.code.isNotEmpty ? '${r.name} (${r.code})' : r.name,
            'name': r.name,
            'code': r.code,
            'start_point': r.startPoint,
            'end_point': r.endPoint,
            'distance_km': r.totalDistanceKm,
          };
        }
        routes.assignAll(map.values.toList());
        return true;
      }
      return rRes.success;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _fetchDrivers() async {
    try {
      final dRes = await _fleetService.getDrivers(
        limit: 100,
        excludeStatus: _excludedStatuses,
      );
      if (dRes.success && dRes.data != null) {
        final map = <String, Map<String, dynamic>>{};
        for (final DriverItemModel d in dRes.data!) {
          if (!_isAllowedStatus(d.status)) continue;
          final idStr = d.id.toString().trim();
          if (idStr.isEmpty) continue;
          map[idStr] = {
            'id': idStr,
            'label': d.phone.isNotEmpty ? '${d.name} (${d.phone})' : d.name,
            'name': d.name,
            'phone': d.phone,
          };
        }
        drivers.assignAll(map.values.toList());
        return true;
      }
      return dRes.success;
    } catch (_) {
      return false;
    }
  }

  /// Dynamically load vehicles assigned to the selected transit route corridor
  Future<void> loadRouteVehicles(String routeId) async {
    if (routeId.isEmpty) {
      routeVehicles.clear();
      return;
    }

    isLoadingRouteVehicles.value = true;
    try {
      Future<T?> safeFetch<T>(Future<T> future) async {
        try {
          return await future;
        } catch (_) {
          return null;
        }
      }

      final assignFuture = safeFetch(_fleetService.getRouteVehicles(routeId));
      final directFuture = safeFetch(
        _fleetService.getVehicles(
          routeId: routeId,
          limit: 100,
          excludeStatus: _excludedStatuses,
        ),
      );

      final assignRes = await assignFuture;
      final directRes = await directFuture;

      final fleetVehicleMap = <String, Map<String, dynamic>>{
        for (final v in allVehicles) v['id'].toString(): v,
      };
      final merged = <String, Map<String, dynamic>>{};

      // 1. From route assignments
      if (assignRes != null && assignRes.success && assignRes.data != null) {
        for (final RouteAssignmentModel a in assignRes.data!) {
          final vid = (a.vehicleId ?? '').toString().trim();
          if (vid.isEmpty) continue;
          if (fleetVehicleMap.containsKey(vid)) {
            merged[vid] = fleetVehicleMap[vid]!;
          } else if (!isFleetPortal) {
            final reg = a.vehicleRegNo.isNotEmpty
                ? a.vehicleRegNo
                : '${'bus_hash_prefix'.tr}$vid';
            merged[vid] = {
              'id': vid,
              'label': a.vehicleModel.isNotEmpty
                  ? '$reg (${a.vehicleModel})'
                  : reg,
              'bus_number': reg,
              'model': a.vehicleModel,
              'assigned_driver_id': '',
            };
          }
        }
      }

      // 2. From direct /vehicles?route_id= query
      if (directRes != null && directRes.success && directRes.data != null) {
        for (final VehicleItemModel v in directRes.data!) {
          if (!_isAllowedStatus(v.status)) continue;
          final vid = v.id.toString().trim();
          if (vid.isEmpty) continue;
          if (isFleetPortal &&
              fleetVehicleMap.isNotEmpty &&
              !fleetVehicleMap.containsKey(vid)) {
            continue;
          }
          merged[vid] = fleetVehicleMap[vid] ??
              {
                'id': vid,
                'label': v.busNumber.isNotEmpty
                    ? (v.model.isNotEmpty ? '${v.busNumber} (${v.model})' : v.busNumber)
                    : (v.registrationNumber.isNotEmpty
                        ? v.registrationNumber
                        : '${'bus_hash_prefix'.tr}$vid'),
                'bus_number':
                    v.busNumber.isNotEmpty ? v.busNumber : v.registrationNumber,
                'plate': v.registrationNumber,
                'model': v.model,
                'assigned_driver_id': v.assignedDriverId?.toString() ?? '',
              };
        }
      }

      // 3. Fallback: match vehicles from loaded pool whose route_id matches
      for (final v in allVehicles) {
        if (v['route_id']?.toString() == routeId) {
          merged[v['id'].toString()] = v;
        }
      }

      // 4. Preserve existing saved vehicle in edit mode
      final currentVid = selectedVehicleId.value;
      if (isEditMode &&
          currentVid != null &&
          currentVid.isNotEmpty &&
          !merged.containsKey(currentVid) &&
          fleetVehicleMap.containsKey(currentVid)) {
        merged[currentVid] = fleetVehicleMap[currentVid]!;
      }

      routeVehicles.assignAll(merged.values.toList());

      if (currentVid != null &&
          currentVid.isNotEmpty &&
          !merged.containsKey(currentVid)) {
        selectedVehicleId.value = null;
        conflictWarning.value = null;
      }
    } finally {
      isLoadingRouteVehicles.value = false;
    }
  }

  void onRouteChanged(String? routeId) {
    selectedRouteId.value = routeId;
    fieldErrors.remove('route_id');
    if (routeId == null || routeId.isEmpty) {
      routeVehicles.clear();
      selectedVehicleId.value = null;
      conflictWarning.value = null;
      return;
    }
    loadRouteVehicles(routeId);
  }

  void onVehicleChanged(String? vehicleId) {
    selectedVehicleId.value = vehicleId;
    fieldErrors.remove('vehicle_id');

    if (vehicleId != null && vehicleId.isNotEmpty) {
      final v = routeVehicles.firstWhereOrNull((x) => x['id'] == vehicleId) ??
          allVehicles.firstWhereOrNull((x) => x['id'] == vehicleId);
      final autoDriverId = v?['assigned_driver_id']?.toString() ?? '';
      if (autoDriverId.isNotEmpty &&
          (selectedDriverId.value == null || selectedDriverId.value!.isEmpty)) {
        final exists = drivers.any((d) => d['id'] == autoDriverId);
        if (exists) {
          selectedDriverId.value = autoDriverId;
          fieldErrors.remove('driver_id');
        }
      }
    }
    _scheduleConflictCheck();
  }

  void onDriverChanged(String? driverId) {
    selectedDriverId.value = driverId;
    fieldErrors.remove('driver_id');
  }

  void onShiftTypeChanged(String? val) {
    if (val != null) {
      selectedShiftType.value = val;
    }
  }

  Future<void> pickStartTime(BuildContext context) async {
    final initial = _parseTime(startTime.value);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      startTime.value =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      fieldErrors.remove('start_time');
      fieldErrors.remove('end_time');
      _scheduleConflictCheck();
    }
  }

  Future<void> pickEndTime(BuildContext context) async {
    final initial = _parseTime(endTime.value);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      endTime.value =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      fieldErrors.remove('end_time');
      _scheduleConflictCheck();
    }
  }

  TimeOfDay _parseTime(String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts.isNotEmpty ? parts[0] : '7') ?? 7;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  void toggleDay(String dayKey) {
    var currentDays = operatingDays.value == 'ALL'
        ? weekDays.map((w) => w['key']!).toList()
        : operatingDays.value
            .split(',')
            .map((d) => d.trim())
            .where((d) => d.isNotEmpty)
            .toList();

    if (currentDays.contains(dayKey)) {
      currentDays.remove(dayKey);
    } else {
      currentDays.add(dayKey);
    }

    operatingDays.value =
        currentDays.length == 7 ? 'ALL' : currentDays.join(',');
    _scheduleConflictCheck();
  }

  void setDaysPreset(String preset) {
    if (preset == 'ALL') {
      operatingDays.value = 'ALL';
    } else if (preset == 'WEEKDAYS') {
      operatingDays.value = 'Mon,Tue,Wed,Thu,Fri';
    } else if (preset == 'WEEKENDS') {
      operatingDays.value = 'Sat,Sun';
    }
    _scheduleConflictCheck();
  }

  bool isDaySelected(String dayKey) {
    if (operatingDays.value == 'ALL') return true;
    return operatingDays.value
        .split(',')
        .map((d) => d.trim().toLowerCase())
        .contains(dayKey.toLowerCase());
  }

  void _scheduleConflictCheck() {
    final vid = selectedVehicleId.value;
    if (vid == null || vid.isEmpty || startTime.value.isEmpty || endTime.value.isEmpty) {
      conflictWarning.value = null;
      return;
    }

    if (startTime.value.compareTo(endTime.value) >= 0) {
      conflictWarning.value = SlotConflictResult(
        hasConflict: true,
        message: 'end_time_after_start_err'.tr,
      );
      return;
    }

    _conflictTimer?.cancel();
    _conflictTimer = Timer(const Duration(milliseconds: 350), () {
      _runConflictCheck(vid);
    });
  }

  Future<void> _runConflictCheck(String vid) async {
    isCheckingConflict.value = true;
    try {
      final payload = {
        'vehicle_id': int.tryParse(vid) ?? vid,
        'start_time': startTime.value,
        'end_time': endTime.value,
        'operating_days': operatingDays.value,
        if (isEditMode) 'exclude_id': int.tryParse(slotId) ?? slotId,
      };
      final res = await _fleetService.checkVehicleSlotConflict(payload);
      if (res.success && res.data is Map) {
        final result = SlotConflictResult.fromJson(
          Map<String, dynamic>.from(res.data as Map),
        );
        conflictWarning.value = result.hasConflict ? result : null;
      } else {
        conflictWarning.value = null;
      }
    } catch (_) {
      conflictWarning.value = null;
    } finally {
      isCheckingConflict.value = false;
    }
  }

  Map<String, dynamic>? get selectedRouteObj {
    final id = selectedRouteId.value;
    if (id == null) return null;
    return routes.firstWhereOrNull((r) => r['id'] == id);
  }

  Map<String, dynamic>? get selectedVehicleObj {
    final id = selectedVehicleId.value;
    if (id == null) return null;
    return routeVehicles.firstWhereOrNull((v) => v['id'] == id) ??
        allVehicles.firstWhereOrNull((v) => v['id'] == id);
  }

  String get shiftDurationStr =>
      VehicleSlotModel.calculateDuration(startTime.value, endTime.value);

  String shiftLabel(String shift) {
    switch (shift) {
      case 'morning_peak':
        return 'shift_morning_peak'.tr;
      case 'regular_day':
        return 'shift_regular_day'.tr;
      case 'evening_peak':
        return 'shift_evening_peak'.tr;
      case 'night_shuttle':
        return 'shift_night_shuttle'.tr;
      default:
        return shift;
    }
  }

  String operationalStatusLabel(String st) {
    switch (st) {
      case 'active':
        return 'status_active_scheduled'.tr;
      case 'paused':
        return 'status_paused_suspended'.tr;
      case 'in_transit':
        return 'status_in_transit_label'.tr;
      case 'inactive':
        return 'status_inactive_draft'.tr;
      default:
        return st;
    }
  }

  void goToAssignBusOnRoute() {
    final rid = selectedRouteId.value;
    if (rid == null || rid.isEmpty) return;
    Get.toNamed(Routes.ROUTE_DETAILS, arguments: int.tryParse(rid) ?? rid)?.then((_) {
      loadRouteVehicles(rid);
    });
  }

  Future<void> submitForm() async {
    final errors = <String, String>{};
    if (selectedRouteId.value == null || selectedRouteId.value!.isEmpty) {
      errors['route_id'] = 'please_select_route_err'.tr;
    }
    if (selectedVehicleId.value == null || selectedVehicleId.value!.isEmpty) {
      errors['vehicle_id'] = 'please_select_vehicle_err'.tr;
    }
    if (selectedDriverId.value == null || selectedDriverId.value!.isEmpty) {
      errors['driver_id'] = 'please_select_driver_err'.tr;
    }
    if (startTime.value.isEmpty) {
      errors['start_time'] = 'start_time_required_err'.tr;
    }
    if (endTime.value.isEmpty) {
      errors['end_time'] = 'end_time_required_err'.tr;
    } else if (startTime.value.compareTo(endTime.value) >= 0) {
      errors['end_time'] = 'end_time_after_start_err'.tr;
    }

    fieldErrors.assignAll(errors);
    if (errors.isNotEmpty) {
      Get.snackbar(
        'validation_required'.tr,
        'fix_form_errors_msg'.tr,
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    if (conflictWarning.value?.hasConflict == true) {
      Get.snackbar(
        'scheduling_conflict'.tr,
        'resolve_conflict_before_saving'.tr,
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
      return;
    }

    final payload = <String, dynamic>{
      if (slotNameController.text.trim().isNotEmpty)
        'slot_name': slotNameController.text.trim(),
      'vehicle_id': int.tryParse(selectedVehicleId.value!) ?? selectedVehicleId.value,
      'route_id': int.tryParse(selectedRouteId.value!) ?? selectedRouteId.value,
      if (selectedDriverId.value != null && selectedDriverId.value!.isNotEmpty)
        'driver_id': int.tryParse(selectedDriverId.value!) ?? selectedDriverId.value,
      'shift_type': selectedShiftType.value,
      'start_time': startTime.value,
      'end_time': endTime.value,
      'operating_days': operatingDays.value,
      'headway_minutes': int.tryParse(headwayController.text.trim()) ?? 15,
      'status': selectedStatus.value,
      'notes': notesController.text.trim().isNotEmpty
          ? notesController.text.trim()
          : null,
    };

    isSaving.value = true;
    try {
      final res = isEditMode
          ? await _fleetService.updateVehicleSlot(slotId, payload)
          : await _fleetService.createVehicleSlot(payload);

      if (res.success) {
        Get.snackbar(
          isEditMode ? 'slot_updated'.tr : 'slot_created'.tr,
          isEditMode ? 'slot_updated_msg'.tr : 'slot_created_msg'.tr,
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.2),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
        Get.back(result: true);
      } else {
        Get.snackbar(
          'error'.tr,
          res.displayErrorMessage,
          backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isSaving.value = false;
    }
  }
}
