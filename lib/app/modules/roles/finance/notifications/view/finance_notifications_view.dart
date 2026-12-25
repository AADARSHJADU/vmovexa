import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/finance_palette.dart';
import '../controller/finance_notifications_controller.dart';
import '../model/notification_model.dart';

class FinanceNotificationsView extends GetView<FinanceNotificationsController> {
  const FinanceNotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    if (!Get.isRegistered<FinanceNotificationsController>()) {
      Get.put(FinanceNotificationsController());
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(p),
            _buildFilterTabs(p),
            _buildSearchBar(p),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.allNotifications.isEmpty) {
                  return Center(child: CircularProgressIndicator(color: p.purple));
                }

                if (controller.filteredNotifications.isEmpty) {
                  return _buildEmptyState(p);
                }

                return RefreshIndicator(
                  color: p.purple,
                  backgroundColor: p.cardBg,
                  onRefresh: controller.onRefresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: controller.filteredNotifications.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = controller.filteredNotifications[index];
                      return _buildNotificationCard(p, item);
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // 1. Header with Breadcrumb and Mark All as Read Gradient Button
  Widget _buildHeader(FinPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: controller.onBackPressed,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: p.bg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.border),
                  ),
                  child: Icon(Icons.arrow_back, color: p.iconPrimary, size: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'finance_portal_breadcrumb'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.textSecondary, fontSize: 11),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'alerts_and_messages'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.indigoText,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'financial_alerts'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              // GestureDetector(
              //   onTap: controller.markAllAsRead,
              //   child: Container(
              //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              //     decoration: BoxDecoration(
              //       gradient: AppTheme.primaryGradient,
              //       borderRadius: BorderRadius.circular(10),
              //     ),
              //     child: const Row(
              //       mainAxisSize: MainAxisSize.min,
              //       children: [
              //         Icon(Icons.done_all, color: Colors.white, size: 14),
              //         SizedBox(width: 5),
              //         Text(
              //           'Mark Read',
              //           style: TextStyle(
              //             color: Colors.white,
              //             fontSize: 11.5,
              //             fontWeight: FontWeight.bold,
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'automated_alerts_subtitle'.tr,
            style: TextStyle(color: p.textFaint, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // 2. Filter Tabs using AppTheme.primaryGradient for active tab
  Widget _buildFilterTabs(FinPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Obx(
        () => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(controller.tabLabels.length, (index) {
              final label = controller.tabLabels[index];
              final isSelected = controller.selectedTabIndex.value == index;
              final count = controller.getCountForTab(label);

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => controller.onTabSelected(index),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                      color: isSelected ? null : p.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? Colors.transparent : p.border,
                      ),
                      boxShadow: isSelected ? null : p.cardShadows,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.getTabLocalizedKey(label).tr,
                          style: TextStyle(
                            color: isSelected ? Colors.white : p.textSecondary,
                            fontSize: 11.5,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.25)
                                : p.badgeNeutralBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              color: isSelected ? Colors.white : p.textPrimary,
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
            }),
          ),
        ),
      ),
    );
  }

  // 3. Search Bar
  Widget _buildSearchBar(FinPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: p.border),
          boxShadow: p.cardShadows,
        ),
        child: TextField(
          onChanged: controller.onSearchChanged,
          style: TextStyle(color: p.textPrimary, fontSize: 12),
          decoration: InputDecoration(
            hintText: 'search_notifications_hint'.tr,
            hintStyle: TextStyle(color: p.textMuted, fontSize: 11.5),
            prefixIcon: Icon(Icons.search, color: p.textMuted, size: 16),
            border: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
          ),
        ),
      ),
    );
  }

  // 4. Notification Card (Exact Admin Panel Replica)
  Widget _buildNotificationCard(FinPalette p, FinanceNotificationModel item) {
    return Obx(() {
      final unread = item.isUnread.value;
      return Dismissible(
        key: Key(item.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => controller.deleteNotification(item),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: p.red.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.delete_outline, color: p.red, size: 22),
        ),
        child: GestureDetector(
          onTap: () {
            if (unread) controller.markAsRead(item);
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: unread ? p.unreadCardBg : p.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: unread
                    ? p.indigo.withValues(alpha: 0.35)
                    : p.border,
              ),
              boxShadow: p.cardShadows,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Icon
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: item.iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(item.icon, color: item.iconColor, size: 18),
                ),
                const SizedBox(width: 12),

                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: item.iconColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: item.iconColor.withValues(alpha: 0.3)),
                              ),
                              child: Text(
                                item.category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: item.iconColor,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          if (unread) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: p.blueText,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        style: TextStyle(
                          color: p.textBody,
                          fontSize: 11.5,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.time,
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),

                // Action to mark single as read
                if (unread) ...[
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => controller.markAsRead(item),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.check_circle_outline,
                        color: p.green.withValues(alpha: 0.7),
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildEmptyState(FinPalette p) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: p.cardBg,
              shape: BoxShape.circle,
              border: Border.all(color: p.border),
              boxShadow: p.cardShadows,
            ),
            child: Icon(Icons.notifications_off_outlined, color: p.textMuted, size: 36),
          ),
          const SizedBox(height: 14),
          Text(
            'no_notifications_found'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'all_caught_up_alerts'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
