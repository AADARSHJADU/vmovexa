import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/government/utils/gov_palette.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../controllers/gov_compliance_reports_controller.dart';

class GovComplianceReportsView extends GetView<GovComplianceReportsController> {
  const GovComplianceReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.gov;
    return Scaffold(
      backgroundColor: p.bg,
      appBar: AppBar(
        backgroundColor: p.cardBg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: p.iconPrimary, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'gov_reports.compliance_reports'.tr,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Obx(() {
            final isRef = controller.isRefreshing.value;
            return IconButton(
              icon: isRef
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: p.iconPrimary),
                    )
                  : Icon(Icons.refresh_rounded, color: p.iconPrimary, size: 22),
              onPressed: isRef ? null : () => controller.handleRefresh(),
            );
          }),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: p.cardBorder, height: 1),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(p.blue),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.handleRefresh(),
          color: p.blue,
          backgroundColor: p.cardBg,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Banner
                _buildHeaderBanner(context, p),
                const SizedBox(height: 16),

                // 2. Performance Trend Daily Bar Chart
                _buildPerformanceTrendSection(p),
                const SizedBox(height: 16),

                // 3. Search and View Mode Toggle
                _buildSearchAndControlsRow(p),
                const SizedBox(height: 14),

                // 4. Reports List (Card or Table)
                _buildReportsContent(context, p),
                const SizedBox(height: 16),

                // 5. Pagination
                _buildPaginationSection(p),
                const SizedBox(height: 16),

                // 6. Impressions by Location (from adAnalytics.advertisements)
                _buildLocationImpressionsSection(p),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      }),
    );
  }

  // 1. Header Banner
  Widget _buildHeaderBanner(BuildContext context, GovPalette p) {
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
          // Breadcrumb
          Text(
            '${'nav_government'.tr} / ${'gov_reports.breadcrumb'.tr}',
            style: TextStyle(
              color: p.textMuted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),

          // Title & Subtitle
          Text(
            'gov_reports.title'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'gov_reports.subtitle'.tr,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 11,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),

          // Filter Controls Row
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Category Filter Dropdown
              Obx(() {
                final selectedCat = controller.selectedCategory.value;
                final categories = controller.availableCategories;
                final validCat = (selectedCat == 'all' || categories.contains(selectedCat))
                    ? selectedCat
                    : 'all';

                return Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder, width: 1),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: validCat,
                      dropdownColor: p.elevatedBg,
                      icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.iconSecondary, size: 18),
                      style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.w600),
                      items: [
                        DropdownMenuItem<String>(
                          value: 'all',
                          child: Text('activity.all_categories'.tr),
                        ),
                        ...categories.map((cat) => DropdownMenuItem<String>(
                          value: cat,
                          child: Text(controller.localizedCategory(cat)),
                        )),
                      ],
                      onChanged: (val) {
                        if (val != null) controller.onCategoryChanged(val);
                      },
                    ),
                  ),
                );
              }),

              // Date Range Filter Dropdown
              Obx(() {
                final range = controller.dateRange.value;

                return Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder, width: 1),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: range,
                      dropdownColor: p.elevatedBg,
                      icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.iconSecondary, size: 18),
                      style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.w600),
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
                        DropdownMenuItem<String>(
                          value: 'lastmonth',
                          child: Text('gov_analytics.last_month'.tr),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) controller.onDateRangeChanged(val);
                      },
                    ),
                  ),
                );
              }),

              // Export Report CTA Button with AppTheme.primaryGradient
              Obx(() {
                final isExp = controller.isExporting.value;
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isExp ? null : () => controller.showExportOptionsSheet(context),
                    borderRadius: BorderRadius.circular(10),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF3B82F6).withValues(alpha: 0.35),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isExp)
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            else
                              const Icon(Icons.file_download_outlined, color: Colors.white, size: 17),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'gov_reports.export_report'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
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
          const SizedBox(height: 12),

          // Excel Campaign Selector + Direct Export Excel Bar
          Container(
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
                  children: [
                    Icon(Icons.table_view_rounded, color: p.blueText, size: 15),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'gov_reports.excel_campaign'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Obx(() {
                        final opts = controller.excelCampaignOptions;
                        final selected = controller.selectedExcelCampaign.value;
                        final safeVal = (selected == 'all' || opts.any((o) => o['id'] == selected))
                            ? selected
                            : 'all';
                        return Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: p.cardBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.cardBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: safeVal,
                              isExpanded: true,
                              dropdownColor: p.elevatedBg,
                              icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.iconSecondary, size: 18),
                              style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600),
                              items: [
                                DropdownMenuItem<String>(
                                  value: 'all',
                                  child: Text('gov_analytics.all_campaigns'.tr, overflow: TextOverflow.ellipsis),
                                ),
                                ...opts.map(
                                  (o) => DropdownMenuItem<String>(
                                    value: o['id'],
                                    child: Text(o['name'] ?? '—', overflow: TextOverflow.ellipsis),
                                  ),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  controller.selectedExcelCampaign.value = val;
                                }
                              },
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(width: 8),
                    Obx(() {
                      final isExp = controller.isExporting.value;
                      return InkWell(
                        onTap: isExp ? null : () => controller.exportExcel(),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: p.greenPillBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.green.withValues(alpha: 0.45)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.download_rounded, color: p.greenText, size: 15),
                              const SizedBox(width: 5),
                              Text(
                                'gov_analytics.export_excel'.tr,
                                style: TextStyle(
                                  color: p.greenText,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'gov_reports.excel_note'.tr,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 2. Performance Trend Section (DOOH Playback Telemetry)
  Widget _buildPerformanceTrendSection(GovPalette p) {
    return Obx(() {
      final daysTrend = controller.daysTrend;
      final maxDayCount = controller.maxDayCount;
      final totalPlays = controller.totalPlaysInWindow;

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'gov_reports.perf_trend'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${'gov_reports.perf_trend_sub'.tr} — $totalPlays ${'gov_reports.broadcast_plays_verified'.tr}',
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Status Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: totalPlays > 0 ? p.greenPillBg : p.fieldBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: totalPlays > 0
                          ? p.green.withValues(alpha: 0.3)
                          : p.cardBorder,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    totalPlays > 0
                        ? 'gov_reports.verified_telemetry'.tr
                        : 'gov_reports.waiting_telemetry'.tr,
                    style: TextStyle(
                      color: totalPlays > 0 ? p.greenText : p.textMuted,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Daily Bars
            if (daysTrend.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Text(
                  'gov_reports.no_playback_loops'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textMuted, fontSize: 11),
                ),
              )
            else
              Container(
                height: 160,
                padding: const EdgeInsets.fromLTRB(10, 16, 10, 8),
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // final chartHeight = constraints.maxHeight - 28;
                    final chartHeight = (constraints.maxHeight - 48).clamp(20.0, double.infinity);
                    final isFewItems = daysTrend.length <= 4;
                    final barContainerWidth = isFewItems ? 54.0 : 38.0;
                    final barWidth = isFewItems ? 28.0 : 22.0;

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: (constraints.maxWidth - 20).clamp(0.0, double.infinity)),
                        child: Row(
                          mainAxisAlignment: isFewItems ? MainAxisAlignment.center : MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: daysTrend.map((d) {
                            final count = (d['count'] as num?)?.toDouble() ?? 0.0;
                            final double heightFactor = maxDayCount > 0
                                ? (count / maxDayCount).clamp(0.06, 1.0)
                                : 0.06;
                            final barHeight = chartHeight * heightFactor;
                            final dayLabel = d['day']?.toString() ?? '';

                            return Container(
                              width: barContainerWidth,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    count > 0 ? (count >= 1000 ? '${(count / 1000).toStringAsFixed(1)}${'unit_k_abbr'.tr}' : '${count.toInt()}') : '—',
                                    style: TextStyle(
                                      color: count > 0 ? p.blueText : p.textMuted,
                                      fontSize: isFewItems ? 9.5 : 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Container(
                                    width: barWidth,
                                    height: barHeight,
                                    decoration: BoxDecoration(
                                      gradient: count > 0 ? AppTheme.primaryGradient : null,
                                      color: count > 0 ? null : p.elevatedBg,
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    dayLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: count > 0 ? p.textSecondary : p.textMuted,
                                      fontSize: isFewItems ? 9.5 : 8.5,
                                      fontWeight: FontWeight.w600,
                                    ),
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
          ],
        ),
      );
    });
  }

  // 3. Search and View Mode Controls Row
  Widget _buildSearchAndControlsRow(GovPalette p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          // Search Field
          Expanded(
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.cardBorder, width: 1),
              ),
              child: Row(
                children: [
                  Icon(Icons.search_rounded, color: p.iconMuted, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: controller.searchController,
                      style: TextStyle(color: p.textPrimary, fontSize: 11.5),
                      decoration: InputDecoration(
                        hintText: 'gov_reports.search_ph'.tr,
                        hintStyle: TextStyle(color: p.textMuted, fontSize: 11),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  Obx(() {
                    if (controller.searchQuery.value.isNotEmpty) {
                      return GestureDetector(
                        onTap: () => controller.searchController.clear(),
                        child: Icon(Icons.close_rounded, color: p.iconMuted, size: 16),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),

          // View Mode Toggle
          Obx(() {
            final vm = controller.viewMode.value;
            return Container(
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
                    onTap: () => controller.viewMode.value = 'card',
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: vm == 'card' ? p.blue : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.grid_view_rounded,
                        size: 16,
                        color: vm == 'card' ? Colors.white : p.textMuted,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => controller.viewMode.value = 'table',
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: vm == 'table' ? p.blue : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.table_rows_rounded,
                        size: 16,
                        color: vm == 'table' ? Colors.white : p.textMuted,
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

  // 4. Reports Content (Card View vs Table View)
  Widget _buildReportsContent(BuildContext context, GovPalette p) {
    return Obx(() {
      final list = controller.paginatedReports;
      final vm = controller.viewMode.value;

      if (list.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.cardBorder, width: 1.2),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: p.fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Icon(Icons.search_off_rounded, color: p.iconMuted, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                'gov_reports.no_reports'.tr,
                style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'gov_reports.no_reports_desc'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.textSecondary, fontSize: 10),
              ),
            ],
          ),
        );
      }

      if (vm == 'card') {
        return Column(
          children: list.map((item) => _buildReportCard(item, p)).toList(),
        );
      }

      // Table View
      return Container(
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.cardBorder, width: 1.2),
          boxShadow: p.cardShadows,
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: DataTable(
            showCheckboxColumn: false,
            horizontalMargin: 12,
            columnSpacing: 18,
            headingRowHeight: 40,
            dataRowMinHeight: 48,
            dataRowMaxHeight: 52,
            border: TableBorder(
              horizontalInside: BorderSide(color: p.divider, width: 1),
            ),
            columns: [
              DataColumn(label: Text('gov_reports.rank_campaign'.tr.toUpperCase(), style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('gov_reports.total_scans'.tr.toUpperCase(), style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('gov_reports.unique_scanners'.tr.toUpperCase(), style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('gov_reports.scan_rate'.tr.toUpperCase(), style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('gov_reports.avg_day'.tr.toUpperCase(), style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('gov_reports.primary_location'.tr.toUpperCase(), style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold))),
              DataColumn(label: Text('common.status'.tr.toUpperCase(), style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold))),
            ],
            rows: list.map((item) {
              return DataRow(
                onSelectChanged: (_) {
                  if (item['rawId'] != null) {
                    Get.toNamed(Routes.GOV_CAMPAIGN_DETAILS, arguments: {'campaignId': item['rawId']});
                  }
                },
                cells: [
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name']?.toString() ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item['category']} · ${item['id']}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.textMuted, fontSize: 9),
                          ),
                        ],
                      ),
                    ),
                  ),
                  DataCell(Text('${item['qrScans']}', style: TextStyle(color: p.blueText, fontSize: 11, fontWeight: FontWeight.bold))),
                  DataCell(Text('${item['unique']}', style: TextStyle(color: p.textPrimary, fontSize: 11))),
                  DataCell(Text('${item['rate']}', style: TextStyle(color: p.greenText, fontSize: 11, fontWeight: FontWeight.bold))),
                  DataCell(Text('${item['avgPerDay']}', style: TextStyle(color: p.textPrimary, fontSize: 11))),
                  DataCell(Text(item['location']?.toString() ?? '', style: TextStyle(color: p.textSecondary, fontSize: 10))),
                  DataCell(_buildStatusBadge(item['rawStatus']?.toString() ?? '', p)),
                ],
              );
            }).toList(),
          ),
        ),
      );
    });
  }

  Widget _buildReportCard(Map<String, dynamic> item, GovPalette p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: InkWell(
        onTap: () {
          if (item['rawId'] != null) {
            Get.toNamed(Routes.GOV_CAMPAIGN_DETAILS, arguments: {'campaignId': item['rawId']});
          }
        },
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Category tag, Code, Title, Status
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: p.bluePillBg,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: p.blue.withValues(alpha: 0.3)),
                              ),
                              child: Text(
                                item['category']?.toString() ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.blueText, fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              item['name']?.toString() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            flex: 0,
                            child: Text(
                              item['id']?.toString() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.textMuted, fontSize: 9.5, fontFamily: 'monospace'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(item['rawStatus']?.toString() ?? '', p),
              ],
            ),
            const SizedBox(height: 12),

            // 4 Metric Pills (2x2 Grid)
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 2.0,
              children: [
                _buildMetricPill(p, 'gov_reports.total_scans'.tr, '${item['qrScans']}', p.blueText),
                _buildMetricPill(p, 'gov_reports.unique_scanners'.tr, '${item['unique']}', p.textPrimary),
                _buildMetricPill(p, 'gov_reports.scan_rate'.tr, item['rate']?.toString() ?? '0%', p.greenText),
                _buildMetricPill(p, 'gov_reports.avg_day'.tr, '${item['avgPerDay']}', p.textPrimary),
              ],
            ),
            const SizedBox(height: 12),

            // Footer: Location + Verified Telemetry
            Container(
              padding: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.divider, width: 0.8)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.location_on_outlined, color: p.iconMuted, size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item['location']?.toString() ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.textSecondary, fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Text(
                      'gov_reports.verified_telemetry'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.blueText, fontSize: 9.5, fontWeight: FontWeight.bold),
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

  Widget _buildMetricPill(GovPalette p, String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.cardBorder, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textMuted, fontSize: 8.5, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(color: valueColor, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, GovPalette p) {
    final s = status.trim().toLowerCase();
    Color bg;
    Color border;
    Color textColor;
    String label = s;

    if (s == 'live' || s == 'active') {
      bg = p.greenPillBg;
      border = p.green.withValues(alpha: 0.4);
      textColor = p.greenText;
      label = 'common.live'.tr;
    } else if (s == 'completed') {
      bg = p.bluePillBg;
      border = p.blue.withValues(alpha: 0.4);
      textColor = p.blueText;
      label = 'common.completed'.tr;
    } else if (s == 'approved') {
      bg = p.greenPillBg;
      border = p.green.withValues(alpha: 0.4);
      textColor = p.greenText;
      label = 'common.approved'.tr;
    } else if (s == 'rejected') {
      bg = p.redPillBg;
      border = p.red.withValues(alpha: 0.4);
      textColor = p.redText;
      label = 'gov_analytics.status_rejected'.tr;
    } else if (s == 'paused') {
      bg = p.amberPillBg;
      border = p.amber.withValues(alpha: 0.4);
      textColor = p.amberText;
      label = 'status_paused'.tr;
    } else if (s == 'scheduled') {
      bg = p.amberPillBg;
      border = p.amber.withValues(alpha: 0.4);
      textColor = p.amberText;
      label = 'status_scheduled'.tr;
    } else if (s == 'draft') {
      bg = p.subtleOverlay;
      border = p.cardBorder;
      textColor = p.textSecondary;
      label = 'status_draft'.tr;
    } else if (s == 'pending_approval' || s == 'pending') {
      bg = p.amberPillBg;
      border = p.amber.withValues(alpha: 0.4);
      textColor = p.amberText;
      label = 'pending'.tr;
    } else {
      bg = p.subtleOverlay;
      border = p.cardBorder;
      textColor = p.textSecondary;
      label = s.isEmpty ? 'wo_urgency_unknown'.tr : s.replaceAll('_', ' ');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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

  // 6. Impressions by Location Section (from adAnalytics.advertisements)
  Widget _buildLocationImpressionsSection(GovPalette p) {
    return Obx(() {
      final rows = controller.locationImpressionRows;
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
            Row(
              children: [
                Icon(Icons.location_on_outlined, color: p.blueText, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'gov_reports.impressions_by_location'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'gov_reports.impressions_by_location_sub'.tr,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Text(
                    '${rows.length}',
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'gov_analytics.no_location_impressions'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 11.5),
                ),
              )
            else
              ...rows.map((r) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r['locationName']?.toString() ?? '—',
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${r['campaignName']} · ${r['adName']}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: p.bluePillBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: p.blue.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          '${r['impressions'] ?? 0}',
                          style: TextStyle(
                            color: p.blueText,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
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
    });
  }

  // 5. Pagination Section
  Widget _buildPaginationSection(GovPalette p) {
    return Obx(() {
      final totalP = controller.totalPages;
      final currentP = controller.currentPage.value;
      final total = controller.totalItems;

      if (total <= 6) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder, width: 1),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '${'gov_reports.page'.tr} $currentP ${'gov_reports.of'.tr} $totalP ($total ${'items_suffix'.tr})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.textSecondary, fontSize: 10.5, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_left_rounded, color: p.iconPrimary, size: 22),
                  onPressed: currentP > 1 ? () => controller.currentPage.value-- : null,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 14),
                IconButton(
                  icon: Icon(Icons.chevron_right_rounded, color: p.iconPrimary, size: 22),
                  onPressed: currentP < totalP ? () => controller.currentPage.value++ : null,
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
}
