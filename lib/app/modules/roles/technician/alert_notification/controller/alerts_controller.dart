import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/api_response_model.dart';
import 'package:vmovexa/app/data/models/notification_model.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/data/services/technician_service.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import '../model/alert_item_model.dart';

class AlertsController extends GetxController {
  // ---------------- Loading ----------------
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;

  // ---------------- Search ----------------
  final RxString searchQuery = ''.obs;

  // ---------------- Filter ----------------
  final Rx<AlertSeverity?> activeSeverityFilter = Rx<AlertSeverity?>(null);

  // ---------------- Alerts ----------------
  final RxList<AlertItem> allAlerts = <AlertItem>[].obs;

  // Pagination — how many of the filtered list are currently visible
  final RxInt visibleCount = 5.obs;
  static const int pageSize = 5;

  List<AlertItem> get filteredAlerts {
    var list = allAlerts.toList();

    if (searchQuery.value.trim().isNotEmpty) {
      final q = searchQuery.value.trim().toLowerCase();
      list = list.where((a) =>
          a.title.toLowerCase().contains(q) ||
          a.message.toLowerCase().contains(q) ||
          a.deviceId.toLowerCase().contains(q) ||
          a.vehicleNumber.toLowerCase().contains(q)).toList();
    }

    if (activeSeverityFilter.value != null) {
      list = list.where((a) => a.severity == activeSeverityFilter.value).toList();
    }

    return list;
  }

  List<AlertItem> get visibleAlerts {
    final list = filteredAlerts;
    return list.take(visibleCount.value).toList();
  }

  bool get canLoadMore => visibleCount.value < filteredAlerts.length;

  // ---------------- Summary counts (based on full unfiltered list) ----------------
  int get criticalCount => allAlerts.where((a) => a.severity == AlertSeverity.critical).length;
  int get warningCount => allAlerts.where((a) => a.severity == AlertSeverity.warning).length;
  int get infoCount => allAlerts.where((a) => a.severity == AlertSeverity.info).length;
  int get resolvedCount => allAlerts.where((a) => a.severity == AlertSeverity.resolved).length;

  @override
  void onInit() {
    super.onInit();
    fetchAlerts();
  }

  Future<void> fetchAlerts() async {
    isLoading.value = true;
    try {
      ApiResponseModel<List<AppNotificationModel>>? res;
      if (Get.isRegistered<TechnicianService>()) {
        res = await TechnicianService.to.getNotifications(limit: 50);
      } else if (Get.isRegistered<FleetService>()) {
        res = await FleetService.to.getNotifications(limit: 50);
      }

      if (res != null && res.success && res.data != null && res.data!.isNotEmpty) {
        final mapped = res.data!.map((n) {
          AlertSeverity sev = AlertSeverity.info;
          final typeStr = n.type.toLowerCase();
          if (typeStr.contains('critical') || typeStr.contains('error') || typeStr.contains('danger')) {
            sev = AlertSeverity.critical;
          } else if (typeStr.contains('warn')) {
            sev = AlertSeverity.warning;
          } else if (typeStr.contains('resolve') || typeStr.contains('success')) {
            sev = AlertSeverity.resolved;
          }

          return AlertItem(
            id: n.id,
            title: n.title,
            message: n.body,
            deviceId: n.metadata['deviceId']?.toString() ?? 'VMX-DEV-${n.id}',
            vehicleNumber: n.metadata['vehicleNumber']?.toString() ?? 'Fleet Vehicle',
            depotLocation: n.metadata['depot']?.toString() ?? 'Depot',
            timestamp: DateTime.tryParse(n.createdAt) ?? DateTime.now(),
            severity: sev,
            isRead: n.isRead.value,
          );
        }).toList();
        allAlerts.assignAll(mapped);
        visibleCount.value = pageSize;
        return;
      }
      allAlerts.clear();
      visibleCount.value = pageSize;
    } catch (_) {
      allAlerts.clear();
      visibleCount.value = pageSize;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onRefresh() async {
    visibleCount.value = pageSize;
    await fetchAlerts();
  }

  // ---------------- Search / filter actions ----------------
  void onSearchChanged(String value) {
    searchQuery.value = value;
    visibleCount.value = pageSize;
  }

  void onFilterSeverity(AlertSeverity? severity) {
    activeSeverityFilter.value = severity;
    visibleCount.value = pageSize;
  }

  void clearFilter() {
    activeSeverityFilter.value = null;
    visibleCount.value = pageSize;
  }

  void onOpenFilterSheet() {
    // Hook this up to a bottom sheet / dialog calling onFilterSeverity()
  }

  // ---------------- Load more ----------------
  Future<void> onLoadMore() async {
    if (!canLoadMore || isLoadingMore.value) return;
    isLoadingMore.value = true;
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      visibleCount.value += pageSize;
    } finally {
      isLoadingMore.value = false;
    }
  }

  // ---------------- Read state ----------------
  void onAlertTap(AlertItem alert) {
    alert.isRead = true;
    allAlerts.refresh();
    try {
      if (Get.isRegistered<TechnicianService>()) {
        TechnicianService.to.markNotificationRead(alert.id);
      } else if (Get.isRegistered<FleetService>()) {
        FleetService.to.markNotificationRead(alert.id);
      }
    } catch (_) {}
    Get.toNamed(Routes.DEVICE_DIAGNOSTICS, arguments: {
      'deviceId': alert.deviceId,
      'deviceType': 'Display Device',
      'vehicleNumber': alert.vehicleNumber,
    });
  }

  void onMarkAllAsRead() {
    for (final alert in allAlerts) {
      alert.isRead = true;
    }
    allAlerts.refresh();
    try {
      if (Get.isRegistered<TechnicianService>()) {
        TechnicianService.to.markAllNotificationsRead();
      } else if (Get.isRegistered<FleetService>()) {
        FleetService.to.markAllNotificationsRead();
      }
    } catch (_) {}
  }

  void onBackPressed() => Get.back();

  // ---------------- Timestamp formatting ----------------
  String formatTimestamp(DateTime dt) {
    final now = DateTime.now();
    final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = dt.year == yesterday.year && dt.month == yesterday.month && dt.day == yesterday.day;

    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final time = '${hour12.toString().padLeft(2, '0')}:$minute $period';

    if (isToday) return time;
    if (isYesterday) return 'Yesterday $time';
    return '${dt.day}/${dt.month}/${dt.year} $time';
  }
}
