import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class TripReportController extends GetxController {
  late String tripId;
  late String vehicleName;
  late String driverName;
  late String date;

  final RxBool isExporting = false.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      tripId = args['tripId']?.toString() ?? 'TRIP-20260805-001';
      vehicleName = args['vehicleName']?.toString() ?? 'sample_bus_reg_no'.tr;
      driverName = args['driverName']?.toString() ?? 'sample_driver_name'.tr;
      date = args['date']?.toString() ?? 'sample_trip_date'.tr;
    } else {
      tripId = 'TRIP-20260805-001';
      vehicleName = 'sample_bus_reg_no'.tr;
      driverName = 'sample_driver_name'.tr;
      date = 'sample_trip_date'.tr;
    }
  }

  void copyTripId() {
    Clipboard.setData(ClipboardData(text: tripId));
    Get.snackbar(
      'success'.tr,
      'trip_id_copied_msg'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF6366F1),
      colorText: Colors.white,
    );
  }

  Future<void> exportPdf() async {
    await downloadReport();
  }

  void shareReport() {
    Clipboard.setData(ClipboardData(text: 'trip_report_share_msg'.trParams({
      'id': tripId,
      'vehicle': vehicleName,
      'driver': driverName,
      'date': date,
    })));
    Get.snackbar(
      'share_report_btn'.tr,
      'trip_report_manifest_copied'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF6366F1),
      colorText: Colors.white,
    );
  }

  Future<void> downloadReport() async {
    if (isExporting.value) return;
    isExporting.value = true;
    try {
      final pdfContent = '''%PDF-1.4
%=======================================================
% ${'fleet_pdf_manifest_header'.tr}
%=======================================================
${'trip_id_label'.tr.toUpperCase()}: $tripId
${'date'.tr.toUpperCase()}: $date
${'status_label'.tr.toUpperCase()}: ${'completed'.tr.toUpperCase()}
${'vehicle_label'.tr.toUpperCase()}: $vehicleName
${'fleet_pdf_assigned_driver'.tr}: $driverName
${'fleet_pdf_platform_label'.tr}: ${'fleet_pdf_platform_val'.tr}
-------------------------------------------------------
''';

      final cleanTripId = tripId.replaceAll(RegExp(r'[^\w\-]'), '_');
      final fileName = 'TRIP_REPORT_$cleanTripId.pdf';

      Directory saveDir;
      if (Platform.isAndroid) {
        final downloadDir = Directory('/storage/emulated/0/Download');
        if (await downloadDir.exists()) {
          saveDir = downloadDir;
        } else {
          saveDir = Directory.systemTemp;
        }
      } else {
        saveDir = Directory.systemTemp;
      }

      final file = File('${saveDir.path}/$fileName');
      await file.writeAsString(pdfContent, flush: true);

      Get.snackbar(
        'export_pdf_btn'.tr,
        'trip_pdf_saved_download'.trParams({'path': file.path}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF10B981),
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        mainButton: TextButton(
          onPressed: () => _openDownloadedFile(file.path),
          child: Text('open'.tr.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      );
    } catch (e) {
      Get.snackbar(
        'export_pdf_btn'.tr,
        'export_failed_err'.trParams({'error': '$e'}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isExporting.value = false;
    }
  }

  Future<void> _openDownloadedFile(String filePath) async {
    try {
      final uri = Uri.file(filePath);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        Get.snackbar(
          'open_file'.tr,
          'file_saved_at_path'.trParams({'path': filePath}),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF6366F1),
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'open_file'.tr,
        'file_saved_at_path'.trParams({'path': filePath}),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF6366F1),
        colorText: Colors.white,
      );
    }
  }
}
