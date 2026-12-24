import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/models/gps_device_model.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../routes/app_routes.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';

class GpsDetailsController extends GetxController {
  final Rxn<GpsDeviceModel> device = Rxn<GpsDeviceModel>();
  final RxBool isLoading = true.obs;
  late final String deviceId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      deviceId = args['id']?.toString() ?? '';
      if (args['device'] is GpsDeviceModel) {
        device.value = args['device'] as GpsDeviceModel;
      }
    } else if (args != null) {
      deviceId = args.toString();
    } else {
      deviceId = '';
    }

    if (deviceId.isNotEmpty) {
      fetchDeviceDetails();
    } else {
      isLoading.value = false;
    }
  }

  Future<void> fetchDeviceDetails() async {
    isLoading.value = true;
    try {
      final res = await FleetService.to.getGpsDevice(deviceId);
      if (res.success && res.data != null) {
        device.value = res.data;
      } else if (device.value == null) {
        Get.snackbar(
          'error'.tr,
          res.displayErrorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      if (device.value == null) {
        Get.snackbar(
          'error'.tr,
          'failed_load_edge_spec'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Unlink Edge Device & GPS from vehicle (matching GpsDeviceDetailsPage.jsx handleUnassign)
  Future<void> handleUnassign() async {
    final d = device.value;
    final busLabel = d?.vehicle?.busNumber.isNotEmpty == true
        ? d!.vehicle!.busNumber
        : (d?.vehicleId != null
            ? '${'bus_hash_prefix'.tr}${d!.vehicleId}'
            : 'vehicle_word'.tr);
    final boxLabel = d?.displayCode ?? '${'edge_unit_prefix'.tr}$deviceId';

    final p = FleetOpPalette.current;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
        title: Text(
          'unlink_edge_device'.tr,
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'unlink_edge_confirm_msg'.trParams({
            'box': boxLabel,
            'bus': busLabel,
          }),
          style: TextStyle(color: p.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'cancel'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade700,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Get.back(result: true),
            child: Text(
              'unassign_btn'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final res = await FleetService.to.assignGpsVehicle(deviceId, null);
        if (res.success) {
          Get.snackbar(
            'success'.tr,
            'edge_unlinked_success'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
          fetchDeviceDetails();
        } else {
          Get.snackbar(
            'error'.tr,
            res.message ?? 'edge_unlink_failed'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        Get.snackbar(
          'error'.tr,
          '${'edge_unlink_failed'.tr}: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    }
  }

  /// Delete Edge Device record (if unassigned, matching GpsDeviceDetailsPage.jsx handleDelete)
  Future<void> handleDelete() async {
    final d = device.value;
    if (d?.isAssigned == true) {
      Get.snackbar(
        'action_prohibited'.tr,
        'cannot_delete_assigned_edge'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.shade700,
        colorText: Colors.white,
      );
      return;
    }

    final boxLabel = d?.displayCode ?? deviceId;
    final p = FleetOpPalette.current;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
        title: Text(
          'delete'.tr,
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'delete_edge_confirm_msg'.trParams({'box': boxLabel}),
          style: TextStyle(color: p.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'cancel'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Get.back(result: true),
            child: Text(
              'delete'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final res = await FleetService.to.deleteGpsDevice(deviceId);
        if (res.success) {
          Get.back(result: true);
          Get.snackbar(
            'success'.tr,
            'edge_deleted_success'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
          );
        } else {
          Get.snackbar(
            'error'.tr,
            res.message ?? 'edge_delete_failed'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        Get.snackbar(
          'error'.tr,
          '${'edge_delete_failed'.tr}: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    }
  }

  void goToAssign() async {
    final result = await Get.toNamed(
      Routes.ASSIGN_GPS,
      arguments: {'id': deviceId, 'gpsDevice': device.value},
    );
    if (result != null) {
      fetchDeviceDetails();
    }
  }

  void goToVehicleDetails() {
    final vId = device.value?.vehicleId;
    if (vId != null && vId.toString().isNotEmpty) {
      Get.toNamed(Routes.VEHICLE_DETAILS, arguments: {'id': vId.toString()});
    }
  }
}
