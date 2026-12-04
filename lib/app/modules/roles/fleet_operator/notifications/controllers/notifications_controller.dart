import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/services/fleet_service.dart';
import 'package:vmovexa/app/modules/auth/login/controllers/login_controller.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String time;
  final String formattedTime;
  final String type; // 'Alerts', 'Maintenance', 'Trips', 'System', 'Updates' or 'Campaigns', 'Payments'
  final String severity; // 'CRITICAL', 'WARNING', 'INFO'
  final String? actionUrl;
  final String? actionText;
  final RxBool isUnread;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.formattedTime,
    required this.type,
    this.severity = 'INFO',
    this.actionUrl,
    this.actionText,
    bool isUnread = true,
  }) : isUnread = isUnread.obs;
}

class NotificationsController extends GetxController {
  final RxString activeFilter = 'All'.obs;
  final RxBool yesterdayExpanded = true.obs;
  final RxBool isLoading = false.obs;

  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();
  Timer? _searchDebounce;

  // Pagination state matching Admin Panel SharedNotificationsView (pageSize [6, 10, 20, 50], default 6)
  final RxInt currentPage = 1.obs;
  final RxInt pageSize = 6.obs;
  final List<int> pageSizeOptions = const [6, 10, 20, 50];
  final RxInt totalItems = 0.obs;
  final RxInt totalPages = 1.obs;

  // Server stats counts matching meta.stats: { all, unread, critical, warning, info }
  final RxInt statAll = 0.obs;
  final RxInt statUnread = 0.obs;
  final RxInt statCritical = 0.obs;
  final RxInt statWarning = 0.obs;
  final RxInt statInfo = 0.obs;

  final RxList<AppNotification> notifications = <AppNotification>[].obs;
  final RxList<AppNotification> filteredNotifications = <AppNotification>[].obs;

