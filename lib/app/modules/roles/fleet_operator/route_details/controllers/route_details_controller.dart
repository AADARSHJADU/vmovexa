import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../data/services/auth_service.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/app_theme.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';

class RouteDetailsController extends GetxController {
  final Rxn<RouteItemModel> route = Rxn<RouteItemModel>();
  final RxList<RouteAssignmentModel> routeVehicles = <RouteAssignmentModel>[].obs;
  final RxList<VehicleItemModel> availableVehicles = <VehicleItemModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool actionLoading = false.obs;
  final RxBool assignLoading = false.obs;
  final RxInt activeTab = 0.obs; // 0: Interactive Route Map, 1: Stops Timeline, 2: Assigned Vehicles

  dynamic routeId;

  // Admin-panel aligned RBAC permission helpers
  bool can(String rel) {
    final user = Get.isRegistered<AuthService>() ? AuthService.to.currentUser : null;
    if (user == null) return false;
    final perms = user.permissions;
    final roleUpper = (user.role ?? '').toUpperCase();
    if (perms.isEmpty) {
      if (rel == 'routes.approve') {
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

  bool get canUpdate => can('routes.update');
  bool get canDelete => can('routes.delete');
  bool get canApprove => can('routes.approve');
  bool get canViewVehicles => can('vehicles.view');
  bool get canAssign => can('routes.assign') && canViewVehicles;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      if (args is RouteItemModel) {
        route.value = args;
        routeId = args.id;
      } else if (args is Map) {
        routeId = args['id'];
        route.value = RouteItemModel.fromJson(Map<String, dynamic>.from(args));
      } else {
        routeId = args;
      }
    }
    loadData();
  }

  Future<void> loadData() async {
    if (routeId == null) return;
    isLoading.value = true;
    try {
      await Future.wait([
        _loadRouteDetails(),
        _loadRouteVehicles(),
        if (canAssign) _loadAvailableVehicles(),
      ]);
    } catch (e) {
      debugPrint('Error loading route details: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadRouteDetails() async {
    final res = await FleetService.to.getRoute(routeId.toString());
    if (res.success && res.data != null) {
      route.value = res.data!;
    }
  }

  Future<void> _loadRouteVehicles() async {
    final res = await FleetService.to.getRouteVehicles(routeId.toString());
    if (res.success && res.data != null) {
      routeVehicles.assignAll(res.data!);
    } else if (route.value != null && route.value!.assignments.isNotEmpty) {
      routeVehicles.assignAll(route.value!.assignments);
    } else {
      routeVehicles.clear();
    }
  }

  Future<void> _loadAvailableVehicles() async {
    final res = await FleetService.to.getVehicles(limit: 100);
    if (res.success && res.data != null) {
      availableVehicles.assignAll(res.data!);
    }
  }

  void goToEdit() async {
    if (route.value == null) return;
    final result = await Get.toNamed(Routes.ADD_ROUTE, arguments: route.value);
    if (result == true) {
      loadData();
    }
  }

  Future<void> approveRoute() async {
    if (routeId == null) return;
    actionLoading.value = true;
    try {
      final res = await FleetService.to.approveRoute(routeId.toString());
      if (res.success) {
        Get.snackbar(
          'success'.tr,
          'route_approved_activated_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        _loadRouteDetails();
      } else {
        Get.snackbar('error'.tr, res.message ?? 'failed_to_approve_route'.tr,
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('error'.tr, e.toString(),
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      actionLoading.value = false;
    }
  }

  void openRejectDialog() {
    final reasonController = TextEditingController();
    final p = FleetOpPalette.current;
    Get.defaultDialog(
      title: 'reject_transit_route'.tr,
      titleStyle: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: p.dialogBg,
      radius: 12,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            Text(
              'reject_route_feedback_prompt'.tr,
              style: TextStyle(color: p.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 12),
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
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: p.inputBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: p.inputBorder),
                ),
              ),
            ),
          ],
        ),
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: p.rose),
        onPressed: () async {
          final r = reasonController.text.trim();
          if (r.isEmpty) {
            Get.snackbar('error'.tr, 'please_enter_rejection_reason'.tr,
                snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
            return;
          }
          Get.back();
          actionLoading.value = true;
          try {
            final res = await FleetService.to.rejectRoute(routeId.toString(), r);
            if (res.success) {
              Get.snackbar('success'.tr, 'route_marked_as_rejected'.tr,
                  snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFFF43F5E), colorText: Colors.white);
              _loadRouteDetails();
            } else {
              Get.snackbar('error'.tr, res.message ?? 'failed_to_reject_route'.tr,
                  snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
            }
          } catch (e) {
            Get.snackbar('error'.tr, e.toString(),
                snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
          } finally {
            actionLoading.value = false;
          }
        },
        child: Text('confirm_rejection'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      cancel: TextButton(
        onPressed: () => Get.back(),
        child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textSecondary)),
      ),
    );
  }

  void confirmDelete() {
    final p = FleetOpPalette.current;
    Get.defaultDialog(
      title: 'delete_route'.tr,
      titleStyle: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: p.dialogBg,
      radius: 12,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          'confirm_delete_route_msg'.tr,
          style: TextStyle(color: p.textSecondary, fontSize: 13),
          textAlign: TextAlign.center,
        ),
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
        onPressed: () async {
          Get.back();
          isLoading.value = true;
          try {
            final res = await FleetService.to.deleteRoute(routeId.toString());
            if (res.success) {
              Get.back(result: true);
              Get.snackbar(
                'success'.tr,
                'route_deleted_success'.tr,
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xFF10B981),
                colorText: Colors.white,
              );
            } else {
              Get.snackbar('error'.tr, res.message ?? 'failed_to_delete_route'.tr,
                  snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
            }
          } catch (e) {
            Get.snackbar('error'.tr, e.toString(),
                snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
          } finally {
            isLoading.value = false;
          }
        },
        child: Text('delete'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      cancel: TextButton(
        onPressed: () => Get.back(),
        child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF94A3B8))),
      ),
    );
  }

