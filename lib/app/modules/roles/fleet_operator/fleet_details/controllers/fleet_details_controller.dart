import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/fleet_models.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/fleet_list/controllers/fleet_list_controller.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/routes/app_routes.dart';

class FleetDetailsController extends GetxController {
  final RxString fleetId = ''.obs;
  final Rxn<FleetDetailModel> fleet = Rxn<FleetDetailModel>();
  final RxList<VehicleItemModel> assignedVehicles = <VehicleItemModel>[].obs;

  final RxBool isLoading = true.obs;
  final RxBool isLoadingVehicles = false.obs;
  final RxBool isUpdatingStatus = false.obs;

  // Active Tab: 'overview' | 'vehicles' | 'activity'
  final RxString activeTab = 'overview'.obs;

  // Role permissions
  final RxBool isPlatformAdmin = false.obs;

  // Track if any modification occurred to reload list on back
  bool hasChanges = false;

  @override
  void onInit() {
    super.onInit();
    _checkRole();
    _parseArguments();
  }

  void _checkRole() {
    if (Get.isRegistered<StorageService>()) {
      final user = StorageService.to.getUser();
      if (user != null) {
        final roleStr = (user.role ?? user.displayRole).toUpperCase();
        if (roleStr.contains('SUPER-ADMIN') || roleStr.contains('ADMIN') || roleStr.contains('ROOT')) {
          isPlatformAdmin.value = true;
        }
      }
    }
  }

  void _parseArguments() {
    final args = Get.arguments;
    if (args == null) {
      // Default fallback
      fleetId.value = 'FLT20240521001';
      fleet.value = FleetDetailModel(
        id: 'FLT20240521001',
        name: 'city_bus_fleet_default'.tr,
        status: 'active',
        assignedBuses: 24,
        activeDriversCount: 31,
      );
      isLoading.value = false;
      return;
    }

    if (args is Fleet) {
      fleetId.value = args.id;
      // Optimistic initial view while fetching latest from API
      fleet.value = FleetDetailModel(
        id: args.id,
        name: args.name,
        status: args.status.toLowerCase(),
        assignedBuses: args.vehiclesCount,
        activeDriversCount: args.driversCount,
      );
    } else if (args is FleetItemModel) {
      fleetId.value = args.id;
      fleet.value = FleetDetailModel(
        id: args.id,
        name: args.name,
        description: args.description,
        status: args.status.toLowerCase(),
        assignedBuses: args.vehicleCount,
        activeDriversCount: args.driverCount,
        depotName: args.depotName ?? 'central_base_depot'.tr,
      );
    } else if (args is FleetDetailModel) {
      fleetId.value = args.id;
      fleet.value = args;
    } else if (args is Map) {
      fleetId.value = (args['id'] ?? '').toString();
    } else if (args is String) {
      fleetId.value = args;
    }

    if (fleetId.value.isNotEmpty) {
      loadFleetDetails();
      loadAssignedVehicles();
    } else {
      isLoading.value = false;
    }
  }

  Future<void> loadFleetDetails() async {
    if (fleet.value == null) {
      isLoading.value = true;
    }
    try {
      final res = await FleetService.to.getFleet(fleetId.value);
      if (res.success && res.data != null) {
        final data = res.data is Map ? Map<String, dynamic>.from(res.data as Map) : <String, dynamic>{};
        fleet.value = FleetDetailModel.fromJson(data);
      }
    } catch (e) {
      debugPrint('Error loading fleet details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadAssignedVehicles() async {
    isLoadingVehicles.value = true;
    try {
      final res = await FleetService.to.getVehicles(limit: 50);
      if (res.success && res.data != null) {
        final currentFleetName = fleet.value?.name.trim().toLowerCase() ?? '';
        final currentId = fleetId.value.trim().toLowerCase();

        final filtered = res.data!.where((v) {
          final vFleetName = (v.fleetName ?? '').trim().toLowerCase();
          final matchesName = currentFleetName.isNotEmpty && vFleetName == currentFleetName;
          final matchesFleetId = v.fleetId != null && v.fleetId.toString().trim().toLowerCase() == currentId;
          return matchesName || matchesFleetId;
        }).toList();

        assignedVehicles.assignAll(filtered);
      }
    } catch (e) {
      debugPrint('Error loading vehicles: $e');
    } finally {
      isLoadingVehicles.value = false;
    }
  }

  void switchTab(String tabKey) {
    activeTab.value = tabKey;
  }

  Future<void> toggleStatus(String newStatus) async {
    if (fleet.value == null) return;
    isUpdatingStatus.value = true;
    try {
      final res = await FleetService.to.updateFleetStatus(fleetId.value, newStatus);
      if (res.success) {
        hasChanges = true;
        Get.snackbar(
          'status_updated'.tr,
          'fleet_op_set_status'.trParams({'status': newStatus.toUpperCase()}),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        await loadFleetDetails();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_update_fleet_status'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        '${'could_not_update_status'.tr}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isUpdatingStatus.value = false;
    }
  }

  Future<void> approveFleet() async {
    if (fleet.value == null) return;
    isUpdatingStatus.value = true;
    try {
      final res = await FleetService.to.approveFleet(fleetId.value);
      if (res.success) {
        hasChanges = true;
        Get.snackbar(
          'status_updated'.tr,
          'fleet_op_approved_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        await loadFleetDetails();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_approve_fleet'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        '${'could_not_approve_fleet'.tr}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isUpdatingStatus.value = false;
    }
  }

  Future<void> rejectFleet(String reason) async {
    if (fleet.value == null) return;
    isUpdatingStatus.value = true;
    try {
      final res = await FleetService.to.rejectFleet(fleetId.value, reason);
      if (res.success) {
        hasChanges = true;
        Get.snackbar(
          'status_updated'.tr,
          'fleet_op_rejected_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
        await loadFleetDetails();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_reject_fleet'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        '${'could_not_reject_fleet'.tr}: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isUpdatingStatus.value = false;
    }
  }

  void showRejectDialog(BuildContext context) {
    final p = FleetOpPalette.current;
    final reasonController = TextEditingController(text: 'requirements_not_fulfilled'.tr);

    Get.dialog(
      Dialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: p.red, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'reject_fleet_title'.tr,
                    style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'enter_rejection_reason'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: reasonController,
                maxLines: 3,
                style: TextStyle(color: p.textPrimary, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'enter_reason_hint'.tr,
                  hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                  filled: true,
                  fillColor: p.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: p.inputBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: p.inputBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: p.red),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      final reason = reasonController.text.trim();
                      if (reason.isEmpty) return;
                      Get.back();
                      rejectFleet(reason);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: p.red,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text('confirm_reject'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> goToEditFleet() async {
    final currentFleet = fleet.value;
    final result = await Get.toNamed(
      Routes.ADD_FLEET,
      arguments: currentFleet ?? {'id': fleetId.value},
    );
    if (result == true) {
      hasChanges = true;
      await loadFleetDetails();
      await loadAssignedVehicles();
    }
  }

  Future<void> goToAddVehicle() async {
    final res = await Get.toNamed(Routes.ADD_VEHICLE, arguments: {
      'fleet_id': fleetId.value,
      'fleet_name': fleet.value?.name,
    });
    if (res == true) {
      loadFleetDetails();
    }
  }

  void goToAddDriver() {
    Get.toNamed(Routes.ADD_DRIVER);
  }

  void goToAssignGps() {
    Get.toNamed(Routes.ASSIGN_GPS);
  }

  void backToFleetList() {
    Get.back(result: hasChanges);
  }
}
