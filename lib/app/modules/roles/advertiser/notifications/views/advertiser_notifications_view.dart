import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_palette.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../controllers/advertiser_notifications_controller.dart';

class AdvertiserNotificationsView extends GetView<AdvertiserNotificationsController> {
  const AdvertiserNotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(context, p),
            Divider(color: p.divider, height: 1),

            // Content
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.loadNotifications,
                color: p.blue,
                backgroundColor: p.cardBg,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Control Bar: Filter Tabs & Search
                      _buildControlBar(p),
                      const SizedBox(height: 16),

                      // Notification List / Empty State
                      Obx(() {
                        if (controller.isLoading.value) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: CircularProgressIndicator(color: p.blue),
                            ),
                          );
                        }

                        final items = controller.paginatedNotifications;
                        if (items.isEmpty) {
                          return _buildEmptyState(p);
                        }

                        return Column(
                          children: [
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: items.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 10),
                              itemBuilder: (ctx, i) {
                                return _buildNotificationCard(p, items[i]);
                              },
                            ),
                            const SizedBox(height: 16),

                            // Pagination Controls
                            _buildPaginationBar(p),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // TOP BAR
  // ==========================================================
  Widget _buildTopBar(BuildContext context, AdvertiserPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const CustomBackButton(),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'notifications_alerts_title'.tr,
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
                      final unread = controller.unreadCount;
                      if (unread == 0) return const SizedBox.shrink();
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.bluePillBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.blue.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          '$unread ${'new_badge'.tr}',
                          style: TextStyle(
                            color: p.blueText,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'notifications_alerts_sub'.tr,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // Actions: Preferences & Mark All Read
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.tune_rounded, color: p.iconSecondary, size: 20),
                tooltip: 'notification_preferences'.tr,
                onPressed: () => Get.toNamed(Routes.ADVERTISER_NOTIFICATION_SETTINGS),
              ),
              Obx(() {
                if (controller.unreadCount == 0) return const SizedBox.shrink();
                return IconButton(
                  icon: Icon(Icons.done_all_rounded, color: p.blueText, size: 20),
                  tooltip: 'mark_all_read'.tr,
                  onPressed: controller.markAllAsRead,
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // CONTROL BAR: TABS & SEARCH
  // ==========================================================
  Widget _buildControlBar(AdvertiserPalette p) {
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
          // Filter Tabs (Horizontal Scrollable)
          Obx(() {
            final active = controller.activeTab.value;
            final tabs = [
              {'id': 'All', 'label': 'tab_all'.tr, 'count': controller.allCount},
              {'id': 'Campaigns', 'label': 'campaigns_tab'.tr, 'count': controller.campaignsCount},
              {'id': 'Payments', 'label': 'payments_tab'.tr, 'count': controller.paymentsCount},
              {'id': 'System', 'label': 'system_tab'.tr, 'count': controller.systemCount},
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
                      onTap: () => controller.setTab(id),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppTheme.primaryGradient : null,
                          color: isSelected ? null : p.fieldBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? Colors.transparent : p.borderStrong,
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

          // Search Field
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.borderStrong),
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    onChanged: controller.onSearchChanged,
                    style: TextStyle(color: p.textPrimary, fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'search_campaign_alerts_hint'.tr,
                      hintStyle: TextStyle(color: p.textSubtle, fontSize: 11.5),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                Obx(() {
                  if (controller.searchQuery.value.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    icon: Icon(Icons.close_rounded, color: p.textMuted, size: 16),
                    onPressed: controller.clearSearch,
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // NOTIFICATION CARD
  // ==========================================================
  Widget _buildNotificationCard(AdvertiserPalette p, AdvertiserNotificationItem item) {
    final iconConfig = _getIconConfig(item.icon);

    return Obx(() {
      final isRead = item.isRead.value;

      return Container(
        decoration: BoxDecoration(
          color: isRead
              ? p.cardBg
              : (p.isDark ? const Color(0xFF1E293B) : p.bluePillBg.withValues(alpha: 0.45)),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isRead ? p.cardBorder : p.blue.withValues(alpha: 0.4),
            width: isRead ? 1.0 : 1.2,
          ),
          boxShadow: p.cardShadows,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => controller.markAsRead(item),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type Icon
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: iconConfig.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: iconConfig.color.withValues(alpha: 0.3)),
                    ),
                    child: Icon(iconConfig.icon, color: iconConfig.color, size: 18),
                  ),
                  const SizedBox(width: 12),

                  // Message Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Category Tag
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: p.fieldBg,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: p.borderStrong),
                                ),
                                child: Text(
                                  controller.getCategoryLabel(item.category),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: p.textSecondary, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            if (!isRead) ...[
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
                        const SizedBox(height: 4),
                        Text(
                          item.desc,
                          style: TextStyle(
                            color: p.textBody,
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.time,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 10,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                            if (!isRead)
                              InkWell(
                                onTap: () => controller.markAsRead(item),
                                borderRadius: BorderRadius.circular(6),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  child: Row(
                                    children: [
                                      Icon(Icons.check_rounded, color: p.greenText, size: 14),
                                      const SizedBox(width: 2),
                                      Text('mark_as_read'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.greenText, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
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

  // ==========================================================
  // PAGINATION BAR
  // ==========================================================
  Widget _buildPaginationBar(AdvertiserPalette p) {
    return Obx(() {
      final current = controller.currentPage.value;
      final total = controller.totalPages;
      final totalFiltered = controller.filteredNotifications.length;
      final size = controller.pageSize.value;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            Text(
              'showing_alerts_pagination'.trParams({
                'count': '${controller.paginatedNotifications.length}',
                'total': '$totalFiltered',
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
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.borderStrong),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: size,
                      isDense: true,
                      dropdownColor: p.dialogBg,
                      style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                      items: controller.pageSizeOptions
                          .map((opt) => DropdownMenuItem<int>(value: opt, child: Text('$opt')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) controller.setPageSize(v);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded, size: 20),
                  color: current > 1 ? p.iconPrimary : p.textSubtle,
                  onPressed: current > 1 ? controller.prevPage : null,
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
                  onPressed: current < total ? controller.nextPage : null,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // ==========================================================
  // EMPTY STATE
  // ==========================================================
  Widget _buildEmptyState(AdvertiserPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: p.elevatedBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.borderStrong),
            ),
            child: Icon(Icons.notifications_none_rounded, color: p.textMuted, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            'no_notifications_yet'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Obx(() {
            final q = controller.searchQuery.value;
            return Text(
              q.isNotEmpty
                  ? 'no_matching_alerts_query'.trParams({'query': q})
                  : 'all_caught_up_alerts_desc'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textSecondary, fontSize: 11.5, height: 1.4),
            );
          }),
        ],
      ),
    );
  }

  _NotificationIconConfig _getIconConfig(String icon) {
    switch (icon) {
      case 'check':
        return _NotificationIconConfig(Icons.check_circle_outline_rounded, const Color(0xFF10B981));
      case 'live':
        return _NotificationIconConfig(Icons.rocket_launch_rounded, const Color(0xFF6366F1));
      case 'payment':
        return _NotificationIconConfig(Icons.credit_card_rounded, const Color(0xFFF59E0B));
      case 'invoice':
        return _NotificationIconConfig(Icons.receipt_long_rounded, const Color(0xFF3B82F6));
      case 'report':
        return _NotificationIconConfig(Icons.bar_chart_rounded, const Color(0xFFA855F7));
      case 'complete':
        return _NotificationIconConfig(Icons.task_alt_rounded, const Color(0xFF14B8A6));
      case 'alert':
      default:
        return _NotificationIconConfig(Icons.warning_amber_rounded, const Color(0xFFF43F5E));
    }
  }
}

class _NotificationIconConfig {
  final IconData icon;
  final Color color;

  _NotificationIconConfig(this.icon, this.color);
}