  void openAssignVehicleModal() {
    String? selectedVehId;
    String selectedShift = 'Full Day';
    final notesCtrl = TextEditingController();
    final p = FleetOpPalette.current;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: p.sheetBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: p.border)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'allocate_vehicle_to_route'.tr,
                              style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${'bind_bus_to_corridor'.tr} "${route.value?.name ?? ''}"',
                              style: TextStyle(color: p.textSecondary, fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, color: p.iconSecondary),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Select Vehicle Dropdown
                  Text('select_bus_vehicle'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: p.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.inputBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedVehId,
                        hint: Text('choose_bus_from_fleet'.tr, style: TextStyle(color: p.textMuted, fontSize: 12)),
                        isExpanded: true,
                        dropdownColor: p.dialogBg,
                        icon: Icon(Icons.arrow_drop_down_rounded, color: p.iconSecondary),
                        style: TextStyle(color: p.textPrimary, fontSize: 13),
                        items: availableVehicles.map((v) {
                          final modelLabel = v.model.isNotEmpty ? v.model : 'bus_label'.tr;
                          return DropdownMenuItem<String>(
                            value: v.id.toString(),
                            child: Text(
                              '${v.registrationNumber} ($modelLabel - ${'status'.tr}: ${v.status})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setModalState(() {
                            selectedVehId = val;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Select Shift Dropdown
                  Text('operational_shift'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: p.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.inputBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedShift,
                        isExpanded: true,
                        dropdownColor: p.dialogBg,
                        icon: Icon(Icons.arrow_drop_down_rounded, color: p.iconSecondary),
                        style: TextStyle(color: p.textPrimary, fontSize: 13),
                        items: [
                          DropdownMenuItem(value: 'Full Day', child: Text('shift_full_day'.tr)),
                          DropdownMenuItem(value: 'Morning', child: Text('shift_morning'.tr)),
                          DropdownMenuItem(value: 'Evening', child: Text('shift_evening'.tr)),
                          DropdownMenuItem(value: 'Night', child: Text('shift_night'.tr)),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() {
                              selectedShift = val;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Shift Notes
                  Text('deployment_notes_optional'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 2,
                    style: TextStyle(color: p.textPrimary, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'deployment_notes_hint'.tr,
                      hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
                      filled: true,
                      fillColor: p.inputBg,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.inputBorder)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.inputBorder)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: p.indigo)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Submit Button
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF9333EA).withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () async {
                          if (selectedVehId == null) {
                            Get.snackbar('error'.tr, 'please_select_vehicle'.tr,
                                snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.amber, colorText: Colors.black);
                            return;
                          }
                          Get.back();
                          assignLoading.value = true;
                          try {
                            final payload = {
                              'vehicle_id': selectedVehId,
                              'shift': selectedShift,
                              'notes': notesCtrl.text.trim(),
                            };
                            final res = await FleetService.to.assignVehicleToRoute(routeId.toString(), payload);
                            if (res.success) {
                              final rawStatus = (res.data is Map ? res.data['status']?.toString() : null) ?? '';
                              final isPendingApproval = rawStatus.toLowerCase() == 'pending_approval';
                              Get.snackbar(
                                'success'.tr,
                                isPendingApproval
                                    ? 'vehicle_allocation_submitted_admin_msg'.tr
                                    : 'vehicle_allocated_route_success_msg'.tr,
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: const Color(0xFF10B981),
                                colorText: Colors.white,
                              );
                              _loadRouteVehicles();
                              _loadRouteDetails();
                            } else {
                              Get.snackbar('error'.tr, res.message ?? 'failed_to_assign_vehicle'.tr,
                                  snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
                            }
                          } catch (e) {
                            Get.snackbar('error'.tr, e.toString(),
                                snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
                          } finally {
                            assignLoading.value = false;
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Center(
                            child: Text(
                              'confirm'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  Future<void> approveAssignment(RouteAssignmentModel assign) async {
    assignLoading.value = true;
    try {
      final res = await FleetService.to.approveRouteAssignment(assign.id.toString());
      if (res.success) {
        Get.snackbar(
          'success'.tr,
          'vehicle_assignment_approved_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        _loadRouteVehicles();
        _loadRouteDetails();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_to_approve_assignment'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar('error'.tr, e.toString(),
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      assignLoading.value = false;
    }
  }

  void rejectAssignment(RouteAssignmentModel assign) {
    final reasonController = TextEditingController();
    final p = FleetOpPalette.current;
    Get.defaultDialog(
      title: 'reject_assignment_title'.tr,
      titleStyle: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: p.dialogBg,
      radius: 12,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            Text(
              'enter_rejection_reason_label'.tr,
              style: TextStyle(color: p.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 12),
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
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: p.inputBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: p.inputBorder),
                ),
              ),
            ),
          ],
        ),
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: p.rose),
        onPressed: () async {
          final reason = reasonController.text.trim().isNotEmpty
              ? reasonController.text.trim()
              : 'assignment_rejected_by_admin'.tr;
          Get.back();
          assignLoading.value = true;
          try {
            final res = await FleetService.to.rejectRouteAssignment(assign.id.toString(), reason);
            if (res.success) {
              Get.snackbar(
                'success'.tr,
                'vehicle_assignment_rejected_msg'.tr,
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xFFF43F5E),
                colorText: Colors.white,
              );
              _loadRouteVehicles();
              _loadRouteDetails();
            } else {
              Get.snackbar(
                'error'.tr,
                res.message ?? 'failed_to_reject_assignment'.tr,
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.redAccent,
                colorText: Colors.white,
              );
            }
          } catch (e) {
            Get.snackbar('error'.tr, e.toString(),
                snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
          } finally {
            assignLoading.value = false;
          }
        },
        child: Text('reject_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      cancel: TextButton(
        onPressed: () => Get.back(),
        child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textSecondary)),
      ),
    );
  }

  Future<void> removeAssignment(RouteAssignmentModel assign) async {
    final p = FleetOpPalette.current;
    final confirmed = await Get.defaultDialog<bool>(
      title: 'remove_assignment'.tr,
      titleStyle: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: p.dialogBg,
      radius: 12,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          '${'confirm_remove_vehicle_assignment'.tr} (${assign.vehicleRegNo})',
          style: TextStyle(color: p.textSecondary, fontSize: 13),
          textAlign: TextAlign.center,
        ),
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
        onPressed: () => Get.back(result: true),
        child: Text('remove_action'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      cancel: TextButton(
        onPressed: () => Get.back(result: false),
        child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textSecondary)),
      ),
    );

    if (confirmed == true) {
      assignLoading.value = true;
      try {
        final res = await FleetService.to.deleteRouteAssignment(assign.id.toString());
        if (res.success) {
          Get.snackbar('success'.tr, 'vehicle_removed_from_schedule'.tr,
              snackPosition: SnackPosition.BOTTOM, backgroundColor: const Color(0xFF10B981), colorText: Colors.white);
          _loadRouteVehicles();
          _loadRouteDetails();
        } else {
          Get.snackbar('error'.tr, res.message ?? 'failed_to_remove_assignment'.tr,
              snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
        }
      } catch (e) {
        Get.snackbar('error'.tr, e.toString(),
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      } finally {
        assignLoading.value = false;
      }
    }
  }
}
