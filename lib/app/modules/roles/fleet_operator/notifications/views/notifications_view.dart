import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/notifications_controller.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../utils/fleet_op_palette.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    final c = Get.isRegistered<NotificationsController>()
        ? Get.find<NotificationsController>()
        : Get.put(NotificationsController());

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, p, c),
            Divider(color: p.divider, height: 1),
            Expanded(
              child: c.isSharedSeverityMode
                  ? _buildSharedSeverityBody(context, p, c)
                  : _buildGovernmentLegacyBody(p, c),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, FleetOpPalette p, NotificationsController c) {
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
                    style: TextStyle(
                      color: p.textPrimary,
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
                      color: p.redPillBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.red.withValues(alpha: 0.45)),
                    ),
                    child: Text(
                      '$unread ${'new_badge'.tr}',
                      style: TextStyle(
                        color: p.redText,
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
              icon: Icon(Icons.done_all_rounded, color: p.blueText, size: 20),
              tooltip: 'mark_all_as_read'.tr,
              onPressed: c.markAllAsRead,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 40),
            );
          }),
          IconButton(
            icon: Icon(Icons.tune_rounded, color: p.iconPrimary, size: 20),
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
  Widget _buildSharedSeverityBody(BuildContext context, FleetOpPalette p, NotificationsController c) {
    return RefreshIndicator(
      color: p.blue,
      backgroundColor: p.cardBg,
      onRefresh: c.loadNotifications,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildControlBar(p, c),
            const SizedBox(height: 16),
            Obx(() {
              final items = c.filteredNotifications;
              if (c.isLoading.value && items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: CircularProgressIndicator(color: p.blue),
                  ),
                );
              }

              if (items.isEmpty) {
                return _buildEmptyState(p, c);
              }

              return Column(
                children: [
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) => _buildSharedCard(p, c, items[idx]),
                  ),
                  const SizedBox(height: 14),
                  _buildPaginationFooter(context, p, c, items.length),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildControlBar(FleetOpPalette p, NotificationsController c) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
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
                          color: isSelected ? null : p.fieldBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? Colors.transparent : p.inputBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                color: isSelected ? Colors.white : p.textSecondary,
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
                                    : p.elevatedBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$count',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : p.textMuted,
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
              color: p.inputBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.inputBorder),
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: c.searchController,
                    onChanged: c.onSearchChanged,
                    style: TextStyle(color: p.textPrimary, fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'search_alerts_ph'.tr,
                      hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                Obx(() {
                  if (c.searchQuery.value.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    icon: Icon(Icons.close_rounded, color: p.textMuted, size: 16),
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

  Widget _buildSharedCard(FleetOpPalette p, NotificationsController c, AppNotification n) {
    final kind = c.severityKind(n.severity);
    final Color sevColor;
    final String sevLabel;
    if (kind == 'critical') {
      sevColor = p.red;
      sevLabel = 'critical'.tr;
    } else if (kind == 'warning') {
      sevColor = p.amber;
      sevLabel = 'warning'.tr;
    } else {
      sevColor = p.blue;
      sevLabel = 'info_tab_label'.tr;
    }

    return Obx(() {
      final isUnread = n.isUnread.value;
      return Container(
        decoration: BoxDecoration(
          color: isUnread ? (p.isDark ? const Color(0xFF1E293B) : const Color(0xFFEFF6FF)) : p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isUnread
                ? p.blue.withValues(alpha: 0.4)
                : p.cardBorder,
            width: isUnread ? 1.2 : 1.0,
          ),
          boxShadow: p.cardShadows,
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
                          ? p.bluePillBg
                          : p.fieldBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isUnread
                            ? p.blue.withValues(alpha: 0.35)
                            : p.inputBorder,
                      ),
                    ),
                    child: Icon(
                      Icons.notifications_none_rounded,
                      color: isUnread ? p.blueText : p.textMuted,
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
                                style: TextStyle(
                                  color: p.textPrimary,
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
                                decoration: BoxDecoration(
                                  color: p.blue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          n.body,
                          style: TextStyle(
                            color: p.textSecondary,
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
                              style: TextStyle(
                                color: p.textMuted,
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
                                          Icon(Icons.check_rounded, color: p.green, size: 15),
                                          const SizedBox(width: 3),
                                          Text(
                                            'mark_as_read'.tr,
                                            style: TextStyle(
                                              color: p.green,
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
                                  icon: Icon(Icons.delete_outline_rounded, color: p.red, size: 17),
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

  Widget _buildPaginationFooter(BuildContext context, FleetOpPalette p, NotificationsController c, int visibleCount) {
    return Obx(() {
      final current = c.currentPage.value;
      final total = c.totalPages.value;
      final totalAll = c.totalItems.value;
      final size = c.pageSize.value;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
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
                  style: TextStyle(color: p.textSecondary, fontSize: 11),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'per_page_label'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 10.5),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.inputBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.inputBorder),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: size,
                          isDense: true,
                          dropdownColor: p.cardBg,
                          style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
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
                      color: current > 1 ? p.iconPrimary : p.textSubtle,
                      onPressed: current > 1 ? c.prevPage : null,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$current / $total',
                      style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded, size: 20),
                      color: current < total ? p.iconPrimary : p.textSubtle,
                      onPressed: current < total ? c.nextPage : null,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ),
            Divider(color: p.divider, height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _confirmClearAll(context, p, c),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'clear_all_notifications_btn'.tr,
                  style: TextStyle(
                    color: p.red,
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

  void _confirmClearAll(BuildContext context, FleetOpPalette p, NotificationsController c) {
    Get.dialog(
      AlertDialog(
        backgroundColor: p.dialogBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'clear_all_notifications_btn'.tr,
          style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'clear_all_notifications_confirm'.tr,
          style: TextStyle(color: p.textSecondary, fontSize: 12.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('cancel'.tr, style: TextStyle(color: p.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              c.clearAllNotifications();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: p.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('confirm'.tr, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(FleetOpPalette p, NotificationsController c) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.inputBorder),
            ),
            child: Icon(Icons.notifications_none_rounded, color: p.textMuted, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            'no_notifications_found'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Obx(() {
            final q = c.searchQuery.value.trim();
            return Text(
              q.isNotEmpty
                  ? 'no_alerts_matched_query'.trParams({'query': q})
                  : 'notifications_inbox_clean'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textSecondary, fontSize: 11.5, height: 1.4),
            );
          }),
        ],
      ),
    );
  }

  // ===========================================================================
  // GOVERNMENT COMPATIBILITY LAYOUT (preserved for non-Fleet Government callers)
  // ===========================================================================
  Widget _buildGovernmentLegacyBody(FleetOpPalette p, NotificationsController c) {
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
                  _buildLegacyCapsule(p, c, 'All', 'notif_tab_all'.tr, '${c.notifications.length}'),
                  const SizedBox(width: 10),
                  _buildLegacyCapsule(p, c, 'Alerts', 'alerts_tab'.tr, '${c.notifications.where((n) => n.type == 'Alerts').length}'),
                  const SizedBox(width: 10),
                  _buildLegacyCapsule(p, c, 'Updates', 'updates_tab'.tr, '${c.notifications.where((n) => n.type == 'Updates').length}'),
                  const SizedBox(width: 10),
                  _buildLegacyCapsule(p, c, 'Reports', 'reports_tab_label'.tr, '${c.notifications.where((n) => n.type == 'Reports').length}'),
                  const SizedBox(width: 10),
                  _buildLegacyCapsule(p, c, 'System', 'system_tab'.tr, '${c.notifications.where((n) => n.type == 'System').length}'),
                ],
              );
            }),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Obx(() {
            if (c.isLoading.value) {
              return Center(
                child: CircularProgressIndicator(color: p.indigo),
              );
            }

            final all = c.filteredNotifications;
            if (all.isEmpty) {
              return RefreshIndicator(
                color: p.indigo,
                backgroundColor: p.cardBg,
                onRefresh: c.loadNotifications,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 100),
                    Icon(Icons.notifications_none_rounded, size: 54, color: p.textMuted.withValues(alpha: 0.5)),
                    const SizedBox(height: 14),
                    Center(
                      child: Text(
                        'no_notifications_found'.tr,
                        style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        'no_alerts_at_this_time'.tr,
                        style: TextStyle(color: p.textMuted, fontSize: 12),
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
              color: p.indigo,
              backgroundColor: p.cardBg,
              onRefresh: c.loadNotifications,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (todayList.isNotEmpty) ...[
                    _buildGroupHeader(p, todayLabel, todayList),
                    const SizedBox(height: 10),
                    ...todayList.map((n) => _buildGovernmentCard(p, n)),
                    const SizedBox(height: 16),
                  ],
                  if (yesterdayList.isNotEmpty) ...[
                    _buildGroupHeader(p, yesterdayLabel, yesterdayList),
                    const SizedBox(height: 10),
                    ...yesterdayList.map((n) => _buildGovernmentCard(p, n)),
                    const SizedBox(height: 16),
                  ],
                  if (thisWeekList.isNotEmpty) ...[
                    _buildGroupHeader(p, weekLabel, thisWeekList),
                    const SizedBox(height: 10),
                    ...thisWeekList.map((n) => _buildGovernmentCard(p, n)),
                    const SizedBox(height: 16),
                  ],
                  if (earlierList.isNotEmpty) ...[
                    _buildGroupHeader(p, earlierLabel, earlierList),
                    const SizedBox(height: 10),
                    ...earlierList.map((n) => _buildGovernmentCard(p, n)),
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

  Widget _buildGroupHeader(FleetOpPalette p, String title, List<AppNotification> items) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
        ),
        Text(
          'unread_count'.trParams({'count': items.where((n) => n.isUnread.value).length.toString()}),
          style: TextStyle(color: p.blueText, fontSize: 10.5, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildLegacyCapsule(FleetOpPalette p, NotificationsController c, String filterId, String label, String count) {
    return Obx(() {
      final isSelected = c.activeFilter.value == filterId;
      return GestureDetector(
        onTap: () => c.activeFilter.value = filterId,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isSelected ? p.indigoPillBg : p.cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? p.indigo : p.cardBorder,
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
                  color: isSelected ? p.indigoText : p.textSecondary,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected ? p.indigo : p.blue,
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

  Widget _buildGovernmentCard(FleetOpPalette p, AppNotification n) {
    IconData cardIcon;
    Color iconColor;
    switch (n.type) {
      case 'Alerts':
        cardIcon = Icons.warning_rounded;
        iconColor = p.red;
        break;
      case 'Updates':
        cardIcon = Icons.trending_up_rounded;
        iconColor = p.green;
        break;
      case 'Reports':
        cardIcon = Icons.description_outlined;
        iconColor = p.blue;
        break;
      case 'System':
        cardIcon = Icons.settings_outlined;
        iconColor = p.textMuted;
        break;
      default:
        cardIcon = Icons.notifications_none_rounded;
        iconColor = p.textMuted;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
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
                color: n.isUnread.value ? p.blue : Colors.transparent,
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
                        style: TextStyle(color: p.textPrimary, fontSize: 12.5, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      n.time.contains(',') ? n.time.split(',').last.trim() : n.time,
                      style: TextStyle(color: p.textMuted, fontSize: 9.5),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  n.body,
                  style: TextStyle(color: p.textSecondary, fontSize: 10.5, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, color: p.textMuted, size: 16),
        ],
      ),
    );
  }
}
