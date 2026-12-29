import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/work_order_model.dart';
import 'package:vmovexa/app/modules/roles/technician/utils/tech_palette.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/widgets/theme_toggle_button.dart';
import '../controller/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return Scaffold(
      backgroundColor: p.bgAlt,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: _buildTopBar(context, p),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value &&
                    controller.todaysWorkOrders.isEmpty &&
                    controller.totalDevicesCount.value == 0) {
                  return Center(
                    child: CircularProgressIndicator(color: p.blue),
                  );
                }

                return RefreshIndicator(
                  color: p.blue,
                  backgroundColor: p.elevatedBg,
                  onRefresh: controller.onRefresh,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      const SizedBox(height: 6),

                      // 1. Technician Profile Banner with TOP Rating Pill
                      _buildProfileBanner(p),
                      const SizedBox(height: 18),

                      // 2. 5 Clean KPI Metrics Cards (Rating, Offline, Online, Faults, Total)
                      _buildKpiMetricsGrid(p),
                      const SizedBox(height: 22),

                      // 3. Today's Assigned Tasks (Urgent Work Orders)
                      _buildTodaysWorkOrdersSection(context, p),
                      const SizedBox(height: 22),

                      // 4. Technician Rating & Client Reviews Section (Matching Admin Panel)
                      _buildRatingAndReviewsSection(p),
                      const SizedBox(height: 22),

                      // 5. Quick Actions Grid (6 Field Consoles)
                      _buildQuickActionsHeader(p),
                      const SizedBox(height: 10),
                      _buildQuickActionsGrid(p),
                      const SizedBox(height: 30),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Top App Bar (Hamburger, Logo, Theme Toggle, Notification) ----------------
  Widget _buildTopBar(BuildContext context, TechPalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: controller.openDrawer,
          icon: Icon(Icons.menu_rounded, color: p.iconPrimary, size: 24),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                p.isDark
                    ? 'assets/app_logo/vmovexa_one_transparent.png'
                    : 'assets/app_logo/vmovexa_one_black.png',
                width: p.isDark ? 170 : 120,
                height: p.isDark ? 70 : 40,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ThemeToggleButton(compact: true),
            const SizedBox(width: 8),
            Obx(() {
              final count = controller.unreadNotificationCount.value;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    onPressed: controller.goToNotifications,
                    icon: Icon(Icons.notifications_none_rounded, color: p.iconSecondary, size: 24),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  if (count > 0)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: IgnorePointer(
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: p.bgAlt,
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.25),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              count > 99 ? '99+' : (count > 9 ? '9+' : '$count'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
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
          ],
        ),
      ],
    );
  }

  // ---------------- 1. Technician Profile Banner with TOP Rating Pill ----------------
  Widget _buildProfileBanner(TechPalette p) {
    return Obx(() {
      final name = controller.technicianName.value;
      final role = controller.technicianRole.value;
      final depot = controller.depotName.value;
      final badge = controller.badgeId.value;
      final avatar = controller.avatarUrl.value;
      final synced = controller.isSynced.value;
      final avgRating = controller.formattedRating;
      final totalRatings = controller.totalRatingsCount;
      final certLevel = controller.certLevel;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardAltBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              p.indigo.withValues(alpha: p.isDark ? 0.16 : 0.06),
              p.cardAltBg,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Avatar + Name/Role + Online Status
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar Photo
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.primaryGradient,
                    border: Border.all(color: p.blue, width: 1.8),
                    color: p.fieldBg,
                  ),
                  child: ClipOval(
                    child: avatar.isNotEmpty
                        ? Image.network(
                            avatar,
                            width: 52,
                            height: 52,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _buildAvatarInitial(name),
                          )
                        : _buildAvatarInitial(name),
                  ),
                ),
                const SizedBox(width: 14),

                // Name & Role & Clearance
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: p.greenPillBg,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: p.green.withValues(alpha: 0.4)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: synced ? p.green : Colors.amber,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  synced ? 'online_status'.tr : 'offline_status'.tr,
                                  style: TextStyle(
                                    color: p.greenText,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              role,
                              style: TextStyle(
                                color: p.indigoText,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (certLevel.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: p.bluePillBg,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: p.blue.withValues(alpha: 0.35)),
                              ),
                              child: Text(
                                certLevel,
                                style: TextStyle(
                                  color: p.blueText,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_city_rounded, color: p.textMuted, size: 12),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              depot,
                              style: TextStyle(color: p.textMuted, fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            'ID: $badge',
                            style: TextStyle(color: p.textMuted, fontSize: 10),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // LIVE TECHNICIAN RATING PILL ON TOP (As per Web Portal)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: p.ratingBannerBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.amber.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.star_rounded, color: p.amber, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    avgRating,
                    style: TextStyle(
                      color: p.amberText,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    ' / 5.0',
                    style: TextStyle(
                      color: p.textSubtle,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '•',
                    style: TextStyle(color: p.amberText, fontSize: 12),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$totalRatings ${totalRatings == 1 ? 'client_rating'.tr : 'client_ratings'.tr}',
                      style: TextStyle(
                        color: p.textBody,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: p.amber.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'verified_badge'.tr,
                      style: TextStyle(
                        color: p.amberText,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAvatarInitial(String name) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'T';
    return Center(
      child: Text(
        initial,
        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  // ---------------- 2. 5 Clean KPI Metrics Cards ----------------
  Widget _buildKpiMetricsGrid(TechPalette p) {
    return Obx(() {
      final avgRating = controller.formattedRating;
      final totalRatings = controller.totalRatingsCount;
      final online = controller.onlineDevicesCount.value;
      final offline = controller.offlineDevicesCount.value;
      final issues = controller.issuesDevicesCount.value;
      final total = controller.totalDevicesCount.value;

      return Column(
        children: [
          // Top Featured KPI: Technician Rating Card (Full width or prominent)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.cardAltBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.amber.withValues(alpha: 0.35), width: 1.2),
              boxShadow: p.cardShadows,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'technician_rating_caps'.tr,
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            avgRating,
                            style: TextStyle(
                              color: p.amberText,
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '/ 5.0',
                            style: TextStyle(color: p.textSubtle, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        totalRatings > 0
                            ? '$totalRatings ${'verified_client_ratings'.tr}'
                            : 'no_reviews_yet'.tr,
                        style: TextStyle(color: p.textFaint, fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: p.amberPillBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.star_rounded, color: p.amber, size: 28),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 4 Grid KPI Cards (Offline, Online, Hardware Faults, Total Devices)
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.45,
            children: [
              _buildKpiCard(
                p,
                title: 'offline_devices'.tr,
                count: '$offline',
                subtitle: offline > 0
                    ? '$offline ${'require_inspection'.tr}'
                    : 'all_operational'.tr,
                color: p.red,
                textColor: p.redText,
                icon: Icons.error_rounded,
              ),
              _buildKpiCard(
                p,
                title: 'online_devices'.tr,
                count: '$online',
                subtitle: 'transmitting_live'.tr,
                color: p.green,
                textColor: p.greenText,
                icon: Icons.check_circle_rounded,
              ),
              _buildKpiCard(
                p,
                title: 'broken_with_issues'.tr,
                count: '$issues',
                subtitle: issues > 0
                    ? '$issues ${'units_with_faults'.tr}'
                    : 'zero_hardware_faults'.tr,
                color: p.amber,
                textColor: p.amberText,
                icon: Icons.build_circle_rounded,
              ),
              _buildKpiCard(
                p,
                title: 'devices_label'.tr,
                count: '$total',
                subtitle: 'installed_network'.tr,
                color: p.indigo,
                textColor: p.indigoText,
                icon: Icons.developer_board_rounded,
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildKpiCard(
    TechPalette p, {
    required String title,
    required String count,
    required String subtitle,
    required Color color,
    required Color textColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.2),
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
                  title,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, color: color, size: 18),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              count,
              style: TextStyle(
                color: textColor,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
              maxLines: 1,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.85),
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ---------------- 3. Today's Assigned Tasks Section ----------------
  Widget _buildTodaysWorkOrdersSection(BuildContext context, TechPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _buildSectionHeader(p, 'todays_assigned_tasks_caps'.tr),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Obx(() => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: p.bluePillBg,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: p.blue.withValues(alpha: 0.35)),
                          ),
                          child: Text(
                            '${controller.todaysWorkOrders.length} ${'active_tasks'.tr}',
                            style: TextStyle(
                              color: p.blueText,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: controller.onViewAllTasks,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'view_all'.tr,
                    style: TextStyle(
                      color: p.blueText,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Icon(Icons.chevron_right_rounded, color: p.blueText, size: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          'tasks_desc'.tr,
          style: TextStyle(color: p.textSubtle, fontSize: 10.5),
        ),
        const SizedBox(height: 10),
        _buildTodaysWorkOrdersList(context, p),
      ],
    );
  }

  Widget _buildTodaysWorkOrdersList(BuildContext context, TechPalette p) {
    return Obx(() {
      final orders = controller.todaysWorkOrders;

      if (orders.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: p.cardAltBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.cardBorder),
            boxShadow: p.cardShadows,
          ),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.assignment_turned_in_outlined, color: p.textMuted, size: 36),
                const SizedBox(height: 8),
                Text(
                  'no_assigned_tasks_today'.tr,
                  style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  'dispatch_queue_clear'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: orders.take(5).length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final order = orders[index];
          return _WorkOrderSummaryTile(
            order: order,
            onTap: () => controller.onTaskTap(context, order),
          );
        },
      );
    });
  }

  // ---------------- 4. Technician Rating & Client Reviews Section (Matching Admin Panel) ----------------
  Widget _buildRatingAndReviewsSection(TechPalette p) {
    return Obx(() {
      final avgRating = controller.formattedRating;
      final totalRatings = controller.totalRatingsCount;
      final certLevel = controller.certLevel;
      final breakdown = controller.ratingBreakdown;
      final reviews = controller.recentRatings;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardAltBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: p.amberPillBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.star_rounded, color: p.amber, size: 18),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'client_ratings_and_reviews'.tr,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'client_ratings_reviews_sub'.tr,
              style: TextStyle(color: p.textSubtle, fontSize: 10.5),
            ),
            const SizedBox(height: 14),

            // Overall Satisfaction & Star Distribution
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.divider),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Score block
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: p.cardAltBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: p.cardBorder),
                        ),
                        child: Column(
                          children: [
                            Text(
                              avgRating,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(
                                5,
                                (i) => Icon(
                                  Icons.star_rounded,
                                  color: i < (double.tryParse(avgRating) ?? 5).round()
                                      ? p.amber
                                      : p.subtleBorder,
                                  size: 13,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'out_of_5'.tr,
                              style: TextStyle(color: p.textSubtle, fontSize: 9.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Satisfaction details & clearance
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'overall_satisfaction'.tr,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${'based_on'.tr} $totalRatings ${'verified_client_ratings'.tr} ${'from_completed_work_orders'.tr}',
                              style: TextStyle(color: p.textBody, fontSize: 11),
                            ),
                            if (certLevel.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Text(
                                    '${'clearance_level'.tr}: ',
                                    style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                                  ),
                                  Expanded(
                                    child: Text(
                                      certLevel,
                                      style: TextStyle(
                                        color: p.blueText,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: p.divider, height: 1),
                  const SizedBox(height: 10),

                  // 5★ to 1★ Progress Bars
                  ...breakdown.map((item) {
                    final percent = totalRatings > 0 ? (item.count / totalRatings) : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.5),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 32,
                            child: Row(
                              children: [
                                Text(
                                  '${item.stars}',
                                  style: TextStyle(
                                    color: p.textBody,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(Icons.star_rounded, color: p.amber, size: 12),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: percent,
                                minHeight: 6,
                                backgroundColor: p.divider,
                                valueColor: AlwaysStoppedAnimation<Color>(p.amber),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 24,
                            child: Text(
                              '${item.count}',
                              textAlign: TextAlign.end,
                              style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Recent Client Feedback & Comments Subtitle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'recent_client_feedback'.tr,
                    style: TextStyle(
                      color: p.textBody,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${reviews.length} ${'shown'.tr}',
                  style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Reviews List or Empty Placeholder
            if (reviews.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: p.inputBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.divider),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.rate_review_outlined, color: p.textSubtle, size: 32),
                      const SizedBox(height: 6),
                      Text(
                        'no_client_reviews'.tr,
                        style: TextStyle(color: p.textBody, fontSize: 12.5, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'no_client_reviews_desc'.tr,
                        style: TextStyle(color: p.textSubtle, fontSize: 10.5),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviews.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, idx) {
                  final rev = reviews[idx];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Reviewer Top Row
                        Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  rev.clientName.isNotEmpty ? rev.clientName[0].toUpperCase() : 'C',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          rev.clientName,
                                          style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (rev.organizationName != null) ...[
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            '(${rev.organizationName})',
                                            style: TextStyle(color: p.textSubtle, fontSize: 10),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    '${rev.code}${rev.busNumber != null ? ' • ${rev.busNumber}' : ''}',
                                    style: TextStyle(color: p.textSubtle, fontSize: 9.5),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: p.amberPillBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star_rounded, color: p.amber, size: 13),
                                  const SizedBox(width: 2),
                                  Text(
                                    rev.rating.toStringAsFixed(1),
                                    style: TextStyle(color: p.amberText, fontSize: 10.5, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (rev.comment.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            '"${rev.comment}"',
                            style: TextStyle(color: p.textBody, fontSize: 11, fontStyle: FontStyle.italic),
                          ),
                        ],
                        if (rev.tags.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: rev.tags.map((t) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: p.greenPillBg,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: p.green.withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check, color: p.green, size: 10),
                                    const SizedBox(width: 3),
                                    Text(
                                      t,
                                      style: TextStyle(color: p.greenText, fontSize: 9, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      );
    });
  }

  // ---------------- 5. Quick Action Grid (6 Field Consoles) ----------------
  Widget _buildQuickActionsHeader(TechPalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'quick_actions_caps'.tr,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: p.isDark ? null : p.indigoPillBg,
            gradient: p.isDark
                ? LinearGradient(
                    colors: [
                      AppTheme.primaryGradient.colors.first.withValues(alpha: 0.2),
                      AppTheme.primaryGradient.colors.last.withValues(alpha: 0.2),
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: p.indigo.withValues(alpha: 0.4),
            ),
          ),
          child: Text(
            'field_console'.tr,
            style: TextStyle(
              color: p.isDark ? Colors.white : p.indigoText,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionsGrid(TechPalette p) {
    return Obx(() {
      final assignedTasks = controller.todaysWorkOrders.length;
      final totalDevices = controller.totalDevicesCount.value;

      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.28,
        children: [
          _buildQuickActionTile(
            p,
            title: 'field_work_orders'.tr,
            subtitle: 'assigned_depot_tasks'.tr,
            badge: '$assignedTasks ${'assigned'.tr}',
            icon: 'assets/icons/fleet_operator_icons/fleetsManagedA2.svg',
            iconColor: p.cyan,
            onTap: controller.onViewAllTasks,
          ),
          _buildQuickActionTile(
            p,
            title: 'display_devices'.tr,
            subtitle: 'active_edge_units'.tr,
            badge: '$totalDevices ${'total'.tr}',
            icon: 'assets/icons/tv.svg',
            iconColor: p.indigoText,
            onTap: controller.goToEdgeDevicesTab,
          ),
          _buildQuickActionTile(
            p,
            title: 'hardware_config'.tr,
            subtitle: 'screen_network_setup'.tr,
            badge: 'configure_btn'.tr,
            icon: 'assets/icons/fleet_operator_icons/profileHeaderSettingA.svg',
            iconColor: p.amber,
            onTap: controller.goToHardwareConfigTab,
          ),
          _buildQuickActionTile(
            p,
            title: 'gps_installation'.tr,
            subtitle: 'telematics_wiring'.tr,
            badge: 'install_badge'.tr,
            icon: 'assets/icons/location.svg',
            iconColor: p.green,
            onTap: controller.goToGpsInstallation,
          ),
          _buildQuickActionTile(
            p,
            title: 'device_diagnostics'.tr,
            subtitle: 'run_subsystem_tests'.tr,
            badge: 'run_test_btn'.tr,
            icon: 'assets/icons/doctor.svg',
            iconColor: p.pink,
            onTap: controller.goToDiagnostics,
          ),
          _buildQuickActionTile(
            p,
            title: 'hardware_status'.tr,
            subtitle: 'telemetry_noc_health'.tr,
            badge: 'live_status_badge'.tr,
            icon: 'assets/icons/hotspot.svg',
            iconColor: p.purple,
            onTap: controller.goToHardwareStatus,
          ),
        ],
      );
    });
  }

  Widget _buildQuickActionTile(
    TechPalette p, {
    required String title,
    required String subtitle,
    required String badge,
    required String icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardAltBg,
          borderRadius: BorderRadius.circular(14),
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
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: iconColor.withValues(alpha: 0.25)),
                  ),
                  child: SvgPicture.asset(
                    icon,
                    width: 16,
                    height: 16,
                    colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: p.btnMutedBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.subtleBorder),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(color: p.textBody, fontSize: 9, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(color: p.textMuted, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(TechPalette p, String title) {
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      softWrap: false,
      style: TextStyle(
        color: p.textMuted,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }
}

class _WorkOrderSummaryTile extends StatelessWidget {
  final WorkOrderModel order;
  final VoidCallback onTap;

  const _WorkOrderSummaryTile({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.tech;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardAltBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: p.cardBorder, width: 1.1),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.build_rounded, color: Colors.white, size: 18),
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
                          order.code,
                          style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _buildUrgencyPill(p, order.urgency),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    order.issueCategory,
                    style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${order.busNumber} • ${order.depotName}',
                    style: TextStyle(color: p.textMuted, fontSize: 10.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _buildStatusBadge(p, order.status),
          ],
        ),
      ),
    );
  }

  Widget _buildUrgencyPill(TechPalette p, String urgency) {
    Color color;
    String label = urgency.toUpperCase();
    switch (urgency.toLowerCase()) {
      case 'critical':
        color = p.redText;
        label = 'critical'.tr.toUpperCase();
        break;
      case 'high':
        color = p.amberText;
        label = 'high'.tr.toUpperCase();
        break;
      case 'medium':
        color = p.cyanText;
        label = 'medium'.tr.toUpperCase();
        break;
      default:
        color = p.cyanText;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: color, fontSize: 8.5, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusBadge(TechPalette p, String status) {
    Color color;
    String label = status;
    switch (status.toLowerCase()) {
      case 'resolved':
      case 'completed':
        color = p.greenText;
        label = 'resolved'.tr;
        break;
      case 'on_site':
      case 'in_progress':
        color = p.amberText;
        label = 'in_progress'.tr;
        break;
      default:
        color = p.indigoText;
        label = 'dispatched'.tr;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: color, fontSize: 9.5, fontWeight: FontWeight.bold),
      ),
    );
  }
}
