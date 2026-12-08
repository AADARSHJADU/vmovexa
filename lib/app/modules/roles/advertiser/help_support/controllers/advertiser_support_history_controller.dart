import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../data/services/advertiser_service.dart';

class AdvertiserSupportHistoryController extends GetxController {
  final AdvertiserService _service = AdvertiserService.to;

  final RxList<Map<String, dynamic>> allTickets = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;

  // Filter States
  final RxString activeTab = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();

  // Two-way Ticket Conversation States (matching TicketConversation.jsx)
  final RxList<Map<String, dynamic>> activeMessages = <Map<String, dynamic>>[].obs;
  final RxBool isLoadingMessages = false.obs;
  final RxBool isSendingReply = false.obs;
  final TextEditingController replyController = TextEditingController();

  // Pagination States (matching Admin panel AdvertiserSupportHistoryPage)
  final RxInt currentPage = 1.obs;
  final RxInt pageSize = 10.obs;
  final List<int> pageSizeOptions = const [5, 10, 20, 50];

  @override
  void onInit() {
    super.onInit();
    loadTickets();
  }

  @override
  void onClose() {
    searchController.dispose();
    replyController.dispose();
    super.onClose();
  }

  Future<void> loadTickets() async {
    try {
      isLoading.value = true;
      final res = await _service.getMyTickets(page: 1, limit: 100);

      if (res.success && res.data != null) {
        final d = res.data;
        if (d is List) {
          allTickets.assignAll(d.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList());
        } else if (d is Map && (d['rows'] is List || d['items'] is List || d['data'] is List)) {
          final list = (d['rows'] ?? d['items'] ?? d['data']) as List;
          allTickets.assignAll(list.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList());
        }
      }
    } catch (e) {
      debugPrint('[SupportHistory] Error loading tickets: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadTicketMessages(String ticketId) async {
    if (ticketId.trim().isEmpty) return;
    try {
      isLoadingMessages.value = true;
      activeMessages.clear();
      final res = await _service.getTicketDetails(ticketId);
      if (res.success && res.data is Map) {
        final map = res.data as Map;
        final ticketObj = map['ticket'] is Map ? map['ticket'] as Map : map;
        final rawMsgs = ticketObj['messages'] ?? map['messages'];
        if (rawMsgs is List) {
          activeMessages.assignAll(
            rawMsgs.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList(),
          );
        }
      }
    } catch (e) {
      debugPrint('[SupportHistory] Error loading ticket messages: $e');
    } finally {
      isLoadingMessages.value = false;
    }
  }

  Future<void> sendTicketReply(String ticketId) async {
    final text = replyController.text.trim();
    if (text.isEmpty || isSendingReply.value || ticketId.trim().isEmpty) return;
    try {
      isSendingReply.value = true;
      final res = await _service.replyToTicket(ticketId, body: text);
      if (res.success) {
        replyController.clear();
        if (res.data is Map) {
          final m = res.data as Map;
          final msgMap = m['message'] is Map
              ? Map<String, dynamic>.from(m['message'] as Map)
              : Map<String, dynamic>.from(m);
          activeMessages.add(msgMap);
        } else {
          await loadTicketMessages(ticketId);
        }
      } else {
        Get.snackbar(
          'error'.tr,
          res.message ?? 'failed_to_send_reply'.tr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFEF4444),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'error'.tr,
        'failed_to_send_reply'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFEF4444),
        colorText: Colors.white,
      );
    } finally {
      isSendingReply.value = false;
    }
  }

  List<Map<String, dynamic>> get filteredTickets {
    final q = searchQuery.value.trim().toLowerCase();
    final tab = activeTab.value;

    return allTickets.where((t) {
      final code = (t['code'] ?? t['id'] ?? '').toString().toLowerCase();
      final subject = (t['subject'] ?? '').toString().toLowerCase();
      final category = (t['category'] ?? '').toString().toLowerCase();

      final matchesSearch = q.isEmpty ||
          code.contains(q) ||
          subject.contains(q) ||
          category.contains(q);

      final status = (t['status'] ?? 'open').toString().toLowerCase();

      bool matchesTab = true;
      if (tab == 'Open') {
        matchesTab = status == 'open' || status == 'in_progress';
      } else if (tab == 'Resolved') {
        matchesTab = status == 'resolved';
      } else if (tab == 'Closed') {
        matchesTab = status == 'closed';
      }

      return matchesSearch && matchesTab;
    }).toList();
  }

  int get totalPages {
    final count = filteredTickets.length;
    if (count == 0) return 1;
    return (count / pageSize.value).ceil();
  }

  List<Map<String, dynamic>> get paginatedTickets {
    final list = filteredTickets;
    final from = (currentPage.value - 1) * pageSize.value;
    if (from >= list.length) {
      if (currentPage.value > 1) {
        currentPage.value = 1;
      }
      return list.take(pageSize.value).toList();
    }
    return list.skip(from).take(pageSize.value).toList();
  }

  int get paginationStartIndex {
    if (filteredTickets.isEmpty) return 0;
    return (currentPage.value - 1) * pageSize.value + 1;
  }

  int get paginationEndIndex {
    final end = currentPage.value * pageSize.value;
    return end > filteredTickets.length ? filteredTickets.length : end;
  }

  void setTab(String tab) {
    activeTab.value = tab;
    currentPage.value = 1;
  }

  void setSearch(String query) {
    searchQuery.value = query;
    currentPage.value = 1;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    currentPage.value = 1;
  }

  void setPage(int page) {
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

  void setPageSize(int newSize) {
    pageSize.value = newSize;
    currentPage.value = 1;
  }

  Color getStatusColor(String rawStatus) {
    final status = rawStatus.toLowerCase().replaceAll(' ', '_');
    switch (status) {
      case 'resolved':
        return const Color(0xFF10B981);
      case 'in_progress':
        return const Color(0xFFF59E0B);
      case 'closed':
        return const Color(0xFF64748B);
      case 'open':
      default:
        return const Color(0xFF3B82F6);
    }
  }

  String getStatusLabel(String rawStatus) {
    final status = rawStatus.toLowerCase().replaceAll(' ', '_');
    switch (status) {
      case 'resolved':
        return 'ticket_status_resolved'.tr;
      case 'in_progress':
        return 'ticket_status_in_progress'.tr;
      case 'closed':
        return 'ticket_status_closed'.tr;
      case 'open':
      default:
        return 'ticket_status_open'.tr;
    }
  }

  String getCategoryLabel(String? rawCategory) {
    final cat = (rawCategory ?? '').trim();
    switch (cat.toLowerCase()) {
      case '':
      case 'general':
        return 'category_general'.tr;
      case 'technical':
        return 'category_technical'.tr;
      case 'fastag & tolls':
        return 'category_fastag_tolls'.tr;
      case 'billing & payouts':
        return 'category_billing_payouts'.tr;
      case 'hardware & telematics':
        return 'category_hardware_telematics'.tr;
      case 'driver & fleet roster':
        return 'category_driver_roster'.tr;
      case 'route & schedule':
        return 'category_route_schedule'.tr;
      default:
        return cat;
    }
  }

  String getPriorityLabel(String? rawPriority) {
    final p = (rawPriority ?? 'medium').trim().toLowerCase();
    switch (p) {
      case 'low':
        return 'priority_low'.tr;
      case 'high':
        return 'priority_high'.tr;
      case 'urgent':
        return 'priority_urgent'.tr;
      case 'medium':
      default:
        return 'priority_medium'.tr;
    }
  }
}