  bool get isGovernmentRole => LoginController.currentRole == 'Government';
  bool get isSharedSeverityMode => !isGovernmentRole;

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
    ever(activeFilter, (_) {
      if (!isSharedSeverityMode) {
        _filterNotifications();
      }
    });
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    super.onClose();
  }

  void setTab(String tab) {
    if (activeFilter.value == tab && !isSharedSeverityMode) return;
    activeFilter.value = tab;
    if (isSharedSeverityMode) {
      currentPage.value = 1;
      loadNotifications();
    } else {
      _filterNotifications();
    }
  }

  void onSearchChanged(String val) {
    searchQuery.value = val;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      currentPage.value = 1;
      if (isSharedSeverityMode) {
        loadNotifications();
      } else {
        _filterNotifications();
      }
    });
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchQuery.value = '';
    currentPage.value = 1;
    if (isSharedSeverityMode) {
      loadNotifications();
    } else {
      _filterNotifications();
    }
  }

  void setPage(int page) {
    if (page >= 1 && page <= totalPages.value && page != currentPage.value) {
      currentPage.value = page;
      loadNotifications();
    }
  }

  void prevPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
      loadNotifications();
    }
  }

  void nextPage() {
    if (currentPage.value < totalPages.value) {
      currentPage.value++;
      loadNotifications();
    }
  }

  void setPageSize(int size) {
    if (pageSize.value == size) return;
    pageSize.value = size;
    currentPage.value = 1;
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    isLoading.value = true;
    try {
      final useShared = isSharedSeverityMode;
      final filter = activeFilter.value;
      final res = await FleetService.to.getNotifications(
        page: useShared ? currentPage.value : 1,
        limit: useShared ? pageSize.value : 100,
        search: useShared && searchQuery.value.trim().isNotEmpty ? searchQuery.value.trim() : null,
        read: useShared && filter == 'Unread' ? 'unread' : null,
        severity: (useShared && filter != 'All' && filter != 'Unread') ? filter.toLowerCase() : null,
      );

      if (res.success && res.data != null) {
        final list = res.data!.map((n) {
          final meta = n.metadata;
          return AppNotification(
            id: n.id,
            title: n.title,
            body: n.body,
            time: _formatNotificationTime(n.createdAt),
            formattedTime: n.createdAt.isNotEmpty ? n.formattedTime : 'just_now'.tr,
            type: n.type.isNotEmpty ? n.type : 'Alerts',
            severity: n.severity,
            actionUrl: meta['action_url']?.toString(),
            actionText: meta['action_text']?.toString(),
            isUnread: !n.isRead.value,
          );
        }).toList();
        notifications.assignAll(list);

        final metaMap = res.meta;
        if (metaMap != null) {
          final rawStats = metaMap['stats'];
          if (rawStats is Map) {
            statAll.value = _asInt(rawStats['all']) ?? list.length;
            statUnread.value = _asInt(rawStats['unread']) ?? list.where((n) => n.isUnread.value).length;
            statCritical.value = _asInt(rawStats['critical']) ?? 0;
            statWarning.value = _asInt(rawStats['warning']) ?? 0;
            statInfo.value = _asInt(rawStats['info']) ?? 0;
          } else {
            _syncStatsFromList(list);
          }

          final total = _asInt(metaMap['total']) ?? list.length;
          totalItems.value = total;
          final pages = _asInt(metaMap['totalPages']) ?? ((total / pageSize.value).ceil());
          totalPages.value = pages < 1 ? 1 : pages;
        } else {
          _syncStatsFromList(list);
          totalItems.value = list.length;
          final pages = (list.length / pageSize.value).ceil();
          totalPages.value = pages < 1 ? 1 : pages;
        }
      } else {
        notifications.clear();
        totalItems.value = 0;
        totalPages.value = 1;
      }
    } catch (e) {
      debugPrint('Error loading notifications: $e');
      notifications.clear();
      totalItems.value = 0;
      totalPages.value = 1;
    } finally {
      _filterNotifications();
      isLoading.value = false;
    }
  }

  int? _asInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  void _syncStatsFromList(List<AppNotification> list) {
    statAll.value = list.length;
    statUnread.value = list.where((n) => n.isUnread.value).length;
    statCritical.value = list.where((n) => severityKind(n.severity) == 'critical').length;
    statWarning.value = list.where((n) => severityKind(n.severity) == 'warning').length;
    statInfo.value = list.where((n) => severityKind(n.severity) == 'info').length;
  }

  String severityKind(String severity) {
    final norm = severity.trim().toLowerCase();
    if (['critical', 'error', 'danger', 'emergency'].contains(norm)) return 'critical';
    if (['warning', 'warn'].contains(norm)) return 'warning';
    return 'info';
  }

  String _formatNotificationTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'today'.tr;
    try {
      final dt = DateTime.parse(dateStr).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);

      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final period = dt.hour >= 12 ? 'PM' : 'AM';
      final min = dt.minute.toString().padLeft(2, '0');
      final timePart = '$hour:$min $period';

      if (diff.inDays == 0 && now.day == dt.day) {
        return '${'today'.tr}, $timePart';
      } else if (diff.inDays <= 1 || (diff.inDays == 0 && now.day != dt.day)) {
        return '${'yesterday'.tr}, $timePart';
      } else if (diff.inDays < 7) {
        return '${'this_week'.tr}, $timePart';
      } else {
        return '${'earlier'.tr}, ${dt.day}/${dt.month}/${dt.year}';
      }
    } catch (_) {
      return dateStr;
    }
  }

  void _filterNotifications() {
    if (isSharedSeverityMode) {
      filteredNotifications.assignAll(notifications);
      return;
    }
    String filter = activeFilter.value;
    if (filter == 'All') {
      filteredNotifications.assignAll(notifications);
    } else {
      filteredNotifications.assignAll(
        notifications.where((n) => n.type.toLowerCase() == filter.toLowerCase()).toList(),
      );
    }
  }

  int get unreadCount => isSharedSeverityMode ? statUnread.value : notifications.where((n) => n.isUnread.value).length;

  Future<void> markAsRead(AppNotification n) async {
    if (!n.isUnread.value) return;
    n.isUnread.value = false;
    if (statUnread.value > 0) statUnread.value--;

    try {
      final res = await FleetService.to.markNotificationRead(n.id);
      if (res.success) {
        Get.snackbar(
          'success'.tr,
          'notification_marked_read'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        n.isUnread.value = true;
        statUnread.value++;
        Get.snackbar(
          'error'.tr,
          res.message ?? 'mark_read_failed'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      n.isUnread.value = true;
      statUnread.value++;
    }
  }

  Future<void> markAllAsRead() async {
    for (var n in notifications) {
      n.isUnread.value = false;
    }
    statUnread.value = 0;
    _filterNotifications();
    try {
      await FleetService.to.markAllNotificationsRead();
    } catch (_) {}
    Get.snackbar(
      'notifications_read_title'.tr,
      'all_notifications_marked_read'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF10B981),
      colorText: Colors.white,
    );
  }

  Future<void> deleteItem(AppNotification n) async {
    try {
      final res = await FleetService.to.deleteNotification(n.id);
      if (res.success) {
        notifications.remove(n);
        filteredNotifications.remove(n);
        if (statAll.value > 0) statAll.value--;
        if (totalItems.value > 0) totalItems.value--;
        if (n.isUnread.value && statUnread.value > 0) statUnread.value--;
        final kind = severityKind(n.severity);
        if (kind == 'critical' && statCritical.value > 0) statCritical.value--;
        if (kind == 'warning' && statWarning.value > 0) statWarning.value--;
        if (kind == 'info' && statInfo.value > 0) statInfo.value--;

        if (notifications.isEmpty && currentPage.value > 1) {
          currentPage.value--;
        }
        await loadNotifications();

        Get.snackbar(
          'success'.tr,
          'notification_removed_msg'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_remove_notification'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'error'.tr,
        'failed_remove_notification'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  Future<void> clearAllNotifications() async {
    try {
      final res = await FleetService.to.clearAllNotifications();
      if (res.success) {
        notifications.clear();
        filteredNotifications.clear();
        statAll.value = 0;
        statUnread.value = 0;
        statCritical.value = 0;
        statWarning.value = 0;
        statInfo.value = 0;
        totalItems.value = 0;
        totalPages.value = 1;
        currentPage.value = 1;

        Get.snackbar(
          'success'.tr,
          'all_notifications_cleared'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_clear_notifications'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'error'.tr,
        'failed_clear_notifications'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  void toggleYesterdayExpanded() {
    yesterdayExpanded.value = !yesterdayExpanded.value;
  }
}
