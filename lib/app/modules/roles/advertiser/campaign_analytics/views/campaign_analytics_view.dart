import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import '../controllers/campaign_analytics_controller.dart';
import '../../../../../widgets/custom_back_button.dart';
import '../../../../../theme/app_colors.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/modules/roles/advertiser/utils/advertiser_l10n_helper.dart';

class CampaignAnalyticsView extends GetView<CampaignAnalyticsController> {
  const CampaignAnalyticsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const CustomBackButton(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'analytics_and_heatmaps'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Obx(() => IconButton(
                        icon: controller.refreshing.value
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF8B5CF6),
                                ),
                              )
                            : const Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
                        onPressed: controller.refreshing.value ? null : () => controller.handleRefresh(),
                        tooltip: 'refresh_analytics_tooltip'.tr,
                      )),
                ],
              ),
            ),

            // Main Content Area
            Expanded(
              child: CampaignAnalyticsContent(controller: controller),
            ),
          ],
        ),
      ),
    );
  }
}

/// Unified reusable Analytics content widget used both in standalone page & Bottom Nav Tab
class CampaignAnalyticsContent extends StatelessWidget {
  final CampaignAnalyticsController controller;

  const CampaignAnalyticsContent({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.analyticsData.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.handleRefresh,
        color: const Color(0xFF8B5CF6),
        backgroundColor: const Color(0xFF1E293B),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Page Subtitle & Action Row
              _buildTopActionHeader(),
              const SizedBox(height: 14),

              // Campaign Selector Dropdown Card
              _buildCampaignSelectorCard(),
              const SizedBox(height: 16),

              // Exactly 4 KPI Performance Cards (2x2 Grid)
              _buildKpiMetricsGrid(),
              const SizedBox(height: 20),

              // The 2 Tabs Navigation (Admin Panel parity)
              _buildTabsNavigation(),
              const SizedBox(height: 16),

              // Active Tab Content
              Obx(() {
                switch (controller.activeTab.value) {
                  case 'qr':
                    return _buildQrAttributionTab();
                  case 'overview':
                  default:
                    return _buildPerformanceOverviewTab();
                }
              }),

              // Customer Reviews Section (Single Campaign Scope - Admin Panel parity)
              Obx(() {
                final revs = controller.selectedReviews;
                if (controller.isOverview || revs == null) {
                  return const SizedBox.shrink();
                }
                return Column(
                  children: [
                    const SizedBox(height: 16),
                    _buildCustomerReviewsCard(revs),
                  ],
                );
              }),

              const SizedBox(height: 32),
            ],
          ),
        ),
      );
    });
  }

  // ==========================================================
  // TOP ACTION HEADER & EXPORT CSV BUTTON (PRIMARY GRADIENT)
  // ==========================================================
  Widget _buildTopActionHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'analytics_hero_desc'.tr,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 11.5,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            // Export CSV Button with AppTheme.primaryGradient
            Expanded(
              child: GestureDetector(
                onTap: controller.isExporting.value ? null : () => controller.handleExportCsv(),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      controller.isExporting.value
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.description_outlined, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          controller.isExporting.value ? 'exporting_text'.tr : 'export_csv_report'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Refresh Button
            GestureDetector(
              onTap: controller.refreshing.value ? null : () => controller.handleRefresh(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    controller.refreshing.value
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70),
                          )
                        : const Icon(Icons.sync_rounded, color: Colors.white70, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      'refresh_tooltip'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================================
  // CAMPAIGN SELECTOR CARD (DROPDOWN + DETAILS LINK)
  // ==========================================================
  Widget _buildCampaignSelectorCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /*Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.3)),
                    ),
                    child: const Icon(Icons.track_changes_rounded, color: Color(0xFF38BDF8), size: 16),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'active_filter_hdr'.tr,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'select_campaign'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  '${controller.campaigns.length} ${'campaigns_available_count'.tr}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),*/
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF38BDF8)
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Icon(
                        Icons.track_changes_rounded,
                        color: Color(0xFF38BDF8),
                        size: 16,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'active_filter_hdr'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),

                          Text(
                            'select_campaign'.tr,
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
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.cardBorder,
                    ),
                  ),
                  child: Text(
                    '${controller.campaigns.length} ${'campaigns_available_count'.tr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Custom Dropdown Picker
          GestureDetector(
            onTap: () => _openCampaignPickerSheet(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      controller.isOverview
                          ? 'all_campaigns_overview'.tr
                          : '${controller.currentCampaign?.title ?? controller.title} [${controller.code}]',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white54, size: 20),
                ],
              ),
            ),
          ),

          // View Details Action Link if single campaign selected
          if (!controller.isOverview && controller.currentCampaign != null) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                Get.toNamed(
                  Routes.CAMPAIGN_DETAILS,
                  arguments: {'campaign': controller.currentCampaign},
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        'view_campaign_details'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF38BDF8),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.open_in_new_rounded, color: Color(0xFF38BDF8), size: 14),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openCampaignPickerSheet() {
    Get.bottomSheet(
      Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.75),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1.2)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'select_campaign_analytics'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // All Campaigns option
                    _buildPickerItem(
                      title: 'all_campaigns_overview'.tr,
                      subtitle: 'aggregated_analytics'.tr,
                      code: 'all_campaigns_code_label'.tr,
                      isSelected: controller.selectedCampaignId.value == 'all',
                      onTap: () {
                        controller.handleCampaignChange('all');
                        Get.back();
                      },
                    ),
                    const Divider(color: AppColors.cardBorder, height: 16),
                    ...controller.campaigns.map((c) {
                      final isSelected = controller.selectedCampaignId.value == c.id ||
                          controller.selectedCampaignId.value == c.code;
                      final cTitle = (c.title != null && c.title!.isNotEmpty)
                          ? c.title!
                          : ((c.name != null && c.name!.isNotEmpty) ? c.name! : 'untitled_campaign'.tr);
                      final cCode = (c.code != null && c.code!.isNotEmpty) ? c.code! : '#${c.id}';
                      return _buildPickerItem(
                        title: cTitle,
                        subtitle:
                            '${'status_label'.tr}: ${controller.localizedCampaignStatus(c.status)} • ${'budget_label'.tr}: ${c.formattedTotalPayable}',
                        code: cCode,
                        isSelected: isSelected,
                        onTap: () {
                          controller.handleCampaignChange(c.id);
                          Get.back();
                        },
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildPickerItem({
    required String title,
    required String subtitle,
    required String code,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E293B) : const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF8B5CF6) : AppColors.cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? const Color(0xFFC084FC) : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white54, fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  code,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF38BDF8),
                    fontFamily: 'monospace',
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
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
  // EXACTLY 4 TOP KPI PERFORMANCE CARDS (2x2 GRID MATCHING ADMIN PANEL)
  // ==========================================================
  Widget _buildKpiMetricsGrid() {
    final kpis = [
      {
        'label': 'impressions_delivered'.tr,
        'value': controller.formattedImpressions,
        'sub': 'audited_dooh_displays'.tr,
        'accent': [const Color(0xFF3B82F6), const Color(0xFF6366F1)],
        'icon': Icons.visibility_rounded,
        'badge': null,
        'isPositiveStatus': false,
      },
      {
        'label': 'screen_playbacks'.tr,
        'value': controller.formattedPlaybacks,
        'sub': 'gps_verified_slots'.tr,
        'accent': [const Color(0xFF6366F1), const Color(0xFFA855F7)],
        'icon': Icons.tv_rounded,
        'badge': null,
        'isPositiveStatus': false,
      },
      {
        'label': 'smart_qr_leads'.tr,
        'value': controller.formattedScans,
        'sub': '${'ctr_label'.tr}: ${controller.ctr}% ${'scan_rate_text'.tr}',
        'accent': [const Color(0xFF10B981), const Color(0xFF14B8A6)],
        'icon': Icons.smartphone_rounded,
        'badge': null,
        'isPositiveStatus': false,
      },
      {
        'label': 'total_campaign_amount'.tr,
        'value': controller.formattedBudget,
        'sub': '${controller.budgetUtilization}% ${'budget_utilized_text'.tr}',
        'accent': [const Color(0xFFF59E0B), const Color(0xFFEA580C)],
        'icon': Icons.currency_rupee_rounded,
        'badge': controller.status.toUpperCase(),
        'isPositiveStatus': controller.rawStatus.toLowerCase() == 'live' ||
            controller.rawStatus.toLowerCase() == 'active',
      },
    ];

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildKpiCard(kpis[0])),
              const SizedBox(width: 10),
              Expanded(child: _buildKpiCard(kpis[1])),
            ],
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildKpiCard(kpis[2])),
              const SizedBox(width: 10),
              Expanded(child: _buildKpiCard(kpis[3])),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCard(Map<String, dynamic> item) {
    final colors = item['accent'] as List<Color>;
    final badge = item['badge'] as String?;
    final isPositive = item['isPositiveStatus'] == true;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Accent Line
            Container(
              height: 3.5,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item['label'] as String,
                                style: const TextStyle(
                                  color: Colors.white54,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  height: 1.25,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(item['icon'] as IconData, color: colors.first, size: 16),
                          ],
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            item['value'] as String,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.only(top: 8),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.cardBorder)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item['sub'] as String,
                            style: const TextStyle(color: Colors.white54, fontSize: 9.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 4),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isPositive
                                    ? const Color(0xFF10B981).withValues(alpha: 0.15)
                                    : const Color(0xFFF59E0B).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: isPositive
                                      ? const Color(0xFF10B981)
                                      : const Color(0xFFF59E0B),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                badge,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isPositive
                                      ? const Color(0xFF34D399)
                                      : const Color(0xFFFBBF24),
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // THE 2 TABS NAVIGATION (ADMIN PANEL PARITY + AppTheme.primaryGradient)
  // ==========================================================
  Widget _buildTabsNavigation() {
    final tabs = [
      {'id': 'overview', 'label': 'performance_trend_and_charts'.tr, 'icon': Icons.bar_chart_rounded},
      {'id': 'qr', 'label': 'smart_qr_attribution'.tr, 'icon': Icons.qr_code_2_rounded},
    ];

    return Row(
      children: tabs.asMap().entries.map((entry) {
        final idx = entry.key;
        final t = entry.value;
        final isSelected = controller.activeTab.value == t['id'];
        return Expanded(
          flex: idx == 0 ? 11 : 9,
          child: Padding(
            padding: EdgeInsets.only(right: idx == 0 ? 8 : 0),
            child: GestureDetector(
              onTap: () => controller.setActiveTab(t['id'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppTheme.primaryGradient : null,
                  color: isSelected ? null : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected ? null : Border.all(color: AppColors.cardBorder),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF8B5CF6).withValues(alpha: 0.35),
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
                      t['icon'] as IconData,
                      color: isSelected ? Colors.white : Colors.white70,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          t['label'] as String,
                          maxLines: 1,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ==========================================================
  // TAB 1: PERFORMANCE TREND & CHARTS (OVERVIEW)
  // ==========================================================
  Widget _buildPerformanceOverviewTab() {
    final telemetry = controller.dailyTelemetry;
    final paginated = controller.paginatedTelemetry;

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
          // Header & Period Filter Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'telemetry_proof_play_hdr'.tr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'daily_verified_impression_sub'.tr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white54, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Period Filter Pills with primaryGradient on active
              Flexible(
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  alignment: WrapAlignment.end,
                  children: [
                    _buildPeriodPill('7d', 'days_7_label'.tr),
                    _buildPeriodPill('30d', 'days_30_label'.tr),
                    _buildPeriodPill('all', 'all'.tr),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (telemetry.isEmpty)
            _buildEmptyState(
              icon: Icons.bar_chart_rounded,
              title: 'no_telemetry_recorded_yet'.tr,
              sub: 'recorded_analytics_rows_will_appear_here_whe'.tr,
            )
          else ...[
            // Daily Telemetry Bar Visual
            _buildDailyBarVisual(telemetry),
            const SizedBox(height: 16),

            // Table of logs
            const Divider(color: AppColors.cardBorder),
            const SizedBox(height: 8),
            _buildTelemetryTable(paginated),

            // Pagination Controls
            const SizedBox(height: 14),
            _buildPaginationControls(
              currentPage: controller.telemetryPage.value,
              totalPages: controller.totalTelemetryPages,
              onPrev: controller.telemetryPage.value > 1
                  ? () => controller.telemetryPage.value--
                  : null,
              onNext: controller.telemetryPage.value < controller.totalTelemetryPages
                  ? () => controller.telemetryPage.value++
                  : null,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPeriodPill(String periodKey, String label) {
    final isSelected = controller.period.value == periodKey;
    return GestureDetector(
      onTap: () => controller.setPeriod(periodKey),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(8),
          border: isSelected ? null : Border.all(color: AppColors.cardBorder),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white60,
            fontSize: 9.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildDailyBarVisual(List<Map<String, dynamic>> data) {
    final maxImp = data.map((d) => (d['impressions'] as int?) ?? 0).fold(0, (a, b) => a > b ? a : b);
    final safeMax = maxImp > 0 ? maxImp : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 110,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: data.length,
            itemBuilder: (context, i) {
              final item = data[i];
              final imp = (item['impressions'] as int?) ?? 0;
              final heightPct = (imp / safeMax).clamp(0.08, 1.0);

              return Container(
                width: 56,
                margin: const EdgeInsets.only(right: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      controller.formatInt(imp),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: heightPct,
                          child: Container(
                            width: 24,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  const Color(0xFF3B82F6),
                                  const Color(0xFF8B5CF6).withValues(alpha: 0.8),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item['date'] as String? ?? '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'daily_audited_impressions_sub'.tr,
          style: const TextStyle(color: Colors.white38, fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildTelemetryTable(List<Map<String, dynamic>> rows) {
    return Column(
      children: [
        // Table Header
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'date'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white54, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'impressions'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white54, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'playbacks_col'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white54, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'status_label'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(color: Colors.white54, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),

        // Table Rows
        ...rows.map((r) {
          return Container(
            padding: const EdgeInsets.symmetric(
              vertical: 9,
              horizontal: 8,
            ),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Color(0xFF1E293B),
                  width: 0.8,
                ),
              ),
            ),
            child: Row(
              children: [
                // Date
                Expanded(
                  flex: 3,
                  child: Text(
                    r['date'] as String? ?? '—',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 3),

                // Impressions
                Expanded(
                  flex: 2,
                  child: Text(
                    controller.formatInt(
                      r['impressions'] as num? ?? 0,
                    ),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                    ),
                  ),
                ),

                const SizedBox(width: 3),

                // Playbacks
                Expanded(
                  flex: 2,
                  child: Text(
                    controller.formatInt(
                      r['playbacks'] as num? ?? 0,
                    ),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                    ),
                  ),
                ),

                const SizedBox(width: 3),

                // Verification Badge
                Expanded(
                  flex: 3,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      constraints: const BoxConstraints(
                        maxWidth: double.infinity,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF10B981)
                              .withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.circle,
                            color: Color(0xFF10B981),
                            size: 5,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              'reported'.tr,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF34D399),
                                fontSize: 9,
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
          );
        }),
      ],
    );
  }

  // ==========================================================
  // TAB 2: SMART QR ATTRIBUTION (EXACT ADMIN PANEL PARITY)
  // ==========================================================
  Widget _buildQrAttributionTab() {
    final showNotConfigured = controller.showQrNotConfigured;
    final qrCodeStr = controller.qrCodeValue;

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
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'smart_qr_attribution_hdr'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'realtime_passenger_scan_sub'.tr,
                      style: const TextStyle(color: Colors.white54, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              if (controller.scansNum != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      '${controller.formattedScans} ${'recorded_scans_label'.tr}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF34D399),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Exact Admin Panel logic:
          // !isOverview && !analyticsData?.qrCode -> Empty State
          // Otherwise -> [!isOverview: QR Attribution Code card] + Passenger Scans card
          if (showNotConfigured)
            _buildEmptyState(
              icon: Icons.qr_code_2_rounded,
              title: 'qr_attribution_is_not_configured'.tr,
              sub: 'no_qr_code_record_is_available_for_the_selec'.tr,
            )
          else if (!controller.isOverview && qrCodeStr.isNotEmpty)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildQrInfoCard(
                      label: 'qr_attribution_code_label'.tr.toUpperCase(),
                      value: qrCodeStr,
                      isMonospace: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildQrInfoCard(
                      label: 'passenger_scans_kpi'.tr.toUpperCase(),
                      value: controller.formattedScans,
                    ),
                  ),
                ],
              ),
            )
          else
            _buildQrInfoCard(
              label: 'passenger_scans_kpi'.tr.toUpperCase(),
              value: controller.formattedScans,
            ),
        ],
      ),
    );
  }

  Widget _buildQrInfoCard({
    required String label,
    required String value,
    bool isMonospace = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: Colors.white,
                fontFamily: isMonospace ? 'monospace' : null,
                fontSize: isMonospace ? 12.5 : 22,
                fontWeight: isMonospace ? FontWeight.bold : FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // CUSTOMER REVIEWS CARD (ADMIN PANEL PARITY)
  // ==========================================================
  Widget _buildCustomerReviewsCard(CampaignReviewsData reviews) {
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
                child: Text(
                  'customer_reviews_qr_hdr'.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Text(
                    '${reviews.count} ${'reviews_text'.tr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (reviews.count == 0)
            Text(
              'no_reviews_yet'.tr,
              style: const TextStyle(color: Colors.white54, fontSize: 11.5),
            )
          else ...[
            Row(
              children: [
                Expanded(child: _buildReviewAvgCard('driver_title'.tr, reviews.driverAvg)),
                const SizedBox(width: 8),
                Expanded(child: _buildReviewAvgCard('bus_title'.tr, reviews.busAvg)),
                const SizedBox(width: 8),
                Expanded(child: _buildReviewAvgCard('service_title'.tr, reviews.serviceAvg)),
              ],
            ),
            const SizedBox(height: 10),
            ...reviews.reviews.take(10).map((r) {
              String timeStr = '—';
              if (r.createdAt != null && r.createdAt!.isNotEmpty) {
                final dt = DateTime.tryParse(r.createdAt!);
                timeStr = dt != null ? AdvertiserL10n.formatDateTime(dt, includeYear: false) : r.createdAt!;
              }
              final busStr = (r.busNumber != null && r.busNumber!.isNotEmpty) ? r.busNumber! : 'bus_unknown_label'.tr;
              final devStr = (r.edgeBoxId != null && r.edgeBoxId!.isNotEmpty) ? r.edgeBoxId! : 'device_unknown_label'.tr;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'driver_title'.tr} ${r.driverRating.toStringAsFixed(0)}★ • ${'bus_title'.tr} ${r.busRating.toStringAsFixed(0)}★ • ${'service_title'.tr} ${r.serviceRating.toStringAsFixed(0)}★',
                      style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 10.5, fontWeight: FontWeight.bold),
                    ),
                    if (r.comment != null && r.comment!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        r.comment!,
                        style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '$timeStr · $busStr · $devStr',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white38, fontSize: 9.5),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewAvgCard(String label, double val) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white38, fontSize: 8.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '★ ${val > 0 ? val.toStringAsFixed(1) : "—"}',
              maxLines: 1,
              style: const TextStyle(
                color: Color(0xFFF59E0B),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // SHARED PAGINATION CONTROLS
  // ==========================================================
  Widget _buildPaginationControls({
    required int currentPage,
    required int totalPages,
    required VoidCallback? onPrev,
    required VoidCallback? onNext,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            '${'page'.tr} $currentPage ${'of'.tr} $totalPages',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: onPrev,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: onPrev != null ? const Color(0xFF1E293B) : const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Text(
                  'prev_btn'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: onPrev != null ? Colors.white : Colors.white24,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onNext,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  gradient: onNext != null ? AppTheme.primaryGradient : null,
                  color: onNext != null ? null : const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(8),
                  border: onNext != null ? null : Border.all(color: AppColors.cardBorder),
                  boxShadow: onNext != null
                      ? [
                          BoxShadow(
                            color: const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  'next'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: onNext != null ? Colors.white : Colors.white24,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================================
  // REUSABLE EMPTY STATE WIDGET
  // ==========================================================
  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String sub,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Icon(icon, color: Colors.white38, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white38, fontSize: 10.5, height: 1.4),
          ),
        ],
      ),
    );
  }
}
