import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/models/vehicle_slot_model.dart';
import 'package:vmovexa/app/data/services/auth_service.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import 'package:vmovexa/app/routes/app_routes.dart';

class VehicleSlotDetailsController extends GetxController {
  final Rxn<VehicleSlotModel> slot = Rxn<VehicleSlotModel>();
  final RxBool isLoading = true.obs;
  final RxBool togglingStatus = false.obs;
  final RxBool isDeleting = false.obs;
  final RxBool copied = false.obs;
  bool hasMutated = false;

  String slotId = '';
  Timer? _copyTimer;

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

  bool get canUpdate => can('slots.update');
  bool get canDelete => can('slots.delete');

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is VehicleSlotModel) {
      slot.value = args;
      slotId = args.id;
    } else if (args is Map) {
      slotId = (args['id'] ?? args['slotId'] ?? '').toString();
      if (args['slot'] is VehicleSlotModel) {
        slot.value = args['slot'] as VehicleSlotModel;
      }
    } else if (args is String) {
      slotId = args;
    }

    if (slotId.isNotEmpty) {
      fetchSlotDetails();
    } else {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    _copyTimer?.cancel();
    super.onClose();
  }

  Future<void> fetchSlotDetails() async {
    if (slotId.isEmpty) return;
    if (slot.value == null) isLoading.value = true;
    try {
      final res = await FleetService.to.getVehicleSlot(slotId);
      if (res.success && res.data is Map) {
        slot.value = VehicleSlotModel.fromJson(
          Map<String, dynamic>.from(res.data as Map),
        );
      } else if (slot.value == null) {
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
      if (slot.value == null) {
        Get.snackbar(
          'error'.tr,
          e.toString(),
          backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  void copySlotCode() {
    final code = slot.value?.slotCode;
    if (code == null || code.isEmpty) return;
    Clipboard.setData(ClipboardData(text: code));
    copied.value = true;
    Get.snackbar(
      'copied'.tr,
      'slot_code_copied'.tr,
      backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.2),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
    _copyTimer?.cancel();
    _copyTimer = Timer(const Duration(seconds: 2), () {
      copied.value = false;
    });
  }

  Future<void> handleToggleStatus() async {
    final s = slot.value;
    if (s == null) return;
    final isPaused = s.status.toLowerCase() == 'paused';
    final newStatus = isPaused ? 'active' : 'paused';
    togglingStatus.value = true;
    try {
      final res = await FleetService.to.updateVehicleSlot(
        s.id,
        {'status': newStatus},
      );
      if (res.success) {
        hasMutated = true;
        Get.snackbar(
          'status_updated'.tr,
          isPaused ? 'slot_marked_active'.tr : 'slot_paused_success'.tr,
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.2),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
        await fetchSlotDetails();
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
      togglingStatus.value = false;
    }
  }

  void confirmDeleteSlot() {
    final s = slot.value;
    if (s == null) return;
    final p = FleetOpPalette.current;
    Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
        title: Text(
          'delete_slot_schedule'.tr,
          style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'delete_slot_confirm_msg'.trParams({
            'name': s.slotName.isNotEmpty ? s.slotName : s.slotCode,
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
              _executeDelete(s.id);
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

  Future<void> _executeDelete(String id) async {
    isDeleting.value = true;
    try {
      final res = await FleetService.to.deleteVehicleSlot(id);
      if (res.success) {
        hasMutated = true;
        Get.snackbar(
          'deleted'.tr,
          'slot_removed_msg'.tr,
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
      isDeleting.value = false;
    }
  }

  void goToEditSchedule() async {
    final s = slot.value;
    if (s == null) return;
    final res = await Get.toNamed(
      Routes.FLEET_SCHEDULE_SLOT,
      arguments: {'slotId': s.id, 'slot': s},
    );
    if (res == true) {
      hasMutated = true;
      await fetchSlotDetails();
    }
  }

  void goToVehicleDetails() {
    final id = slot.value?.vehicleId;
    if (id == null || id.isEmpty) return;
    Get.toNamed(Routes.VEHICLE_DETAILS, arguments: {'id': id});
  }

  void goToRouteDetails() {
    final id = slot.value?.routeId;
    if (id == null || id.isEmpty) return;
    Get.toNamed(Routes.ROUTE_DETAILS, arguments: int.tryParse(id) ?? id);
  }

  void goToDriverDetails() {
    final id = slot.value?.driverId;
    if (id == null || id.isEmpty) return;
    Get.toNamed(Routes.DRIVER_DETAILS, arguments: {'id': id});
  }

  void goToDepotDetails() {
    final id = slot.value?.depotId;
    if (id == null || id.isEmpty) return;
    Get.toNamed(Routes.DEPOT_DETAILS, arguments: {'id': id});
  }

  Future<void> callDriver(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.trim());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  String shiftBadgeLabel(String shift) {
    final s = shift.toLowerCase();
    if (s.contains('morning')) return 'morning_peak_shift'.tr;
    if (s.contains('evening')) return 'evening_peak_shift'.tr;
    if (s.contains('night') || s.contains('shuttle')) return 'night_shuttle_shift'.tr;
    if (s == 'regular_day') return 'regular_day_shift'.tr;
    return shift.isNotEmpty ? shift : '—';
  }

  String statusBadgeLabel(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return 'active'.tr;
      case 'paused':
        return 'temporarily_paused'.tr;
      case 'in_transit':
      case 'running':
        return 'status_in_transit_label'.tr;
      case 'completed':
        return 'shift_completed'.tr;
      case 'inactive':
        return 'inactive_label'.tr;
      default:
        return status.isNotEmpty ? status : '—';
    }
  }
}
