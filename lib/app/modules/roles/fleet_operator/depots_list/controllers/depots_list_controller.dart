import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/models/fleet_models.dart';
import '../../../../../data/services/fleet_service.dart';
import '../../../../../routes/app_routes.dart';
import '../../utils/fleet_op_palette.dart';

class DepotsListController extends GetxController {
  final RxList<DepotItemModel> depots = <DepotItemModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();
  final RxString statusFilter = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDepots();
  }

  Future<void> fetchDepots() async {
    isLoading.value = true;
    try {
      final res = await FleetService.to.getDepots(
        limit: 100,
        search: searchQuery.value.trim(),
        status: statusFilter.value,
      );
      if (res.success && res.data != null) {
        depots.assignAll(res.data!);
      } else {
        depots.clear();
      }
    } catch (e) {
      debugPrint('Error fetching depots: $e');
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

  List<DepotItemModel> get filteredDepots {
    final q = searchQuery.value.trim().toLowerCase();
    return depots.where((d) {
      if (statusFilter.value != 'all' && d.status.toLowerCase() != statusFilter.value) {
        return false;
      }
      if (q.isEmpty) return true;
      return d.name.toLowerCase().contains(q) ||
          d.code.toLowerCase().contains(q) ||
          d.city.toLowerCase().contains(q) ||
          d.address.toLowerCase().contains(q);
    }).toList();
  }

  int get totalDepotsCount => depots.length;
  int get operationalCount => depots.where((d) => d.isOperational).length;
  int get totalEvChargers => depots.fold(0, (sum, d) => sum + d.evChargers);

  Future<void> toggleDepotStatus(DepotItemModel dep) async {
    final newStatus = dep.isOperational ? 'closed' : 'operational';
    final actionLabel = dep.isOperational ? 'closing_action'.tr : 'reopening_action'.tr;

    Get.snackbar(
      '$actionLabel ${'depot_label'.tr}',
      '$actionLabel ${dep.name}...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: FleetOpPalette.current.dialogBg,
      colorText: FleetOpPalette.current.textPrimary,
    );

    try {
      final res = await FleetService.to.updateDepotStatus(dep.id.toString(), newStatus);
      if (res.success) {
        Get.snackbar(
          'success'.tr,
          'depot_status_now'.trParams({'name': dep.name, 'status': newStatus.toUpperCase()}),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        fetchDepots();
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_update_depot_status'.tr,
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
    }
  }

  void confirmDeleteDepot(DepotItemModel dep) {
    final p = FleetOpPalette.current;
    Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: p.redPillBg,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.delete_outline_rounded, color: p.red, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'delete_depot_title'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          'delete_depot_confirm_msg'.trParams({'name': dep.name, 'code': dep.displayCode}),
          style: TextStyle(color: p.textSecondary, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: p.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Get.back();
              _deleteDepot(dep);
            },
            child: Text('delete_facility'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteDepot(DepotItemModel dep) async {
    try {
      final res = await FleetService.to.deleteDepot(dep.id.toString());
      if (res.success) {
        Get.snackbar(
          'depot_deleted_title'.tr,
          'facility_removed_msg'.trParams({'name': dep.name}),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
        );
        fetchDepots();
      } else {
        Get.snackbar(
          'delete_failed_title'.tr,
          res.message ?? 'unable_delete_depot_msg'.tr,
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
    }
  }

  void goToAddDepot() {
    Get.toNamed(Routes.ADD_DEPOT)?.then((res) {
      if (res == true) fetchDepots();
    });
  }

  void goToEditDepot(DepotItemModel dep) {
    Get.toNamed(Routes.ADD_DEPOT, arguments: dep)?.then((res) {
      if (res == true) fetchDepots();
    });
  }

  void goToDepotDetails(DepotItemModel dep) {
    Get.toNamed(Routes.DEPOT_DETAILS, arguments: dep)?.then((_) {
      fetchDepots();
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
