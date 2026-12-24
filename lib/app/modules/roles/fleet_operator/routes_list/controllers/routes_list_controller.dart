import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../routes/app_routes.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';

class RoutesListController extends GetxController {
  final RxList<RouteItemModel> routes = <RouteItemModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool actionLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();
  final RxString statusFilter = 'ALL'.obs; // 'ALL', 'active', 'pending_approval', 'rejected'

  @override
  void onInit() {
    super.onInit();
    fetchRoutes();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchRoutes() async {
    isLoading.value = true;
    try {
      final res = await FleetService.to.getRoutes(
        limit: 100,
        search: searchQuery.value.trim(),
        status: '',
      );
      if (res.success && res.data != null) {
        routes.assignAll(res.data!);
      } else {
        routes.clear();
      }
    } catch (e) {
      debugPrint('Error fetching transit routes: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
  }

  void setStatusFilter(String filter) {
    statusFilter.value = filter;
  }

  List<RouteItemModel> get filteredRoutes {
    final q = searchQuery.value.trim().toLowerCase();
    return routes.where((r) {
      if (statusFilter.value == 'active' && !r.isActive) {
        return false;
      } else if (statusFilter.value == 'pending_approval' && !r.isPending) {
        return false;
      } else if (statusFilter.value == 'rejected' && !r.isRejected) {
        return false;
      }
      if (q.isEmpty) return true;
      final matchName = r.name.toLowerCase().contains(q);
      final matchCode = r.code.toLowerCase().contains(q);
      final matchStart = r.startPoint.toLowerCase().contains(q);
      final matchEnd = r.endPoint.toLowerCase().contains(q);
      final matchStops = r.stops.any((s) => s.name.toLowerCase().contains(q) || s.address.toLowerCase().contains(q));
      return matchName || matchCode || matchStart || matchEnd || matchStops;
    }).toList();
  }

  int get totalRoutesCount => routes.length;
  int get activeCorridorsCount => routes.where((r) => r.isActive).length;
  int get pendingReviewCount => routes.where((r) => r.isPending).length;
  int get totalWaypointsCount => routes.fold(0, (sum, r) => sum + r.stopsCount);

  void goToAddRoute() async {
    final result = await Get.toNamed(Routes.ADD_ROUTE);
    if (result == true) {
      fetchRoutes();
    }
  }

  void goToRouteDetails(RouteItemModel route) async {
    final result = await Get.toNamed(Routes.ROUTE_DETAILS, arguments: route);
    if (result == true) {
      fetchRoutes();
    }
  }

  void goToEditRoute(RouteItemModel route) async {
    final result = await Get.toNamed(Routes.ADD_ROUTE, arguments: route);
    if (result == true) {
      fetchRoutes();
    }
  }

  Future<void> approveRoute(RouteItemModel route) async {
    actionLoading.value = true;
    try {
      final res = await FleetService.to.approveRoute(route.id.toString());
      if (res.success) {
        Get.snackbar(
          'route_approved_title'.tr,
          'route_approved_active_msg'.trParams({'name': route.name}),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        fetchRoutes();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_approve_route'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      actionLoading.value = false;
    }
  }

  void openRejectDialog(RouteItemModel route) {
    final reasonController = TextEditingController();
    final p = FleetOpPalette.current;
    Get.defaultDialog(
      title: 'reject_transit_route_title'.tr,
      titleStyle: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: p.dialogBg,
      radius: 12,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${'specify_rejection_reason_msg'.tr} "${route.name}":',
              style: TextStyle(color: p.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              style: TextStyle(color: p.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'route_reject_reason_hint'.tr,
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
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: p.indigo),
                ),
              ),
            ),
          ],
        ),
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.rose,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () async {
          final reason = reasonController.text.trim();
          if (reason.isEmpty) {
            Get.snackbar('required_label'.tr, 'enter_rejection_reason_msg'.tr,
                snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.amber, colorText: Colors.black);
            return;
          }
          Get.back();
          actionLoading.value = true;
          try {
            final res = await FleetService.to.rejectRoute(route.id.toString(), reason);
            if (res.success) {
              Get.snackbar(
                'route_rejected_title'.tr,
                'route_marked_rejected_msg'.trParams({'name': route.name}),
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xFFF43F5E),
                colorText: Colors.white,
              );
              fetchRoutes();
            } else {
              Get.snackbar('error'.tr, res.message ?? 'failed_reject_route'.tr,
                  snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
            }
          } catch (e) {
            Get.snackbar('error'.tr, e.toString(),
                snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
          } finally {
            actionLoading.value = false;
          }
        },
        child: Text('reject_route'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      cancel: TextButton(
        onPressed: () => Get.back(),
        child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textSecondary)),
      ),
    );
  }

  void confirmDeleteRoute(RouteItemModel route) {
    final p = FleetOpPalette.current;
    Get.defaultDialog(
      title: 'delete_transit_route_title'.tr,
      titleStyle: TextStyle(color: p.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
      backgroundColor: p.dialogBg,
      radius: 12,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          'delete_route_confirm_msg'.trParams({'name': route.name, 'code': route.displayCode}),
          style: TextStyle(color: p.textSecondary, fontSize: 13, height: 1.4),
          textAlign: TextAlign.center,
        ),
      ),
      confirm: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF4444),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () async {
          Get.back();
          isLoading.value = true;
          try {
            final res = await FleetService.to.deleteRoute(route.id.toString());
            if (res.success) {
              Get.snackbar(
                'route_deleted_title'.tr,
                'route_permanently_removed_msg'.trParams({'name': route.name}),
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: const Color(0xFF10B981),
                colorText: Colors.white,
              );
              fetchRoutes();
            } else {
              Get.snackbar(
                'delete_failed'.tr,
                res.message ?? 'failed_delete_route'.tr,
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.redAccent,
                colorText: Colors.white,
              );
            }
          } catch (e) {
            Get.snackbar(
              'error'.tr,
              e.toString(),
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.redAccent,
              colorText: Colors.white,
            );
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
}
