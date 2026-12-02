import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/data/constants/api_constants.dart';
import 'package:vmovexa/app/data/services/storage_service.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';
import '../../../../../widgets/custom_button.dart';
import '../../../../../routes/app_routes.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import '../controllers/advertiser_dashboard_controller.dart';
import '../../widgets/advertiser_drawer_widget.dart';
import 'campaign_lifecycle_flow_widget.dart';
import '../../campaign_analytics/controllers/campaign_analytics_controller.dart';
import '../../campaign_analytics/views/campaign_analytics_view.dart';
import '../../create_campaign/widgets/campaign_geofence_widget.dart';
import '../../profile/controllers/advertiser_profile_controller.dart';
import '../../profile/views/advertiser_profile_view.dart';
import '../../help_support/controllers/advertiser_help_support_controller.dart';

class AdvertiserDashboardView extends GetView<AdvertiserDashboardController> {
  const AdvertiserDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: controller.scaffoldKey,
      drawer: const AdvertiserDrawerWidget(),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          switch (controller.selectedNavIndex.value) {
            case 0:
              return _buildHomeTab();
            case 1:
              return _buildCampaignsTab();
            case 2:
              return _buildLifecycleFlowTab();
            case 3:
              return _buildAnalyticsTab();
            case 4:
              return _buildDynamicTab4Body();
            default:
              return _buildHomeTab();
          }
        }),
      ),
      bottomNavigationBar: Obx(() {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.cardBg,
            border: Border(
              top: BorderSide(color: AppColors.cardBorder, width: 1.2),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: controller.selectedNavIndex.value.clamp(0, 4),
            onTap: controller.changeTab,
            backgroundColor: Colors.transparent,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFF8B5CF6),
            unselectedItemColor: AppColors.textMuted,
            selectedFontSize: 9.5,
            unselectedFontSize: 9.5,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.dashboard_rounded, size: 20),
                label: 'dashboard'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.campaign_rounded, size: 20),
                label: 'campaigns'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.account_tree_outlined, size: 20),
                label: 'lifecycle_and_flow'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.bar_chart_rounded, size: 20),
                label: 'analytics'.tr,
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline_rounded, size: 20),
                label: 'profile'.tr,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDynamicTab4Body() {
    String mode = controller.tab4Mode.value;
    if (mode == 'help') {
      return _buildHelpSupportTab();
    } else {
      return _buildSettingsTab();
    }
  }

  // ==========================================
  // HOME / OVERVIEW TAB (Index 0) - Real API
  // ==========================================
  Widget _buildHomeTab() {
    return Column(
      children: [
        // Top App Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.menu_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: controller.openDrawer,
              ),
              Image.asset(
                'assets/app_logo/newLogo.png',
                width: 140,
                height: 38,
              ),
              Row(
                children: [
                  Obx(() {
                    final count = controller.unreadNotificationCount.value;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                          onPressed: () async {
                            await Get.toNamed(Routes.ADVERTISER_NOTIFICATIONS);
                            controller.fetchUnreadNotificationCount();
                          },
                        ),
                        if (count > 0)
                          Positioned(
                            top: 4,
                            right: 4,
                            child: IgnorePointer(
                              child: Container(
                                constraints: const BoxConstraints(
                                  minWidth: 18,
                                  minHeight: 18,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFF0F172A),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    count > 99
                                        ? '99+'
                                        : (count > 9 ? '9+' : '$count'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  }),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: controller.switchToProfile,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF8B5CF6).withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      child: ClipOval(
                        child: Builder(
                          builder: (_) {
                            final profileCtrl =
                                Get.isRegistered<AdvertiserProfileController>()
                                ? Get.find<AdvertiserProfileController>()
                                : null;
                            final u =
                                profileCtrl?.user.value ??
                                (Get.isRegistered<StorageService>()
                                    ? StorageService.to.getUser()
                                    : null);
                            final rawAvatar =
                                (profileCtrl != null &&
                                    profileCtrl.avatarUrl.value.isNotEmpty)
                                ? profileCtrl.avatarUrl.value
                                : (u?.avatarUrl ?? '');
                            final resolvedAvatar = ApiConstants.resolveFileUrl(
                              rawAvatar,
                            );
                            if (resolvedAvatar.isNotEmpty) {
                              return Image.network(
                                resolvedAvatar,
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Center(
                                      child: Icon(
                                        Icons.person_outline_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                              );
                            }
                            return const Center(
                              child: Icon(
                                Icons.person_outline_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Body with Pull-to-refresh
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => controller.loadDashboardData(isRefresh: true),
            color: const Color(0xFF6366F1),
            backgroundColor: AppColors.cardBg,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF8B5CF6),
                      ),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome & Telemetry Header
                    _buildDashboardHeader(),
                    const SizedBox(height: 20),

                    // 3 Real KPI Cards (matching Admin Panel)
                    _buildKpiGrid(),
                    const SizedBox(height: 24),

                    // 7-Day Performance Bar Chart
                    _buildPerformanceSection(),
                    const SizedBox(height: 24),

                    // Quick Actions
                    _buildQuickActions(),
                    const SizedBox(height: 24),

                    // Recent Campaigns
                    _buildRecentCampaignsHeader(),
                    const SizedBox(height: 12),
                    _buildRecentCampaigns(),
                    const SizedBox(height: 20),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'welcome_back'.tr,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${controller.greetingName}!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'transit_display_telemetry_sub'.tr,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            // Live MQTT Telemetry Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: controller.isMqttConnected
                      ? const Color(0xFF10B981).withValues(alpha: 0.3)
                      : const Color(0xFFEF4444).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: controller.isMqttConnected
                          ? const Color(0xFF10B981)
                          : const Color(0xFFEF4444),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${controller.onlineDevicesCount} ${'online_devices_label'.tr}',
                    style: TextStyle(
                      color: controller.isMqttConnected
                          ? const Color(0xFF34D399)
                          : const Color(0xFFF87171),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'create_campaign'.tr,
                isGradient: true,
                height: 42,
                onTap: controller.goToCreateCampaign,
                prefixIcon: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () => controller.loadDashboardData(isRefresh: true),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildKpiGrid() {
    final bool hasStats = controller.hasOverviewAnalytics;
    final String unavailable = 'analytics_unavailable'.tr;
    return Column(
      children: [
        _buildKpiCard(
          label: 'active_campaigns'.tr,
          value: hasStats
              ? controller.formatCount(controller.activeCampaignsCount)
              : '—',
          sub: hasStats
              ? '${controller.formatCount(controller.totalCampaignsCount)} ${'total_campaigns_sub'.tr}'
              : unavailable,
          icon: Icons.trending_up_rounded,
          iconColor: const Color(0xFF6366F1),
          bgColor: const Color(0xFF6366F1).withValues(alpha: 0.14),
        ),
        const SizedBox(height: 12),
        _buildKpiCard(
          label: 'impressions_delivered'.tr,
          value: hasStats
              ? controller.formatCount(controller.impressionsDeliveredCount)
              : '—',
          sub: hasStats
              ? '${controller.formatCount(controller.screenPlaybacksCount)} ${'reported_playbacks_sub'.tr}'
              : unavailable,
          icon: Icons.remove_red_eye_rounded,
          iconColor: const Color(0xFF0EA5E9),
          bgColor: const Color(0xFF0EA5E9).withValues(alpha: 0.14),
        ),
        const SizedBox(height: 12),
        _buildKpiCard(
          label: 'qr_scan_leads'.tr,
          value: hasStats
              ? controller.formatCount(controller.qrScansCount)
              : '—',
          sub: hasStats ? 'recorded_qr_scans_sub'.tr : unavailable,
          icon: Icons.qr_code_scanner_rounded,
          iconColor: const Color(0xFF10B981),
          bgColor: const Color(0xFF10B981).withValues(alpha: 0.14),
        ),
      ],
    );
  }

  Widget _buildKpiCard({
    required String label,
    required String value,
    required String sub,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: iconColor.withValues(alpha: 0.28)),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'campaign_performance'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      'last_7_days_telemetry'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              TextButton(
                onPressed: () => controller.changeTab(3),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  '${'analytics'.tr} ›',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF818CF8),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          /*Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'campaign_performance'.tr,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text('last_7_days_telemetry'.tr,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => controller.changeTab(3),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text('${'analytics'.tr} ›', style: const TextStyle(color: Color(0xFF818CF8), fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),*/
          const SizedBox(height: 16),
          if (controller.perfSeries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.bar_chart_rounded,
                      color: AppColors.textMuted,
                      size: 36,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'no_telemetry_7days'.tr,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final int maxVal = controller.perfSeries
                      .map((p) => (p['impressions'] as int?) ?? 0)
                      .fold(1, (a, b) => a > b ? a : b);
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: controller.perfSeries.map((d) {
                          final int val = (d['impressions'] as int?) ?? 0;
                          final int playbacks = (d['playbacks'] as int?) ?? 0;
                          final double ratio = maxVal > 0
                              ? (val / maxVal).clamp(0.06, 1.0)
                              : 0.06;
                          final String date = d['date']?.toString() ?? '';
                          const double trackHeight = 148.0;
                          final double fillHeight = ((trackHeight - 4) * ratio)
                              .clamp(8.0, trackHeight - 4);

                          return Container(
                            width: 48,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  controller.formatCount(val),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Tooltip(
                                  message:
                                      '$date: ${controller.formatCount(val)} ${'impressions_unit'.tr}, ${controller.formatCount(playbacks)} ${'playbacks_unit'.tr}',
                                  child: Container(
                                    width: 28,
                                    height: trackHeight,
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1E293B),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      width: double.infinity,
                                      height: fillHeight,
                                      decoration: BoxDecoration(
                                        gradient: AppTheme.primaryGradient,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  date,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'daily_impressions_fleet_sub'.tr,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'quick_actions'.tr,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildQuickActionChip(
                label: 'create_new_campaign'.tr,
                icon: Icons.add_circle_outline_rounded,
                color: const Color(0xFF6366F1),
                onTap: controller.goToCreateCampaign,
              ),
              const SizedBox(width: 10),
              _buildQuickActionChip(
                label: 'view_all_campaigns'.tr,
                icon: Icons.campaign_outlined,
                color: const Color(0xFF0EA5E9),
                onTap: () => controller.changeTab(1),
              ),
              const SizedBox(width: 10),
              _buildQuickActionChip(
                label: 'reports_and_analytics'.tr,
                icon: Icons.bar_chart_rounded,
                color: const Color(0xFF14B8A6),
                onTap: () => Get.toNamed(Routes.ADVERTISER_REPORTS),
              ),
              const SizedBox(width: 10),
              _buildQuickActionChip(
                label: 'billing_and_payments'.tr,
                icon: Icons.credit_card_outlined,
                color: const Color(0xFF10B981),
                onTap: controller.switchToBilling,
              ),
              const SizedBox(width: 10),
              _buildQuickActionChip(
                label: 'help_support'.tr,
                icon: Icons.help_outline_rounded,
                color: const Color(0xFF8B5CF6),
                onTap: () => Get.toNamed(Routes.ADVERTISER_HELP_SUPPORT),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionChip({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentCampaignsHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'recent_campaigns'.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(width: 8),

        TextButton(
          onPressed: () => controller.changeTab(1),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            '${'view_all'.tr} ›',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF818CF8),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
  /*
  Widget _buildRecentCampaignsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'recent_campaigns'.tr,
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
        ),
        TextButton(
          onPressed: () => controller.changeTab(1),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text('${'view_all'.tr} ›', style: const TextStyle(color: Color(0xFF818CF8), fontSize: 11, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }*/

  Widget _buildRecentCampaigns() {
    final list = controller.recentCampaigns;
    if (list.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.campaign_outlined,
              color: AppColors.textMuted,
              size: 40,
            ),
            const SizedBox(height: 8),
            Text(
              'no_campaigns_found'.tr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'create_first_campaign_transit'.tr,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            CustomButton(
              text: 'create_campaign'.tr,
              isGradient: true,
              height: 38,
              width: 160,
              onTap: controller.goToCreateCampaign,
            ),
          ],
        ),
      );
    }

    return Column(
      children: list.map((c) => _buildRecentCampaignCard(c)).toList(),
    );
  }

  Widget _buildRecentCampaignCard(CampaignModel c) {
    return GestureDetector(
      onTap: () => controller.goToCampaignDetails(c),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.statusColor.withValues(alpha: 0.3)),
              ),
              child: Icon(
                Icons.campaign_outlined,
                color: c.statusColor,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.displayTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${c.displayCode} · ${c.dateRangeText}',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${'budget_label'.tr}: ${c.formattedBudget}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: c.statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: c.statusColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    c.statusLabel.toUpperCase(),
                    style: TextStyle(
                      color: c.statusColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // LIFECYCLE & FLOW TAB (Index 2)
  // ==========================================
  String _stageDisplayLabel(String stage) {
    switch (stage.toLowerCase()) {
      case 'all':
        return 'all'.tr;
      case 'draft':
        return 'draft'.tr;
      case 'pending_approval':
      case 'pending':
        return 'status_under_review'.tr;
      case 'approved':
        return 'status_approved'.tr;
      case 'paid':
        return 'paid_ready_status'.tr;
      case 'live':
        return 'live_status'.tr;
      case 'paused':
        return 'status_paused'.tr;
      case 'completed':
        return 'status_completed'.tr;
      case 'rejected':
        return 'status_rejected'.tr;
      default:
        return stage.replaceAll('_', ' ');
    }
  }

  Widget _buildLifecycleFlowTab() {
    final stages = [
      {'key': 'all', 'label': 'all'.tr},
      {'key': 'draft', 'label': 'draft'.tr},
      {'key': 'pending_approval', 'label': 'status_under_review'.tr},
      {'key': 'approved', 'label': 'status_approved'.tr},
      {'key': 'paid', 'label': 'paid_ready_status'.tr},
      {'key': 'live', 'label': 'live_status'.tr},
      {'key': 'paused', 'label': 'status_paused'.tr},
      {'key': 'completed', 'label': 'status_completed'.tr},
      {'key': 'rejected', 'label': 'status_rejected'.tr},
    ];

    return Column(
      children: [
        // Top Bar
        /*Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
                onPressed: controller.openDrawer,
              ),
              Text('lifecycle_and_flow'.tr,
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
                onPressed: () => controller.loadDashboardData(isRefresh: true),
              ),
            ],
          ),
        ),*/
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/icons/advertiser_ic/layers.svg',
                width: 22,
                height: 22,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  'lifecycle_and_flow'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 8),

              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                onPressed: () => controller.loadDashboardData(isRefresh: true),
              ),
            ],
          ),
        ),
        // Scrollable Content
        Expanded(
          child: RefreshIndicator(
            color: const Color(0xFF8B5CF6),
            backgroundColor: const Color(0xFF1E293B),
            onRefresh: () => controller.loadDashboardData(isRefresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              children: [
                // 0. Subtitle & Create Campaign CTA (Admin Panel parity)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          'lifecycle_board_sub'.tr,
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: controller.goToCreateCampaign,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF6366F1,
                                ).withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.add_rounded,
                                color: Colors.white,
                                size: 15,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'create_campaign'.tr,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 1. Featured Lifecycle Diagram / Engine Widget (Visual Pipeline, Roles & Actions)
                CampaignLifecycleFlowWidget(controller: controller),

                const SizedBox(height: 12),

                // 2. Stage Filter Header
                /* Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text('campaigns_by_stage_hdr'.tr,
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Obx(() => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Text(
                          '${controller.lifecycleCampaigns.length} ${'campaigns_suffix'.tr}',
                          style: const TextStyle(color: Color(0xFF818CF8), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      )),
                    ],
                  ),
                ),*/
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'campaigns_by_stage_hdr'.tr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Obx(
                        () => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Text(
                            '${controller.lifecycleCampaigns.length} ${'campaigns_suffix'.tr}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF818CF8),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // 3. Stages Filter Bar (9 Stages)
                /* Obx(() {
                return SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: stages.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final s = stages[index];
                      final key = s['key']!;
                      final label = s['label']!;
                      final isSelected = controller.activeLifecycleStage.value == key;
                      final count = controller.getCountForStage(key);

                      return GestureDetector(
                        onTap: () => controller.setLifecycleStage(key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            gradient: isSelected ? AppTheme.primaryGradient : null,
                            color: isSelected ? null : AppColors.cardBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? Colors.transparent : AppColors.cardBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                label,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.25)
                                      : Colors.black.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$count',
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : AppColors.textMuted,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),*/
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: stages.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final s = stages[index];
                      final key = s['key']!;
                      final label = s['label']!;

                      // Rx values are read inside this Obx's own builder
                      return Obx(() {
                        final isSelected =
                            controller.activeLifecycleStage.value == key;
                        final count = controller.getCountForStage(key);

                        return GestureDetector(
                          onTap: () => controller.setLifecycleStage(key),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              gradient: isSelected
                                  ? AppTheme.primaryGradient
                                  : null,
                              color: isSelected ? null : AppColors.cardBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : AppColors.cardBorder,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Colors.white.withValues(alpha: 0.25)
                                        : Colors.black.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$count',
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textMuted,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      });
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // 4. Campaigns List for current stage
                Obx(() {
                  final list = controller.lifecycleCampaigns;
                  if (list.isEmpty) {
                    return Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 20,
                      ),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.rocket_launch_outlined,
                            color: AppColors.textMuted,
                            size: 44,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'no_campaigns_in_stage_msg'.trParams({
                              'stage': _stageDisplayLabel(
                                controller.activeLifecycleStage.value,
                              ),
                            }),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'select_another_stage_sub'.tr,
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final c = list[index];
                      return _buildLifecycleCampaignCard(c);
                    },
                  );
                }),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLifecycleCampaignCard(CampaignModel c) {
    final bool isPaid = c.isPaid;
    final String stage = c.stageOf;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Title + Status + Payment Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  c.displayTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: c.statusColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      _stageDisplayLabel(stage).toUpperCase(),
                      style: TextStyle(
                        color: c.statusColor,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isPaid
                          ? const Color(0xFF10B981).withValues(alpha: 0.15)
                          : const Color(0xFFEF4444).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isPaid
                            ? const Color(0xFF10B981).withValues(alpha: 0.4)
                            : const Color(0xFFEF4444).withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      isPaid
                          ? 'paid'.tr.toUpperCase()
                          : 'unpaid'.tr.toUpperCase(),
                      style: TextStyle(
                        color: isPaid
                            ? const Color(0xFF10B981)
                            : const Color(0xFFEF4444),
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),

          // Code
          Text(
            c.displayCode,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontFamily: 'monospace',
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          // Client & Metrics
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.currency_rupee_rounded,
                    size: 12,
                    color: Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    '${'budget_label'.tr}: ${c.formattedTotalPayable}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.payments_outlined,
                    size: 12,
                    color: Color(0xFF10B981),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${'spent_prefix'.tr}: ${c.formatInrAmount(c.stats?.spend ?? 0)}',
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.remove_red_eye_outlined,
                    size: 12,
                    color: Color(0xFF0EA5E9),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${NumberFormat.decimalPattern('en_IN').format(num.tryParse(c.impressionsCount.toString()) ?? 0)} ${'impressions_unit'.tr}',
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 10,
                    ),
                  ),
                  /*Text(
                    '${NumberFormat.decimalPattern('en_IN').format(c.impressionsCount)} ${'impressions_unit'.tr}',
                    style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 10),
                  ),*/
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.tv_rounded,
                    size: 12,
                    color: Color(0xFF818CF8),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    c.isGeofence
                        ? (c.geofences.isNotEmpty
                              ? '${c.geofences.first.label.isNotEmpty ? c.geofences.first.label : 'geofence_selected_location'.tr} · ${c.geofences.length}'
                              : 'geofence_title'.tr)
                        : '${c.screensCount} ${'screens_suffix'.tr}',
                    style: const TextStyle(
                      color: Color(0xFFCBD5E1),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(color: AppColors.cardBorder, height: 1),
          const SizedBox(height: 10),

          // Contextual Action Buttons (Admin Panel renderActions parity)
          Obx(() {
            final bool isBusy = controller.busyCampaignId.value == c.id;
            return Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.end,
                children: [
                  // 1. Send Payment link (when approved & unpaid)
                  if (c.canSharePaymentLink)
                    Opacity(
                      opacity: isBusy ? 0.55 : 1.0,
                      child: GestureDetector(
                        onTap: isBusy
                            ? null
                            : () => controller.openSharePaymentLinkDialog(c),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF3B82F6,
                            ).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(
                                0xFF3B82F6,
                              ).withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.share_rounded,
                                color: Color(0xFF60A5FA),
                                size: 13,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'send_payment_link'.tr,
                                style: const TextStyle(
                                  color: Color(0xFF60A5FA),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // 2. Start Ad (when approved & paid)
                  if (c.isApproved && c.isPaid)
                    Opacity(
                      opacity: isBusy ? 0.55 : 1.0,
                      child: GestureDetector(
                        onTap: isBusy
                            ? null
                            : () => controller.startCampaign(c.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isBusy)
                                const SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.8,
                                    color: Color(0xFF34D399),
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Color(0xFF34D399),
                                  size: 14,
                                ),
                              const SizedBox(width: 3),
                              Text(
                                'start_ad'.tr,
                                style: const TextStyle(
                                  color: Color(0xFF34D399),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // 3. Pause Ad (when live)
                  if (c.canPause)
                    Opacity(
                      opacity: isBusy ? 0.55 : 1.0,
                      child: GestureDetector(
                        onTap: isBusy
                            ? null
                            : () => controller.pauseCampaign(c.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFF97316,
                            ).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(
                                0xFFF97316,
                              ).withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isBusy)
                                const SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.8,
                                    color: Color(0xFFFB923C),
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.pause_rounded,
                                  color: Color(0xFFFB923C),
                                  size: 14,
                                ),
                              const SizedBox(width: 3),
                              Text(
                                'pause_ad'.tr,
                                style: const TextStyle(
                                  color: Color(0xFFFB923C),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // 4a. Resume Schedule (when paused manually)
                  if (c.isPaused && c.manualPause)
                    Opacity(
                      opacity: isBusy ? 0.55 : 1.0,
                      child: GestureDetector(
                        onTap: isBusy
                            ? null
                            : () => controller.startCampaign(
                                c.id,
                                isResume: true,
                              ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isBusy)
                                const SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.8,
                                    color: Color(0xFF34D399),
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.play_arrow_rounded,
                                  color: Color(0xFF34D399),
                                  size: 14,
                                ),
                              const SizedBox(width: 3),
                              Text(
                                'resume_schedule_btn'.tr,
                                style: const TextStyle(
                                  color: Color(0xFF34D399),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // 4b. Outside Window badge (when paused automatically by schedule)
                  if (c.isPaused && !c.manualPause)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(
                            0xFFF59E0B,
                          ).withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            color: Color(0xFFFBBF24),
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'outside_window_label'.tr,
                            style: const TextStyle(
                              color: Color(0xFFFBBF24),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // 5. End broadcast (when live or paused)
                  if (c.canEnd)
                    Opacity(
                      opacity: isBusy ? 0.55 : 1.0,
                      child: GestureDetector(
                        onTap: isBusy
                            ? null
                            : () => controller.confirmEndCampaign(c),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFEF4444,
                            ).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(
                                0xFFEF4444,
                              ).withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.stop_rounded,
                                color: Color(0xFFF87171),
                                size: 14,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                'end_action'.tr,
                                style: const TextStyle(
                                  color: Color(0xFFF87171),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // 6. View Details
                  GestureDetector(
                    onTap: () => controller.goToCampaignDetails(c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'view_arrow_action'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  // 7. Analytics
                  GestureDetector(
                    onTap: () => controller.goToCampaignAnalytics(c),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Icon(
                        Icons.bar_chart_rounded,
                        color: Color(0xFF818CF8),
                        size: 15,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ==========================================
  // CAMPAIGNS TAB (Index 1)
  // ==========================================
  Widget _buildCampaignsTab() {
    return Stack(
      children: [
        Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  SvgPicture.asset('assets/icons/advertiser_ic/speaker.svg'),
                  const SizedBox(width: 10),
                  Text(
                    'campaigns_title'.tr,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white70,
                      size: 20,
                    ),
                    onPressed: () => controller.fetchCampaigns(),
                    tooltip: 'refresh_campaigns_tooltip'.tr,
                  ),
                ],
              ),
            ),

            // Search Bar & Sort Dropdown
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.inputBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.cardBorder,
                          width: 1.2,
                        ),
                      ),
                      child: TextField(
                        controller: controller.searchController,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                        onChanged: controller.searchCampaigns,
                        decoration: InputDecoration(
                          hintText: 'search_campaigns_ph'.tr,
                          hintStyle: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.textMuted,
                            size: 18,
                          ),
                          suffixIcon: Obx(() {
                            if (controller.searchQuery.value.isNotEmpty) {
                              return IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: AppColors.textMuted,
                                  size: 16,
                                ),
                                onPressed: () {
                                  controller.searchController.clear();
                                  controller.searchCampaigns('');
                                },
                              );
                            }
                            return const SizedBox.shrink();
                          }),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    tooltip: controller.getSortLabel(
                      controller.selectedSort.value,
                    ),
                    color: const Color(0xFF1E293B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: controller.setSort,
                    itemBuilder: (context) {
                      final current = controller.selectedSort.value;
                      return controller.sortOptions.map((opt) {
                        final isSel = current == opt;
                        final label = controller.getSortLabel(opt);
                        return PopupMenuItem<String>(
                          value: opt,
                          child: Row(
                            children: [
                              Icon(
                                isSel
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: isSel
                                    ? const Color(0xFF8B5CF6)
                                    : AppColors.textMuted,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                label,
                                style: TextStyle(
                                  color: isSel
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: isSel
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.cardBorder,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/icons/advertiser_ic/filter.svg',
                          ),
                          const SizedBox(width: 6),
                          Obx(
                            () => Text(
                              controller.getSortLabel(
                                controller.selectedSort.value,
                              ),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_drop_down,
                            color: AppColors.textMuted,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Status tabs: NO outer Obx; each pill observes its own state
            SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: controller.statusTabs.length,
                itemBuilder: (context, idx) {
                  final tab = controller.statusTabs[idx];
                  return _buildFilterPill(tab);
                },
              ),
            ),
            const SizedBox(height: 12),

            // Campaign list
            Expanded(
              child: Obx(() {
                final list = controller.filteredCampaigns;
                if (list.isEmpty) {
                  return Center(
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Container(
                        margin: const EdgeInsets.all(20),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: const Icon(
                                Icons.campaign_rounded,
                                size: 30,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'no_campaigns_found'.tr,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'no_campaigns_sub'.tr,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11.5,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                // Clear Filters Button
                                OutlinedButton.icon(
                                  onPressed: controller.clearFilters,
                                  icon: const Icon(
                                    Icons.filter_alt_off_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                  label: Text(
                                    'clear_filters'.tr,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: AppColors.cardBorder,
                                    ),
                                    backgroundColor: const Color(0xFF0F172A),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),

                                // Refresh List Button with Primary Gradient
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF6366F1,
                                        ).withValues(alpha: 0.3),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: () => controller.fetchCampaigns(),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.refresh_rounded,
                                              size: 15,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'refresh_list'.tr,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: controller.goToCreateCampaign,
                                icon: const Icon(
                                  Icons.add_rounded,
                                  size: 16,
                                  color: Color(0xFF8B5CF6),
                                ),
                                label: Text(
                                  'create_campaign'.tr,
                                  style: const TextStyle(
                                    color: Color(0xFF8B5CF6),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Color(0xFF8B5CF6),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return RefreshIndicator(
                  color: const Color(0xFF8B5CF6),
                  backgroundColor: const Color(0xFF1E293B),
                  onRefresh: () => controller.fetchCampaigns(),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      bottom: 84,
                    ),
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    itemCount: list.length,
                    itemBuilder: (context, index) =>
                        _buildDetailedCampaignCard(list[index]),
                  ),
                );
              }),
            ),
          ],
        ),
        Positioned(
          bottom: 20,
          right: 20,
          child: CustomButton(
            width: 175,
            height: 48,
            text: 'create_campaign'.tr,
            isGradient: true,
            onTap: controller.goToCreateCampaign,
            prefixIcon: const Icon(Icons.add, color: Colors.white, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterPill(String filter) {
    return Obx(() {
      final isSelected = controller.activeFilter.value == filter;
      final int count = controller.getTabCount(filter);
      final label = controller.getTabLabel(filter);

      return GestureDetector(
        onTap: () => controller.filterCampaigns(filter),
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            color: isSelected ? null : AppColors.cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? Colors.transparent : AppColors.cardBorder,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.25)
                      : Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildDetailedCampaignCard(CampaignModel c) {
    final statusColor = c.statusColor;
    final isEditable = [
      'draft',
      'pending_approval',
      'rejected',
      'pending',
    ].contains(c.status.toLowerCase());
    final isRunning = c.isLive;
    final isPaused = c.isPaused;
    final isApproved = c.status.toLowerCase() == 'approved';

    return GestureDetector(
      onTap: () => controller.goToCampaignDetails(c),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Accent Gradient Line
            Container(
              height: 3,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meta Row: ID + Status + 3-Dots Action Menu
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: AppColors.cardBorder,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          c.displayCode,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontFamily: 'monospace',
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: statusColor.withValues(alpha: 0.4),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              c.statusLabel,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),

                          // 3-DOTS POPUP MENU
                          PopupMenuButton<String>(
                            icon: const Icon(
                              Icons.more_vert_rounded,
                              color: Colors.white70,
                              size: 20,
                            ),
                            color: const Color(0xFF1E293B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (action) {
                              if (action == 'view_details') {
                                controller.goToCampaignDetails(c);
                              } else if (action == 'submit_campaign') {
                                controller.submitCampaign(c.id);
                              } else if (action == 'edit_campaign') {
                                controller.goToEditCampaign(c);
                              } else if (action == 'start_broadcast' ||
                                  action == 'resume_ad') {
                                controller.startCampaign(c.id);
                              } else if (action == 'pause_ad') {
                                controller.pauseCampaign(c.id);
                              } else if (action == 'end_campaign') {
                                controller.confirmEndCampaign(c);
                              } else if (action == 'view_analytics') {
                                controller.goToCampaignAnalytics(c);
                              } else if (action == 'delete_campaign') {
                                controller.confirmDeleteCampaign(c);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem<String>(
                                value: 'view_details',
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.visibility_outlined,
                                      size: 16,
                                      color: Colors.white70,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'view_details'.tr,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (c.canSubmit)
                                PopupMenuItem<String>(
                                  value: 'submit_campaign',
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.send_rounded,
                                        size: 16,
                                        color: Color(0xFF38BDF8),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'submit_for_review_btn'.tr,
                                        style: const TextStyle(
                                          color: Color(0xFF38BDF8),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (isEditable)
                                PopupMenuItem<String>(
                                  value: 'edit_campaign',
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.edit_outlined,
                                        size: 16,
                                        color: Colors.white70,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'edit_campaign'.tr,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (isApproved && c.isPaid)
                                PopupMenuItem<String>(
                                  value: 'start_broadcast',
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.play_arrow_rounded,
                                        size: 16,
                                        color: Color(0xFF10B981),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'start_broadcast'.tr,
                                        style: const TextStyle(
                                          color: Color(0xFF10B981),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (isRunning)
                                PopupMenuItem<String>(
                                  value: 'pause_ad',
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.pause_rounded,
                                        size: 16,
                                        color: Color(0xFFF59E0B),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'pause_ad'.tr,
                                        style: const TextStyle(
                                          color: Color(0xFFF59E0B),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (isPaused)
                                PopupMenuItem<String>(
                                  value: 'resume_ad',
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.play_arrow_rounded,
                                        size: 16,
                                        color: Color(0xFF10B981),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'resume_ad'.tr,
                                        style: const TextStyle(
                                          color: Color(0xFF10B981),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (isRunning || isPaused)
                                PopupMenuItem<String>(
                                  value: 'end_campaign',
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.stop_rounded,
                                        size: 16,
                                        color: Color(0xFFEF4444),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'end_campaign'.tr,
                                        style: const TextStyle(
                                          color: Color(0xFFEF4444),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              PopupMenuItem<String>(
                                value: 'view_analytics',
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.bar_chart_rounded,
                                      size: 16,
                                      color: Colors.white70,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'view_analytics'.tr,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (c.canDelete)
                                PopupMenuItem<String>(
                                  value: 'delete_campaign',
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 16,
                                        color: Color(0xFFEF4444),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'delete_campaign'.tr,
                                        style: const TextStyle(
                                          color: Color(0xFFEF4444),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Title & Brand
                  Text(
                    c.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        c.brandName?.isNotEmpty == true
                            ? c.brandName!
                            : c.displayClient,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (c.clientName != null && c.clientName!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        const Text(
                          '·',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF3B82F6,
                            ).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: const Color(
                                0xFF3B82F6,
                              ).withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.person_outline_rounded,
                                size: 10,
                                color: Color(0xFF60A5FA),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${'client_prefix'.tr} ${c.clientName}',
                                style: const TextStyle(
                                  color: Color(0xFF93C5FD),
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Badges Row: Format, QR, Payment
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              (c.mediaType ?? '').toLowerCase().contains(
                                    'video',
                                  )
                                  ? Icons.videocam_outlined
                                  : Icons.image_outlined,
                              size: 10,
                              color: const Color(0xFF8B5CF6),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              AdvertiserL10n.mediaType(c.mediaType).toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (c.promoCode != null && c.promoCode!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.qr_code_2_rounded,
                                size: 10,
                                color: Color(0xFF10B981),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                c.promoCode!,
                                style: const TextStyle(
                                  color: Color(0xFF34D399),
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF6366F1,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(
                              0xFF6366F1,
                            ).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          '${'payment_prefix'.tr} ${c.isPaid ? 'paid'.tr : 'unpaid'.tr}',
                          style: const TextStyle(
                            color: Color(0xFFA5B4FC),
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  const Divider(color: AppColors.cardBorder, height: 1),
                  const SizedBox(height: 10),

                  // Flight Duration & Amount Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'flight_duration'.tr,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 9,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            c.dates,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'total_amount'.tr,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 9,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            c.budget,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Target screens pill OR Geofence compact summary
                  if (c.isGeofence)
                    CampaignGeofenceSummaryWidget(
                      compact: true,
                      deliveryMode: 'geofence',
                      geofences: c.geofences,
                      deliverySummary: c.deliverySummary,
                    )
                  else
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B).withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.tv_rounded,
                                size: 13,
                                color: Color(0xFF8B5CF6),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${c.screensCount} ${'target_screens'.tr}',
                                style: const TextStyle(
                                  color: Color(0xFFC4B5FD),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 12,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${c.targets.length} ${'cities_count'.tr}',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 10,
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
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ANALYTICS & HEATMAPS TAB (Index 3)
  // ==========================================
  Widget _buildAnalyticsTab() {
    final analyticsCtrl =
        Get.isRegistered<CampaignAnalyticsController>(tag: 'tab_analytics')
        ? Get.find<CampaignAnalyticsController>(tag: 'tab_analytics')
        : Get.put(CampaignAnalyticsController(), tag: 'tab_analytics');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/icons/advertiser_ic/campaignAnalytics.svg',
                width: 22,
                height: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'analytics_and_heatmaps'.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Obx(
                () => IconButton(
                  icon: analyticsCtrl.refreshing.value
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF8B5CF6),
                          ),
                        )
                      : const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                  onPressed: analyticsCtrl.refreshing.value
                      ? null
                      : () => analyticsCtrl.handleRefresh(),
                  tooltip: 'refresh_analytics_tooltip'.tr,
                ),
              ),
            ],
          ),
        ),
        Expanded(child: CampaignAnalyticsContent(controller: analyticsCtrl)),
      ],
    );
  }

  // ==========================================
  // PROFILE / SETTINGS TAB (Index 4 - Sub View Mode)
  // ==========================================
  Widget _buildSettingsTab() {
    final profileCtrl = Get.isRegistered<AdvertiserProfileController>()
        ? Get.find<AdvertiserProfileController>()
        : Get.put(AdvertiserProfileController());

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/icons/profile.svg',
                width: 22,
                height: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'profile'.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.edit_note_rounded,
                  color: Color(0xFF8B5CF6),
                  size: 24,
                ),
                onPressed: () => Get.toNamed(Routes.ADVERTISER_EDIT_PROFILE),
                tooltip: 'edit_profile'.tr,
              ),
              IconButton(
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                onPressed: () => profileCtrl.loadProfileData(),
                tooltip: 'refresh_profile_tooltip'.tr,
              ),
            ],
          ),
        ),
        Expanded(
          child: AdvertiserProfileContent(
            controller: profileCtrl,
            showHeaderBanner: true,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // HELP & SUPPORT TAB (Index 4 - Sub View Mode)
  // ==========================================
  Widget _buildHelpSupportTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      controller.switchToProfile();
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.socialBtnBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.socialBtnBorder,
                          width: 1.2,
                        ),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.textPrimary,
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'help_support'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SvgPicture.asset(
                'assets/icons/fleet_operator_icons/profileHeaderSettingA.svg',
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            physics: const BouncingScrollPhysics(),
            children: [
              // Search input
              Container(
                decoration: BoxDecoration(
                  color: AppColors.inputBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder, width: 1.2),
                ),
                child: TextField(
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'search_help_hint'.tr,
                    hintStyle: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: AppColors.textMuted,
                      size: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Quick Help Grid
              Text(
                'quick_help'.tr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              _buildQuickHelpGrid(),
              const SizedBox(height: 20),

              // Contact Support banner
              //_buildContactSupportBanner(),
              //const SizedBox(height: 16),

              // Channels
              _buildSupportChannelsGrid(),
              const SizedBox(height: 20),

              // My Support Tickets
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'my_support_tickets'.tr,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.toNamed(Routes.ADVERTISER_HELP_SUPPORT),
                    child: Text(
                      'view_all_arrow'.tr,
                      style: TextStyle(
                        color: Color(0xFF8B5CF6),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildTicketsCard(),
              const SizedBox(height: 20),

              // Popular Articles
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'popular_articles'.tr,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Get.toNamed(Routes.ADVERTISER_HELP_SUPPORT),
                    child: Text(
                      'view_all_arrow'.tr,
                      style: TextStyle(
                        color: Color(0xFF8B5CF6),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildPopularArticlesCard(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickHelpGrid() {
    final items = [
      {
        'title': 'help_faqs_title'.tr,
        'desc': 'help_faqs_desc'.tr,
        'icon': 'assets/icons/advertiser_ic/faqsA.svg',
      },
      {
        'title': 'help_guides_title'.tr,
        'desc': 'help_guides_desc'.tr,
        'icon': 'assets/icons/advertiser_ic/guidesA.svg',
      },
      {
        'title': 'help_tutorials_title'.tr,
        'desc': 'help_tutorials_desc'.tr,
        'icon': 'assets/icons/advertiser_ic/videoTutorial.svg',
      },
      {
        'title': 'help_best_practices_title'.tr,
        'desc': 'help_best_practices_desc'.tr,
        'icon': 'assets/icons/advertiser_ic/pratices.svg',
      },
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.43,
      children: items.map((i) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icon(
              //   i['icon'] as IconData,
              //   color: const Color(0xFF8B5CF6),
              //   size: 20,
              // ),
              SvgPicture.asset(i['icon'].toString()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    i['title'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    i['desc'] as String,
                    style: const TextStyle(color: Colors.white, fontSize: 8),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSupportChannelsGrid() {
    final channels = [
      {
        'title': 'live_chat_title'.tr,
        'sub': 'live_chat_sub'.tr,
        'info': 'available_now_status'.tr,
        'icon': 'assets/icons/fleet_operator_icons/smsNotificationA.svg',
        'col': const Color(0xFF10B981),
      },
      {
        'title': 'call_support_title'.tr,
        'sub': 'call_support_sub'.tr,
        'info': '+91 98765 43210',
        'icon': 'assets/icons/fleet_operator_icons/mobileNumberA.svg',
        'col': const Color(0xFF8B5CF6),
      },
      {
        'title': 'email_support_title'.tr,
        'sub': 'email_support_sub'.tr,
        'info': 'support@vmovexa.com',
        'icon': 'assets/icons/fleet_operator_icons/emailA.svg',
        'col': Colors.blueAccent,
      },
    ];

    return Row(
      children: channels.map((ch) {
        return Expanded(
          child: Container(
            height: 100,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Icon(
                //   ch['icon'] as IconData,
                //   color: const Color(0xFF8B5CF6),
                //   size: 16,
                // ),
                SvgPicture.asset(ch['icon'].toString()),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ch['title'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ch['info'] as String,
                      style: TextStyle(
                        color: ch['col'] as Color,
                        fontSize: 7.5,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTicketsCard() {
    final helpCtrl = Get.isRegistered<AdvertiserHelpSupportController>()
        ? Get.find<AdvertiserHelpSupportController>()
        : Get.put(AdvertiserHelpSupportController());

    if (helpCtrl.myTickets.isEmpty && !helpCtrl.isLoadingTickets.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        helpCtrl.loadMyTickets();
      });
    }

    return Obx(() {
      final tickets = helpCtrl.myTickets;
      if (helpCtrl.isLoadingTickets.value) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder, width: 1.2),
          ),
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Color(0xFF8B5CF6),
                strokeWidth: 2,
              ),
            ),
          ),
        );
      }

      if (tickets.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.cardBorder, width: 1.2),
          ),
          child: Center(
            child: Text(
              'no_active_tickets_found'.tr,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
            ),
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          children: tickets.take(5).map((t) {
            final id = (t['code'] ?? t['id'] ?? 'TICKET').toString();
            final title =
                (t['subject'] ?? t['title'] ?? 'support_inquiry_fallback'.tr)
                    .toString();
            final date = (t['created_at'] ?? t['date'] ?? 'recent_fallback'.tr)
                .toString();
            final status = (t['status'] ?? 'open').toString().toLowerCase();
            final statusLabel = status == 'resolved'
                ? 'status_resolved'.tr
                : (status == 'closed' ? 'status_closed'.tr : 'status_open'.tr);
            final col = status == 'resolved'
                ? const Color(0xFF10B981)
                : (status == 'closed'
                      ? AppColors.textMuted
                      : const Color(0xFFF59E0B));

            return InkWell(
              onTap: () => Get.toNamed(Routes.ADVERTISER_HELP_SUPPORT),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/icons/fleet_operator_icons/privacyPolicyA.svg',
                      width: 15,
                      height: 15,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            id,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            title,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 9,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            date,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: col.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        statusLabel.toUpperCase(),
                        style: TextStyle(
                          color: col,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                      size: 16,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  Widget _buildPopularArticlesCard() {
    final helpCtrl = Get.isRegistered<AdvertiserHelpSupportController>()
        ? Get.find<AdvertiserHelpSupportController>()
        : Get.put(AdvertiserHelpSupportController());

    return Obx(() {
      final list = helpCtrl.allFaqs.isNotEmpty
          ? helpCtrl.allFaqs.take(3).map((f) => f.q).toList()
          : [
              'faq_create_campaign_q'.tr,
              'faq_creative_specs_q'.tr,
              'faq_billing_gst_q'.tr,
            ];

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
        ),
        child: Column(
          children: list.map((a) {
            return InkWell(
              onTap: () => Get.toNamed(Routes.ADVERTISER_HELP_SUPPORT),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/icons/fleet_operator_icons/privacyPolicyA.svg',
                            width: 14,
                            height: 14,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              a,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                      size: 16,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}
