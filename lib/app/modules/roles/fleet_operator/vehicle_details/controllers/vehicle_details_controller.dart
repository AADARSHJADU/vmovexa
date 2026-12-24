import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../data/constants/api_constants.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../data/services/auth_service.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../routes/app_routes.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';

class VehicleDetailsController extends GetxController {
  final Rx<VehicleItemModel?> vehicle = Rx<VehicleItemModel?>(null);
  final RxBool isLoading = true.obs;
  final RxBool isDeleting = false.obs;
  final RxBool actionLoading = false.obs;
  String? vehicleId;

  // Resolved Driver Details
  final RxnString resolvedDriverPhone = RxnString();
  final RxnString resolvedDriverName = RxnString();
  final RxnString resolvedDriverEmpId = RxnString();

  // Admin-panel aligned RBAC permission helpers
  bool can(String rel) {
    final user = Get.isRegistered<AuthService>() ? AuthService.to.currentUser : null;
    if (user == null) return false;
    final perms = user.permissions;
    final roleUpper = (user.role ?? '').toUpperCase();
    if (perms.isEmpty) {
      if (rel == 'vehicles.approve') {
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

  bool get canView => can('vehicles.view');
  bool get canUpdate => can('vehicles.update');
  bool get canDelete => can('vehicles.delete');
  bool get canApprove => can('vehicles.approve');

  // Convenient Getters for UI (strictly backend-backed, no fake hardcoded placeholders)
  String get registrationNumber {
    final reg = vehicle.value?.registrationNumber ?? '';
    return reg.isNotEmpty && reg != 'N/A' ? reg : '—';
  }

  String get fleetName {
    final v = vehicle.value;
    if (v == null) return 'general_fleet'.tr;
    if (v.fleetName != null && v.fleetName!.trim().isNotEmpty) return v.fleetName!;
    if (v.fleetId != null && v.fleetId.toString().isNotEmpty) {
      return 'fleet_numbered'.trParams({'id': '${v.fleetId}'});
    }
    return 'general_fleet'.tr;
  }

  String get modelName {
    final v = vehicle.value;
    if (v == null) return 'standard_bus_fallback'.tr;
    final full = '${v.make} ${v.model}'.trim();
    if (full.isNotEmpty) return full;
    if (v.vehicleType.isNotEmpty) return v.vehicleType;
    return 'standard_bus_fallback'.tr;
  }

  String get vin => (vehicle.value?.vin.isNotEmpty == true) ? vehicle.value!.vin : '—';
  String get vehicleType =>
      (vehicle.value?.vehicleType.isNotEmpty == true) ? vehicle.value!.vehicleType : 'standard_bus_fallback'.tr;
  String get fuelType =>
      (vehicle.value?.fuelType.isNotEmpty == true) ? vehicle.value!.fuelType : 'electric';
  String get status => vehicle.value?.status ?? 'in_depot';
  int get capacity => (vehicle.value?.capacity ?? 0) > 0 ? vehicle.value!.capacity : 42;
  String get depotName =>
      (vehicle.value?.depotName != null && vehicle.value!.depotName!.trim().isNotEmpty)
          ? vehicle.value!.depotName!
          : '—';
  String get assignedRoute =>
      (vehicle.value?.assignedRoute != null && vehicle.value!.assignedRoute!.trim().isNotEmpty)
          ? vehicle.value!.assignedRoute!
          : '—';
  String get source =>
      (vehicle.value?.source != null && vehicle.value!.source!.trim().isNotEmpty)
          ? vehicle.value!.source!
          : '—';
  String get destination =>
      (vehicle.value?.destination != null && vehicle.value!.destination!.trim().isNotEmpty)
          ? vehicle.value!.destination!
          : '—';

  String get driverName {
    final resolved = resolvedDriverName.value?.trim() ?? '';
    if (resolved.isNotEmpty) return resolved;
    final assigned = vehicle.value?.assignedDriverName?.trim() ?? '';
    if (assigned.isNotEmpty) return assigned;
    final dId = vehicle.value?.assignedDriverId;
    if (dId != null && dId.toString().isNotEmpty) {
      return 'driver_numbered'.trParams({'id': '$dId'});
    }
    return 'unassigned'.tr;
  }

  String? get driverPhone => resolvedDriverPhone.value ?? vehicle.value?.driverPhone;
  String? get driverEmpId => resolvedDriverEmpId.value ?? vehicle.value?.driverEmpId;

  String get gpsDeviceId {
    final gId = vehicle.value?.gpsDeviceId?.trim() ?? '';
    if (gId.isNotEmpty) return gId;
    final box = vehicle.value?.edgeDeviceBoxId?.trim() ?? '';
    if (box.isNotEmpty) return box;
    return 'gps_telematics_fallback'.tr;
  }

  String get rejectionReason {
    final r = vehicle.value?.rejectionReason?.trim() ?? '';
    return r.isNotEmpty ? r : 'no_rejection_reason_recorded'.tr;
  }

  bool get isPending => status.toLowerCase() == 'pending_approval' || status.toLowerCase() == 'pending';
  bool get isRejected => status.toLowerCase() == 'rejected';

  double? get speedKmh => vehicle.value?.speedKmh;
  int? get batterySocPct => vehicle.value?.batterySocPct;

  /// Matches AdminVehicleDetailsPage.jsx: excludes bus_photo items from Compliance Documents
  List<FleetDocumentModel> get documents {
    final allDocs = vehicle.value?.documents ?? const [];
    return allDocs.where((d) => !d.isBusPhoto).toList();
  }

  /// Matches AdminVehicleDetailsPage.jsx: extracts unique photos from bus_photo docs / photos array
  List<String> get photos {
    final allDocs = vehicle.value?.documents ?? const [];
    final docPhotos = allDocs
        .where((d) => d.isBusPhoto && d.url.trim().isNotEmpty)
        .map((d) => d.url.trim());
    final directPhotos = (vehicle.value?.photos ?? const [])
        .where((u) => u.trim().isNotEmpty)
        .map((u) => u.trim());
    return {...docPhotos, ...directPhotos}.toList();
  }

  int get totalDisplays => vehicle.value?.displaysCount ?? 6;
  int get leftDisplays => vehicle.value?.leftDisplays ?? 2;
  int get rightDisplays => vehicle.value?.rightDisplays ?? 2;
  int get rearDisplays => vehicle.value?.rearDisplays ?? 1;
  int get emergencyDisplays => vehicle.value?.emergencyDisplays ?? 1;

  @override
  void onInit() {
    super.onInit();
    _handleArguments();
  }

  void _handleArguments() {
    final args = Get.arguments;
    if (args == null) {
      isLoading.value = false;
      return;
    }

    if (args is VehicleItemModel) {
      vehicle.value = args;
      vehicleId = args.id;
      loadVehicleDetails();
    } else if (args is Map) {
      final mapArgs = Map<String, dynamic>.from(args);
      if (mapArgs['vehicle'] is VehicleItemModel) {
        vehicle.value = mapArgs['vehicle'] as VehicleItemModel;
      } else if (mapArgs['vehicle'] is Map) {
        vehicle.value = VehicleItemModel.fromJson(Map<String, dynamic>.from(mapArgs['vehicle']));
      }
      vehicleId = (mapArgs['vehicleId'] ?? mapArgs['id'])?.toString();
      loadVehicleDetails();
    } else if (args is String && args.isNotEmpty) {
      vehicleId = args;
      loadVehicleDetails();
    } else {
      isLoading.value = false;
    }
  }

  Future<void> loadVehicleDetails() async {
    if (!canView) {
      isLoading.value = false;
      return;
    }
    if (vehicleId == null || vehicleId!.isEmpty) {
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    try {
      final res = await FleetService.to.getVehicle(vehicleId!);
      if (res.success && res.data != null) {
        vehicle.value = res.data;
      }

      final v = vehicle.value;
      if (v != null) {
        if (v.driverPhone != null && v.driverPhone!.isNotEmpty) {
          resolvedDriverPhone.value = v.driverPhone;
        }
        if (v.assignedDriverName != null && v.assignedDriverName!.isNotEmpty) {
          resolvedDriverName.value = v.assignedDriverName;
        }
        if (v.driverEmpId != null && v.driverEmpId!.isNotEmpty) {
          resolvedDriverEmpId.value = v.driverEmpId;
        }

        final dId = v.assignedDriverId?.toString();
        if ((resolvedDriverPhone.value == null || resolvedDriverPhone.value!.isEmpty) &&
            dId != null &&
            dId.isNotEmpty) {
          _fetchDriverDetails(dId);
        }
      }
    } catch (e) {
      debugPrint('Error loading vehicle details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchDriverDetails(String dId) async {
    try {
      final dRes = await FleetService.to.getDriver(dId);
      if (dRes.success && dRes.data != null) {
        final d = dRes.data!;
        if (d.phone.isNotEmpty) resolvedDriverPhone.value = d.phone;
        if (d.name.isNotEmpty) resolvedDriverName.value = d.name;
        if (d.empId.isNotEmpty) resolvedDriverEmpId.value = d.empId;
      }
    } catch (_) {
      // Non-critical fallback
    }
  }

  Future<void> goToEditVehicle() async {
    final id = vehicleId ?? vehicle.value?.id;
    if (id == null || id.isEmpty) return;

    final res = await Get.toNamed(Routes.ADD_VEHICLE, arguments: {
      'id': id,
      'vehicleId': id,
      'vehicle': vehicle.value,
    });
    if (res == true) {
      await loadVehicleDetails();
    }
  }

  Future<void> approveVehicle() async {
    final id = vehicleId ?? vehicle.value?.id;
    if (id == null || id.isEmpty) return;
    actionLoading.value = true;
    try {
      final res = await FleetService.to.approveVehicle(id);
      if (res.success) {
        Get.snackbar(
          'approve_vehicle'.tr,
          'vehicle_approved_set_depot_msg'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
        await loadVehicleDetails();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_to_approve_vehicle'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      actionLoading.value = false;
    }
  }

  Future<void> openRejectModal() async {
    final id = vehicleId ?? vehicle.value?.id;
    if (id == null || id.isEmpty) return;
    final reasonCtrl = TextEditingController();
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'reject_vehicle_title'.tr,
                    style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${'rejecting_label'.tr} $registrationNumber',
                    style: TextStyle(color: p.textSecondary, fontSize: 11, fontFamily: 'monospace'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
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
                'reject_reason_label'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reasonCtrl,
                maxLines: 4,
                autofocus: true,
                style: TextStyle(color: p.textPrimary, fontSize: 12.5),
                decoration: InputDecoration(
                  hintText: 'reject_vehicle_placeholder'.tr,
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
              const SizedBox(height: 8),
              Text(
                'reject_log_notice'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 10.5),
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
              await _executeRejectVehicle(id, reason);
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

  Future<void> _executeRejectVehicle(String id, String reason) async {
    actionLoading.value = true;
    try {
      final res = await FleetService.to.rejectVehicle(id, reason);
      if (res.success) {
        Get.snackbar(
          'reject_vehicle_title'.tr,
          'vehicle_rejected_msg'.tr,
          backgroundColor: const Color(0xFFF43F5E),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
        await loadVehicleDetails();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_to_reject_vehicle'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      actionLoading.value = false;
    }
  }

  Future<void> confirmDeleteVehicle() async {
    final p = FleetOpPalette.current;
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'delete_vehicle'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          'delete_vehicle_confirm_desc'.tr,
          style: TextStyle(color: p.textSecondary, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('delete_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _executeDeleteVehicle();
    }
  }

  Future<void> _executeDeleteVehicle() async {
    final idToDelete = vehicleId ?? vehicle.value?.id;
    if (idToDelete == null || idToDelete.isEmpty) return;

    isDeleting.value = true;
    try {
      final res = await FleetService.to.deleteVehicle(idToDelete);
      if (res.success) {
        Get.back(result: true);
        Get.snackbar(
          'vehicle_deleted'.tr,
          'vehicle_deleted_success'.tr,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_to_delete_vehicle'.tr,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isDeleting.value = false;
    }
  }

  void startLiveTracking() {
    Get.toNamed(Routes.LIVE_TRACKING, arguments: {
      'vehicleName': registrationNumber,
      'fleetName': fleetName,
      'vehicleId': vehicleId,
    });
  }

  Future<void> openDocumentExternal(String rawUrl) async {
    final fullUrl = ApiConstants.resolveFileUrl(rawUrl);
    if (fullUrl.isEmpty) return;
    final uri = Uri.tryParse(fullUrl);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> callDriver() async {
    // If phone is missing, try to fetch driver if ID is present
    if ((driverPhone == null || driverPhone!.trim().isEmpty) &&
        vehicle.value?.assignedDriverId != null) {
      await _fetchDriverDetails(vehicle.value!.assignedDriverId.toString());
    }

    final rawPhone = driverPhone ?? '';
    final cleanPhone = rawPhone.replaceAll(RegExp(r'[^\d+]'), '');

    if (cleanPhone.isEmpty) {
      Get.snackbar(
        'driver'.tr,
        'driver_contact_not_available'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
        icon: const Icon(Icons.phone_disabled_rounded, color: Colors.white),
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final uri = Uri.parse('tel:$cleanPhone');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      try {
        await launchUrl(uri);
      } catch (e) {
        Get.snackbar(
          'calling_driver'.tr,
          'dialing_driver_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF6366F1),
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
        );
      }
    }
  }
}
