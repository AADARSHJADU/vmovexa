// lib/app/modules/roles/government/emergency_details/controllers/gov_emergency_details_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/data/services/government_service.dart';
import 'package:vmovexa/app/modules/roles/government/dashboard/controllers/government_dashboard_controller.dart';
import 'package:vmovexa/app/modules/roles/government/utils/gov_palette.dart';
import 'package:vmovexa/app/routes/app_routes.dart';

class GovEmergencyDetailsController extends GetxController {
  final GovernmentService _govService = GovernmentService.to;

  final Rx<EmergencyBroadcastModel?> broadcast = Rx<EmergencyBroadcastModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isActionLoading = false.obs;
  final RxInt selectedMediaIndex = 0.obs;

  String? get broadcastId => broadcast.value?.id;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is EmergencyBroadcastModel) {
      broadcast.value = args;
      if (args.id != null) {
        fetchDetails(args.id!);
      }
    } else if (args is String && args.isNotEmpty) {
      fetchDetails(args);
    } else {
      final paramId = Get.parameters['id'];
      if (paramId != null && paramId.isNotEmpty) {
        fetchDetails(paramId);
      }
    }
  }

  Future<void> fetchDetails([String? idToFetch]) async {
    final id = idToFetch ?? broadcastId;
    if (id == null || id.isEmpty) return;

    if (broadcast.value == null) {
      isLoading.value = true;
    }
    try {
      final res = await _govService.getEmergencyBroadcastById(id);
      if (res.success && res.data != null) {
        broadcast.value = res.data;
      }
    } catch (e) {
      debugPrint('Error fetching emergency broadcast details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> handleRevoke() async {
    final current = broadcast.value;
    if (current == null || current.id == null) return;

    final p = GovPalette.current;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: p.red, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'gov_emergency.confirm_revoke_title'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            'gov_emergency.confirm_revoke_desc'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 13, height: 1.4),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('common.cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('gov_emergency.revoke_broadcast'.tr, maxLines: 1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    isActionLoading.value = true;
    try {
      final res = await _govService.revokeEmergencyBroadcast(current.id!);
      if (res.success) {
        Get.snackbar(
          'common.success'.tr,
          'gov_emergency.revoke_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        await fetchDetails(current.id!);
        _refreshDashboard();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_to_revoke'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> handleDelete() async {
    final current = broadcast.value;
    if (current == null || current.id == null) return;

    final p = GovPalette.current;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.delete_outline_rounded, color: p.red, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'gov_emergency.confirm_delete_title'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            'gov_emergency.confirm_delete_desc'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 13, height: 1.4),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('common.cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('gov_emergency.delete_broadcast'.tr, maxLines: 1, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    isActionLoading.value = true;
    try {
      final res = await _govService.deleteEmergencyBroadcast(current.id!);
      if (res.success) {
        Get.snackbar(
          'common.success'.tr,
          'gov_emergency.delete_success'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        _refreshDashboard();
        Get.back();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_to_delete'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isActionLoading.value = false;
    }
  }

  void navigateToEdit() {
    final current = broadcast.value;
    if (current == null) return;
    Get.toNamed(Routes.GOV_EDIT_EMERGENCY, arguments: current)?.then((_) {
      if (current.id != null) {
        fetchDetails(current.id!);
      }
      _refreshDashboard();
    });
  }

  void _refreshDashboard() {
    if (Get.isRegistered<GovernmentDashboardController>()) {
      Get.find<GovernmentDashboardController>().loadDashboardData(silent: true);
    }
  }

  String? extractYouTubeId(String url) {
    final regExp = RegExp(
      r'(?:youtu\.be\/|youtube\.com\/(?:embed\/|v\/|shorts\/|watch\?v=|watch\?.+&v=))([\w-]{11})',
      caseSensitive: false,
    );
    return regExp.firstMatch(url)?.group(1);
  }

  Future<void> handleOpenUrl(String url) async {
    debugPrint('[GovEmergencyDetailsController] opening url: $url');
    if (url.trim().isEmpty) return;
    try {
      final uri = Uri.parse(url.trim());
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint('[GovEmergencyDetailsController] error launching url: $e');
      Get.snackbar(
        'error'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    }
  }
}
