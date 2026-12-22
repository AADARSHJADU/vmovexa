import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/edge_device_model.dart';
import 'package:vmovexa/app/data/services/technician_service.dart';
import '../../utils/technician_l10n.dart';

class TechEdgeSetupController extends GetxController {
  final targetBoxId = 'APC3588Q26360091'.obs;
  final boxIdTextCtrl = TextEditingController(text: 'APC3588Q26360091');

  final isVerifying = false.obs;
  final isDownloading = false.obs;
  final handshakeData = Rxn<Map<String, dynamic>>();
  final lastCheckTime = ''.obs;

  final registeredDevices = <EdgeDeviceModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    boxIdTextCtrl.addListener(() {
      targetBoxId.value = boxIdTextCtrl.text.trim();
    });
    loadRegisteredDevices();
  }

  @override
  void onClose() {
    boxIdTextCtrl.dispose();
    super.onClose();
  }

  Future<void> loadRegisteredDevices() async {
    try {
      final res = await TechnicianService.to.getEdgeDevices(page: 1, limit: 100);
      if (res.success && res.data != null && res.data!.isNotEmpty) {
        registeredDevices.assignAll(res.data!);
        if (targetBoxId.value == 'APC3588Q26360091' && registeredDevices.isNotEmpty) {
          final firstBox = registeredDevices.first.boxId;
          if (firstBox.isNotEmpty) {
            targetBoxId.value = firstBox;
            boxIdTextCtrl.text = firstBox;
          }
        }
      }
    } catch (_) {}
    // Initial verification
    verifyHandshake(targetBoxId.value);
  }

  Future<void> verifyHandshake([String? boxId]) async {
    final id = (boxId != null && boxId.trim().isNotEmpty) ? boxId.trim() : targetBoxId.value.trim();
    if (id.isEmpty) {
      Get.snackbar(
        'box_id_required'.tr,
        'enter_box_id_ph'.tr,
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.25),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isVerifying.value = true;
    try {
      final res = await TechnicianService.to.getEdgeDeviceHandshake(id);
      if (res.success && res.data != null && res.data is Map) {
        final data = Map<String, dynamic>.from(res.data as Map);
        handshakeData.value = data;
      } else {
        handshakeData.value = {
          'boxId': id,
          'isRegistered': false,
          'isOnline': false,
          'lastSeen': null,
          'gps': {'locked': false, 'satellites': 0, 'speed': 0},
          'telemetry': null,
          'message': res.message ?? 'tech_device_not_reg_installer'.tr,
        };
      }

      lastCheckTime.value = TechnicianL10n.formatClock12(DateTime.now(), padHour: false, includeSeconds: true);

      final isOnline = handshakeData.value?['isOnline'] == true;
      final isReg = handshakeData.value?['isRegistered'] == true;
      if (isOnline) {
        Get.snackbar(
          'online'.tr,
          'tech_device_online_live_msg'.trParams({'id': id}),
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.25),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else if (isReg) {
        Get.snackbar(
          'registered'.tr,
          'tech_device_reg_backend_msg'.trParams({'id': id}),
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.25),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'not_registered'.tr,
          res.message ?? 'tech_device_not_reg_id_msg'.trParams({'id': id}),
          backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.25),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'handshake_failed'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.25),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isVerifying.value = false;
    }
  }

  Future<void> downloadCorePackage() async {
    if (isDownloading.value) return;
    isDownloading.value = true;
    try {
      final res = await TechnicianService.to.downloadAndSaveEdgeCorePackage();
      if (res.success && res.filePath != null) {
        Get.snackbar(
          'package_download_initiated'.tr,
          'export_report_saved_msg'.trParams({
            'file': res.fileName ?? 'vmovexa-edge-core-v1.0.zip',
            'path': res.filePath!,
          }),
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.25),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
          duration: const Duration(seconds: 4),
        );
      } else {
        Get.snackbar(
          'download_failed'.tr,
          res.errorMessage ?? 'pkg_download_failed'.tr,
          backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.25),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.25),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      isDownloading.value = false;
    }
  }

  Future<void> copyCommand(String cmd, String label) async {
    await Clipboard.setData(ClipboardData(text: cmd));
    Get.snackbar(
      'copied_to_clipboard'.tr,
      '$label: $cmd',
      backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.25),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }
}
