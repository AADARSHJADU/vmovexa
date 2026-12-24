import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import '../../../../../theme/app_theme.dart';
import '../controllers/fleet_list_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../utils/fleet_op_palette.dart';
import '../../utils/fleet_l10n_helper.dart';

class FleetListView extends StatelessWidget {
  final bool isEmbedded;
  const FleetListView({super.key, this.isEmbedded = false});

  FleetListController get controller => Get.isRegistered<FleetListController>()
      ? Get.find<FleetListController>()
      : Get.put(FleetListController());


  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        if (!isEmbedded) ...[
                          const CustomBackButton(),
                          const SizedBox(width: 8),
                        ] else ...[
                          Icon(Icons.directions_bus_rounded, color: p.indigo, size: 24),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            'fleet_management'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.search_rounded, color: p.iconPrimary, size: 24),
                        onPressed: () {},
                      ),
                      Stack(
                        children: [
                          IconButton(
                            icon: Icon(Icons.notifications_none_rounded, color: p.iconPrimary, size: 24),
                            onPressed: () {},
                          ),
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: p.purple,
                                shape: BoxShape.circle,
                              ),
                              child: const Text(
                                '5',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.bold,
                                ),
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

            // Search Bar & Filters
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                children: [
                  // Search Field
                  Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: p.inputBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.inputBorder, width: 1.2),
                    ),
                    child: TextField(
                      controller: controller.searchController,
                      style: TextStyle(color: p.textPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        icon: Icon(Icons.search_rounded, color: p.textSecondary, size: 20),
                        hintText: 'search_fleet_hint'.tr,
                        hintStyle: TextStyle(color: p.textMuted, fontSize: 14),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Filter Tabs
                  Obx(
                    () => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterPill(p, 'All'),
                          const SizedBox(width: 10),
                          _buildFilterPill(p, 'Active'),
                          const SizedBox(width: 10),
                          _buildFilterPill(p, 'Inactive'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Fleet List
            Expanded(
              child: Obx(
                () => controller.filteredFleets.isEmpty
                    ? Center(
                        child: Text(
                          'no_fleets_found'.tr,
                          style: TextStyle(color: p.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        itemCount: controller.filteredFleets.length,
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          final fleet = controller.filteredFleets[index];
                          return _buildFleetCard(p, fleet);
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
      // Add Fleet Floating Action Button
      floatingActionButton: Container(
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
            onTap: controller.goToAddFleet,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    'add_fleet'.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill(FleetOpPalette p, String tabName) {
    bool isSelected = controller.selectedTab.value == tabName;
    return GestureDetector(
      onTap: () => controller.selectTab(tabName),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? p.indigoPillBg : p.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? p.indigo : p.cardBorder,
            width: 1.2,
          ),
        ),
        child: Text(
          tabName == 'All' ? 'all'.tr : (tabName == 'Active' ? 'active'.tr : 'inactive'.tr),
          style: TextStyle(
            color: isSelected ? p.indigoText : p.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildFleetCard(FleetOpPalette p, Fleet fleet) {
    bool isMaintenance = fleet.status == 'Maintenance';
    return GestureDetector(
      onTap: () => controller.goToFleetDetails(fleet),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bus Icon Container with Neon Gradient
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: p.indigo.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.indigo.withValues(alpha: 0.2), width: 1.2),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: SvgPicture.asset('assets/icons/bus.svg'),
                  )
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Fleet Name
                          Expanded(
                            child: Text(
                              fleet.name,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Status Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isMaintenance ? p.amberPillBg : p.greenPillBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: isMaintenance ? p.amberText : p.green,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  FleetL10n.statusLabel(fleet.status),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isMaintenance ? p.amberText : p.greenText,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 20,
                        runSpacing: 8,
                        children: [
                          IntrinsicWidth(
                            child: _buildSubStat(
                              p,
                              'assets/icons/car.svg',
                              '${fleet.vehiclesCount} ${'vehicles'.tr}',
                            ),
                          ),
                          IntrinsicWidth(
                            child: _buildSubStat(
                              p,
                              'assets/icons/profile.svg',
                              '${fleet.driversCount} ${'drivers'.tr}',
                            ),
                          ),
                          IntrinsicWidth(
                            child: _buildSubStat(
                              p,
                              'assets/icons/hotspot.svg',
                              '${fleet.gpsOnlineCount} ${'gps_online'.tr}',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: p.divider, height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${'last_updated'.tr}: ${fleet.lastUpdated}',
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: p.textSecondary,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubStat(FleetOpPalette p, String svgPath, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          svgPath,
          height: 12,
          width: 12,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: p.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
