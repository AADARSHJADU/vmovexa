import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/notifications_controller.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/app_colors.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.isRegistered<NotificationsController>()
        ? Get.find<NotificationsController>()
        : Get.put(NotificationsController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, c),
            const Divider(color: Color(0xFF1E293B), height: 1),
            Expanded(
              child: c.isSharedSeverityMode
                  ? _buildSharedSeverityBody(context, c)
                  : _buildGovernmentLegacyBody(c),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, NotificationsController c) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const CustomBackButton(),
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    'notifications'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Obx(() {
                  final unread = c.unreadCount;
                  if (unread <= 0) return const SizedBox.shrink();
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.45)),
                    ),
                    child: Text(
                      '$unread ${'new_badge'.tr}',
                      style: const TextStyle(
                        color: Color(0xFFFCA5A5),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Obx(() {
            if (c.unreadCount <= 0) return const SizedBox.shrink();
            return IconButton(
              icon: const Icon(Icons.done_all_rounded, color: Color(0xFF60A5FA), size: 20),
              tooltip: 'mark_all_as_read'.tr,
              onPressed: c.markAllAsRead,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 40),
            );
          }),
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
            tooltip: 'alert_preferences'.tr,
            onPressed: () => Get.toNamed(Routes.NOTIFICATION_SETTINGS),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 40),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // ADMIN PANEL PARITY BODY FOR FLEET OPERATOR (SharedNotificationsView.jsx)
  // ===========================================================================
  Widget _buildSharedSeverityBody(BuildContext context, NotificationsController c) {
    return RefreshIndicator(
      color: const Color(0xFF2563EB),
      backgroundColor: AppColors.cardBg,
      onRefresh: c.loadNotifications,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildControlBar(c),
            const SizedBox(height: 16),
            Obx(() {
              final items = c.filteredNotifications;
              if (c.isLoading.value && items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF2563EB)),
                  ),
                );
              }

              if (items.isEmpty) {
                return _buildEmptyState(c);
              }

              return Column(
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) => _buildSharedCard(c, items[idx]),
                  ),
                  const SizedBox(height: 14),
                  _buildPaginationFooter(context, c, items.length),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildControlBar(NotificationsController c) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Obx(() {
            final active = c.activeFilter.value;
            final tabs = [
              {'id': 'All', 'label': 'notif_tab_all'.tr, 'count': c.statAll.value},
              {'id': 'Unread', 'label': 'notif_tab_unread'.tr, 'count': c.statUnread.value},
              {'id': 'Critical', 'label': 'critical'.tr, 'count': c.statCritical.value},
              {'id': 'Warning', 'label': 'warning'.tr, 'count': c.statWarning.value},
              {'id': 'Info', 'label': 'info_tab_label'.tr, 'count': c.statInfo.value},
            ];

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: tabs.map((tab) {
                  final id = tab['id'] as String;
                  final label = tab['label'] as String;
                  final count = tab['count'] as int;
                  final isSelected = active == id;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => c.setTab(id),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppTheme.primaryGradient : null,
                          color: isSelected ? null : const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? Colors.transparent : const Color(0xFF334155),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                color: isSelected ? Colors.white : const Color(0xFF94A3B8),
                                fontSize: 11.5,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.white.withValues(alpha: 0.25)
                                    : const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : const Color(0xFF64748B),
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
          const SizedBox(height: 12),
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                const Icon(Icons.search_rounded, color: Color(0xFF64748B), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: c.searchController,
                    onChanged: c.onSearchChanged,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'search_alerts_ph'.tr,
                      hintStyle: const TextStyle(color: Color(0xFF475569), fontSize: 11.5),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                Obx(() {
                  if (c.searchQuery.value.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 16),
                    onPressed: c.clearSearch,
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSharedCard(NotificationsController c, AppNotification n) {
    final kind = c.severityKind(n.severity);
    final Color sevColor;
    final String sevLabel;
    if (kind == 'critical') {
      sevColor = const Color(0xFFEF4444);
      sevLabel = 'critical'.tr;
    } else if (kind == 'warning') {
      sevColor = const Color(0xFFF59E0B);
      sevLabel = 'warning'.tr;
    } else {
      sevColor = const Color(0xFF3B82F6);
      sevLabel = 'info_tab_label'.tr;
    }

    return Obx(() {
      final isUnread = n.isUnread.value;
      return Container(
        decoration: BoxDecoration(
          color: isUnread ? const Color(0xFF1E293B) : AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isUnread
                ? const Color(0xFF2563EB).withValues(alpha: 0.4)
                : AppColors.cardBorder,
            width: isUnread ? 1.2 : 1.0,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isUnread ? () => c.markAsRead(n) : null,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isUnread
                          ? const Color(0xFF3B82F6).withValues(alpha: 0.16)
                          : const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isUnread
                            ? const Color(0xFF3B82F6).withValues(alpha: 0.35)
                            : const Color(0xFF334155),
                      ),
                    ),
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: isUnread ? const Color(0xFF60A5FA) : const Color(0xFF64748B),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                n.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: sevColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: sevColor.withValues(alpha: 0.4)),
                              ),
                              child: Text(
                                sevLabel,
                                style: TextStyle(
                                  color: sevColor,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (isUnread) ...[
                              const SizedBox(width: 6),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF3B82F6),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          n.body,
                          style: const TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              n.formattedTime,
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 10,
                                fontFamily: 'monospace',
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isUnread)
                                  InkWell(
                                    onTap: () => c.markAsRead(n),
                                    borderRadius: BorderRadius.circular(6),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.check_rounded, color: Color(0xFF10B981), size: 15),
                                          const SizedBox(width: 3),
                                          Text(
                                            'mark_as_read'.tr,
                                            style: const TextStyle(
                                              color: Color(0xFF10B981),
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 4),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 17),
                                  tooltip: 'delete'.tr,
                                  onPressed: () => c.deleteItem(n),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildPaginationFooter(BuildContext context, NotificationsController c, int visibleCount) {
    return Obx(() {
      final current = c.currentPage.value;
      final total = c.totalPages.value;
      final totalAll = c.totalItems.value;
      final size = c.pageSize.value;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Text(
                  'showing_alerts_pagination'.trParams({
                    'count': '$visibleCount',
                    'total': '$totalAll',
                  }),
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'per_page_label'.tr,
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 10.5),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: size,
                          isDense: true,
                          dropdownColor: const Color(0xFF1E293B),
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          items: c.pageSizeOptions
                              .map((opt) => DropdownMenuItem<int>(value: opt, child: Text('$opt')))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) c.setPageSize(v);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded, size: 20),
                      color: current > 1 ? Colors.white : const Color(0xFF475569),
                      onPressed: current > 1 ? c.prevPage : null,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$current / $total',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded, size: 20),
                      color: current < total ? Colors.white : const Color(0xFF475569),
                      onPressed: current < total ? c.nextPage : null,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ),
            const Divider(color: Color(0xFF1E293B), height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _confirmClearAll(context, c),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'clear_all_notifications_btn'.tr,
                  style: const TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  void _confirmClearAll(BuildContext context, NotificationsController c) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'clear_all_notifications_btn'.tr,
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'clear_all_notifications_confirm'.tr,
          style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, style: const TextStyle(color: Color(0xFF94A3B8))),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              c.clearAllNotifications();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('confirm'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(NotificationsController c) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: const Icon(Icons.notifications_none_rounded, color: Color(0xFF64748B), size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            'no_notifications_found'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Obx(() {
            final q = c.searchQuery.value.trim();
            return Text(
              q.isNotEmpty
                  ? 'no_alerts_matched_query'.trParams({'query': q})
                  : 'notifications_inbox_clean'.tr,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5, height: 1.4),
            );
          }),
        ],
      ),
    );
  }

  // ===========================================================================
  // GOVERNMENT COMPATIBILITY LAYOUT (preserved for non-Fleet Government callers)
  // ===========================================================================
  Widget _buildGovernmentLegacyBody(NotificationsController c) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: SizedBox(
            height: 38,
            child: Obx(() {
              return ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildLegacyCapsule(c, 'All', 'notif_tab_all'.tr, '${c.notifications.length}'),
                  const SizedBox(width: 10),
                  _buildLegacyCapsule(c, 'Alerts', 'alerts_tab'.tr, '${c.notifications.where((n) => n.type == 'Alerts').length}'),
                  const SizedBox(width: 10),
                  _buildLegacyCapsule(c, 'Updates', 'updates_tab'.tr, '${c.notifications.where((n) => n.type == 'Updates').length}'),
                  const SizedBox(width: 10),
                  _buildLegacyCapsule(c, 'Reports', 'reports_tab_label'.tr, '${c.notifications.where((n) => n.type == 'Reports').length}'),
                  const SizedBox(width: 10),
                  _buildLegacyCapsule(c, 'System', 'system_tab'.tr, '${c.notifications.where((n) => n.type == 'System').length}'),
                ],
              );
            }),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Obx(() {
            if (c.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF6366F1)),
              );
            }

            final all = c.filteredNotifications;
            if (all.isEmpty) {
              return RefreshIndicator(
                color: const Color(0xFF6366F1),
                backgroundColor: AppColors.cardBg,
                onRefresh: c.loadNotifications,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 100),
                    Icon(Icons.notifications_none_rounded, size: 54, color: Colors.grey.withValues(alpha: 0.4)),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        'no_notifications_found'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        'no_alerts_at_this_time'.tr,
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
            }

            final todayLabel = 'today'.tr;
            final yesterdayLabel = 'yesterday'.tr;
            final weekLabel = 'this_week'.tr;
            final earlierLabel = 'earlier'.tr;

            final todayList = all.where((n) => n.time.startsWith(todayLabel) || (!n.time.contains(',') && !n.time.contains(yesterdayLabel) && !n.time.contains(weekLabel) && !n.time.contains(earlierLabel))).toList();
            final yesterdayList = all.where((n) => n.time.startsWith(yesterdayLabel)).toList();
            final thisWeekList = all.where((n) => n.time.startsWith(weekLabel)).toList();
            final earlierList = all.where((n) => n.time.startsWith(earlierLabel)).toList();

            return RefreshIndicator(
              color: const Color(0xFF6366F1),
              backgroundColor: AppColors.cardBg,
              onRefresh: c.loadNotifications,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (todayList.isNotEmpty) ...[
                    _buildGroupHeader(todayLabel, todayList),
                    const SizedBox(height: 10),
                    ...todayList.map((n) => _buildGovernmentCard(n)),
                    const SizedBox(height: 16),
                  ],
                  if (yesterdayList.isNotEmpty) ...[
                    _buildGroupHeader(yesterdayLabel, yesterdayList),
                    const SizedBox(height: 10),
                    ...yesterdayList.map((n) => _buildGovernmentCard(n)),
                    const SizedBox(height: 16),
                  ],
                  if (thisWeekList.isNotEmpty) ...[
                    _buildGroupHeader(weekLabel, thisWeekList),
                    const SizedBox(height: 10),
                    ...thisWeekList.map((n) => _buildGovernmentCard(n)),
                    const SizedBox(height: 16),
                  ],
                  if (earlierList.isNotEmpty) ...[
                    _buildGroupHeader(earlierLabel, earlierList),
                    const SizedBox(height: 10),
                    ...earlierList.map((n) => _buildGovernmentCard(n)),
                    const SizedBox(height: 20),
                  ],
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildGroupHeader(String title, List<AppNotification> items) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
        ),
        Text(
          'unread_count'.trParams({'count': items.where((n) => n.isUnread.value).length.toString()}),
          style: const TextStyle(color: AppColors.textLink, fontSize: 10.5, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildLegacyCapsule(NotificationsController c, String filterId, String label, String count) {
    return Obx(() {
      final isSelected = c.activeFilter.value == filterId;
      return GestureDetector(
        onTap: () => c.activeFilter.value = filterId,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF6366F1).withValues(alpha: 0.12) : AppColors.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? const Color(0xFF6366F1) : AppColors.cardBorder,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF6366F1) : const Color(0xFF3B82F6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count,
                  style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildGovernmentCard(AppNotification n) {
    IconData cardIcon;
    Color iconColor;
    switch (n.type) {
      case 'Alerts':
        cardIcon = Icons.warning_rounded;
        iconColor = const Color(0xFFEF4444);
        break;
      case 'Updates':
        cardIcon = Icons.trending_up_rounded;
        iconColor = const Color(0xFF10B981);
        break;
      case 'Reports':
        cardIcon = Icons.description_outlined;
        iconColor = const Color(0xFF3B82F6);
        break;
      case 'System':
        cardIcon = Icons.settings_outlined;
        iconColor = const Color(0xFF64748B);
        break;
      default:
        cardIcon = Icons.notifications_none_rounded;
        iconColor = Colors.grey;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(
            () => Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(top: 14, right: 10),
              decoration: BoxDecoration(
                color: n.isUnread.value ? const Color(0xFF3B82F6) : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(cardIcon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        n.title,
                        style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      n.time.contains(',') ? n.time.split(',').last.trim() : n.time,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 9.5),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  n.body,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 10.5, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 16),
        ],
      ),
    );
  }
}
