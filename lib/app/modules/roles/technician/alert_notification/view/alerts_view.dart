import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/technician/utils/tech_palette.dart';

import '../controller/alerts_controller.dart';
import '../model/alert_item_model.dart';

class AlertsView extends GetView<AlertsController> {
  const AlertsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _buildHeader(p),
            ),
            Expanded(
              child: Obx(
                () => controller.isLoading.value && controller.allAlerts.isEmpty
                    ? Center(child: CircularProgressIndicator(color: p.purple))
                    : RefreshIndicator(
                        color: p.purple,
                        backgroundColor: p.cardBg,
                        onRefresh: controller.onRefresh,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            const SizedBox(height: 6),
                            _buildStatsGrid(),
                            const SizedBox(height: 16),
                            _buildSearchBar(p),
                            const SizedBox(height: 18),
                            _buildRecentAlertsHeader(p),
                            const SizedBox(height: 10),
                            _buildAlertsList(p),
                            const SizedBox(height: 14),
                            _buildLoadMoreButton(p),
                            const SizedBox(height: 12),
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

  // ---------------- Header ----------------
  Widget _buildHeader(TechPalette p) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('alerts'.tr, style: TextStyle(color: p.textPrimary, fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text('view_manage_system_alerts'.tr, style: TextStyle(color: p.textSecondary, fontSize: 12.5)),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- 4-stat grid (Critical / Warning / Info / Resolved) ----------------
  Widget _buildStatsGrid() {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _StatCard(
              svgPath: AlertSeverity.critical.svgPath,
              color: const Color(0xFFFF4D4D),
              count: '${controller.criticalCount}',
              label: 'critical'.tr,
              onTap: () => controller.onFilterSeverity(AlertSeverity.critical),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              svgPath: AlertSeverity.warning.svgPath,
              color: const Color(0xFFFFA726),
              count: '${controller.warningCount}',
              label: 'warning'.tr,
              onTap: () => controller.onFilterSeverity(AlertSeverity.warning),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              svgPath: AlertSeverity.info.svgPath,
              color: const Color(0xFF3F7BF5),
              count: '${controller.infoCount}',
              label: 'info'.tr,
              onTap: () => controller.onFilterSeverity(AlertSeverity.info),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _StatCard(
              svgPath: AlertSeverity.resolved.svgPath,
              color: const Color(0xFF2ECC71),
              count: '${controller.resolvedCount}',
              label: 'resolved'.tr,
              onTap: () => controller.onFilterSeverity(AlertSeverity.resolved),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Search bar ----------------
  Widget _buildSearchBar(TechPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.border),
        boxShadow: p.cardShadows,
      ),
      child: TextField(
        onChanged: controller.onSearchChanged,
        style: TextStyle(color: p.textPrimary, fontSize: 13),
        decoration: InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          hintText: 'search_alerts_hint'.tr,
          hintStyle: TextStyle(color: p.textMuted, fontSize: 12.5),
          prefixIcon: Icon(Icons.search, color: p.textMuted, size: 20),
        ),
      ),
    );
  }

  // ---------------- "Recent Alerts" + Mark all as read ----------------
  Widget _buildRecentAlertsHeader(TechPalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'recent_alerts'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: controller.onMarkAllAsRead,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'mark_all_as_read'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.purple, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 6),
              SvgPicture.asset(
                'assets/icons/new_fleet-op-ic/mynaui_mail.svg',
                width: 15,
                height: 15,
                colorFilter: ColorFilter.mode(p.purple, BlendMode.srcIn),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- Alerts list ----------------
  Widget _buildAlertsList(TechPalette p) {
    return Obx(() {
      final alerts = controller.visibleAlerts;
      if (alerts.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Center(child: Text('no_alerts_found'.tr, style: TextStyle(color: p.textSubtle, fontSize: 13))),
        );
      }
      return Column(
        children: alerts
            .map(
              (alert) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AlertCard(
                  alert: alert,
                  timeText: controller.formatTimestamp(alert.timestamp),
                  onTap: () => controller.onAlertTap(alert),
                ),
              ),
            )
            .toList(),
      );
    });
  }

  // ---------------- Load More button ----------------
  Widget _buildLoadMoreButton(TechPalette p) {
    return Obx(() {
      if (!controller.canLoadMore) return const SizedBox();
      return GestureDetector(
        onTap: controller.isLoadingMore.value ? null : controller.onLoadMore,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.border),
            boxShadow: p.cardShadows,
          ),
          alignment: Alignment.center,
          child: controller.isLoadingMore.value
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(color: p.purple, strokeWidth: 2),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh, color: p.purple, size: 16),
                    const SizedBox(width: 6),
                    Text('load_more'.tr, style: TextStyle(color: p.purple, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
        ),
      );
    });
  }
}

// =====================================================================
// Stat card (Critical / Warning / Info / Resolved)
// =====================================================================
class _StatCard extends StatelessWidget {
  final String svgPath;
  final Color color;
  final String count;
  final String label;
  final VoidCallback onTap;

  const _StatCard({
    required this.svgPath,
    required this.color,
    required this.count,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.border),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SvgPicture.asset(
                  svgPath,
                  width: 18,
                  height: 18,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                ),
                const SizedBox(width: 6),
                Text(count, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 2),
            Center(child: Text(label, style: TextStyle(color: p.textSecondary, fontSize: 10))),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Alert card
// =====================================================================
class _AlertCard extends StatelessWidget {
  final AlertItem alert;
  final String timeText;
  final VoidCallback onTap;

  const _AlertCard({required this.alert, required this.timeText, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.border),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: alert.severity.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: SvgPicture.asset(
                alert.severity.svgPath,
                width: 18,
                height: 18,
                colorFilter: ColorFilter.mode(alert.severity.color, BlendMode.srcIn),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          alert.title,
                          style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(timeText, style: TextStyle(color: p.textSubtle, fontSize: 10.5)),
                      const SizedBox(width: 6),
                      if (!alert.isRead)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(color: p.purple, shape: BoxShape.circle),
                        ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right, color: p.textMuted, size: 16),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(alert.message, style: TextStyle(color: p.textBody, fontSize: 11.5)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      SvgPicture.asset(
                        'assets/icons/tv.svg',
                        width: 12,
                        height: 12,
                        colorFilter: ColorFilter.mode(p.blueText, BlendMode.srcIn),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${alert.deviceId} \u2022 ${alert.depotLocation}',
                        style: TextStyle(color: p.blueText, fontSize: 10.5),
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
  }
}
