import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/edge_device_model.dart';
import 'package:vmovexa/app/data/services/technician_service.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../../utils/tech_palette.dart';

class EdgeDeviceDetailController extends GetxController {
  final Rxn<EdgeDeviceModel> device = Rxn<EdgeDeviceModel>();
  final RxList<Map<String, dynamic>> deviceLogs = <Map<String, dynamic>>[].obs;

  final RxBool isLoading = true.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isExporting = false.obs;
  final RxBool isLogsLoading = false.obs;
  final RxnString errorMessage = RxnString();

  String _deviceId = '';
  Timer? _detailTimer;
  Timer? _logsTimer;

  @override
  void onInit() {
    super.onInit();
    _initFromArgs();
    if (_deviceId.isNotEmpty) {
      fetchDeviceDetails();
      fetchDeviceLogs();
      _detailTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => fetchDeviceDetails(silent: true),
      );
      _logsTimer = Timer.periodic(
        const Duration(seconds: 15),
        (_) => fetchDeviceLogs(silent: true),
      );
    } else {
      isLoading.value = false;
      errorMessage.value = 'device_not_found'.tr;
    }
  }

  @override
  void onClose() {
    _detailTimer?.cancel();
    _logsTimer?.cancel();
    super.onClose();
  }

  void _initFromArgs() {
    final args = Get.arguments;
    if (args is EdgeDeviceModel) {
      device.value = args;
      _deviceId = args.idStr;
    } else if (args is Map) {
      if (args['device'] is EdgeDeviceModel) {
        final d = args['device'] as EdgeDeviceModel;
        device.value = d;
        _deviceId = d.idStr;
      } else if (args['id'] != null) {
        _deviceId = args['id'].toString();
      }
    } else if (args is String && args.isNotEmpty) {
      _deviceId = args;
    } else if (Get.parameters['id'] != null && Get.parameters['id']!.isNotEmpty) {
      _deviceId = Get.parameters['id']!;
    }
  }

  Future<void> fetchDeviceDetails({bool silent = false}) async {
    if (_deviceId.isEmpty) return;
    if (!silent && device.value == null) {
      isLoading.value = true;
    } else if (silent) {
      isRefreshing.value = true;
    }
    if (!silent) errorMessage.value = null;

    try {
      final res = await TechnicianService.to.getEdgeDevice(_deviceId);
      if (res.success && res.data != null) {
        device.value = res.data;
        errorMessage.value = null;
      } else if (!silent && device.value == null) {
        errorMessage.value = res.displayErrorMessage;
      }
    } catch (e) {
      if (!silent && device.value == null) {
        errorMessage.value = e.toString();
      }
    } finally {
      if (!silent) isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> fetchDeviceLogs({bool silent = false}) async {
    if (_deviceId.isEmpty) return;
    if (!silent) isLogsLoading.value = true;
    try {
      final res = await TechnicianService.to.getEdgeDeviceReportLogs(_deviceId, limit: 100);
      if (res.success && res.data != null) {
        deviceLogs.assignAll(res.data!);
      }
    } catch (_) {
    } finally {
      if (!silent) isLogsLoading.value = false;
    }
  }

  Future<void> onRefresh() async {
    await Future.wait([
      fetchDeviceDetails(silent: true),
      fetchDeviceLogs(),
    ]);
  }

  Future<void> handleExportReport() async {
    final dev = device.value;
    if (dev == null || isExporting.value) return;
    isExporting.value = true;
    try {
      final res = await TechnicianService.to.exportAndSaveEdgeDeviceReport(
        deviceId: dev.idStr,
        boxId: dev.boxId,
      );
      if (res.success && res.filePath != null) {
        await fetchDeviceLogs(silent: true);
        Get.snackbar(
          'export_excel_btn'.tr,
          'export_report_saved_msg'.trParams({
            'file': res.fileName ?? '',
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
          'error'.tr,
          res.errorMessage ?? 'export_report_failed_msg'.tr,
          backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.25),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
      }
    } finally {
      isExporting.value = false;
    }
  }

  Future<void> handleToggleActive() async {
    final dev = device.value;
    if (dev == null) return;
    final nextStatus = !dev.isActive;
    try {
      final res = await TechnicianService.to.toggleEdgeDevice(dev.idStr, nextStatus);
      if (res.success) {
        await fetchDeviceDetails(silent: true);
        Get.snackbar(
          nextStatus ? 'device_activated'.tr : 'device_deactivated'.tr,
          'tech_device_toggle_status_msg'.trParams({
            'id': dev.boxId,
            'status': nextStatus ? 'active'.tr : 'inactive'.tr,
          }),
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.25),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
      } else {
        Get.snackbar(
          'toggle_failed'.tr,
          res.displayErrorMessage,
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
    }
  }

  Future<void> handleReboot(BuildContext context) async {
    final dev = device.value;
    if (dev == null) return;
    final p = context.tech;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'reboot_edge_device'.tr,
          style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '${'reboot_confirm_msg'.tr} (${dev.boxId})',
          style: TextStyle(color: p.textBody, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('cancel'.tr, style: TextStyle(color: p.textMuted)),
          ),
          InkWell(
            onTap: () => Navigator.pop(ctx, true),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'reboot_now'.tr,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final res = await TechnicianService.to.rebootEdgeDevice(dev.idStr);
      await fetchDeviceDetails(silent: true);
      Get.snackbar(
        'reboot_dispatched'.tr,
        res.message?.isNotEmpty == true ? res.message! : 'tech_mqtt_reboot_sent_msg'.trParams({'id': dev.boxId}),
        backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.25),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'reboot_error'.tr,
        e.toString(),
        backgroundColor: const Color(0xFFEF4444).withValues(alpha: 0.25),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  void handleEdit() {
    final dev = device.value;
    if (dev == null) return;
    Get.toNamed(Routes.REGISTER_DISPLAY_DEVICE, arguments: dev)?.then((_) {
      fetchDeviceDetails(silent: true);
    });
  }

  Future<void> handleDelete(BuildContext context) async {
    final dev = device.value;
    if (dev == null) return;
    final p = context.tech;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'delete_edge_device'.tr,
          style: TextStyle(color: p.redText, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '${'delete_device_confirm_msg'.tr} (${dev.boxId})',
          style: TextStyle(color: p.textBody, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('cancel'.tr, style: TextStyle(color: p.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('delete'.tr),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final res = await TechnicianService.to.deleteEdgeDevice(dev.idStr);
      if (res.success) {
        Get.back(result: true);
        Get.snackbar(
          'device_deleted'.tr,
          'tech_edge_device_removed_msg'.trParams({'id': dev.boxId}),
          backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.25),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
      } else {
        Get.snackbar(
          'delete_failed'.tr,
          res.displayErrorMessage,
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
    }
  }
}
