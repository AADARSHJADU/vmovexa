import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../data/constants/api_constants.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../data/services/auth_service.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../routes/app_routes.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';

class DriverDetailsController extends GetxController {
  final Rxn<DriverItemModel> driver = Rxn<DriverItemModel>();
  final RxBool isLoading = false.obs;
  final RxBool isActionLoading = false.obs;
  final RxBool isVerifying = false.obs;
  final RxBool isApproving = false.obs;
  final RxBool isRejecting = false.obs;
  String driverId = '';

  // Admin-panel aligned RBAC permission helpers
  bool can(String rel) {
    final user = Get.isRegistered<AuthService>() ? AuthService.to.currentUser : null;
    if (user == null) return false;
    final perms = user.permissions;
    final roleUpper = (user.role ?? '').toUpperCase();
    if (perms.isEmpty) {
      if (rel == 'drivers.approve') {
        return roleUpper.contains('ADMIN') ||
            roleUpper.contains('SUPER') ||
            roleUpper.contains('TENANT');
      }
      return true;
    }
    if (perms.contains('*')) return true;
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

  bool get canView => can('drivers.view');
  bool get canUpdate => can('drivers.update');
  bool get canDelete => can('drivers.delete');
  bool get canApprove => can('drivers.approve');

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is DriverItemModel) {
      driver.value = args;
      driverId = args.id;
      loadDriverDetails(driverId);
    } else if (args is Map) {
      driverId = (args['id'] ?? args['driverId'] ?? '').toString();
      if (args['driver'] is DriverItemModel) {
        driver.value = args['driver'] as DriverItemModel;
      }
      if (driverId.isNotEmpty) {
        loadDriverDetails(driverId);
      }
    } else if (args is String && args.isNotEmpty) {
      driverId = args;
      loadDriverDetails(driverId);
    }
  }

  Future<void> loadDriverDetails(String id) async {
    if (!canView || id.isEmpty) return;
    isLoading.value = true;
    try {
      final res = await FleetService.to.getDriver(id);
      if (res.success && res.data != null) {
        final raw = res.data;
        if (raw is DriverItemModel) {
          driver.value = raw;
        } else if (raw is Map) {
          final map = Map<String, dynamic>.from(raw);
          final inner = map['driver'] is Map
              ? Map<String, dynamic>.from(map['driver'] as Map)
              : (map['data'] is Map ? Map<String, dynamic>.from(map['data'] as Map) : map);
          driver.value = DriverItemModel.fromJson(inner);
        }
      } else {
        // Fallback: search in list (matches AdminDriverDetailsPage.jsx)
        final listRes = await FleetService.to.getDrivers(limit: 100);
        if (listRes.success && listRes.data != null) {
          final found = listRes.data!.firstWhereOrNull((d) => d.id == id);
          if (found != null) {
            driver.value = found;
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading driver details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleDutyStatus(String newStatus) async {
    if (driverId.isEmpty) return;
    isActionLoading.value = true;
    try {
      final res = await FleetService.to.updateDriverStatus(driverId, newStatus);
      if (res.success) {
        Get.snackbar(
          'status_updated'.tr,
          '${'driver_duty_status_updated_msg'.tr} ${newStatus.toUpperCase()}',
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await loadDriverDetails(driverId);
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_update_duty_status'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isActionLoading.value = false;
    }
  }

  /// Step 1 of Admin Approval: Verify KYC documents
  Future<void> verifyDriverDocs() async {
    if (driverId.isEmpty) return;
    isVerifying.value = true;
    isActionLoading.value = true;
    try {
      final res = await FleetService.to.verifyDriverDocuments(driverId);
      if (res.success) {
        Get.snackbar(
          'kyc_verified'.tr,
          'driver_kyc_verified_ready_msg'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await loadDriverDetails(driverId);
      } else {
        Get.snackbar(
          'verification_failed'.tr,
          res.message ?? 'failed_verify_driver_kyc'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isVerifying.value = false;
      isActionLoading.value = false;
    }
  }

  /// Step 2 of Admin Approval: Approve Driver (requires documents_verified)
  Future<void> approveDriver() async {
    final d = driver.value;
    if (d == null || driverId.isEmpty) return;
    if (!d.documentsVerified) {
      Get.snackbar(
        'error'.tr,
        'driver_docs_must_be_verified_msg'.tr,
        backgroundColor: const Color(0xFFF59E0B),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    isApproving.value = true;
    isActionLoading.value = true;
    try {
      final res = await FleetService.to.approveDriver(driverId);
      if (res.success) {
        Get.snackbar(
          'success'.tr,
          '${d.name}: ${'driver_approved_available_msg'.tr}',
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await loadDriverDetails(driverId);
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_approve_driver_msg'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isApproving.value = false;
      isActionLoading.value = false;
    }
  }

  /// Reject Driver Modal matching AdminDriverDetailsPage.jsx
  Future<void> openRejectDialog() async {
    final d = driver.value;
    if (d == null || driverId.isEmpty) return;
    final reasonCtrl = TextEditingController(text: 'driver_kyc_incomplete_default'.tr);
    final p = FleetOpPalette.current;

    await Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: p.border),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: p.rose.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.rose.withValues(alpha: 0.35)),
              ),
              child: Icon(Icons.close_rounded, color: p.rose, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'reject_driver_btn'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${'rejection_reason_for_label'.tr} ${d.name}:',
                style: TextStyle(color: p.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: reasonCtrl,
                maxLines: 3,
                autofocus: true,
                style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                decoration: InputDecoration(
                  hintText: 'enter_reason_hint'.tr,
                  hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
                  filled: true,
                  fillColor: p.inputBg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: p.inputBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: p.inputBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: p.rose),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, style: TextStyle(color: p.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final reason = reasonCtrl.text.trim();
              if (reason.isEmpty) {
                Get.snackbar(
                  'error'.tr,
                  'rejection_reason_required'.tr,
                  backgroundColor: Colors.redAccent,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              Get.back();
              await _executeRejectDriver(reason);
            },
            child: Text(
              'confirm_reject'.tr,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _executeRejectDriver(String reason) async {
    isRejecting.value = true;
    isActionLoading.value = true;
    try {
      final res = await FleetService.to.rejectDriver(driverId, reason);
      if (res.success) {
        Get.snackbar(
          'reject_driver_btn'.tr,
          'driver_kyc_rejected_msg'.tr,
          backgroundColor: const Color(0xFFF43F5E),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
        await loadDriverDetails(driverId);
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_reject_driver_msg'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isRejecting.value = false;
      isActionLoading.value = false;
    }
  }

  void confirmDeleteDriver() {
    final d = driver.value;
    final name = d?.name ?? 'this_driver_fallback'.tr;
    final p = FleetOpPalette.current;
    Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
        title: Text(
          'delete_driver_profile'.tr,
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text(
          '${'confirm_terminate_driver_prefix'.tr} $name ${'confirm_terminate_driver_suffix'.tr}',
          style: TextStyle(color: p.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await _executeDeleteDriver();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('delete_driver'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _executeDeleteDriver() async {
    if (driverId.isEmpty) return;
    isActionLoading.value = true;
    try {
      final res = await FleetService.to.deleteDriver(driverId);
      if (res.success) {
        Get.back(result: true);
        Get.snackbar(
          'status_updated'.tr,
          'driver_deleted_roster_msg'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'could_not_delete_driver_msg'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isActionLoading.value = false;
    }
  }

  Future<void> goToEditDriver() async {
    if (driver.value == null) return;
    final result = await Get.toNamed(Routes.ADD_DRIVER, arguments: driver.value);
    if (result == true) {
      await loadDriverDetails(driverId);
    }
  }

  Future<void> openGoogleMaps(double lat, double lng) async {
    final uri = Uri.parse('https://www.google.com/maps?q=$lat,$lng');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> openDocumentUrl(String rawUrl) async {
    final fullUrl = ApiConstants.resolveFileUrl(rawUrl);
    if (fullUrl.isEmpty) return;
    final uri = Uri.tryParse(fullUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
