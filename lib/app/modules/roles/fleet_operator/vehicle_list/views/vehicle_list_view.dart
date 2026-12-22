import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/constants/api_constants.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../data/services/auth_service.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../theme/app_theme.dart';

class VehicleListController extends GetxController {
  final searchController = TextEditingController();

  // Exact Admin Panel tabs: All, Pending Approval, Moving, Idle, Offline
  final RxString selectedTab = 'All'.obs;
  final RxString selectedFleetId = ''.obs;

  final RxBool isLoading = false.obs;
  final RxBool isDeleting = false.obs;
  final RxnString approvingId = RxnString();
  final RxnString rejectingId = RxnString();

  final RxList<VehicleItemModel> vehicles = <VehicleItemModel>[].obs;
  final RxList<VehicleItemModel> filteredVehicles = <VehicleItemModel>[].obs;
  final RxList<FleetItemModel> operators = <FleetItemModel>[].obs;

  Timer? _searchDebounce;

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
    if (portal == 'admin' && rel == 'fleets.view') {
      return perms.contains('admin.fleet_operators.view') || perms.contains('fleet_operators.view');
    }
    return perms.contains(rel) || perms.contains('$portal.$rel');
  }

  bool get canView => can('vehicles.view');
  bool get canCreate => can('vehicles.create');
  bool get canUpdate => can('vehicles.update');
  bool get canDelete => can('vehicles.delete');
  bool get canViewOperators => can('fleet_operators.view') || can('fleets.view');
  bool get canApproveVehicles => can('vehicles.approve');

  String get activeFleetName {
    final id = selectedFleetId.value;
    if (id.isEmpty) return '';
    for (final op in operators) {
      if (op.id == id) return op.name;
    }
    return 'fleet_numbered'.trParams({'id': id});
  }

  @override
  void onInit() {
    super.onInit();
    loadOperators();
    loadVehicles();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.onClose();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      loadVehicles();
    });
  }

  String _mapTabToApiStatus(String tab) {
    switch (tab) {
      case 'Pending Approval':
        return 'pending_approval';
      case 'Moving':
        return 'moving,on_route';
      case 'Idle':
        return 'idle,in_depot';
      case 'Offline':
        return 'offline,maintenance,rejected';
      default:
        return '';
    }
  }

  Future<void> loadOperators() async {
    try {
      List<FleetItemModel> fetched = [];
      if (canViewOperators) {
        final res = await FleetService.to.getFleetOperators(limit: 100);
        if (res.success && res.data != null && res.data!.isNotEmpty) {
          fetched = res.data!;
        }
      }
      if (fetched.isEmpty) {
        final fleetsRes = await FleetService.to.getFleets(limit: 100);
        if (fleetsRes.success && fleetsRes.data != null && fleetsRes.data!.isNotEmpty) {
          fetched = fleetsRes.data!;
        }
      }
      if (fetched.isNotEmpty) {
        operators.assignAll(fetched);
      }
    } catch (_) {
      // Fallback handled by enriching from loaded vehicles
    }
  }

  Future<void> loadVehicles() async {
    if (!canView) {
      vehicles.clear();
      filteredVehicles.clear();
      return;
    }
    isLoading.value = true;
    try {
      final res = await FleetService.to.getVehicles(
        limit: 100,
        search: searchController.text.trim(),
        status: _mapTabToApiStatus(selectedTab.value),
        fleetId: selectedFleetId.value,
      );
      if (res.success && res.data != null) {
        vehicles.assignAll(res.data!);
        _enrichOperatorsFromVehicles(res.data!);
      } else {
        vehicles.clear();
      }
    } catch (_) {
      vehicles.clear();
    } finally {
      isLoading.value = false;
      _filterVehiclesLocally();
    }
  }

  void _enrichOperatorsFromVehicles(List<VehicleItemModel> list) {
    final existingIds = operators.map((o) => o.id).toSet();
    final extras = <FleetItemModel>[];
    for (final v in list) {
      final fId = v.fleetId?.toString() ?? '';
      if (fId.isNotEmpty && !existingIds.contains(fId)) {
        existingIds.add(fId);
        extras.add(
          FleetItemModel(
            id: fId,
            name: (v.fleetName?.isNotEmpty == true) ? v.fleetName! : 'fleet_numbered'.trParams({'id': fId}),
          ),
        );
      }
    }
    if (extras.isNotEmpty) {
      operators.addAll(extras);
    }
  }

  void _filterVehiclesLocally() {
    final query = searchController.text.trim().toLowerCase();
    final tab = selectedTab.value;
    final fleetFilter = selectedFleetId.value;

    final results = vehicles.where((v) {
      final matchesSearch = query.isEmpty ||
          v.registrationNumber.toLowerCase().contains(query) ||
          v.model.toLowerCase().contains(query) ||
          v.make.toLowerCase().contains(query) ||
          v.vin.toLowerCase().contains(query) ||
          (v.assignedDriverName ?? '').toLowerCase().contains(query) ||
          (v.fleetName ?? '').toLowerCase().contains(query);

      final matchesFleet = fleetFilter.isEmpty ||
          (v.fleetId?.toString() == fleetFilter);

      final s = v.status.toLowerCase();
      bool matchesTab = true;
      if (tab == 'Pending Approval') {
        matchesTab = s == 'pending_approval' || s == 'pending';
      } else if (tab == 'Moving') {
        matchesTab = s == 'moving' || s == 'on_route' || s == 'active';
      } else if (tab == 'Idle') {
        matchesTab = s == 'idle' || s == 'in_depot';
      } else if (tab == 'Offline') {
        matchesTab = s == 'offline' || s == 'maintenance' || s == 'rejected';
      }

      return matchesSearch && matchesFleet && matchesTab;
    }).toList();

    filteredVehicles.assignAll(results);
  }

  void selectTab(String tabName) {
    if (selectedTab.value == tabName) return;
    selectedTab.value = tabName;
    loadVehicles();
  }

  void selectOperator(String? fleetId) {
    final nextId = fleetId ?? '';
    if (selectedFleetId.value == nextId) return;
    selectedFleetId.value = nextId;
    loadVehicles();
  }

  void clearFleetFilter() {
    selectOperator('');
  }

  Future<void> refreshAll() async {
    await Future.wait([
      loadOperators(),
      loadVehicles(),
    ]);
  }

  Future<void> navigateToAddVehicle() async {
    final res = await Get.toNamed(Routes.ADD_VEHICLE);
    if (res == true) {
      await loadVehicles();
    }
  }

  Future<void> navigateToEditVehicle(VehicleItemModel v) async {
    final res = await Get.toNamed(Routes.ADD_VEHICLE, arguments: {
      'id': v.id,
      'vehicleId': v.id,
      'vehicle': v,
    });
    if (res == true) {
      await loadVehicles();
    }
  }

  Future<void> navigateToVehicleDetails(VehicleItemModel v) async {
    final res = await Get.toNamed(Routes.VEHICLE_DETAILS, arguments: {
      'id': v.id,
      'vehicleId': v.id,
      'vehicle': v,
    });
    if (res == true) {
      await loadVehicles();
    }
  }

  Future<void> approveVehicle(VehicleItemModel v) async {
    approvingId.value = v.id;
    try {
      final res = await FleetService.to.approveVehicle(v.id);
      if (res.success) {
        Get.snackbar(
          'approve_vehicle'.tr,
          '${v.registrationNumber}: ${'vehicle_approved_set_depot_msg'.tr}',
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
        await loadVehicles();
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
      approvingId.value = null;
    }
  }

  Future<void> openRejectModal(VehicleItemModel v) async {
    final reasonCtrl = TextEditingController();
    await Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFF43F5E).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFF43F5E).withValues(alpha: 0.35)),
              ),
              child: const Icon(Icons.close_rounded, color: Color(0xFFF43F5E), size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'reject_vehicle_title'.tr,
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${'rejecting_label'.tr} ${v.registrationNumber}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontFamily: 'monospace'),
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
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reasonCtrl,
                maxLines: 4,
                autofocus: true,
                style: const TextStyle(color: Colors.white, fontSize: 12.5),
                decoration: InputDecoration(
                  hintText: 'reject_vehicle_placeholder'.tr,
                  hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                  filled: true,
                  fillColor: const Color(0xFF0F172A),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF334155)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF334155)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFF43F5E)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'reject_log_notice'.tr,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, style: const TextStyle(color: Colors.white70)),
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
              await _confirmRejectVehicle(v, reason);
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

  Future<void> _confirmRejectVehicle(VehicleItemModel v, String reason) async {
    rejectingId.value = v.id;
    try {
      final res = await FleetService.to.rejectVehicle(v.id, reason);
      if (res.success) {
        Get.snackbar(
          'reject_vehicle_title'.tr,
          '${v.registrationNumber}: ${'vehicle_rejected_msg'.tr}',
          backgroundColor: const Color(0xFFF43F5E),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
        );
        await loadVehicles();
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
      rejectingId.value = null;
    }
  }

  Future<void> confirmDeleteVehicle(VehicleItemModel v) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'delete_vehicle'.tr,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          '${'confirm_delete_vehicle'.tr} ${v.registrationNumber}?\n${'action_cannot_undone'.tr}',
          style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('delete'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      isDeleting.value = true;
      try {
        final res = await FleetService.to.deleteVehicle(v.id);
        if (res.success) {
          Get.snackbar(
            'delete_vehicle'.tr,
            'vehicle_deleted_success'.tr,
            backgroundColor: const Color(0xFF10B981),
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
            margin: const EdgeInsets.all(16),
          );
          await loadVehicles();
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
  }
}

class VehicleListView extends StatelessWidget {
  const VehicleListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(VehicleListController());

    if (!controller.canView) {
      return Container(
        color: AppColors.background,
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.shield_outlined, color: Color(0xFFF43F5E), size: 42),
                const SizedBox(height: 12),
                Text(
                  'access_restricted_title'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'vehicles_permission_revoked_msg'.tr,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // 1. Top Header Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.gradientPink.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'vehicles_displays'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'vehicles_subtitle'.tr,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),

                // Refresh Button (Admin Panel parity)
                Obx(
                  () => IconButton(
                    onPressed: controller.isLoading.value ? null : controller.refreshAll,
                    tooltip: 'refresh_vehicles'.tr,
                    icon: controller.isLoading.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70),
                          )
                        : const Icon(Icons.refresh_rounded, color: Colors.white70, size: 22),
                  ),
                ),

                // Add Vehicle Button (RBAC gated)
                if (controller.canCreate)
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF9333EA).withValues(alpha: 0.28),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: controller.navigateToAddVehicle,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.add, color: Colors.white, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                'add_vehicle'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // 2. Search Input + "All Operators" Dropdown beside it (Admin Panel parity)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                // Search Bar
                Expanded(
                  flex: 6,
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.inputBorder, width: 1.2),
                    ),
                    child: TextField(
                      controller: controller.searchController,
                      style: const TextStyle(color: Colors.white, fontSize: 12.5),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 18),
                        prefixIconConstraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                        hintText: 'search_bus_number_model_hint'.tr,
                        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // All Operators Dropdown
                Expanded(
                  flex: 4,
                  child: Obx(() {
                    final opList = controller.operators;
                    final currentId = controller.selectedFleetId.value;
                    final hasCurrent = currentId.isEmpty || opList.any((o) => o.id == currentId);
                    final safeValue = hasCurrent ? currentId : '';

                    return Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppColors.inputBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: safeValue.isNotEmpty ? AppTheme.gradientBlue : AppColors.inputBorder,
                          width: 1.2,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: safeValue,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF1E293B),
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary, size: 18),
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                          items: [
                            DropdownMenuItem<String>(
                              value: '',
                              child: Text(
                                'all_operators'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            ...opList.map(
                              (opr) => DropdownMenuItem<String>(
                                value: opr.id,
                                child: Text(
                                  opr.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: controller.selectOperator,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          // Active Fleet Operator Filter Banner (Admin Panel parity)
          Obx(() {
            if (controller.selectedFleetId.value.isEmpty) {
              return const SizedBox.shrink();
            }
            return Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.gradientBlue.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.gradientBlue.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        style: const TextStyle(fontSize: 11.5),
                        children: [
                          TextSpan(
                            text: '${'filtered_by_fleet'.tr} ',
                            style: const TextStyle(color: Color(0xFF93C5FD), fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: controller.activeFleetName,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: controller.clearFleetFilter,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'clear_filter'.tr,
                            style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.close_rounded, color: Colors.white, size: 12),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          // 3. Admin Panel Filter Tabs: All, Pending Approval, Moving, Idle, Offline
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Obx(
              () => Row(
                children: [
                  {'key': 'All', 'label': 'all'.tr},
                  {'key': 'Pending Approval', 'label': 'pending_approval'.tr},
                  {'key': 'Moving', 'label': 'tab_moving'.tr},
                  {'key': 'Idle', 'label': 'tab_idle'.tr},
                  {'key': 'Offline', 'label': 'tab_offline'.tr},
                ].map((tab) {
                  final tabKey = tab['key']!;
                  final tabLabel = tab['label']!;
                  final isSelected = controller.selectedTab.value == tabKey;
                  final isPendingTab = tabKey == 'Pending Approval';

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => controller.selectTab(tabKey),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppTheme.primaryGradient : null,
                          color: isSelected
                              ? null
                              : (isPendingTab
                                  ? const Color(0xFFF59E0B).withValues(alpha: 0.14)
                                  : AppColors.cardBg),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : (isPendingTab
                                    ? const Color(0xFFF59E0B).withValues(alpha: 0.4)
                                    : AppColors.cardBorder),
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.gradientPink.withValues(alpha: 0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          tabLabel,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (isPendingTab ? const Color(0xFFFCD34D) : AppColors.textMuted),
                            fontSize: 12,
                            fontWeight: isSelected || isPendingTab ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 4. Vehicle Cards List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.filteredVehicles.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: AppTheme.gradientBlue),
                      const SizedBox(height: 10),
                      Text(
                        'loading'.tr,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                );
              }

              if (controller.filteredVehicles.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.refreshAll,
                  color: AppTheme.gradientBlue,
                  backgroundColor: AppColors.cardBg,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 80),
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.directions_bus_filled_outlined, size: 48, color: Colors.white.withValues(alpha: 0.2)),
                              const SizedBox(height: 12),
                              Text(
                                'no_vehicles_match'.tr,
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5, fontWeight: FontWeight.w600),
                                textAlign: TextAlign.center,
                              ),
                              if (controller.canCreate) ...[
                                const SizedBox(height: 14),
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: controller.navigateToAddVehicle,
                                      borderRadius: BorderRadius.circular(12),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                                        child: Text(
                                          '+ ${'add_vehicle'.tr}',
                                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.refreshAll,
                color: AppTheme.gradientBlue,
                backgroundColor: AppColors.cardBg,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: controller.filteredVehicles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final vehicle = controller.filteredVehicles[index];
                    return _buildVehicleCard(context, controller, vehicle);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(BuildContext context, VehicleListController controller, VehicleItemModel v) {
    final sLower = v.status.toLowerCase();
    final isPending = sLower == 'pending_approval' || sLower == 'pending';
    final isRejected = sLower == 'rejected';

    Color statusColor;
    String statusLabel;
    if (isPending) {
      statusColor = const Color(0xFFF59E0B);
      statusLabel = 'pending_approval'.tr;
    } else if (isRejected) {
      statusColor = const Color(0xFFF43F5E);
      statusLabel = 'rejected'.tr;
    } else if (sLower == 'on_route' || sLower == 'moving' || sLower == 'active') {
      statusColor = const Color(0xFF10B981);
      statusLabel = sLower == 'moving' ? 'tab_moving'.tr : 'on_route_status'.tr;
    } else if (sLower == 'in_depot' || sLower == 'idle') {
      statusColor = const Color(0xFF38BDF8);
      statusLabel = sLower == 'idle' ? 'tab_idle'.tr : 'in_depot_status'.tr;
    } else {
      statusColor = const Color(0xFF94A3B8);
      statusLabel = sLower == 'maintenance' ? 'maintenance_status'.tr : 'tab_offline'.tr;
    }

    final busPhoto = v.photos.isNotEmpty ? ApiConstants.resolveFileUrl(v.photos.first) : '';
    final fleetDisplay = (v.fleetName?.isNotEmpty == true)
        ? v.fleetName!
        : (v.fleetId != null ? 'fleet_numbered'.trParams({'id': '${v.fleetId}'}) : 'general_fleet'.tr);
    final driverDisplay = (v.assignedDriverName?.isNotEmpty == true)
        ? v.assignedDriverName!
        : (v.assignedDriverId != null ? 'driver_numbered'.trParams({'id': '${v.assignedDriverId}'}) : 'unassigned'.tr);
    final depotDisplay = (v.depotName?.isNotEmpty == true)
        ? v.depotName!
        : (v.depotId != null ? 'depot_numbered'.trParams({'id': '${v.depotId}'}) : '—');
    final typeDisplay = '${v.make} ${v.model}'.trim().isNotEmpty
        ? '${v.make} ${v.model}'.trim()
        : (v.vehicleType.isNotEmpty ? v.vehicleType : 'standard_bus_fallback'.tr);

    return InkWell(
      onTap: () => controller.navigateToVehicleDetails(v),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bus Photo Cover (matching Admin Panel Grid View)
            if (busPhoto.isNotEmpty)
              SizedBox(
                height: 120,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      busPhoto,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: const Color(0xFF0F172A),
                        child: const Center(
                          child: Icon(Icons.directions_bus_rounded, color: AppColors.textMuted, size: 36),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Bus/Reg Number + 3-Dot Action Menu
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            v.registrationNumber,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                              letterSpacing: 0.7,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 36),
                        icon: const Icon(Icons.more_vert, color: Colors.white60, size: 20),
                        color: const Color(0xFF1E293B),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        onSelected: (val) {
                          if (val == 'view') {
                            controller.navigateToVehicleDetails(v);
                          } else if (val == 'edit') {
                            controller.navigateToEditVehicle(v);
                          } else if (val == 'approve') {
                            controller.approveVehicle(v);
                          } else if (val == 'reject') {
                            controller.openRejectModal(v);
                          } else if (val == 'delete') {
                            controller.confirmDeleteVehicle(v);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'view',
                            child: Row(
                              children: [
                                const Icon(Icons.visibility_outlined, size: 16, color: Color(0xFF60A5FA)),
                                const SizedBox(width: 8),
                                Text('view_details'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12)),
                              ],
                            ),
                          ),
                          if (controller.canUpdate)
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  const Icon(Icons.edit_outlined, size: 16, color: Colors.amberAccent),
                                  const SizedBox(width: 8),
                                  Text('edit_vehicle'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12)),
                                ],
                              ),
                            ),
                          if (controller.canApproveVehicles && isPending) ...[
                            const PopupMenuDivider(height: 1),
                            PopupMenuItem(
                              value: 'approve',
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle_outline_rounded, size: 16, color: Color(0xFF10B981)),
                                  const SizedBox(width: 8),
                                  Text('approve_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF34D399), fontSize: 12, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'reject',
                              child: Row(
                                children: [
                                  const Icon(Icons.cancel_outlined, size: 16, color: Color(0xFFF43F5E)),
                                  const SizedBox(width: 8),
                                  Text('reject_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFF43F5E), fontSize: 12, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                          if (controller.canDelete) ...[
                            const PopupMenuDivider(height: 1),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.redAccent),
                                  const SizedBox(width: 8),
                                  Text('delete'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Sub-Header: Vehicle Type/Model + Displays Badge + Status Pill
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          typeDisplay,
                          style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              statusLabel,
                              style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Structured Specs Box (Fleet, Driver, VIN, Displays) matching Admin Panel
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Column(
                      children: [
                        _buildSpecRow('${'fleet_label'.tr}:', fleetDisplay),
                        const SizedBox(height: 5),
                        _buildSpecRow('${'driver_label'.tr}:', driverDisplay),
                        const SizedBox(height: 5),
                        _buildSpecRow('${'vin_label'.tr}:', v.vin.isNotEmpty ? v.vin : '—', isMono: true),
                        const SizedBox(height: 5),
                        _buildSpecRow('${'displays'.tr}:', '${v.displaysCount}'),
                      ],
                    ),
                  ),

                  // Inline Admin Approval Bar for Pending Vehicles (or Footer Details)
                  if (controller.canApproveVehicles && isPending) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'pending_approval'.tr,
                              style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 11, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Obx(() {
                            final approving = controller.approvingId.value == v.id;
                            final rejecting = controller.rejectingId.value == v.id;
                            return Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: approving ? null : () => controller.approveVehicle(v),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.primaryGradient,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      approving ? 'approving_label'.tr : 'approve_btn'.tr,
                                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: rejecting ? null : () => controller.openRejectModal(v),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE11D48),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'reject_btn'.tr,
                                      style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.location_city_rounded, size: 14, color: AppColors.textSecondary),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  depotDisplay,
                                  style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (v.speedKmh != null) ...[
                                const SizedBox(width: 8),
                                const Icon(Icons.speed_rounded, size: 13, color: Colors.cyanAccent),
                                const SizedBox(width: 3),
                                Text(
                                  '${v.speedKmh!.toStringAsFixed(1)} ${'km_per_hour'.tr}',
                                  style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                                ),
                              ],
                              if (v.batterySocPct != null) ...[
                                const SizedBox(width: 6),
                                const Icon(Icons.battery_charging_full_rounded, size: 13, color: Color(0xFF10B981)),
                                Text(
                                  '${v.batterySocPct}%',
                                  style: const TextStyle(color: Color(0xFF34D399), fontSize: 10.5, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                              child: Text(
                                'view_details'.tr,
                                style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 3),
                            const Icon(Icons.arrow_forward_rounded, size: 14, color: AppTheme.gradientPink),
                          ],
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecRow(String label, String value, {bool isMono = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              fontFamily: isMono ? 'monospace' : null,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
