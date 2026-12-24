import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/fleet_operator/utils/fleet_op_palette.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../data/models/fleet_models.dart';
import '../controllers/routes_list_controller.dart';

class RoutesListView extends GetView<RoutesListController> {
  const RoutesListView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: p.cardBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.iconPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'transit_routes'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'transit_corridors_sub'.tr,
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: p.iconPrimary, size: 22),
            onPressed: () => controller.fetchRoutes(),
            tooltip: 'refresh_routes_tooltip'.tr,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => controller.fetchRoutes(),
        color: p.indigo,
        backgroundColor: p.cardBg,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Action Row
              _buildTopBar(context, p),
              const SizedBox(height: 16),

              // KPI 4-Card Strip
              _buildStatsStrip(p),
              const SizedBox(height: 16),

              // Status Filter Tabs
              _buildFilterTabs(p),
              const SizedBox(height: 12),

              // Search Bar
              _buildSearchBar(p),
              const SizedBox(height: 16),

              // Routes List
              _buildRoutesList(p),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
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
                  'route_network'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'manage_corridors_sub'.tr,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF9333EA).withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: controller.goToAddRoute,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        'add_route'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),],
      ),
    );
  }

  Widget _buildStatsStrip(FleetOpPalette p) {
    return Obx(() {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.2,
        children: [
          _buildStatCard(
            p,
            'total_routes'.tr,
            controller.totalRoutesCount.toString(),
            'corridors_registered'.tr,
            Icons.alt_route_rounded,
            p.blueText,
            p.bluePillBg,
          ),
          _buildStatCard(
            p,
            'active_lines'.tr,
            controller.activeCorridorsCount.toString(),
            'operational_corridors'.tr,
            Icons.check_circle_outline_rounded,
            p.greenText,
            p.greenPillBg,
          ),
          _buildStatCard(
            p,
            'pending_review'.tr,
            controller.pendingReviewCount.toString(),
            'awaiting_approval'.tr,
            Icons.hourglass_top_rounded,
            p.amberText,
            p.amberPillBg,
          ),
          _buildStatCard(
            p,
            'waypoints'.tr,
            controller.totalWaypointsCount.toString(),
            'total_scheduled_stops'.tr,
            Icons.pin_drop_outlined,
            p.indigoText,
            p.indigoPillBg,
          ),
        ],
      );
    });
  }

  Widget _buildStatCard(
    FleetOpPalette p,
    String label,
    String value,
    String subtitle,
    IconData icon,
    Color color,
    Color bg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs(FleetOpPalette p) {
    final tabs = [
      {'key': 'ALL', 'label': 'all_routes'.tr},
      {'key': 'active', 'label': 'active'.tr},
      {'key': 'pending_approval', 'label': 'pending'.tr},
      {'key': 'rejected', 'label': 'rejected'.tr},
    ];

    return Obx(() {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((t) {
            final isSelected = controller.statusFilter.value == t['key'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => controller.setStatusFilter(t['key']!),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : p.cardBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : p.cardBorder,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppTheme.gradientPink.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    t['label']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : p.textSecondary,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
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

  Widget _buildSearchBar(FleetOpPalette p) {
    return Container(
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.inputBorder),
      ),
      child: TextField(
        controller: controller.searchController,
        onChanged: controller.onSearchChanged,
        style: TextStyle(color: p.textPrimary, fontSize: 13),
        decoration: InputDecoration(
          hintText: 'search_routes_hint'.tr,
          hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
          prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 20),
          suffixIcon: Obx(() {
            return controller.searchQuery.value.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear_rounded, color: p.textMuted, size: 18),
                    onPressed: () {
                      controller.searchController.clear();
                      controller.onSearchChanged('');
                    },
                  )
                : const SizedBox.shrink();
          }),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        ),
      ),
    );
  }

  Widget _buildRoutesList(FleetOpPalette p) {
    return Obx(() {
      if (controller.isLoading.value) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: CircularProgressIndicator(color: p.indigo),
          ),
        );
      }

      final list = controller.filteredRoutes;

      if (list.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.alt_route_rounded, color: p.textMuted, size: 30),
              ),
              const SizedBox(height: 12),
              Text(
                'no_routes_found'.tr,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                controller.searchQuery.value.isNotEmpty
                    ? 'no_corridors_match_query'.trParams({'query': controller.searchQuery.value})
                    : 'create_first_route'.tr,
                style: TextStyle(color: p.textSecondary, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF9333EA).withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: controller.goToAddRoute,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'add_route'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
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
        );
      }

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final route = list[index];
          return _buildRouteCard(p, route);
        },
      );
    });
  }

  Widget _buildRouteCard(FleetOpPalette p, RouteItemModel route) {
    Color statusColor;
    Color statusBg;
    String statusLabel;

    if (route.isActive) {
      statusColor = p.greenText;
      statusBg = p.greenPillBg;
      statusLabel = 'active_status_label'.tr;
    } else if (route.isPending) {
      statusColor = p.amberText;
      statusBg = p.amberPillBg;
      statusLabel = 'pending_approval'.tr;
    } else {
      statusColor = p.redText;
      statusBg = p.redPillBg;
      statusLabel = 'status_rejected'.tr;
    }

    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => controller.goToRouteDetails(route),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Code Badge + Route Name + Status + Popup Menu
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.bluePillBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: p.blue.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        route.displayCode,
                        style: TextStyle(
                          color: p.blueText,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        route.name,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        statusLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert_rounded, color: p.textMuted, size: 20),
                      color: p.dialogBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: p.cardBorder),
                      ),
                      onSelected: (val) {
                        switch (val) {
                          case 'view':
                            controller.goToRouteDetails(route);
                            break;
                          case 'edit':
                            controller.goToEditRoute(route);
                            break;
                          case 'approve':
                            controller.approveRoute(route);
                            break;
                          case 'reject':
                            controller.openRejectDialog(route);
                            break;
                          case 'delete':
                            controller.confirmDeleteRoute(route);
                            break;
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'view',
                          child: Row(
                            children: [
                              Icon(Icons.visibility_outlined, color: p.blueText, size: 16),
                              const SizedBox(width: 8),
                              Text('view_details_stops'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 12)),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit_outlined, color: p.amberText, size: 16),
                              const SizedBox(width: 8),
                              Text('edit_route'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.textPrimary, fontSize: 12)),
                            ],
                          ),
                        ),
                        if (route.isPending) ...[
                          PopupMenuItem(
                            value: 'approve',
                            child: Row(
                              children: [
                                Icon(Icons.check_circle_outline_rounded, color: p.greenText, size: 16),
                                const SizedBox(width: 8),
                                Text('approve_route'.tr, style: TextStyle(color: p.greenText, fontSize: 12)),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'reject',
                            child: Row(
                              children: [
                                Icon(Icons.cancel_outlined, color: p.redText, size: 16),
                                const SizedBox(width: 8),
                                Text('reject_route'.tr, style: TextStyle(color: p.redText, fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline_rounded, color: p.redText, size: 16),
                              const SizedBox(width: 8),
                              Text('delete_route'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.redText, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Corridor Graphic: Origin ➔ Destination
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: p.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              route.originDisplay,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 3.5),
                        child: Row(
                          children: [
                            Container(
                              width: 1,
                              height: 14,
                              color: p.borderStrong,
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: p.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              route.destinationDisplay,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Metrics Badges: Distance • Duration • Stops • Assigned Buses
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _buildMetricChip(
                      icon: Icons.straighten_rounded,
                      text: route.totalDistanceKm > 0 ? '${route.totalDistanceKm} ${'km_unit'.tr}' : '— ${'km_unit'.tr}',
                      color: p.cyanText,
                    ),
                    _buildMetricChip(
                      icon: Icons.timer_outlined,
                      text: route.totalDurationMin > 0 ? '~${route.totalDurationMin} ${'min_short'.tr}' : '— ${'min_short'.tr}',
                      color: p.purpleText,
                    ),
                    _buildMetricChip(
                      icon: Icons.location_on_outlined,
                      text: '${route.stopsCount} ${'stops'.tr}',
                      color: p.greenText,
                    ),
                    _buildMetricChip(
                      icon: Icons.directions_bus_rounded,
                      text: '${route.assignedVehiclesCount} ${'buses'.tr}',
                      color: p.amberText,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
