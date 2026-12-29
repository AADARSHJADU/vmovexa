import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:vmovexa/app/modules/roles/government/utils/gov_palette.dart';
import 'package:vmovexa/app/widgets/theme_toggle_button.dart';
import '../../../../../theme/app_theme.dart';
import '../../goverment_profile/view/goverment_profile_view.dart';
import '../controllers/government_dashboard_controller.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import '../../../../../routes/app_routes.dart';
import '../widgets/gov_side_drawer.dart';
import 'gov_create_emergency_view.dart';

class GovernmentDashboardView extends GetView<GovernmentDashboardController> {
  const GovernmentDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.gov;
    return Obx(() {
      final index = controller.selectedNavIndex.value;
      return Scaffold(
        backgroundColor: p.bg,
        drawer: const GovSideDrawer(),
        body: Builder(
          builder: (scaffoldContext) {
            return SafeArea(
              child: Column(
                children: [
                  // Top Navigation Header
                  index == 4 || index == 3 || index == 1 || index == 2
                      ? const SizedBox()
                      : _buildTopHeader(scaffoldContext, p, index),

                  // Main Tab Content
                  Expanded(
                    child: IndexedStack(
                      index: index,
                      children: [
                        _buildHomeTab(p),
                        _buildCampaignsTab(p),
                        _buildEmergencyBroadcastTab(p),
                        _buildAnalyticsTab(scaffoldContext, p),
                        GovernmentProfileView(),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: SafeArea(top: false, child: _buildBottomNav(p)),
        floatingActionButton: index == 1 ? _buildCreateCampaignFab() : null,
      );
    });
  }

  Widget _buildCreateCampaignFab() {
    return FloatingActionButton.extended(
      heroTag: 'gov_create_campaign_fab',
      onPressed: controller.createNewCampaign,
      backgroundColor: Colors.transparent,
      elevation: 0,
      highlightElevation: 0,
      extendedPadding: EdgeInsets.zero,
      shape: const StadiumBorder(),
      label: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9333EA).withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Text(
              'gov_campaigns_create_btn'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context, GovPalette p, int index) {
    String title = 'app_name'.tr;
    String subtitle = 'gov_portal_subtitle'.tr;
    bool showActions = true;

    if (index == 1) {
      title = 'campaigns'.tr;
      subtitle = 'gov_campaigns_header_sub'.tr;
    } else if (index == 3) {
      title = 'analytics'.tr;
      subtitle = 'gov_analytics_header_sub'.tr;
    } else if (index == 4) {
      title = 'portal_settings'.tr;
      subtitle = 'portal_settings_sub'.tr;
      showActions = false;
    }

    return index == 0
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.menu_rounded,
                    color: p.iconPrimary,
                    size: 28,
                  ),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
                Flexible(
                  child: Image.asset(
                    p.isDark
                        ? 'assets/app_logo/vmovexa_one_transparent.png'
                        : 'assets/app_logo/vmovexa_one_black.png',
                    width: p.isDark ? 170 : 120,
                    height: p.isDark ? 70 : 40,
                    fit: BoxFit.contain,
                  ),
                ),
                // const AppLogoHeader(height: 38),
                Row(
                  children: [
                    // Notification Bell with Badge count 5
                    if (showActions) ...[
                      const SizedBox(width: 8),

                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const ThemeToggleButton(compact: true),
                          const SizedBox(width: 10),
                          Obx(() {
                            final count =
                                controller.unreadNotificationCount.value;
                            return GestureDetector(
                              onTap: () async {
                                await Get.toNamed(Routes.NOTIFICATIONS_LIST);
                                controller.fetchUnreadNotificationCount();
                              },
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    Icons.notifications_outlined,
                                    color: p.iconPrimary,
                                    size: 22,
                                  ),
                                  if (count > 0)
                                    Positioned(
                                      top: -4,
                                      right: -4,
                                      child: Container(
                                        constraints: const BoxConstraints(
                                          minWidth: 16,
                                          minHeight: 16,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 3,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEF4444),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: p.bg,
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
                                              fontSize: 8.5,
                                              fontWeight: FontWeight.bold,
                                              height: 1.0,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(width: 10),
                          Image.asset(
                            'assets/icons/govermentHeader.png',
                            width: 30,
                            height: 30,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.menu_rounded,
                          color: p.iconPrimary,
                          size: 24,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              subtitle,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 10,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                if (showActions) ...[
                  const SizedBox(width: 8),

                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Obx(() {
                        final count = controller.unreadNotificationCount.value;
                        return GestureDetector(
                          onTap: () async {
                            await Get.toNamed(Routes.NOTIFICATIONS_LIST);
                            controller.fetchUnreadNotificationCount();
                          },
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                Icons.notifications_outlined,
                                color: p.iconPrimary,
                                size: 22,
                              ),
                              if (count > 0)
                                Positioned(
                                  top: -4,
                                  right: -4,
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEF4444),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: p.bg,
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
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.bold,
                                          height: 1.0,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(width: 10),
                      Image.asset(
                        'assets/icons/govermentHeader.png',
                        width: 30,
                        height: 30,
                      ),
                      // Container(
                      //   padding: const EdgeInsets.all(6),
                      //   decoration: BoxDecoration(
                      //     color: const Color(0xFF3B82F6).withOpacity(0.12),
                      //     shape: BoxShape.circle,
                      //     border: Border.all(
                      //       color: const Color(0xFF3B82F6).withOpacity(0.3),
                      //       width: 1.2,
                      //     ),
                      //   ),
                      //   child: const Icon(
                      //     Icons.gavel_rounded,
                      //     color: Color(0xFF3B82F6),
                      //     size: 16,
                      //   ),
                      // ),
                    ],
                  ),
                ],
              ],
            ),
          );
  }

  // ==========================================
  // TAB 1: HOME PORTAL
  // ==========================================
  Widget _buildHomeTab(GovPalette p) {
    return RefreshIndicator(
      onRefresh: controller.onRefresh,
      color: p.blue,
      backgroundColor: p.cardBg,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            // 1. Header Banner & Quick Actions
            _buildGovHeaderCard(p),
            const SizedBox(height: 16),

            // 2. Real 4 KPI Cards (2x2 Grid)
            _buildRealKpiGrid(p),
            const SizedBox(height: 16),

            // 3. Emergency Hero Box (Channel Title & Override Dispatch)
            _buildEmergencyHeroCard(p),
            const SizedBox(height: 16),

            // 4. Live Transit Coverage (Google Maps via FlutterMap)
            _buildLiveCoverageMapCard(p),
            const SizedBox(height: 16),

            // 5. Recent Broadcast Campaigns (List Format)
            _buildRecentBroadcastCampaignsCard(p),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // 1. Header Banner & Quick Actions
  Widget _buildGovHeaderCard(GovPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Official State Agency Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: p.bluePillBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: p.blue.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: p.blue,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'official_state_agency'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.blueText,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Title
          Text(
            '${controller.officerName} ${'public_transit_communication_console'.tr}',
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),

          // Subtitle
          Text(
            'monitor_and_manage_state_public_welfare_camp'.tr,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 11,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),

          // Action Buttons Row (Refresh, Emergency Alert, Create Campaign)
          Row(
            children: [
              // Refresh Button
              Obx(
                () => InkWell(
                  onTap: controller.isLoading.value
                      ? null
                      : () => controller.loadDashboardData(),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: p.fieldBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: p.cardBorder,
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        controller.isLoading.value
                            ? SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: p.textPrimary,
                                ),
                              )
                            : Icon(
                                Icons.refresh_rounded,
                                size: 14,
                                color: p.textPrimary,
                              ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'refresh'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Emergency Alert Button
              Expanded(
                child: InkWell(
                  onTap: () => controller.selectedNavIndex.value = 2,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: p.redPillBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: p.red.withValues(alpha: 0.4),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: p.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 14,
                          color: p.redText,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'emergency_alert'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.redText,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Create Campaign Button (Primary Gradient)
              Expanded(
                child: InkWell(
                  onTap: controller.createNewCampaign,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'create_campaign'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Real 4 KPI Cards (2x2 Grid)
  Widget _buildRealKpiGrid(GovPalette p) {
    return Obx(() {
      final active = controller.kpiActiveCampaignsCount;
      final scheduled = controller.kpiScheduledCampaignsCount;
      final onlineVehicles = controller.kpiVehiclesWithGpsCount;
      final broadcasting = controller.kpiBroadcastingVehiclesCount;
      final totalVehicles = controller.kpiTotalVehiclesCount;
      final alerts = controller.kpiEmergencyAlertsCount;

      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildRealKpiCard(
                  p: p,
                  title: 'active_campaigns'.tr,
                  val: '$active',
                  sub: 'live_screens'.tr,
                  icon: Icons.flag_rounded,
                  color: p.amber,
                  onTap: () => controller.selectedNavIndex.value = 1,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildRealKpiCard(
                  p: p,
                  title: 'pending_scheduled'.tr,
                  val: '$scheduled',
                  sub: 'awaiting_approval_admin'.tr,
                  icon: Icons.access_time_rounded,
                  color: p.blue,
                  onTap: () => controller.selectedNavIndex.value = 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildRealKpiCard(
                  p: p,
                  title: 'vehicles_gps'.tr,
                  val: '$onlineVehicles',
                  sub:
                      '$broadcasting ${'broadcasting_label'.tr} · $totalVehicles ${'total_label'.tr}',
                  icon: Icons.gps_fixed_rounded,
                  color: p.green,
                  onTap: () => Get.toNamed(Routes.GOV_LIVE_TRACKING),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildRealKpiCard(
                  p: p,
                  title: 'active_alerts'.tr,
                  val: '$alerts',
                  sub: 'active_alerts_sub'.tr,
                  icon: Icons.notifications_active_rounded,
                  color: p.red,
                  isAlert: true,
                  onTap: () => controller.selectedNavIndex.value = 2,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildRealKpiCard({
    required GovPalette p,
    required String title,
    required String val,
    required String sub,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool isAlert = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 118,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isAlert ? p.redText : p.textSecondary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: color.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: Center(child: Icon(icon, size: 14, color: color)),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  val,
                  style: TextStyle(
                    color: isAlert ? p.redText : p.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isAlert ? p.redText.withValues(alpha: 0.85) : p.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 3. Emergency Hero Box
  Widget _buildEmergencyHeroCard(GovPalette p) {
    return Obx(() {
      final active = controller.activeAlert.value;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.isDark ? const Color(0xFF1E1719) : const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: p.red.withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: p.red.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // If active alert exists, show active banner
            if (active != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: p.redPillBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: p.red.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: p.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${'active_critical_alert'.tr}: ${GovernmentDashboardController.localizedSeverity(active.severity).toUpperCase()}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.redText,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: p.redPillBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: p.red.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.warning_amber_rounded,
                      size: 22,
                      color: p.red,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'channel_title'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'submit_high_priority_override_alerts_super_a'.tr,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Dispatch Alert Action Button
            InkWell(
              onTap: () => controller.selectedNavIndex.value = 2,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFDC2626).withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        'dispatch_alert'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  // 4. Live Communication Coverage Map
  Widget _buildLiveCoverageMapCard(GovPalette p) {
    return Obx(() {
      final vehicles = controller.liveTracking.value.vehicles;
      final withGpsList = vehicles
          .where((v) => v.lat != null && v.lng != null)
          .toList();
      final hasGps = withGpsList.isNotEmpty;

      final centerLat = hasGps ? withGpsList.first.lat! : 23.2380;
      final centerLng = hasGps ? withGpsList.first.lng! : 77.4180;

      final markers = withGpsList.map((v) {
        final color = v.screenStatus == 'Broadcasting'
            ? const Color(0xFF10B981)
            : (v.screenStatus == 'Standby'
                  ? const Color(0xFFF59E0B)
                  : const Color(0xFF64748B));

        return Marker(
          point: LatLng(v.lat!, v.lng!),
          width: 80,
          height: 40,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.28),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  v.id,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 7.5,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList();

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: p.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'live_comm_coverage_maps'.tr.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'maps_sub'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: InkWell(
                    onTap: () => Get.toNamed(Routes.GOV_LIVE_TRACKING),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'view_full_map'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.blueText,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 12,
                            color: p.blueText,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Map Container
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 240,
                width: double.infinity,
                child: Stack(
                  children: [
                    FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(centerLat, centerLng),
                        initialZoom: 11.5,
                        interactionOptions: const InteractionOptions(
                          flags:
                              InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                        ),
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                          userAgentPackageName: 'com.vmovexa.app',
                        ),
                        MarkerLayer(markers: markers),
                      ],
                    ),

                    // Empty state backdrop if no GPS
                    if (!hasGps)
                      Positioned.fill(
                        child: Container(
                          color: p.bg.withValues(alpha: 0.65),
                          child: Center(
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: p.cardBg.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: p.cardBorder),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'no_gps_positions'.tr,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'gps_appear_desc'.tr,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: p.textSecondary,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Floating Bottom Pills (Online Vehicles & Broadcasting Live)
                    Positioned(
                      bottom: 8,
                      left: 8,
                      right: 8,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: p.cardBg.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.cardBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: p.green,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${controller.kpiVehiclesWithGpsCount}',
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'vehicles_gps'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.textSecondary,
                                      fontSize: 9,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: p.cardBg.withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.cardBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: p.blue,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '${controller.kpiBroadcastingVehiclesCount}',
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'broadcasting_live'.tr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.textSecondary,
                                      fontSize: 9,
                                    ),
                                  ),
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
            ),
          ],
        ),
      );
    });
  }

  // 5. Recent Broadcast Campaigns (List Format)
  Widget _buildRecentBroadcastCampaignsCard(GovPalette p) {
    return Obx(() {
      final recent = controller.recentCampaigns;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.campaign_rounded,
                            size: 16,
                            color: p.indigo,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'recent_campaigns'.tr.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'recent_sub'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Actions: New Campaign & View All
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // InkWell(
                    //   onTap: controller.createNewCampaign,
                    //   borderRadius: BorderRadius.circular(8),
                    //   child: Container(
                    //     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    //     decoration: BoxDecoration(
                    //       gradient: AppTheme.primaryGradient,
                    //       borderRadius: BorderRadius.circular(8),
                    //     ),
                    //     child: Row(
                    //       mainAxisSize: MainAxisSize.min,
                    //       children: [
                    //         const Icon(Icons.add_rounded, size: 12, color: Colors.white),
                    //         const SizedBox(width: 3),
                    //         Text(
                    //           'create_campaign'.tr,
                    //           style: const TextStyle(
                    //             color: Colors.white,
                    //             fontSize: 9.5,
                    //             fontWeight: FontWeight.bold,
                    //           ),
                    //         ),
                    //       ],
                    //     ),
                    //   ),
                    // ),
                    // const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 130),
                      child: InkWell(
                        onTap: () => controller.selectedNavIndex.value = 1,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: p.fieldBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: p.cardBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  '${'view_all'.tr} (${controller.campaigns.length})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textSecondary,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 10,
                                color: p.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Content
            if (recent.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder, width: 0.8),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.subtleOverlay,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.campaign_outlined,
                          color: p.textMuted,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'no_campaigns'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'create_first_campaign'.tr,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: controller.createNewCampaign,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.add_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'create_first_broadcast'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: List.generate(recent.length, (index) {
                  final camp = recent[index];
                  return Column(
                    children: [
                      _buildRecentCampaignItem(p, camp),
                      if (index < recent.length - 1)
                        Divider(color: p.cardBorder, height: 20),
                    ],
                  );
                }),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildRecentCampaignItem(GovPalette p, GovCampaignModel camp) {
    final statusColor = _getGovStatusColor(camp.status);
    final mediaThumb = camp.thumbnailOrMedia;

    return InkWell(
      onTap: () => Get.toNamed(Routes.GOV_CAMPAIGN_DETAILS, arguments: camp),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Creative Thumbnail Box
                Container(
                  width: 74,
                  height: 56,
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder, width: 1),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: mediaThumb.isNotEmpty
                            ? Image.network(
                                mediaThumb,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Center(
                                  child: Icon(
                                    Icons.campaign_outlined,
                                    color: p.textMuted,
                                    size: 22,
                                  ),
                                ),
                              )
                            : Center(
                                child: Icon(
                                  Icons.campaign_outlined,
                                  color: p.textMuted,
                                  size: 22,
                                ),
                              ),
                      ),
                      // Category overlay pill
                      Positioned(
                        bottom: 3,
                        right: 3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            (camp.category != null && camp.category!.trim().isNotEmpty)
                                ? camp.localizedCategory
                                : 'gov_analytics.cat_psa'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 7.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),

                // Middle Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Code & Department
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: p.fieldBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: p.cardBorder,
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              camp.displayCode,
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _localizedCampaignDept(camp),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textSecondary,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),

                      // Title
                      Text(
                        camp.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),

                      // Date & Time
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 10,
                            color: p.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              GovernmentDashboardController.formatLocalizedDateRange(
                                camp.startDate,
                                camp.endDate,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 9.5,
                              ),
                            ),
                          ),
                          if (camp.timeDisplay != null) ...[
                            const SizedBox(width: 6),
                            Icon(
                              Icons.access_time_rounded,
                              size: 10,
                              color: p.textMuted,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                camp.timeDisplay!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 9.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Bottom Reach, Impressions, Status & Arrow
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Buses & Screens
                Expanded(
                  child: Text(
                    '${camp.totalBuses} ${'buses_label'.tr} · ${camp.totalScreens} ${'screens_label'.tr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Impressions
                Flexible(
                  child: Text(
                    '${camp.impressions ?? 0} ${'impressions'.tr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 9.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Status Pill
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _localizedRecentStatus(camp.status).toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Forward Arrow
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 12,
                      color: p.textSecondary,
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

  Color _getGovStatusColor(String? status) {
    final s = (status ?? '').toLowerCase();
    if (s == 'live' || s == 'running' || s == 'active') {
      return const Color(0xFF10B981);
    }
    if (s == 'completed') {
      return const Color(0xFF64748B);
    }
    if (s == 'scheduled') {
      return const Color(0xFF6366F1);
    }
    if (s == 'approved') {
      return const Color(0xFF3B82F6);
    }
    if (s == 'paused') {
      return const Color(0xFFF59E0B);
    }
    if (s == 'pending_approval' || s == 'under review') {
      return const Color(0xFFA855F7);
    }
    return const Color(0xFF94A3B8);
  }

  // ==========================================
  // TAB 2: CAMPAIGNS LIST
  // ==========================================
  Widget _buildCampaignsTab(GovPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Header with Create Campaign button
          _buildCampaignTabHeader(
            p,
            'gov_campaigns_create_btn'.tr,
            controller.createNewCampaign,
          ),
          const SizedBox(height: 14),

          // Search and Sort controls
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.cardBorder, width: 1),
                    boxShadow: p.cardShadows,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        color: p.textMuted,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: controller.campaignSearchController,
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12,
                          ),
                          decoration: InputDecoration(
                            hintTextDirection: TextDirection.ltr,
                            hintText: 'gov_campaigns_search_placeholder'.tr,
                            hintStyle: TextStyle(
                              color: p.textMuted,
                              fontSize: 11,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                            suffixIcon: Obx(
                              () =>
                                  controller
                                      .campaignSearchQuery
                                      .value
                                      .isNotEmpty
                                  ? IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      icon: Icon(
                                        Icons.clear,
                                        size: 14,
                                        color: p.textMuted,
                                      ),
                                      onPressed: () => controller
                                          .campaignSearchController
                                          .clear(),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 125),
                child: GestureDetector(
                  onTap: () => _showSortBottomSheet(p),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: p.cardBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.cardBorder, width: 1),
                      boxShadow: p.cardShadows,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          color: p.iconPrimary,
                          size: 15,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Obx(
                            () => Text(
                              _getSortLabel(controller.sortBy.value),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: p.textSecondary,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Filter Tab Pills (Admin Panel parity)
          Obx(() {
            final active = controller.campaignsFilterTab.value;
            return SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: GovernmentDashboardController.campaignTabs.length,
                separatorBuilder: (_, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final tab = GovernmentDashboardController.campaignTabs[index];
                  final isSelected = active == tab;
                  final count = controller.tabCounts[tab] ?? 0;
                  return GestureDetector(
                    onTap: () => controller.setCampaignsFilterTab(tab),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected ? AppTheme.primaryGradient : null,
                        color: isSelected ? null : p.cardBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : p.cardBorder,
                          width: 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: const Color(
                                    0xFF9333EA,
                                  ).withValues(alpha: 0.25),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _getTabLabel(tab),
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : p.textSecondary,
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
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.25)
                                  : p.elevatedBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$count',
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : p.textMuted,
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
          }),
          const SizedBox(height: 14),

          // Live dynamic scrollable list
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.campaigns.isEmpty) {
                return Center(
                  child: CircularProgressIndicator(color: p.blue),
                );
              }

              final list = controller.filteredCampaigns;
              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.campaign_outlined,
                        color: p.textMuted,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        controller.campaignSearchQuery.value.isNotEmpty
                            ? 'gov_campaigns_no_found_query'.trParams({
                                'query': controller.campaignSearchQuery.value,
                              })
                            : 'gov_campaign_no_found'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'gov_campaign_no_match'.tr,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 11,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 15),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 260),
                        child: Container(
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF9333EA).withValues(alpha: 0.25),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: controller.createNewCampaign,
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.add,
                                      color: Colors.white,
                                      size: 15,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        'gov_campaigns_create_btn'.tr,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.onRefresh,
                color: p.blue,
                backgroundColor: p.cardBg,
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 84),
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final c = list[index];
                    return _buildGovCampaignItemCard(p, c);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCampaignTabHeader(GovPalette p, String btnText, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'gov_campaigns_title'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'gov_campaigns_subtitle'.tr,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showSortBottomSheet(GovPalette p) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: p.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'gov_sort_by'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: p.iconSecondary,
                    size: 20,
                  ),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            Divider(color: p.divider, height: 16),
            ...[
              {'key': 'Recent', 'label': 'gov_sort_recent'.tr},
              {'key': 'Name', 'label': 'gov_sort_name'.tr},
              {'key': 'Budget-High', 'label': 'gov_sort_budget_high'.tr},
              {'key': 'Budget-Low', 'label': 'gov_sort_budget_low'.tr},
              {'key': 'Screens', 'label': 'gov_sort_screens'.tr},
            ].map((opt) {
              final isSelected = controller.sortBy.value == opt['key'];
              return ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                title: Text(
                  opt['label']!,
                  style: TextStyle(
                    color: isSelected ? p.textPrimary : p.textSecondary,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
                trailing: isSelected
                    ? Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 14,
                        ),
                      )
                    : null,
                onTap: () {
                  controller.sortBy.value = opt['key']!;
                  controller.filterCampaigns();
                  Get.back();
                },
              );
            }),
            const SizedBox(height: 12),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  String _getTabLabel(String tab) {
    switch (tab) {
      case 'All':
        return 'gov_tab_all'.tr;
      case 'Approved':
        return 'gov_tab_approved'.tr;
      case 'Running':
        return 'gov_tab_running'.tr;
      case 'Under Review':
        return 'gov_tab_under_review'.tr;
      case 'Scheduled':
        return 'gov_tab_scheduled'.tr;
      case 'Draft':
        return 'gov_tab_draft'.tr;
      case 'Completed':
        return 'gov_tab_completed'.tr;
      case 'Paused':
        return 'gov_tab_paused'.tr;
      case 'Rejected':
        return 'gov_tab_rejected'.tr;
      default:
        return tab.isEmpty ? 'gov_tab_all'.tr : tab.tr;
    }
  }

  String _getSortLabel(String sort) {
    switch (sort) {
      case 'Recent':
        return 'gov_sort_recent'.tr;
      case 'Name':
        return 'gov_sort_name'.tr;
      case 'Budget-High':
        return 'gov_sort_budget_high'.tr;
      case 'Budget-Low':
        return 'gov_sort_budget_low'.tr;
      case 'Screens':
        return 'gov_sort_screens'.tr;
      default:
        return sort.isEmpty ? 'gov_sort_recent'.tr : sort.tr;
    }
  }

  String _localizedRecentStatus(String? status) {
    switch ((status ?? '').trim().toLowerCase()) {
      case 'live':
      case 'running':
        return 'gov_tab_running'.tr;
      case 'active':
        return 'active'.tr;
      case 'approved':
        return 'gov_tab_approved'.tr;
      case 'pending_approval':
      case 'under review':
        return 'gov_tab_under_review'.tr;
      case 'scheduled':
        return 'gov_tab_scheduled'.tr;
      case 'paused':
        return 'gov_tab_paused'.tr;
      case 'completed':
        return 'gov_tab_completed'.tr;
      case 'rejected':
        return 'gov_tab_rejected'.tr;
      case 'draft':
        return 'gov_tab_draft'.tr;
      default:
        return 'active'.tr;
    }
  }

  String _localizedCampaignDept(GovCampaignModel camp) {
    final val = camp.departmentOrClient;
    if (val == 'Department of Public Safety') {
      return 'gov_dept_public_safety'.tr;
    }
    return val;
  }

  String _localizedFleetOperator(GovCampaignModel camp) {
    final val = camp.fleetOperatorName;
    if (val == 'Transit Fleet') return 'transit_fleet_label'.tr;
    return val;
  }

  String _getEmergencyTabLabel(String tab) {
    switch (tab) {
      case 'All':
        return 'gov_emergency.tab_all'.tr;
      case 'Active':
        return 'gov_emergency.tab_active'.tr;
      case 'Pending Approval':
        return 'gov_emergency.tab_pending'.tr;
      case 'Approved':
        return 'gov_emergency.tab_approved'.tr;
      case 'Revoked':
        return 'gov_emergency.tab_revoked'.tr;
      case 'Expired':
        return 'gov_emergency.tab_expired'.tr;
      default:
        return tab.isEmpty ? 'gov_emergency.tab_all'.tr : tab.tr;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Running':
        return const Color(0xFF10B981);
      case 'Approved':
        return const Color(0xFF3B82F6);
      case 'Under Review':
        return const Color(0xFFF59E0B);
      case 'Scheduled':
        return const Color(0xFF6366F1);
      case 'Paused':
        return const Color(0xFFF97316);
      case 'Completed':
        return const Color(0xFF64748B);
      case 'Draft':
        return const Color(0xFF71717A);
      case 'Rejected':
        return const Color(0xFFF43F5E);
      default:
        return const Color(0xFF94A3B8);
    }
  }

  Widget _buildGovCampaignItemCard(GovPalette p, GovCampaignModel c) {
    final statusColor = _getStatusColor(c.mappedStatus);
    final mediaType = c.primaryMediaType;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Accent Gradient Line
            Container(
              height: 3.5,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Top Meta Row: ID + Status + 3-Dots Menu
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: p.fieldBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: p.borderStrong,
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            c.displayCode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 130),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: statusColor.withValues(alpha: 0.4),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _getTabLabel(c.mappedStatus).toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          PopupMenuButton<String>(
                            icon: Icon(
                              Icons.more_vert,
                              color: p.iconSecondary,
                              size: 18,
                            ),
                            color: p.elevatedBg,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (val) {
                              if (val == 'view') {
                                Get.toNamed(
                                  Routes.GOV_CAMPAIGN_DETAILS,
                                  arguments: c,
                                );
                              } else if (val == 'edit') {
                                Get.toNamed(
                                  Routes.GOVERNMENT_CREATE_CAMPAIGN,
                                  arguments: c,
                                );
                              } else if (val == 'submit') {
                                controller.handleSubmitCampaign(c);
                              } else if (val == 'start' || val == 'resume') {
                                controller.handleStartCampaign(c);
                              } else if (val == 'pause') {
                                controller.handlePauseCampaign(c);
                              } else if (val == 'end') {
                                controller.handleEndCampaign(c);
                              } else if (val == 'delete') {
                                controller.handleDeleteCampaign(c);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'view',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.visibility_outlined,
                                      color: p.iconSecondary,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'gov_action_view_details'.tr,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: p.textPrimary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if ([
                                'Draft',
                                'Under Review',
                                'Rejected',
                              ].contains(c.mappedStatus))
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.edit_outlined,
                                        color: p.iconSecondary,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'gov_action_edit_campaign'.tr,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.textPrimary,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (c.mappedStatus == 'Draft')
                                PopupMenuItem(
                                  value: 'submit',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.send_rounded,
                                        color: p.greenText,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'gov_campaign_details.submit_review'.tr,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.greenText,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (c.mappedStatus == 'Approved')
                                PopupMenuItem(
                                  value: 'start',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.play_circle_outline,
                                        color: p.greenText,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'gov_action_start_broadcast'.tr,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.greenText,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (c.mappedStatus == 'Running')
                                PopupMenuItem(
                                  value: 'pause',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.pause_circle_outline,
                                        color: p.amberText,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'gov_action_pause_broadcast'.tr,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.amberText,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (c.mappedStatus == 'Paused')
                                PopupMenuItem(
                                  value: 'resume',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.play_circle_outline,
                                        color: p.greenText,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'gov_action_resume_broadcast'.tr,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.greenText,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (c.mappedStatus == 'Running' ||
                                  c.mappedStatus == 'Paused')
                                PopupMenuItem(
                                  value: 'end',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.stop_circle_outlined,
                                        color: p.redText,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'gov_action_end_campaign'.tr,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.redText,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if ([
                                'Draft',
                                'Completed',
                                'Rejected',
                              ].contains(c.mappedStatus))
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete_outline,
                                        color: p.redText,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'gov_action_delete_campaign'.tr,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.redText,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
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
                  const SizedBox(height: 8),

                  // 2. Campaign Title & Department Info
                  GestureDetector(
                    onTap: () =>
                        Get.toNamed(Routes.GOV_CAMPAIGN_DETAILS, arguments: c),
                    child: Text(
                      c.displayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _localizedCampaignDept(c),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      if (c.clientName != null && c.clientName!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: p.bluePillBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: p.blue.withValues(alpha: 0.3),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.person_outline,
                                  size: 10,
                                  color: p.blueText,
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    '${'gov_contact_label'.tr} ${c.clientName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.blueText,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),

                  // 3. Badges Row: Media format + QR code + Payment
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      // Format badge
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 160),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: p.fieldBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: p.borderStrong,
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                mediaType == 'video'
                                    ? Icons.videocam_outlined
                                    : mediaType == 'pdf'
                                    ? Icons.description_outlined
                                    : mediaType == 'url'
                                    ? Icons.link_rounded
                                    : Icons.image_outlined,
                                size: 11,
                                color: mediaType == 'video'
                                    ? p.indigoText
                                    : mediaType == 'pdf'
                                    ? p.redText
                                    : mediaType == 'url'
                                    ? p.blueText
                                    : p.greenText,
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  mediaType == 'video'
                                      ? 'gov_campaign_video'.tr
                                      : mediaType == 'pdf'
                                      ? 'gov_campaign_pdf'.tr
                                      : mediaType == 'url'
                                      ? 'gov_campaign_url'.tr
                                      : 'gov_campaign_image'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textSecondary,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // QR Code badge (if present)
                      if (c.qrCode != null && c.qrCode!.isNotEmpty)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 180),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: p.greenPillBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: p.green.withValues(alpha: 0.3),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.qr_code_2_rounded,
                                  size: 11,
                                  color: p.greenText,
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    c.qrCode!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.greenText,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Payment Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: p.indigoPillBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: p.indigo.withValues(alpha: 0.3),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          '${'gov_payment_label'.tr} ${c.localizedPaymentStatus}',
                          style: TextStyle(
                            color: p.indigoText,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 4. Flight Duration & Budget Row
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: p.fieldBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: p.cardBorder,
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'gov_flight_duration'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                GovernmentDashboardController.formatLocalizedDateRange(
                                  c.startDate,
                                  c.endDate,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'gov_budget_grant'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                c.totalAmount > 0
                                    ? '₹ ${c.totalAmount.toStringAsFixed(0)}'
                                    : 'gov_public_welfare_psa'.tr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // 5. Target Screens Pill
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: p.elevatedBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: p.borderStrong,
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.tv_rounded,
                          size: 14,
                          color: p.blueText,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${'gov_target_screens'.tr.toUpperCase()}: ${c.totalScreens} ${'gov_screens_count'.tr}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.blueText,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 6. Bottom Action Footer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: p.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${c.citiesCount} ${c.citiesCount == 1 ? 'gov_city_label'.tr : 'gov_cities_label'.tr} · ${_localizedFleetOperator(c)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textSecondary,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 130),
                        child: GestureDetector(
                          onTap: () => Get.toNamed(
                            Routes.GOV_CAMPAIGN_DETAILS,
                            arguments: c,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  'gov_action_view_details'.tr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.blueText,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: p.blueText,
                              ),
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
    );
  }

  // ==========================================
  // TAB 3: EMERGENCY BROADCASTS (Mirroring GovEmergencyListPage.jsx)
  // ==========================================
  Widget _buildEmergencyBroadcastTab(GovPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // 1. Header with Title, Live Badge, and "+ New Broadcast" button
          _buildEmergencyTabHeader(p),
          const SizedBox(height: 12),

          // 2. Main Scrollable List Area
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => controller.loadDashboardData(silent: true),
              color: p.red,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 5 Status Breakdown Stat Cards (Clickable)
                    _buildEmergencyStatCards(p),
                    const SizedBox(height: 14),

                    // 6 Status Filter Tabs with Live Badges
                    _buildEmergencyFilterTabs(p),
                    const SizedBox(height: 12),

                    // Search Box & Dropdown Filters Bar
                    _buildEmergencySearchAndFilters(p),
                    const SizedBox(height: 10),

                    // Active Filters Chips Bar & Reset
                    _buildEmergencyActiveFilterChips(p),
                    const SizedBox(height: 10),

                    // Broadcasts Cards List
                    _buildEmergencyBroadcastsList(p),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Header with "+ New Broadcast" button and Live Overrides beacon
  Widget _buildEmergencyTabHeader(GovPalette p) {
    return Obx(() {
      final counts = controller.emergencyCounts;
      final activeCount = counts['active'] ?? 0;

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'gov_emergency.emergency_broadcasts'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (activeCount > 0) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: p.redPillBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: p.red.withValues(alpha: 0.5),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: p.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '$activeCount ${activeCount > 1 ? 'gov_emergency.overrides_active'.tr : 'gov_emergency.override_active'.tr}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.redText,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'gov_emergency.subtitle'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  Icons.refresh_rounded,
                  color: p.textSecondary,
                  size: 20,
                ),
                onPressed: () => controller.loadDashboardData(silent: true),
                tooltip: 'common.refresh'.tr,
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(6),
              ),
              const SizedBox(width: 6),
              // "+ New Broadcast" button
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 145),
                child: Container(
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.to(() => const GovCreateEmergencyView())?.then((_) {
                        controller.loadDashboardData(silent: true);
                      });
                    },
                    icon: SvgPicture.asset(
                      'assets/icons/active-alert.svg',
                      width: 14,
                      height: 14,
                    ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'gov_emergency.new_broadcast'.tr,
                        maxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  // 5 Status Breakdown Stat Cards (Matching Admin Panel lines 450-520)
  Widget _buildEmergencyStatCards(GovPalette p) {
    return Obx(() {
      final counts = controller.emergencyCounts;
      final currentTab = controller.selectedEmergencyTab.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            _buildStatCard(
              p: p,
              title: 'gov_emergency.total_alerts'.tr,
              count: counts['all'] ?? 0,
              subtitle: 'gov_emergency.all_logs'.tr,
              isSelected: currentTab == 'All',
              borderColor: const Color(0xFF64748B),
              accentColor: p.textPrimary,
              onTap: () => controller.selectedEmergencyTab.value = 'All',
            ),
            const SizedBox(width: 8),
            _buildStatCard(
              p: p,
              title: 'gov_emergency.live_overrides'.tr,
              count: counts['active'] ?? 0,
              subtitle: 'gov_emergency.broadcasting_now'.tr,
              isSelected: currentTab == 'Active',
              borderColor: p.green,
              accentColor: p.greenText,
              isLive: true,
              onTap: () => controller.selectedEmergencyTab.value = 'Active',
            ),
            const SizedBox(width: 8),
            _buildStatCard(
              p: p,
              title: 'gov_emergency.pending_approval'.tr,
              count: counts['pending'] ?? 0,
              subtitle: 'gov_emergency.awaiting_superadmin'.tr,
              isSelected: currentTab == 'Pending Approval',
              borderColor: p.amber,
              accentColor: p.amberText,
              onTap: () =>
                  controller.selectedEmergencyTab.value = 'Pending Approval',
            ),
            const SizedBox(width: 8),
            _buildStatCard(
              p: p,
              title: 'gov_emergency.approved'.tr,
              count: counts['approved'] ?? 0,
              subtitle: 'gov_emergency.authorized_broadcasts'.tr,
              isSelected: currentTab == 'Approved',
              borderColor: p.blue,
              accentColor: p.blueText,
              onTap: () => controller.selectedEmergencyTab.value = 'Approved',
            ),
            const SizedBox(width: 8),
            _buildStatCard(
              p: p,
              title: 'gov_emergency.revoked_expired'.tr,
              count: counts['inactive'] ?? 0,
              subtitle: 'gov_emergency.override_terminated'.tr,
              isSelected: currentTab == 'Revoked',
              borderColor: p.red,
              accentColor: p.redText,
              onTap: () => controller.selectedEmergencyTab.value = 'Revoked',
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatCard({
    required GovPalette p,
    required String title,
    required int count,
    required String subtitle,
    required bool isSelected,
    required Color borderColor,
    required Color accentColor,
    bool isLive = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 124,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? borderColor.withValues(alpha: 0.12) : p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? borderColor : p.cardBorder,
            width: isSelected ? 1.6 : 1,
          ),
          boxShadow: isSelected ? null : p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: isSelected ? accentColor : p.textMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isLive && count > 0)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: p.green,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '$count',
              style: TextStyle(
                color: accentColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                color: accentColor.withValues(alpha: 0.75),
                fontSize: 7.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // 6 Status Filter Tabs with Live Badges (Matching Admin Panel lines 525-576)
  Widget _buildEmergencyFilterTabs(GovPalette p) {
    return Obx(() {
      final counts = controller.emergencyCounts;
      final selectedTab = controller.selectedEmergencyTab.value;

      final tabs = [
        {
          'label': 'All',
          'title': 'gov_emergency.tab_all'.tr,
          'count': counts['all'] ?? 0,
          'color': p.blueText,
        },
        {
          'label': 'Active',
          'title': 'gov_emergency.tab_active'.tr,
          'count': counts['active'] ?? 0,
          'color': p.greenText,
          'isLive': true,
        },
        {
          'label': 'Pending Approval',
          'title': 'gov_emergency.tab_pending'.tr,
          'count': counts['pending'] ?? 0,
          'color': p.amberText,
        },
        {
          'label': 'Approved',
          'title': 'gov_emergency.tab_approved'.tr,
          'count': counts['approved'] ?? 0,
          'color': p.blueText,
        },
        {
          'label': 'Revoked',
          'title': 'gov_emergency.tab_revoked'.tr,
          'count': counts['revoked'] ?? 0,
          'color': p.redText,
        },
        {
          'label': 'Expired',
          'title': 'gov_emergency.tab_expired'.tr,
          'count': counts['expired'] ?? 0,
          'color': p.textMuted,
        },
      ];

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: tabs.map((t) {
            final label = t['label'] as String;
            final isCurrent = selectedTab == label;
            final color = t['color'] as Color;
            final count = t['count'] as int;
            final title = t['title'] as String;
            final isLive = (t['isLive'] as bool?) ?? false;

            return GestureDetector(
              onTap: () => controller.selectedEmergencyTab.value = label,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: isCurrent ? AppTheme.primaryGradient : null,
                  color: isCurrent ? null : p.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isCurrent ? Colors.transparent : p.cardBorder,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLive && count > 0 && !isCurrent) ...[
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: p.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                    Text(
                      title,
                      style: TextStyle(
                        color: isCurrent ? Colors.white : p.textSecondary,
                        fontSize: 10,
                        fontWeight: isCurrent
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? Colors.black.withValues(alpha: 0.25)
                            : color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$count',
                        style: TextStyle(
                          color: isCurrent ? Colors.white : color,
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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

  // Search Box & Dropdown Filters Bar (Matching Admin Panel lines 580-655)
  Widget _buildEmergencySearchAndFilters(GovPalette p) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          // Search Input
          Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.cardBorder, width: 1),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  color: p.textMuted,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: controller.emergencySearchController,
                    style: TextStyle(color: p.textPrimary, fontSize: 11),
                    decoration: InputDecoration(
                      hintText: 'gov_emergency.search_ph'.tr,
                      hintStyle: TextStyle(
                        color: p.textMuted,
                        fontSize: 10.5,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                Obx(() {
                  if (controller.emergencySearchQuery.value.isNotEmpty) {
                    return GestureDetector(
                      onTap: () {
                        controller.emergencySearchController.clear();
                        controller.emergencySearchQuery.value = '';
                      },
                      child: Icon(
                        Icons.close_rounded,
                        color: p.textMuted,
                        size: 16,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // 3 Filter Dropdowns: Severity, Scope, Sort By
          Row(
            children: [
              // Severity Filter
              Expanded(
                child: Obx(
                  () => _buildFilterDropdown<String>(
                    p: p,
                    value: controller.selectedEmergencySeverity.value,
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text('gov_emergency.all_severity'.tr),
                      ),
                      DropdownMenuItem(
                        value: 'critical',
                        child: Text('critical'.tr),
                      ),
                      DropdownMenuItem(value: 'high', child: Text('high'.tr)),
                      DropdownMenuItem(
                        value: 'medium',
                        child: Text('medium'.tr),
                      ),
                      DropdownMenuItem(value: 'low', child: Text('low'.tr)),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        controller.selectedEmergencySeverity.value = val;
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Scope Filter
              Expanded(
                child: Obx(
                  () => _buildFilterDropdown<String>(
                    p: p,
                    value: controller.selectedEmergencyScope.value,
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text('gov_emergency.all_scope'.tr),
                      ),
                      DropdownMenuItem(
                        value: 'all_screens',
                        child: Text('gov_emergency.entire_network'.tr),
                      ),
                      DropdownMenuItem(
                        value: 'partial',
                        child: Text('gov_emergency.selected_routes'.tr),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        controller.selectedEmergencyScope.value = val;
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Sort By
              Expanded(
                child: Obx(
                  () => _buildFilterDropdown<String>(
                    p: p,
                    value: controller.selectedEmergencySort.value,
                    items: [
                      DropdownMenuItem(
                        value: 'newest',
                        child: Text('newest'.tr),
                      ),
                      DropdownMenuItem(
                        value: 'oldest',
                        child: Text('oldest'.tr),
                      ),
                      DropdownMenuItem(
                        value: 'severity',
                        child: Text('gov_emergency.highest_sev'.tr),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        controller.selectedEmergencySort.value = val;
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown<T>({
    required GovPalette p,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.cardBorder, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          items: items,
          onChanged: onChanged,
          isExpanded: true,
          dropdownColor: p.elevatedBg,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
          icon: Icon(
            Icons.arrow_drop_down_rounded,
            color: p.textMuted,
            size: 16,
          ),
        ),
      ),
    );
  }

  // Active Filters Chips Bar & "Reset All Filters"
  Widget _buildEmergencyActiveFilterChips(GovPalette p) {
    return Obx(() {
      if (!controller.hasActiveEmergencyFilters) return const SizedBox.shrink();

      final tab = controller.selectedEmergencyTab.value;
      final sev = controller.selectedEmergencySeverity.value;
      final scope = controller.selectedEmergencyScope.value;
      final q = controller.emergencySearchQuery.value;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'gov_emergency.active_filters'.tr,
              style: TextStyle(
                color: p.textMuted,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (tab != 'All')
              _buildFilterChip(
                label: '${'filter_tab_label'.tr}: ${_getEmergencyTabLabel(tab)}',
                color: p.redText,
                onClear: () => controller.selectedEmergencyTab.value = 'All',
              ),
            if (sev != 'all')
              _buildFilterChip(
                label: '${'filter_severity_label'.tr}: ${GovernmentDashboardController.localizedSeverity(sev).toUpperCase()}',
                color: p.amberText,
                onClear: () =>
                    controller.selectedEmergencySeverity.value = 'all',
              ),
            if (scope != 'all')
              _buildFilterChip(
                label: scope == 'all_screens'
                    ? 'scope_network'.tr
                    : 'scope_routes'.tr,
                color: p.blueText,
                onClear: () => controller.selectedEmergencyScope.value = 'all',
              ),
            if (q.isNotEmpty)
              _buildFilterChip(
                label: '${'filter_query_label'.tr}: "$q"',
                color: p.textSecondary,
                onClear: () {
                  controller.emergencySearchController.clear();
                  controller.emergencySearchQuery.value = '';
                },
              ),
            GestureDetector(
              onTap: controller.resetEmergencyFilters,
              child: Text(
                'gov_emergency.reset_all_filters'.tr,
                style: TextStyle(
                  color: p.redText,
                  fontSize: 9.5,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFilterChip({
    required String label,
    required Color color,
    required VoidCallback onClear,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onClear,
            child: Icon(Icons.close_rounded, size: 10, color: color),
          ),
        ],
      ),
    );
  }

  // Broadcasts Cards List (Matching Admin Panel lines 760-960)
  Widget _buildEmergencyBroadcastsList(GovPalette p) {
    return Obx(() {
      final list = controller.filteredEmergencyBroadcasts;

      if (list.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder, width: 1),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: p.subtleOverlay,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Center(
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: p.textMuted,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'gov_emergency.no_broadcasts'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                controller.hasActiveEmergencyFilters
                    ? 'gov_emergency.try_adjusting_filters'.tr
                    : 'gov_emergency.no_alerts_logged'.tr,
                style: TextStyle(
                  color: p.textMuted,
                  fontSize: 10.5,
                ),
                textAlign: TextAlign.center,
              ),
              if (controller.hasActiveEmergencyFilters) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: controller.resetEmergencyFilters,
                  child: Text(
                    'gov_emergency.reset_all_filters'.tr,
                    style: TextStyle(
                      color: p.redText,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }

      return Column(children: list.map((b) => _buildEmergencyCard(p, b)).toList());
    });
  }

  // Single Broadcast Card
  Widget _buildEmergencyCard(GovPalette p, EmergencyBroadcastModel item) {
    final isAct = item.isLiveOverride;
    final sevColor = item.severityColor;

    return GestureDetector(
      onTap: () => Get.toNamed(Routes.GOV_EMERGENCY_DETAILS, arguments: item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isAct ? p.red.withValues(alpha: 0.5) : p.cardBorder,
            width: isAct ? 1.4 : 1,
          ),
          boxShadow: isAct
              ? [
                  BoxShadow(
                    color: p.red.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ]
              : p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Siren Icon, Headline, Code, and 3-Dot Actions Menu
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Siren Icon
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isAct ? p.redPillBg : p.subtleOverlay,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isAct ? p.red.withValues(alpha: 0.4) : p.cardBorder,
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/critical.svg',
                      width: 18,
                      height: 18,
                      colorFilter: ColorFilter.mode(
                        isAct ? p.red : p.iconSecondary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Headline & Code
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.displayHeadline,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            flex: 0,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 120),
                              child: Text(
                                item.displayCode,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 9.5,
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          if (item.authority != null) ...[
                            const SizedBox(width: 6),
                            Text(
                              '·',
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 9,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                GovernmentDashboardController.localizedAuthority(item),
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 9,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // 3-Dot Action Menu
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: p.textSecondary,
                    size: 18,
                  ),
                  color: p.elevatedBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: p.cardBorder,
                      width: 1,
                    ),
                  ),
                  onSelected: (val) {
                    if (val == 'details') {
                      Get.toNamed(Routes.GOV_EMERGENCY_DETAILS, arguments: item);
                    } else if (val == 'revoke') {
                      if (item.id != null) {
                        _showRevokeConfirm(p, item);
                      }
                    } else if (val == 'delete') {
                      if (item.id != null) {
                        _showDeleteConfirm(p, item);
                      }
                    }
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem(
                      value: 'details',
                      child: Row(
                        children: [
                          Icon(
                            Icons.remove_red_eye_outlined,
                            color: p.blueText,
                            size: 14,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'gov_emergency.view_full_details'.tr,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.isRevocable && item.id != null)
                      PopupMenuItem(
                        value: 'revoke',
                        child: Row(
                          children: [
                            Icon(
                              Icons.cancel_outlined,
                              color: p.redText,
                              size: 14,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'gov_emergency.revoke_broadcast'.tr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.redText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (item.canDelete && item.id != null)
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              color: p.redText,
                              size: 14,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'gov_emergency.delete_broadcast'.tr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.redText,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Message Snippet
            Text(
              item.message?.isNotEmpty == true
                  ? item.message!
                  : (item.bodyText ?? ''),
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 10.5,
                height: 1.35,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),

            // Scope & Timing Info Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.gps_fixed_rounded,
                        size: 11,
                        color: p.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${GovernmentDashboardController.localizedEmergencyScope(item)} (${'gov_analytics.n_buses'.trParams({'count': '${item.affectedBusesCount}'})})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 9.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 11,
                        color: p.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          item.createdAt != null
                              ? GovernmentDashboardController.formatLocalizedDateTime(
                                  item.createdAt,
                                  includeYear: false,
                                )
                              : GovernmentDashboardController.localizedDuration(
                                  item.displayDuration,
                                  autoExpireMinutes: item.autoExpireMinutes,
                                ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Badges Row: Severity Badge on Left & Status Badge on Right
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Severity Badge
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: sevColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: sevColor.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 10,
                          color: sevColor,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            GovernmentDashboardController.localizedSeverity(item.severity).toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: sevColor,
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Status Badge
                Flexible(child: _buildCardStatusBadge(p, item)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardStatusBadge(GovPalette p, EmergencyBroadcastModel item) {
    if (item.isLiveOverride) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: p.greenPillBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: p.green.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, color: p.greenText, size: 5),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'gov_emergency.badge_live_override'.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.greenText,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }
    if (item.isPendingApproval) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: p.amberPillBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'gov_emergency.badge_pending_review'.tr,
          style: TextStyle(
            color: p.amberText,
            fontSize: 8,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    if (item.isApproved) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: p.bluePillBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'gov_emergency.badge_approved'.tr,
          style: TextStyle(
            color: p.blueText,
            fontSize: 8,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    if (item.isRevoked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: p.redPillBg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'gov_emergency.badge_revoked'.tr,
          style: TextStyle(
            color: p.redText,
            fontSize: 8,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: p.subtleOverlay,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'gov_emergency.badge_expired'.tr,
        style: TextStyle(
          color: p.textMuted,
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showRevokeConfirm(GovPalette p, EmergencyBroadcastModel item) {
    Get.defaultDialog(
      title: 'gov_emergency.confirm_revoke_title'.tr,
      titleStyle: TextStyle(
        color: p.textPrimary,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
      middleText: 'gov_emergency.confirm_revoke_desc'.tr,
      middleTextStyle: TextStyle(color: p.textSecondary, fontSize: 12),
      backgroundColor: p.dialogBg,
      textConfirm: 'gov_emergency.revoke_broadcast'.tr,
      textCancel: 'common.cancel'.tr,
      confirmTextColor: Colors.white,
      cancelTextColor: p.textMuted,
      buttonColor: p.red,
      onConfirm: () {
        Get.back();
        if (item.id != null) {
          controller.revokeEmergencyAlert(item.id!);
        }
      },
    );
  }

  void _showDeleteConfirm(GovPalette p, EmergencyBroadcastModel item) {
    Get.defaultDialog(
      title: 'gov_emergency.confirm_delete_title'.tr,
      titleStyle: TextStyle(
        color: p.textPrimary,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
      middleText: 'gov_emergency.confirm_delete_desc'.tr,
      middleTextStyle: TextStyle(color: p.textSecondary, fontSize: 12),
      backgroundColor: p.dialogBg,
      textConfirm: 'gov_emergency.delete_broadcast'.tr,
      textCancel: 'common.cancel'.tr,
      confirmTextColor: Colors.white,
      cancelTextColor: p.textMuted,
      buttonColor: p.red,
      onConfirm: () {
        Get.back();
        if (item.id != null) {
          controller.deleteEmergencyBroadcast(item.id!);
        }
      },
    );
  }

  // ==========================================
  // ==========================================
  // TAB 4: TRANSIT ANALYTICS & TELEMATICS
  // 100% Parity with Admin GovAnalyticsDashboardPage.jsx
  // ==========================================
  Widget _buildAnalyticsTab(BuildContext context, GovPalette p) {
    return Obx(() {
      final activeTab = controller.analyticsMainTab.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Fixed Top Header & Tab Switcher (Does not scroll)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAnalyticsHeaderBanner(context, p),
                const SizedBox(height: 12),
                _buildAnalyticsMainTabSwitcher(p),
                const SizedBox(height: 10),
              ],
            ),
          ),

          // 2. Scrollable Tab Contents
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => controller.refreshTransitAnalytics(),
              color: p.blue,
              backgroundColor: p.cardBg,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (activeTab == 'overview') ...[
                      _buildNetworkOverviewContent(p),
                    ] else if (activeTab == 'qr') ...[
                      _buildQrAnalyticsContent(p),
                    ] else ...[
                      _buildAdPerformanceContent(p),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  // 1. Header Banner with Title, Subtitle, Refresh & Filters (drawer and breadcrumb removed)
  Widget _buildAnalyticsHeaderBanner(BuildContext context, GovPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title & Subtitle
          Text(
            'gov_analytics.title'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'gov_analytics.sub'.tr,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 11,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),

          // Filters and Refresh Row
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Refresh Button
              Obx(() {
                final isRefreshing = controller.isAnalyticsRefreshing.value;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isRefreshing
                        ? null
                        : () => controller.refreshTransitAnalytics(),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: p.fieldBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: p.cardBorder,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isRefreshing)
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  p.textPrimary,
                                ),
                              ),
                            )
                          else
                            Icon(
                              Icons.refresh_rounded,
                              color: p.iconPrimary,
                              size: 16,
                            ),
                          const SizedBox(width: 6),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 130),
                            child: Text(
                              isRefreshing ? 'updating'.tr : 'common.refresh'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              // Category Filter Dropdown
              Obx(() {
                final selectedCat = controller.analyticsCategory.value;

                // Remove duplicates and any 'all' that the API/controller already included
                final categories = controller.analyticsAvailableCategories
                    .where((c) => c != 'all')
                    .toSet()
                    .toList();

                // Guard: value must match exactly one item
                final safeValue =
                    (selectedCat == 'all' || categories.contains(selectedCat))
                    ? selectedCat
                    : 'all';

                return Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder, width: 1),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: safeValue,
                      dropdownColor: p.elevatedBg,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: p.iconSecondary,
                        size: 18,
                      ),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      items: [
                        DropdownMenuItem<String>(
                          value: 'all',
                          child: Text('gov_analytics.all_categories'.tr),
                        ),
                        ...categories.map(
                          (cat) => DropdownMenuItem<String>(
                            value: cat,
                            child: Text(GovCampaignModel.localizeCategory(cat)),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          controller.analyticsCategory.value = val;
                          controller.fetchAgencyAnalytics(
                            range: controller.analyticsDateRange.value,
                            cat: val,
                          );
                        }
                      },
                    ),
                  ),
                );
              }),
              /*Obx(() {
                final selectedCat = controller.analyticsCategory.value;
                final categories = controller.analyticsAvailableCategories;
                return Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder, width: 1),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedCat,
                      dropdownColor: AppColors.cardBg,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70, size: 18),
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                      items: [
                        DropdownMenuItem<String>(
                          value: 'all',
                          child: Text('gov_analytics.all_categories'.tr),
                        ),
                        ...categories.map((cat) => DropdownMenuItem<String>(
                          value: cat,
                          child: Text(cat),
                        )),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          controller.analyticsCategory.value = val;
                          controller.fetchAgencyAnalytics(
                            range: controller.analyticsDateRange.value,
                            cat: val,
                          );
                        }
                      },
                    ),
                  ),
                );
              }),*/

              // Date Range Filter Dropdown
              Obx(() {
                final selectedRange = controller.analyticsDateRange.value;
                return Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder, width: 1),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedRange,
                      dropdownColor: p.elevatedBg,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: p.iconSecondary,
                        size: 18,
                      ),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      items: [
                        DropdownMenuItem<String>(
                          value: '7days',
                          child: Text('gov_analytics.last_7_days'.tr),
                        ),
                        DropdownMenuItem<String>(
                          value: '30days',
                          child: Text('gov_analytics.last_30_days'.tr),
                        ),
                        DropdownMenuItem<String>(
                          value: 'month',
                          child: Text('gov_analytics.current_month'.tr),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          controller.analyticsDateRange.value = val;
                          controller.fetchAgencyAnalytics(
                            range: val,
                            cat: controller.analyticsCategory.value,
                          );
                        }
                      },
                    ),
                  ),
                );
              }),

              // Export Excel CTA
              Obx(() {
                final isExp = controller.isExportingAnalyticsExcel.value;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isExp ? null : () => controller.exportAnalyticsExcel(),
                    borderRadius: BorderRadius.circular(10),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isExp)
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            else
                              const Icon(
                                Icons.table_view_rounded,
                                color: Colors.white,
                                size: 15,
                              ),
                            const SizedBox(width: 6),
                            Text(
                              isExp
                                  ? 'gov_analytics.exporting'.tr
                                  : 'gov_analytics.export_excel'.tr,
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
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Main Tab Switcher (Network Overview / QR Citizen Analytics / Advertisement Performance)
  Widget _buildAnalyticsMainTabSwitcher(GovPalette p) {
    return Obx(() {
      final activeTab = controller.analyticsMainTab.value;

      Widget buildTabPill({
        required String id,
        required IconData icon,
        required String label,
      }) {
        final isActive = activeTab == id;
        return Expanded(
          child: GestureDetector(
            onTap: () => controller.analyticsMainTab.value = id,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              decoration: BoxDecoration(
                gradient: isActive ? AppTheme.primaryGradient : null,
                borderRadius: BorderRadius.circular(10),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: const Color(0xFF3B82F6).withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    color: isActive ? Colors.white : p.textMuted,
                    size: 15,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isActive ? Colors.white : p.textMuted,
                        fontSize: 10.5,
                        fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: [
            buildTabPill(
              id: 'overview',
              icon: Icons.bar_chart_rounded,
              label: 'gov_analytics.network_overview'.tr,
            ),
            const SizedBox(width: 4),
            buildTabPill(
              id: 'qr',
              icon: Icons.qr_code_2_rounded,
              label: 'gov_analytics.qr_citizen_analytics'.tr,
            ),
            const SizedBox(width: 4),
            buildTabPill(
              id: 'advertisements',
              icon: Icons.campaign_rounded,
              label: 'gov_analytics.ad_performance'.tr,
            ),
          ],
        ),
      );
    });
  }

  // ==========================================
  // TAB 1: NETWORK OVERVIEW CONTENT
  // ==========================================
  Widget _buildNetworkOverviewContent(GovPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4 KPI Cards (2x2 Grid)
        _buildNetworkKpiGrid(p),
        const SizedBox(height: 16),

        // Performance Trend Daily Bar Chart Card
        _buildPerformanceTrendCard(p),
        const SizedBox(height: 16),

        // Campaign Status Breakdown Card
        _buildCampaignStatusCard(p),
        const SizedBox(height: 16),

        // Top Performing Public Service Campaigns Card / Table
        _buildTopPerformingSection(p),
        const SizedBox(height: 24),
      ],
    );
  }

  // 4 KPI Cards (Total Campaigns, Active Campaigns, Emergency Broadcasts, Transit Fleet Reach)
  Widget _buildNetworkKpiGrid(GovPalette p) {
    return Obx(() {
      final totalCampaigns = controller.analyticsTotalCampaigns;
      final activeCampaigns = controller.analyticsActiveCampaigns;
      final completedCampaigns = controller.analyticsCompletedCampaigns;
      final scheduledCampaigns = controller.analyticsScheduledCampaigns;
      final emergencyAlerts = controller.analyticsEmergencyAlerts;
      final reachPct = controller.analyticsNetworkReachPct;
      final activeBuses = controller.analyticsActiveVehiclesCount;
      final totalBuses = controller.analyticsTotalVehiclesCount;

      final reachChange = 'gov_analytics.n_of_n_active_buses'.trParams({
        'active': '$activeBuses',
        'total': '$totalBuses',
      });

      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.15,
        children: [
          _buildKpiCard(
            p: p,
            title: 'gov_analytics.kpi_total_campaigns'.tr,
            value: '$totalCampaigns',
            subtitle:
                '$completedCampaigns ${'gov_analytics.completed_suffix'.tr}',
            dotColor: p.green,
            icon: Icons.flag_rounded,
          ),
          _buildKpiCard(
            p: p,
            title: 'gov_analytics.active_campaigns'.tr,
            value: '$activeCampaigns',
            subtitle:
                '$scheduledCampaigns ${'gov_analytics.pending_scheduled_suffix'.tr}',
            dotColor: p.blue,
            icon: Icons.directions_bus_rounded,
          ),
          _buildKpiCard(
            p: p,
            title: 'gov_analytics.emergency_broadcasts'.tr,
            value: '$emergencyAlerts',
            subtitle: 'gov_analytics.public_alerts_dispatched'.tr,
            dotColor: p.red,
            icon: Icons.warning_amber_rounded,
          ),
          _buildKpiCard(
            p: p,
            title: 'gov_analytics.kpi_fleet_reach'.tr,
            value: '$reachPct%',
            subtitle: reachChange,
            dotColor: p.purple,
            icon: Icons.track_changes_rounded,
          ),
        ],
      );
    });
  }

  Widget _buildKpiCard({
    required GovPalette p,
    required String title,
    required String value,
    required String subtitle,
    required Color dotColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.cardBorder, width: 1),
                ),
                child: Icon(icon, color: p.iconSecondary, size: 15),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ),
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Performance Trend Daily Bar Chart Card
  Widget _buildPerformanceTrendCard(GovPalette p) {
    return Obx(() {
      final daysTrend = controller.analyticsDaysTrend;
      final maxDayCount = controller.analyticsMaxDayCount;
      final totalPlays = controller.analyticsTotalPlaysInWindow;
      final totalCampaigns = controller.analyticsTotalCampaigns;
      final activeCampaigns = controller.analyticsActiveCampaigns;
      final totalImpressions = controller.analyticsTotalImpressions;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title & Subtitle
            Text(
              'gov_analytics.perf_trend_title'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${'gov_analytics.perf_trend_sub'.tr} — $totalPlays ${'gov_analytics.plays_in_selected_window'.tr}',
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 12),

            // 3 Legend Badges
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _buildLegendBadge(
                  p,
                  p.blue,
                  '${'gov_analytics.total_campaigns_legend'.tr} ($totalCampaigns)',
                ),
                _buildLegendBadge(
                  p,
                  p.green,
                  '${'gov_analytics.active_legend'.tr} ($activeCampaigns)',
                ),
                _buildLegendBadge(
                  p,
                  p.purple,
                  '${'gov_analytics.impressions_legend'.tr} ($totalImpressions)',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Dynamic Bars or Empty State
            if (daysTrend.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 36,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: p.cardBorder,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Text(
                  'gov_analytics.no_telemetry_recorded'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                  ),
                ),
              )
            else
              Container(
                height: 170,
                padding: const EdgeInsets.fromLTRB(10, 16, 10, 8),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // count label (~14) + gap (6) + day label (~12) + safety (~8)
                    const double reservedHeight = 40;
                    final chartHeight = (constraints.maxHeight - reservedHeight)
                        .clamp(0.0, double.infinity);

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: daysTrend.map((d) {
                          final count = (d['count'] as num?)?.toDouble() ?? 0.0;
                          final double heightFactor = maxDayCount > 0
                              ? (count / maxDayCount).clamp(0.06, 1.0)
                              : 0.06;
                          final barHeight = chartHeight * heightFactor;
                          final dayLabel = d['day']?.toString() ?? '';

                          return Container(
                            width: 38,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (count > 0)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      count >= 1000
                                          ? '${(count / 1000).toStringAsFixed(1)}${'unit_k_abbr'.tr}'
                                          : '${count.toInt()}',
                                      maxLines: 1,
                                      style: TextStyle(
                                        color: p.textSecondary,
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                Container(
                                  width: 22,
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    gradient: count > 0
                                        ? AppTheme.primaryGradient
                                        : null,
                                    color: count > 0 ? null : p.borderStrong,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(5),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  dayLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textMuted,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
                /*LayoutBuilder(
                  builder: (context, constraints) {
                    final chartHeight = constraints.maxHeight - 28;
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: daysTrend.map((d) {
                          final count = (d['count'] as num?)?.toDouble() ?? 0.0;
                          final double heightFactor = maxDayCount > 0
                              ? (count / maxDayCount).clamp(0.06, 1.0)
                              : 0.06;
                          final barHeight = chartHeight * heightFactor;
                          final dayLabel = d['day']?.toString() ?? '';

                          return Container(
                            width: 38,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (count > 0)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      count >= 1000 ? '${(count / 1000).toStringAsFixed(1)}${'unit_k_abbr'.tr}' : '${count.toInt()}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                Container(
                                  width: 22,
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    gradient: count > 0 ? AppTheme.primaryGradient : null,
                                    color: count > 0 ? null : const Color(0xFF334155),
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  dayLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 8.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                )*/
              ),
          ],
        ),
      );
    });
  }

  Widget _buildLegendBadge(GovPalette p, Color color, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.cardBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Campaign Status Breakdown Card
  Widget _buildCampaignStatusCard(GovPalette p) {
    return Obx(() {
      final total = controller.analyticsTotalCampaigns;
      final active = controller.analyticsActiveCampaigns;
      final scheduled = controller.analyticsScheduledCampaigns;
      final completed = controller.analyticsCompletedCampaigns;
      final emergency = controller.analyticsEmergencyAlerts;

      final activePct = total > 0 ? ((active / total) * 100).round() : 0;
      final scheduledPct = total > 0 ? ((scheduled / total) * 100).round() : 0;
      final completedPct = total > 0 ? ((completed / total) * 100).round() : 0;
      final emergencyPct = total > 0 ? ((emergency / total) * 100).round() : 0;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'gov_analytics.status_title'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'gov_analytics.distribution_desc'.tr,
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 16),

            // Center Visual Ring
            Center(
              child: Container(
                width: 105,
                height: 105,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: p.blue, width: 7),
                  color: p.fieldBg,
                  boxShadow: [
                    BoxShadow(
                      color: p.blue.withValues(alpha: 0.15),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$total',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'gov_analytics.total'.tr.toUpperCase(),
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4 Mini Breakdown Cards (2x2 Grid)
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.85,
              children: [
                _buildStatusMiniCard(
                  p: p,
                  label: 'gov_analytics.active'.tr,
                  count: '$active ($activePct%)',
                  color: p.greenText,
                ),
                _buildStatusMiniCard(
                  p: p,
                  label: 'gov_analytics.scheduled'.tr,
                  count: '$scheduled ($scheduledPct%)',
                  color: p.blueText,
                ),
                _buildStatusMiniCard(
                  p: p,
                  label: 'gov_analytics.completed'.tr,
                  count: '$completed ($completedPct%)',
                  color: p.textMuted,
                ),
                _buildStatusMiniCard(
                  p: p,
                  label: 'gov_analytics.emergency_alerts'.tr,
                  count: '$emergency ($emergencyPct%)',
                  color: p.redText,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStatusMiniCard({
    required GovPalette p,
    required String label,
    required String count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            count,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  // Top Performing Public Service Campaigns Section (Card vs Table toggle)
  Widget _buildTopPerformingSection(GovPalette p) {
    return Obx(() {
      final list = controller.analyticsTopCampaigns;
      final viewMode = controller.analyticsViewMode.value;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Title, ViewModeToggle & View All
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'gov_analytics.top_campaigns_title'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'gov_analytics.top_campaigns_sub'.tr,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // View Mode Toggle (Card vs Table)
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            controller.analyticsViewMode.value = 'card',
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            gradient: viewMode == 'card'
                                ? AppTheme.primaryGradient
                                : null,
                            color: viewMode == 'card'
                                ? null
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.grid_view_rounded,
                            size: 14,
                            color: viewMode == 'card'
                                ? Colors.white
                                : p.textMuted,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            controller.analyticsViewMode.value = 'table',
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            gradient: viewMode == 'table'
                                ? AppTheme.primaryGradient
                                : null,
                            color: viewMode == 'table'
                                ? null
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.table_rows_rounded,
                            size: 14,
                            color: viewMode == 'table'
                                ? Colors.white
                                : p.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // View All Button (Switches to Campaigns Tab)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 95),
                  child: GestureDetector(
                    onTap: () => controller.updateNavIndex(1),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            'gov_analytics.view_all'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.blueText,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: p.blueText,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Content
            if (list.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 32,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: p.cardBorder,
                  ),
                ),
                child: Text(
                  'gov_analytics.no_campaigns_ranked'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                  ),
                ),
              )
            else if (viewMode == 'card')
              Column(
                children: list.map((item) {
                  return InkWell(
                    onTap: () => controller.updateNavIndex(1),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.fieldBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.cardBorder, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Rank Badge with AppTheme.primaryGradient
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  gradient: AppTheme.primaryGradient,
                                  borderRadius: BorderRadius.circular(7),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF3B82F6,
                                      ).withValues(alpha: 0.3),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    '#${item['rank']}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),

                              // Name & Category
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['name']?.toString() ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item['category']?.toString() ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: p.textMuted,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Status Pill
                              Flexible(
                                flex: 0,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 105),
                                  child: _buildStatusPill(p, item['status']?.toString() ?? ''),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Metrics (Reach & Impressions)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: p.elevatedBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          '${'gov_analytics.reach'.tr.toUpperCase()}: ',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.textMuted,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Flexible(
                                        flex: 0,
                                        child: Text(
                                          item['reach']?.toString() ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.textPrimary,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          '${'gov_analytics.impressions'.tr.toUpperCase()}: ',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.textMuted,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Flexible(
                                        flex: 0,
                                        child: Text(
                                          item['impressions']?.toString() ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.blueText,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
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
                }).toList(),
              )
            else
              // Table View
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: DataTable(
                  horizontalMargin: 8,
                  columnSpacing: 16,
                  headingRowHeight: 36,
                  dataRowMinHeight: 42,
                  dataRowMaxHeight: 46,
                  showCheckboxColumn: false,
                  border: TableBorder(
                    horizontalInside: BorderSide(
                      color: p.cardBorder.withValues(alpha: 0.4),
                      width: 1,
                    ),
                  ),
                  columns: [
                    DataColumn(
                      label: Text(
                        'gov_analytics.rank_campaign'.tr.toUpperCase(),
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'gov_analytics.category'.tr.toUpperCase(),
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'gov_analytics.reach'.tr.toUpperCase(),
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'gov_analytics.impressions'.tr.toUpperCase(),
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'gov_analytics.status'.tr.toUpperCase(),
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                  rows: list.map((item) {
                    return DataRow(
                      onSelectChanged: (_) => controller.updateNavIndex(1),
                      cells: [
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: p.elevatedBg,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: p.cardBorder,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '${item['rank']}',
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 140,
                                ),
                                child: Text(
                                  item['name']?.toString() ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        DataCell(
                          Text(
                            item['category']?.toString() ?? '',
                            style: TextStyle(
                              color: p.textSecondary,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            item['reach']?.toString() ?? '',
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(
                            item['impressions']?.toString() ?? '',
                            style: TextStyle(
                              color: p.blueText,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        DataCell(
                          _buildStatusPill(p, item['status']?.toString() ?? ''),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildStatusPill(GovPalette p, String status) {
    final s = status.toLowerCase();
    Color bg;
    Color border;
    Color textColor;
    String label = status;

    if (s == 'live' || s == 'active') {
      bg = p.greenPillBg;
      border = p.green.withValues(alpha: 0.4);
      textColor = p.greenText;
      label = 'gov_analytics.status_live'.tr;
    } else if (s == 'completed') {
      bg = p.bluePillBg;
      border = p.blue.withValues(alpha: 0.4);
      textColor = p.blueText;
      label = 'gov_analytics.status_completed'.tr;
    } else if (s == 'pending_approval' || s == 'pending') {
      bg = p.amberPillBg;
      border = p.amber.withValues(alpha: 0.4);
      textColor = p.amberText;
      label = 'gov_analytics.status_pending'.tr;
    } else if (s == 'scheduled') {
      bg = p.amberPillBg;
      border = p.amber.withValues(alpha: 0.4);
      textColor = p.amberText;
      label = 'gov_analytics.scheduled'.tr;
    } else if (s == 'rejected') {
      bg = p.redPillBg;
      border = p.red.withValues(alpha: 0.4);
      textColor = p.redText;
      label = 'gov_analytics.status_rejected'.tr;
    } else {
      bg = p.subtleOverlay;
      border = p.borderStrong;
      textColor = p.textMuted;
      if (s == 'draft') {
        label = 'draft'.tr;
      } else if (s == 'running') {
        label = 'gov_tab_running'.tr;
      } else if (s == 'paused') {
        label = 'gov_tab_paused'.tr;
      } else if (s == 'approved') {
        label = 'gov_tab_approved'.tr;
      } else if (s == 'under review') {
        label = 'gov_tab_under_review'.tr;
      } else if (s.isEmpty) {
        label = 'draft'.tr;
      } else {
        label = s.tr;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 1),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: textColor,
          fontSize: 8.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ==========================================
  // TAB 2: QR CITIZEN ANALYTICS CONTENT
  // ==========================================
  Widget _buildQrAnalyticsContent(GovPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4 QR KPI Metrics (2x2 Grid)
        _buildQrKpiGrid(p),
        const SizedBox(height: 16),

        // QR Scans by Public Campaign Card
        _buildQrByCampaignCard(p),
        const SizedBox(height: 16),

        // Device Type Breakdown (3 cards)
        _buildQrDeviceBreakdownSection(p),
        const SizedBox(height: 24),
      ],
    );
  }

  // 4 QR KPI Metrics
  Widget _buildQrKpiGrid(GovPalette p) {
    return Obx(() {
      final totalScans = controller.analyticsTotalScans;
      final uniqueScans = controller.analyticsUniqueScans;
      final avgScans = controller.analyticsAvgScansPerDay;
      final scanRate = controller.analyticsOverallScanRate;

      final range = controller.analyticsDateRange.value;
      final days = range == '30days'
          ? 30
          : (range == 'month' ? DateTime.now().day : 7);
      final avgSub =
          '${'gov_analytics.averaged_over'.tr} $days ${'gov_analytics.days'.tr}';

      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.15,
        children: [
          _buildKpiCard(
            p: p,
            title: 'gov_analytics.total_qr_scans'.tr,
            value: '$totalScans',
            subtitle: 'gov_analytics.telemetry_verified'.tr,
            dotColor: p.green,
            icon: Icons.qr_code_scanner_rounded,
          ),
          _buildKpiCard(
            p: p,
            title: 'gov_analytics.unique_scanners'.tr,
            value: '$uniqueScans',
            subtitle: 'gov_analytics.unique_devices'.tr,
            dotColor: p.blue,
            icon: Icons.devices_rounded,
          ),
          _buildKpiCard(
            p: p,
            title: 'gov_analytics.avg_scans_day'.tr,
            value: '$avgScans',
            subtitle: avgSub,
            dotColor: p.amber,
            icon: Icons.calendar_month_rounded,
          ),
          _buildKpiCard(
            p: p,
            title: 'gov_analytics.overall_scan_rate'.tr,
            value: scanRate,
            subtitle: 'gov_analytics.imp_conversion'.tr,
            dotColor: p.purple,
            icon: Icons.trending_up_rounded,
          ),
        ],
      );
    });
  }

  // QR Scans by Public Campaign Card
  Widget _buildQrByCampaignCard(GovPalette p) {
    return Obx(() {
      final items = controller.analyticsQrByCampaign;
      final colors = [
        p.blueText,
        p.redText,
        p.greenText,
        p.amberText,
        p.purpleText,
      ];

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'gov_analytics.qr_by_campaign_title'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 14),

            if (items.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 32,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: p.cardBorder,
                  ),
                ),
                child: Text(
                  'gov_analytics.no_qr_engagement'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                  ),
                ),
              )
            else
              Column(
                children: items.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final c = entry.value;
                  final name = c['name']?.toString() ?? '';
                  final scansFormatted = c['scansFormatted']?.toString() ?? '0';
                  final pct = (c['pct'] as num?)?.toDouble() ?? 0.0;
                  final color = colors[idx % colors.length];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                '$scansFormatted ${'gov_analytics.scans_label'.tr} ($pct%)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (pct / 100).clamp(0.0, 1.0),
                            backgroundColor: p.elevatedBg,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      );
    });
  }

  // Device Type Breakdown (3 Cards: Mobile Scans, Tablet Devices, Other / Web)
  Widget _buildQrDeviceBreakdownSection(GovPalette p) {
    return Obx(() {
      final stats = controller.analyticsQrDeviceStats;
      final mobile = stats['mobile']!;
      final tablet = stats['tablet']!;
      final web = stats['web']!;

      return Row(
        children: [
          Expanded(
            child: _buildDeviceCard(
              p: p,
              icon: Icons.phone_android_rounded,
              label: 'gov_analytics.mobile_scans'.tr,
              pct: '${mobile['pct']}%',
              count: '${mobile['count']} ${'gov_analytics.scans_label'.tr}',
              countColor: p.greenText,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildDeviceCard(
              p: p,
              icon: Icons.tablet_android_rounded,
              label: 'gov_analytics.tablet_devices'.tr,
              pct: '${tablet['pct']}%',
              count: '${tablet['count']} ${'gov_analytics.scans_label'.tr}',
              countColor: p.blueText,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildDeviceCard(
              p: p,
              icon: Icons.language_rounded,
              label: 'gov_analytics.other_web'.tr,
              pct: '${web['pct']}%',
              count: '${web['count']} ${'gov_analytics.scans_label'.tr}',
              countColor: p.textMuted,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildDeviceCard({
    required GovPalette p,
    required IconData icon,
    required String label,
    required String pct,
    required String count,
    required Color countColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: p.cardBorder, width: 1),
            ),
            child: Icon(icon, color: p.iconSecondary, size: 16),
          ),
          const SizedBox(height: 8),
          Text(
            label.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            pct,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            count,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: countColor,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 3: ADVERTISEMENT PERFORMANCE CONTENT
  // ==========================================
  Widget _buildAdPerformanceContent(GovPalette p) {
    return Obx(() {
      final campOptions = controller.analyticsAdCampaignOptions;
      final selectedCamp = controller.selectedAnalyticsCampaign.value;
      final safeCamp = (selectedCamp == 'all' ||
              campOptions.any((c) => c['id'] == selectedCamp))
          ? selectedCamp
          : 'all';

      final matchingAds = controller.matchingAdAnalytics;
      final selectedAd = controller.selectedAnalyticsAd.value;
      final safeAd =
          (selectedAd == 'all' || matchingAds.any((a) => a.id == selectedAd))
              ? selectedAd
              : 'all';

      final scope = controller.activeAdScanScope;
      final ads = controller.visibleAdAnalytics;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Campaign & Advertisement Filter Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.cardBorder, width: 1.2),
              boxShadow: p.cardShadows,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'gov_analytics.campaign_filter'.tr,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: safeCamp,
                      isExpanded: true,
                      dropdownColor: p.elevatedBg,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: p.iconSecondary,
                        size: 18,
                      ),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      items: [
                        DropdownMenuItem<String>(
                          value: 'all',
                          child: Text(
                            'gov_analytics.all_campaigns'.tr,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ...campOptions.map(
                          (c) => DropdownMenuItem<String>(
                            value: c['id'],
                            child: Text(
                              c['name'] ?? '—',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          controller.setAnalyticsCampaign(val);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'gov_analytics.advertisement_filter'.tr,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: safeAd,
                      isExpanded: true,
                      dropdownColor: p.elevatedBg,
                      icon: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: p.iconSecondary,
                        size: 18,
                      ),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      items: [
                        DropdownMenuItem<String>(
                          value: 'all',
                          child: Text(
                            'gov_analytics.all_advertisements'.tr,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ...matchingAds.map(
                          (ad) => DropdownMenuItem<String>(
                            value: ad.id,
                            child: Text(
                              ad.name.isNotEmpty ? ad.name : ad.id,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          controller.selectedAnalyticsAd.value = val;
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // All-dates scope note
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: p.bluePillBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: p.blue.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: p.blueText,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'gov_analytics.ad_perf_all_dates_note'.tr,
                    style: TextStyle(
                      color: p.blueSoftText,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 3 KPI Cards: Rating QR scans, Advertisement QR scans, Submitted enquiries
          Row(
            children: [
              Expanded(
                child: _buildKpiCard(
                  p: p,
                  title: 'gov_analytics.rating_qr_scans'.tr,
                  value: '${scope.ratingScans}',
                  subtitle: 'gov_analytics.feedback_qr_sub'.tr,
                  dotColor: p.amber,
                  icon: Icons.star_rate_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildKpiCard(
                  p: p,
                  title: 'gov_analytics.ad_qr_scans'.tr,
                  value: '${scope.advertisementScans}',
                  subtitle: 'gov_analytics.ad_qr_sub'.tr,
                  dotColor: p.blue,
                  icon: Icons.qr_code_scanner_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.cardBorder, width: 1.2),
              boxShadow: p.cardShadows,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.greenPillBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.people_alt_rounded,
                    color: p.greenText,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'gov_analytics.submitted_enquiries'.tr,
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'gov_analytics.enquiries_sub'.tr,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${scope.leads}',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Breakdown List Header
          Row(
            children: [
              Expanded(
                child: Text(
                  'gov_analytics.ad_perf_breakdown'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Text(
                  '${ads.length} ${'items_suffix'.tr}',
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (ads.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 16),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.cardBorder),
                boxShadow: p.cardShadows,
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.analytics_outlined,
                    color: p.textMuted,
                    size: 34,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'gov_analytics.no_ad_perf'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            )
          else
            ...ads.map((ad) => _buildAdPerformanceCard(p, ad)),

          const SizedBox(height: 24),
        ],
      );
    });
  }

  Widget _buildAdPerformanceCard(GovPalette p, GovAdPerformanceItem ad) {
    final campaignTitle = controller.campaignNameById(ad.campaignId);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ad.name.isNotEmpty ? ad.name : ad.id,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${'leads.campaign'.tr}: $campaignTitle',
            style: TextStyle(
              color: p.textMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildAdMetricChip(
                p,
                'gov_analytics.impressions'.tr,
                '${ad.impressions}',
                p.blueText,
              ),
              const SizedBox(width: 8),
              _buildAdMetricChip(
                p,
                'leads.scans'.tr,
                '${ad.scans}',
                p.amberText,
              ),
              const SizedBox(width: 8),
              _buildAdMetricChip(
                p,
                'leads.enquiries'.tr,
                '${ad.leads}',
                p.greenText,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'gov_analytics.impressions_by_location'.tr,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          if (ad.locations.isEmpty)
            Text(
              'gov_analytics.no_location_impressions'.tr,
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 11.5,
              ),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: ad.locations
                  .map(
                    (loc) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: p.fieldBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Text(
                        '${loc.name.isNotEmpty ? loc.name : '—'}: ${loc.impressions}',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildAdMetricChip(GovPalette p, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(GovPalette p) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border(
          top: BorderSide(color: p.cardBorder, width: 1.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildNavItem(p, 0, Icons.home_filled, 'home'.tr),
          _buildNavItem(p, 1, Icons.campaign_rounded, 'campaigns'.tr),
          // Middle glowing Emergency button
          Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => controller.updateNavIndex(2),
                splashColor: const Color(0xFFEF4444).withValues(alpha: 0.2),
                highlightColor: const Color(0xFFEF4444).withValues(alpha: 0.1),
                child: Center(
                  child: SvgPicture.asset(
                    'assets/icons/emergencyBottom.svg',
                    width: 52,
                    height: 52,
                  ),
                ),
              ),
            ),
          ),
          _buildNavItem(p, 3, Icons.analytics_rounded, 'analytics'.tr),
          _buildNavItem(p, 4, Icons.person, 'profile'.tr),
        ],
      ),
    );
  }

  Widget _buildNavItem(GovPalette p, int idx, IconData icon, String label) {
    final isSelected = controller.selectedNavIndex.value == idx;
    final color = isSelected ? p.blue : p.textMuted;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => controller.updateNavIndex(idx),
          splashColor: p.blue.withValues(alpha: 0.15),
          highlightColor: p.blue.withValues(alpha: 0.08),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 9.5,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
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
}
