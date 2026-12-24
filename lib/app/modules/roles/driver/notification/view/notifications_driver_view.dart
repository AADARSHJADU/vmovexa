import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/driver_colors.dart';
import '../controller/notifications_driver_controller.dart';
import '../model/driver_notification_model.dart';

class NotificationsDriverView extends GetView<NotificationsDriverController> {
  const NotificationsDriverView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                children: [
                  _buildHeader(p),
                  const SizedBox(height: 12),
                  _buildSearchBar(p),
                  const SizedBox(height: 12),
                  _buildFilterTabs(p),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            Expanded(
              child: Obx(
                () => controller.isLoading.value && controller.allNotifications.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(color: AppTheme.gradientBlue),
                      )
                    : RefreshIndicator(
                        color: AppTheme.gradientBlue,
                        backgroundColor: p.cardBg,
                        onRefresh: controller.onRefresh,
                        child: _buildNotificationsList(p),
                      ),
              ),
            ),
            _buildPushBanner(p),
          ],
        ),
      ),
    );
  }

  // ---------------- Header ----------------
  Widget _buildHeader(DriverPalette p) {
    return Row(
      children: [
        GestureDetector(
          onTap: controller.onBackPressed,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.border),
            ),
            child: Icon(Icons.arrow_back, color: p.iconPrimary, size: 20),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'notifications'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'stay_updated_alerts_sub'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Obx(() {
          final unread = controller.unreadCount;
          if (unread > 0) {
            return Tooltip(
              message: 'mark_all_read'.tr,
              child: GestureDetector(
                onTap: controller.markAllAsRead,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.done_all_rounded, color: Colors.white, size: 20),
                ),
              ),
            );
          }
          return Tooltip(
            message: 'clear_all'.tr,
            child: GestureDetector(
              onTap: controller.confirmClearAll,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.border),
                ),
                child: Icon(Icons.delete_sweep_outlined, color: p.iconSecondary, size: 20),
              ),
            ),
          );
        }),
      ],
    );
  }

  // ---------------- Search bar ----------------
  Widget _buildSearchBar(DriverPalette p) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
      ),
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        style: TextStyle(color: p.textPrimary, fontSize: 12.5),
        decoration: InputDecoration(
          hintText: 'search_alerts'.tr,
          hintStyle: TextStyle(color: p.textSubtle, fontSize: 12),
          prefixIcon: Icon(Icons.search, color: p.iconMuted, size: 18),
          suffixIcon: Obx(() {
            if (controller.searchQuery.value.isEmpty) return const SizedBox.shrink();
            return GestureDetector(
              onTap: controller.clearSearch,
              child: Icon(Icons.close, color: p.iconMuted, size: 16),
            );
          }),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  // ---------------- Filter tabs (All, Unread, Critical, Warning, Info) with AppTheme.primaryGradient ----------------
  Widget _buildFilterTabs(DriverPalette p) {
    return Obx(() {
      final active = controller.activeTab.value;
      final tabs = [
        {'id': 'All', 'label': '${'all_tab'.tr} (${controller.countAll})'},
        {'id': 'Unread', 'label': '${'unread'.tr} (${controller.countUnread})'},
        {'id': 'Critical', 'label': '${'critical_alert'.tr} (${controller.countCritical})'},
        {'id': 'Warning', 'label': '${'warning_alert'.tr} (${controller.countWarning})'},
        {'id': 'Info', 'label': '${'info_alert'.tr} (${controller.countInfo})'},
      ];

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: tabs.map((tab) {
            final isSelected = active == tab['id'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => controller.selectTab(tab['id']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : p.cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: isSelected ? null : Border.all(color: p.border),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppTheme.gradientBlue.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    tab['label']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : p.textSecondary,
                      fontSize: 11.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  // ---------------- Notifications list ----------------
  Widget _buildNotificationsList(DriverPalette p) {
    return Obx(() {
      final items = controller.filteredNotifications;
      if (items.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 70),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: p.cardBg,
                      shape: BoxShape.circle,
                      border: Border.all(color: p.border),
                    ),
                    child: Icon(Icons.notifications_off_outlined, color: p.iconMuted, size: 28),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'no_notifications_found'.tr,
                    style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      controller.searchQuery.value.isNotEmpty
                          ? 'no_alerts_matched'.tr
                          : 'inbox_clean_sub'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.textSubtle, fontSize: 11.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final notification = items[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _NotificationCard(
              notification: notification,
              onTap: () => controller.onNotificationTap(notification),
              onMarkRead: () => controller.markAsRead(notification),
              onDelete: () => controller.deleteNotification(notification),
            ),
          );
        },
      );
    });
  }

  // ---------------- Push notification banner (footer) ----------------
  Widget _buildPushBanner(DriverPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'enable_push_notifications_sub'.tr,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textSecondary, fontSize: 11),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: controller.onManagePushSettings,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'manage_btn'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Notification Card with AppTheme.primaryGradient Action Button
// =====================================================================
class _NotificationCard extends StatelessWidget {
  final DriverNotification notification;
  final VoidCallback onTap;
  final VoidCallback onMarkRead;
  final VoidCallback onDelete;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onMarkRead,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.drv;
    return Obx(() {
      final isUnread = !notification.isRead.value;

      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isUnread
                  ? AppTheme.gradientBlue.withValues(alpha: 0.4)
                  : p.border,
            ),
            boxShadow: [
              BoxShadow(
                color: p.cardShadow,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leading Icon with severity styling and unread indicator dot
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: notification.severityBgColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      notification.icon,
                      color: notification.severityColor,
                      size: 19,
                    ),
                  ),
                  if (isUnread)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: AppTheme.gradientPink,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: p.cardBg,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              // Body Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Title + Severity badge + TimeAgo
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12.5,
                              fontWeight: isUnread ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _buildSeverityBadge(p),
                      ],
                    ),
                    const SizedBox(height: 3),
                    // Message
                    Text(
                      notification.message,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 11.5,
                        height: 1.35,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Action Footer Row: "Tap to view" button with AppTheme.primaryGradient + Time + Icons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Dynamic Tap-to-Navigate Button with AppTheme.primaryGradient
                        Flexible(
                          child: GestureDetector(
                            onTap: onTap,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      notification.actionButtonText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 11,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            Text(
                              notification.timeAgo,
                              style: TextStyle(
                                color: p.textSubtle,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (isUnread)
                              GestureDetector(
                                onTap: onMarkRead,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  child: Icon(
                                    Icons.done_rounded,
                                    color: p.green,
                                    size: 16,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: onDelete,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                child: Icon(
                                  Icons.close_rounded,
                                  color: p.iconMuted,
                                  size: 16,
                                ),
                              ),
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
      );
    });
  }

  Widget _buildSeverityBadge(DriverPalette p) {
    final sev = notification.severity.toLowerCase();
    Color bg;
    Color fg;
    String label;

    if (sev == 'critical' || sev == 'danger' || sev == 'error' || sev == 'emergency') {
      bg = p.redPillBg;
      fg = p.redText;
      label = 'critical_alert'.tr;
    } else if (sev == 'warning' || sev == 'warn') {
      bg = p.amberPillBg;
      fg = p.amberText;
      label = 'warning_alert'.tr;
    } else {
      bg = p.bluePillBg;
      fg = p.blueText;
      label = 'info_alert'.tr;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
