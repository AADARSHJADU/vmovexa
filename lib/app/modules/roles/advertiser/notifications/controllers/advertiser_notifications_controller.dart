import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/models/notification_model.dart';
import '../../../../../data/services/advertiser_service.dart';

class AdvertiserNotificationItem {
  final String id;
  final String title;
  final String desc;
  final String category; // 'Campaigns' | 'Payments' | 'System'
  final String
  icon; // 'check' | 'live' | 'payment' | 'invoice' | 'alert' | 'report' | 'complete'
  final String time;
  final RxBool isRead;
  final DateTime? createdAt;

  AdvertiserNotificationItem({
    required this.id,
    required this.title,
    required this.desc,
    required this.category,
    required this.icon,
    required this.time,
    bool isRead = false,
    this.createdAt,
  }) : isRead = isRead.obs;
}

class AdvertiserNotificationsController extends GetxController {
  final AdvertiserService _service = AdvertiserService.to;

  // Master observable lists
  final RxList<AdvertiserNotificationItem> allNotifications =
      <AdvertiserNotificationItem>[].obs;
  final RxBool isLoading = false.obs;

  // Filter Tabs: 'All' | 'Campaigns' | 'Payments' | 'System'
  final RxString activeTab = 'All'.obs;

  // Search state
  final RxString searchQuery = ''.obs;

  // Pagination state (Admin panel defaults: 6 items per page, options [6, 10, 20, 50])
  final RxInt currentPage = 1.obs;
  final RxInt pageSize = 6.obs;
  final List<int> pageSizeOptions = const [6, 10, 20, 50];

  @override
  void onInit() {
    super.onInit();
    loadNotifications();
  }

  // --- Dynamic Tab Counts ---
  int get allCount => allNotifications.length;
  int get unreadCount => allNotifications.where((n) => !n.isRead.value).length;
  int get campaignsCount =>
      allNotifications.where((n) => n.category == 'Campaigns').length;
  int get paymentsCount =>
      allNotifications.where((n) => n.category == 'Payments').length;
  int get systemCount =>
      allNotifications.where((n) => n.category == 'System').length;

  // --- Filtered and Paginated Items ---
  List<AdvertiserNotificationItem> get filteredNotifications {
    final q = searchQuery.value.toLowerCase().trim();
    final tab = activeTab.value;

    return allNotifications.where((n) {
      final matchesTab = tab == 'All' || n.category == tab;
      final matchesSearch =
          q.isEmpty ||
              n.title.toLowerCase().contains(q) ||
              n.desc.toLowerCase().contains(q);
      return matchesTab && matchesSearch;
    }).toList();
  }

  int get totalPages =>
      max(1, (filteredNotifications.length / pageSize.value).ceil());

  List<AdvertiserNotificationItem> get paginatedNotifications {
    final filtered = filteredNotifications;
    final size = pageSize.value;
    final startIndex = (currentPage.value - 1) * size;
    if (startIndex >= filtered.length) return [];
    final endIndex = min(startIndex + size, filtered.length);
    return filtered.sublist(startIndex, endIndex);
  }

  void setPageSize(int newSize) {
    pageSize.value = newSize;
    currentPage.value = 1;
  }

  void setTab(String tab) {
    activeTab.value = tab;
    currentPage.value = 1;
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    currentPage.value = 1;
  }

  void clearSearch() {
    searchQuery.value = '';
    currentPage.value = 1;
  }

  void goToPage(int page) {
    if (page >= 1 && page <= totalPages) {
      currentPage.value = page;
    }
  }

  void nextPage() {
    if (currentPage.value < totalPages) {
      currentPage.value++;
    }
  }

  void prevPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
    }
  }

  /// Load from GET /api/v1/notifications
  Future<void> loadNotifications() async {
    try {
      isLoading.value = true;
      final res = await _service.getNotifications(page: 1, limit: 50);

      if (res.success && res.data != null && res.data!.isNotEmpty) {
        final items = res.data!.map((n) => _mapFromApiModel(n)).toList();
        allNotifications.assignAll(items);
      } else {
        allNotifications.clear();
      }
    } catch (e) {
      debugPrint('[AdvertiserNotifications] Error loading: $e');
    } finally {
      isLoading.value = false;
      // Adjust current page if needed
      if (currentPage.value > totalPages) {
        currentPage.value = totalPages;
      }
    }
  }

  /// Mark single notification as read: POST /api/v1/notifications/:id/read
  Future<void> markAsRead(AdvertiserNotificationItem item) async {
    if (item.isRead.value) return;
    item.isRead.value = true;

    try {
      final res = await _service.markNotificationRead(item.id);
      if (res.success) {
        await loadNotifications();
        Get.snackbar(
          'success'.tr,
          'notification_marked_read'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
        );
      } else {
        item.isRead.value = false;
        Get.snackbar(
          'error'.tr,
          res.message ?? 'mark_read_failed'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
        );
      }
    } catch (e) {
      debugPrint('[AdvertiserNotifications] Error marking read: $e');
    }
  }

  /// Mark all notifications as read: POST /api/v1/notifications/read-all
  Future<void> markAllAsRead() async {
    for (var n in allNotifications) {
      n.isRead.value = true;
    }

    try {
      final res = await _service.markAllNotificationsRead();
      if (res.success) {
        await loadNotifications();
        Get.snackbar('updated_title'.tr,
          'all_notifications_marked_read'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF10B981),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
          margin: const EdgeInsets.all(16),
          borderRadius: 10,
        );
      }
    } catch (e) {
      debugPrint('[AdvertiserNotifications] Error markAllRead: $e');
    }
  }

  static const Set<String> _validIcons = {
    'check',
    'live',
    'payment',
    'invoice',
    'alert',
    'report',
    'complete',
  };

  AdvertiserNotificationItem _mapFromApiModel(AppNotificationModel n) {
    final rawCat = (n.category ?? '').trim();
    String category = 'System';
    if (rawCat.toLowerCase() == 'campaigns') {
      category = 'Campaigns';
    } else if (rawCat.toLowerCase() == 'payments') {
      category = 'Payments';
    } else if (rawCat.toLowerCase() == 'system') {
      category = 'System';
    } else if (rawCat.isNotEmpty) {
      category = rawCat;
    }

    final rawIcon = (n.rawType ?? '').trim().toLowerCase();
    final iconType = _validIcons.contains(rawIcon) ? rawIcon : 'alert';

    return AdvertiserNotificationItem(
      id: n.id,
      title: n.title,
      desc: n.body.trim().isNotEmpty ? n.body : '—',
      category: category,
      icon: iconType,
      time: n.createdAt.trim().isNotEmpty ? n.formattedTime : 'just_now'.tr,
      isRead: n.isRead.value,
    );
  }

  String getCategoryLabel(String category) {
    switch (category.toLowerCase()) {
      case 'campaigns':
        return 'campaigns_tab'.tr;
      case 'payments':
        return 'payments_tab'.tr;
      case 'system':
      default:
        return 'system_tab'.tr;
    }
  }
}
