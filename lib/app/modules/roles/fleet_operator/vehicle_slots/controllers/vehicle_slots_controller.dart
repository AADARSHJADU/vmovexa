import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/slot_eligibility.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/data/models/vehicle_slot_model.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/routes/app_routes.dart';

class VehicleSlotsController extends GetxController {
  static VehicleSlotsController get to => Get.find<VehicleSlotsController>();

  FleetService get _fleetService => FleetService.to;

  final RxBool isLoading = false.obs;
  final RxBool isCheckingConflict = false.obs;
  final RxBool isSaving = false.obs;
  final RxString activeTab = 'All'.obs;
  final RxString viewMode = 'list'.obs; // 'list', 'grid', 'timetable'
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();

  // Pagination
  final RxInt currentPage = 1.obs;
  final int pageSize = 6;
  final RxInt totalSlots = 0.obs;
  final RxInt backendTotalPages = 1.obs;

  // Data lists
  final RxList<VehicleSlotModel> slots = <VehicleSlotModel>[].obs;
  final Rx<SlotConflictResult?> conflictWarning = Rx<SlotConflictResult?>(null);

  // Stats
  final RxInt totalCount = 0.obs;
  final RxInt activeCount = 0.obs;
  final RxInt morningPeakCount = 0.obs;
  final RxInt eveningPeakCount = 0.obs;

  // Auxiliary dropdown lists (shared fallback cache)
  final RxBool isLoadingResources = false.obs;
  final RxList<Map<String, dynamic>> vehicles = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> routes = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> drivers = <Map<String, dynamic>>[].obs;

  Timer? _debounceTimer;

  final List<String> filterTabs = const [
    'All',
    'Active',
    'Morning Peak',
    'Regular Day',
    'Evening Peak',
    'Night Shuttle',
    'Paused',
  ];

  // Admin-panel aligned RBAC permission helpers
  bool can(String rel) {
    final user = Get.isRegistered<AuthService>() ? AuthService.to.currentUser : null;
    if (user == null) return false;
    final perms = user.permissions;
    if (perms.isEmpty || perms.contains('*')) return true;
    final roleUpper = (user.role ?? '').toUpperCase();
    String portal = 'fleet';
    if (roleUpper.contains('SUPER')) {
      portal = 'superadmin';
    } else if (roleUpper.contains('TENANT') || roleUpper.contains('ADMIN')) {
      portal = 'admin';
    } else if (roleUpper.contains('FLEET')) {
      portal = 'fleet';
    }
    return perms.contains(rel) || perms.contains('$portal.$rel');
  }

  bool get canCreate => can('slots.create');
  bool get canUpdate => can('slots.update');
  bool get canDelete => can('slots.delete');

  @override
  void onInit() {
    super.onInit();
    loadSlots();
    loadFormResources();
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    searchController.dispose();
    super.onClose();
  }

  String tabLabel(String tabKey) {
    switch (tabKey) {
      case 'All':
        return 'all'.tr;
      case 'Active':
        return 'active'.tr;
      case 'Morning Peak':
        return 'shift_morning_peak'.tr;
      case 'Regular Day':
        return 'shift_regular_day'.tr;
      case 'Evening Peak':
        return 'shift_evening_peak'.tr;
      case 'Night Shuttle':
        return 'shift_night_shuttle'.tr;
      case 'Paused':
        return 'paused_label'.tr;
      default:
        return tabKey;
    }
  }

  String shiftLabel(String shift) {
    switch (shift.toLowerCase()) {
      case 'morning_peak':
        return 'shift_morning_peak'.tr;
      case 'regular_day':
        return 'shift_regular_day'.tr;
      case 'evening_peak':
        return 'shift_evening_peak'.tr;
      case 'night_shuttle':
        return 'shift_night_shuttle'.tr;
      default:
        return shift.isNotEmpty ? shift : '—';
    }
  }

  String statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return 'active'.tr;
      case 'paused':
        return 'paused_label'.tr;
      case 'in_transit':
      case 'running':
        return 'status_in_transit_label'.tr;
      case 'completed':
        return 'completed_label'.tr;
      case 'inactive':
        return 'inactive_label'.tr;
      default:
        return status.isNotEmpty ? status : '—';
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      currentPage.value = 1;
      loadSlots();
    });
  }

  void clearSearch() {
    searchController.clear();
    onSearchChanged('');
  }

  void setTab(String tab) {
    activeTab.value = tab;
    currentPage.value = 1;
    loadSlots();
  }

  void setViewMode(String mode) {
    viewMode.value = mode;
  }

  int get totalPages {
    final count = filteredSlots.length;
    if (count == 0) return 1;
    return (count / pageSize).ceil().clamp(1, 999);
  }

  List<VehicleSlotModel> get filteredSlots {
    var list = slots.toList();

    // Tab filter
    if (activeTab.value == 'Active') {
      list = list.where((s) => s.status == 'active').toList();
    } else if (activeTab.value == 'Paused') {
      list = list.where((s) => s.status == 'paused').toList();
    } else if (activeTab.value == 'Morning Peak') {
      list = list.where((s) => s.shiftType == 'morning_peak').toList();
    } else if (activeTab.value == 'Regular Day') {
      list = list.where((s) => s.shiftType == 'regular_day').toList();
    } else if (activeTab.value == 'Evening Peak') {
      list = list.where((s) => s.shiftType == 'evening_peak').toList();
    } else if (activeTab.value == 'Night Shuttle') {
      list = list.where((s) => s.shiftType == 'night_shuttle').toList();
    }

    // Search filter
    if (searchQuery.value.trim().isNotEmpty) {
      final q = searchQuery.value.trim().toLowerCase();
      list = list.where((s) {
        return s.slotName.toLowerCase().contains(q) ||
            s.slotCode.toLowerCase().contains(q) ||
            (s.busNumber != null && s.busNumber!.toLowerCase().contains(q)) ||
            (s.vehiclePlate != null && s.vehiclePlate!.toLowerCase().contains(q)) ||
            (s.routeName != null && s.routeName!.toLowerCase().contains(q)) ||
            (s.routeCode != null && s.routeCode!.toLowerCase().contains(q)) ||
            (s.driverName != null && s.driverName!.toLowerCase().contains(q));
      }).toList();
    }

    return list;
  }

  List<VehicleSlotModel> get paginatedSlots {
    final all = filteredSlots;
    final start = (currentPage.value - 1) * pageSize;
    if (start >= all.length) return [];
    final end = (start + pageSize).clamp(0, all.length);
    return all.sublist(start, end);
  }

  void nextPage() {
    if (currentPage.value < totalPages) {
      currentPage.value++;
    }
  }

  void prevPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
    }
  }

  /// Load Vehicle Slots from Backend (matches Admin Panel params)
  Future<void> loadSlots() async {
    isLoading.value = true;
    try {
      String? statusParam;
      String? shiftParam;

      if (activeTab.value == 'Active') statusParam = 'active';
      if (activeTab.value == 'Paused') statusParam = 'paused';
      if (activeTab.value == 'Morning Peak') shiftParam = 'morning_peak';
      if (activeTab.value == 'Regular Day') shiftParam = 'regular_day';
      if (activeTab.value == 'Evening Peak') shiftParam = 'evening_peak';
      if (activeTab.value == 'Night Shuttle') shiftParam = 'night_shuttle';

      final q = searchQuery.value.trim();

      final res = await _fleetService.getVehicleSlots(
        page: 1,
        limit: 100,
        status: statusParam,
        shiftType: shiftParam,
        search: q.isNotEmpty ? q : null,
      );

      if (res.success && res.data != null) {
        List<VehicleSlotModel> loaded = [];
        final raw = res.data;
        if (raw is List) {
          loaded = raw
              .map((item) => VehicleSlotModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (raw is Map && raw['rows'] is List) {
          loaded = (raw['rows'] as List)
              .map((item) => VehicleSlotModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        } else if (raw is Map && raw['items'] is List) {
          loaded = (raw['items'] as List)
              .map((item) => VehicleSlotModel.fromJson(Map<String, dynamic>.from(item)))
              .toList();
        }

        if (loaded.isNotEmpty) {
          slots.assignAll(loaded);
          totalSlots.value = loaded.length;
        } else {
          slots.clear();
          totalSlots.value = 0;
        }
      } else {
        slots.clear();
        totalSlots.value = 0;
      }
    } catch (_) {
      slots.clear();
      totalSlots.value = 0;
    } finally {
      _updateStats();
      isLoading.value = false;
    }
  }

  void _updateStats() {
    totalCount.value = slots.length;
    activeCount.value = slots.where((s) => s.status == 'active').length;
    morningPeakCount.value =
        slots.where((s) => s.shiftType == 'morning_peak').length;
    eveningPeakCount.value =
        slots.where((s) => s.shiftType == 'evening_peak').length;
  }

  /// Load resources for schedule page (Vehicles, Routes, Drivers)
  Future<void> loadFormResources() async {
    isLoadingResources.value = true;
    try {
      final vRes = await _fleetService.getVehicles(
        limit: 100,
        status: SlotEligibility.validVehicleStatusList.join(','),
      );
      if (vRes.success && vRes.data != null) {
        final activeVehicles = vRes.data!
            .where((v) => SlotEligibility.evaluateVehicle(v.status).eligible)
            .toList();
        vehicles.assignAll((activeVehicles)
            .map((v) => {
                  'id': v.id.toString(),
                  'label': v.registrationNumber.isNotEmpty
                      ? (v.busNumber.isNotEmpty
                          ? '${v.registrationNumber} (${v.busNumber})'
                          : v.registrationNumber)
                      : (v.busNumber.isNotEmpty
                          ? v.busNumber
                          : '${'bus_hash_prefix'.tr}${v.id}'),
                  'bus_number': v.busNumber,
                  'registration_number': v.registrationNumber,
                  'assigned_driver_id': v.assignedDriverId?.toString(),
                  'model': v.model,
                  'route_id': v.routeId?.toString(),
                })
            .toList());
      }
    } catch (_) {}

    try {
      final rRes = await _fleetService.getRoutes(limit: 100, status: 'active');
      if (rRes.success && rRes.data != null) {
        routes.assignAll(rRes.data!
            .where((r) => SlotEligibility.evaluateRoute(r.status).eligible)
            .map((r) => {
                  'id': r.id.toString(),
                  'label': r.code.isNotEmpty ? '[${r.code}] ${r.name}' : r.name,
                  'name': r.name,
                  'code': r.code,
                })
            .toList());
      }
    } catch (_) {}

    try {
      final dRes = await _fleetService.getDrivers(limit: 100);
      if (dRes.success && dRes.data != null) {
        drivers.assignAll(dRes.data!
            .map((d) => {
                  'id': d.id.toString(),
                  'label': d.phone.isNotEmpty ? '${d.name} (${d.phone})' : d.name,
                  'name': d.name,
                  'phone': d.phone,
                  'assigned_bus_id': d.assignedBusId?.toString(),
                  'assigned_vehicle_reg': d.assignedVehicleReg,
                })
            .toList());
      }
    } catch (_) {} finally {
      isLoadingResources.value = false;
    }
  }

  /// Navigation Helpers (matching Admin Panel flow)
  void openSchedulePage() async {
    final result = await Get.toNamed(Routes.FLEET_SCHEDULE_SLOT);
    if (result == true) {
      loadSlots();
    }
  }

  void openEditPage(VehicleSlotModel slot) async {
    final result = await Get.toNamed(
      Routes.FLEET_SCHEDULE_SLOT,
      arguments: {'slotId': slot.id, 'slot': slot},
    );
    if (result == true) {
      loadSlots();
    }
  }

  void openDetailsPage(VehicleSlotModel slot) async {
    final result = await Get.toNamed(
      Routes.FLEET_VEHICLE_SLOT_DETAILS,
      arguments: {'id': slot.id, 'slot': slot},
    );
    if (result == true) {
      loadSlots();
    }
  }

  /// Toggle Active / Paused status
  Future<void> toggleStatus(VehicleSlotModel slot) async {
    final newStatus = slot.status == 'active' ? 'paused' : 'active';
    try {
      final res = await _fleetService.updateVehicleSlot(
        slot.id,
        {'status': newStatus},
      );
      if (res.success) {
        Get.snackbar(
          'status_updated'.tr,
          newStatus == 'active'
              ? 'slot_marked_active'.tr
              : 'slot_paused_success'.tr,
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.2),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
        await loadSlots();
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
    }
  }

  /// Confirm and Delete Slot (DELETE /api/v1/vehicle-slots/:id)
  void confirmDeleteSlot(VehicleSlotModel slot) {
    final p = FleetOpPalette.current;
    Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
        title: Text(
          'delete_slot'.tr,
          style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'delete_slot_confirm_msg'.trParams({
            'name': slot.slotName.isNotEmpty ? slot.slotName : slot.slotCode,
          }),
          style: TextStyle(color: p.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, style: TextStyle(color: p.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              deleteSlot(slot.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              'delete'.tr,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> deleteSlot(String id) async {
    try {
      final res = await _fleetService.deleteVehicleSlot(id);
      if (res.success) {
        Get.snackbar(
          'deleted'.tr,
          'slot_removed_msg'.tr,
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.2),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
        await loadSlots();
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
    }
  }
}
