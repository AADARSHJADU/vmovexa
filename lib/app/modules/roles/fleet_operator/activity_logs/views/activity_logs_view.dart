import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/activity_log_model.dart';
import 'package:vmovexa/app/widgets/custom_back_button.dart';
import '../../utils/fleet_l10n_helper.dart';
import '../../utils/fleet_op_palette.dart';
import '../controllers/activity_logs_controller.dart';

class ActivityLogsView extends GetView<ActivityLogsController> {
  const ActivityLogsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.flt;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar with Title, Subtitle, Refresh & Export CSV
            _buildTopAppBar(context, p),

            // Scrollable Body
            Expanded(
              child: RefreshIndicator(
                color: p.cyan,
                backgroundColor: p.cardBg,
                onRefresh: () => controller.loadLogs(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. 4 KPI Stats Cards Strip
                      _buildKpiStatsStrip(p),

                      const SizedBox(height: 16),

                      // 2. Toolbar: Search Bar + View Mode Toggle
                      _buildSearchAndModeToolbar(p),

                      const SizedBox(height: 12),

                      // 3. Dropdown Filter Bar + Reset
                      _buildFiltersBar(p),

                      const SizedBox(height: 16),

                      // 4. Data Section: Table Mode or Card List Mode
                      Obx(() {
                        if (controller.isLoading.value) {
                          return _buildLoadingState(p);
                        }
                        if (controller.paginatedLogs.isEmpty) {
                          return _buildEmptyState(p);
                        }
                        if (controller.viewMode.value == 'table') {
                          return _buildTableView(p);
                        } else {
                          return _buildCardListView(p);
                        }
                      }),

                      const SizedBox(height: 16),

                      // 5. Global Pagination Strip ("Showing X - Y of Z entries")
                      _buildPaginationStrip(p),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      // Details Modal Overlay
      bottomSheet: Obx(() {
        final log = controller.selectedLog.value;
        if (log == null) return const SizedBox.shrink();
        return _buildLogDetailsBottomSheet(p, log);
      }),
    );
  }

  // --- Top App Bar ---
  Widget _buildTopAppBar(BuildContext context, FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 16, 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        border: Border(bottom: BorderSide(color: p.cardBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CustomBackButton(),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'audit_trail'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.cyanText,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'activity_logs'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Refresh Button
              Obx(() => IconButton(
                    icon: controller.isLoading.value
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: p.cyan),
                          )
                        : Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 20),
                    onPressed: controller.isLoading.value ? null : () => controller.loadLogs(),
                    tooltip: 'refresh'.tr,
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(6),
                  )),

              const SizedBox(width: 6),

              // Export CSV Button (Matching Admin Panel)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: p.cyan,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.download_rounded, size: 14, color: Colors.white),
                label: Text(
                  'export_csv'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                ),
                onPressed: () => controller.handleExportCSV(),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 48, top: 2),
            child: Text(
              'audit_trail_sub'.tr,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.textMuted, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  // --- 1. 4 KPI Stats Cards Strip ---
  Widget _buildKpiStatsStrip(FleetOpPalette p) {
    return Obx(() {
      return LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 340;
          return Row(
            children: [
              // Total Events
              Expanded(
                child: _buildKpiCard(
                  title: 'total_logs'.tr,
                  count: controller.totalItems.toString(),
                  color: p.textPrimary,
                  bgColor: p.cardBg,
                  borderColor: p.cardBorder,
                  isNarrow: isNarrow,
                ),
              ),
              const SizedBox(width: 8),

              // Info Logs
              Expanded(
                child: _buildKpiCard(
                  title: 'info_logs_kpi'.tr,
                  count: controller.infoCount.toString(),
                  color: p.cyanText,
                  bgColor: p.cyan.withValues(alpha: 0.12),
                  borderColor: p.cyan.withValues(alpha: 0.3),
                  isNarrow: isNarrow,
                ),
              ),
              const SizedBox(width: 8),

              // Warnings
              Expanded(
                child: _buildKpiCard(
                  title: 'warnings_kpi'.tr,
                  count: controller.warningCount.toString(),
                  color: p.amberText,
                  bgColor: p.amberPillBg,
                  borderColor: p.amber.withValues(alpha: 0.3),
                  isNarrow: isNarrow,
                ),
              ),
              const SizedBox(width: 8),

              // Critical Events
              Expanded(
                child: _buildKpiCard(
                  title: 'critical_kpi'.tr,
                  count: controller.criticalCount.toString(),
                  color: p.redText,
                  bgColor: p.redPillBg,
                  borderColor: p.red.withValues(alpha: 0.3),
                  isNarrow: isNarrow,
                ),
              ),
            ],
          );
        },
      );
    });
  }

  Widget _buildKpiCard({
    required String title,
    required String count,
    required Color color,
    required Color bgColor,
    required Color borderColor,
    bool isNarrow = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isNarrow ? 6 : 8, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color.withValues(alpha: 0.8),
              fontSize: 8.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              count,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. Toolbar: Search Bar + View Mode Toggle ---
  Widget _buildSearchAndModeToolbar(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Row(
        children: [
          // Search Field
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.inputBorder),
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                  ),
                  Expanded(
                    child: TextField(
                      style: TextStyle(color: p.textPrimary, fontSize: 12),
                      decoration: InputDecoration(
                        hintText: 'search_logs_hint'.tr,
                        hintStyle: TextStyle(color: p.textMuted, fontSize: 11),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: controller.onSearchChanged,
                    ),
                  ),
                  Obx(() {
                    if (controller.searchQuery.value.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon: Icon(Icons.close_rounded, color: p.textMuted, size: 16),
                      onPressed: controller.clearSearch,
                    );
                  }),
                ],
              ),
            ),
          ),

          const SizedBox(width: 10),

          // View Mode Switcher: Table vs Cards
          Obx(() {
            final isTable = controller.viewMode.value == 'table';
            return Container(
              height: 40,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: p.inputBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.inputBorder),
              ),
              child: Row(
                children: [
                  // Table Mode Icon Button
                  GestureDetector(
                    onTap: () => controller.viewMode.value = 'table',
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isTable ? p.cyan : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(
                        Icons.table_chart_rounded,
                        size: 16,
                        color: isTable ? Colors.white : p.iconSecondary,
                      ),
                    ),
                  ),
                  // Card Mode Icon Button
                  GestureDetector(
                    onTap: () => controller.viewMode.value = 'list',
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: !isTable ? p.cyan : Colors.transparent,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(
                        Icons.view_agenda_rounded,
                        size: 16,
                        color: !isTable ? Colors.white : p.iconSecondary,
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

  // --- 3. Dropdown Filters Bar ---
  Widget _buildFiltersBar(FleetOpPalette p) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'filter_controls'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: controller.resetFilters,
                child: Row(
                  children: [
                    Icon(Icons.restart_alt_rounded, color: p.cyanText, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'reset_filters_btn'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.cyanText,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Horizontal scrollable filter pills / dropdowns
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Category Filter
                Obx(() => _buildFilterDropdown<String>(
                      p: p,
                      label: 'filter_category'.tr,
                      value: controller.categoryFilter.value,
                      items: controller.categoryOptions.isEmpty
                          ? ['All']
                          : controller.categoryOptions,
                      itemLabels: {
                        'All': 'all'.tr,
                      },
                      onChanged: (val) {
                        if (val != null) {
                          controller.categoryFilter.value = val;
                          controller.currentPage.value = 1;
                        }
                      },
                    )),
                const SizedBox(width: 8),

                // Severity Filter
                Obx(() => _buildFilterDropdown<String>(
                      p: p,
                      label: 'filter_severity'.tr,
                      value: controller.severityFilter.value,
                      items: controller.severityOptions,
                      itemLabels: {
                        'All': 'all'.tr,
                        'INFO': 'info'.tr,
                        'WARNING': 'warning'.tr,
                        'CRITICAL': 'critical'.tr,
                      },
                      onChanged: (val) {
                        if (val != null) {
                          controller.severityFilter.value = val;
                          controller.currentPage.value = 1;
                        }
                      },
                    )),
                const SizedBox(width: 8),

                // Action / Event Filter
                Obx(() => _buildFilterDropdown<String>(
                      p: p,
                      label: 'filter_action'.tr,
                      value: controller.eventFilter.value,
                      items: controller.eventOptions.isEmpty
                          ? ['All']
                          : controller.eventOptions,
                      itemLabels: {
                        'All': 'all'.tr,
                      },
                      onChanged: (val) {
                        if (val != null) {
                          controller.eventFilter.value = val;
                          controller.currentPage.value = 1;
                        }
                      },
                    )),
                const SizedBox(width: 8),

                // Date Range Filter
                Obx(() => _buildFilterDropdown<String>(
                      p: p,
                      label: 'filter_date'.tr,
                      value: controller.dateRangeFilter.value,
                      items: controller.dateOptions,
                      itemLabels: {
                        'ALL': 'date_all_time'.tr,
                        'TODAY': 'date_today'.tr,
                        '7DAYS': 'date_past_7_days'.tr,
                        '30DAYS': 'date_past_30_days'.tr,
                      },
                      onChanged: (val) {
                        if (val != null) {
                          controller.dateRangeFilter.value = val;
                          controller.currentPage.value = 1;
                        }
                      },
                    )),
                const SizedBox(width: 8),

                // Sort Order Filter
                Obx(() => _buildFilterDropdown<String>(
                      p: p,
                      label: 'filter_sort'.tr,
                      value: '${controller.sortBy.value}:${controller.sortOrder.value}',
                      items: const [
                        'created_at:DESC',
                        'created_at:ASC',
                        'id:DESC',
                        'id:ASC',
                        'severity:DESC',
                      ],
                      itemLabels: {
                        'created_at:DESC': 'sort_newest_first'.tr,
                        'created_at:ASC': 'sort_oldest_first'.tr,
                        'id:DESC': 'sort_id_high_low'.tr,
                        'id:ASC': 'sort_id_low_high'.tr,
                        'severity:DESC': 'sort_severity_critical'.tr,
                      },
                      onChanged: (val) {
                        if (val != null) {
                          final parts = val.split(':');
                          controller.sortBy.value = parts[0];
                          controller.sortOrder.value = parts[1];
                          controller.currentPage.value = 1;
                        }
                      },
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown<T>({
    required FleetOpPalette p,
    required String label,
    required T value,
    required List<T> items,
    Map<T, String>? itemLabels,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.inputBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          DropdownButton<T>(
            value: items.contains(value) ? value : items.first,
            underline: const SizedBox.shrink(),
            isDense: true,
            dropdownColor: p.cardBg,
            style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
            icon: Icon(Icons.arrow_drop_down, color: p.cyanText, size: 18),
            items: items.map((item) {
              final text = itemLabels?[item] ?? item.toString();
              return DropdownMenuItem<T>(
                value: item,
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // --- 4. Table Mode View ---
  Widget _buildTableView(FleetOpPalette p) {
    final logs = controller.paginatedLogs;

    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 40,
          dataRowMinHeight: 52,
          dataRowMaxHeight: 56,
          horizontalMargin: 14,
          columnSpacing: 18,
          headingRowColor: WidgetStateProperty.all(p.subtleOverlay),
          columns: [
            DataColumn(
              label: Text(
                'col_id_level'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.w900),
              ),
            ),
            DataColumn(
              label: Text(
                'col_category'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.w900),
              ),
            ),
            DataColumn(
              label: Text(
                'col_action'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.w900),
              ),
            ),
            DataColumn(
              label: Text(
                'col_user_actor'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.w900),
              ),
            ),
            DataColumn(
              label: Text(
                'col_time'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.w900),
              ),
            ),
            DataColumn(
              label: Text(
                'col_details'.tr,
                style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.w900),
              ),
            ),
          ],
          rows: logs.map((log) {
            return DataRow(
              cells: [
                // ID & Level
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '#${log.id}',
                        style: TextStyle(
                          color: p.cyanText,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(width: 6),
                      _buildSeverityBadge(p, log.severity),
                    ],
                  ),
                ),

                // Category
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: p.subtleOverlay,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: p.border),
                    ),
                    child: Text(
                      log.category,
                      style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                // Action
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: Text(
                      log.action,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),

                // User / Actor
                DataCell(
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.actorName,
                        style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      if (log.actorRole.isNotEmpty)
                        Text(
                          log.actorRole,
                          style: TextStyle(color: p.textMuted, fontSize: 9.5),
                        ),
                    ],
                  ),
                ),

                // Time
                DataCell(
                  Text(
                    log.formattedTime,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),

                // Inspect Action
                DataCell(
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(Icons.arrow_forward_rounded, size: 12, color: p.cyanText),
                    label: Text(
                      'inspect_action'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.cyanText, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => controller.openLogDetails(log),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  // --- 4. Card / List Mode View ---
  Widget _buildCardListView(FleetOpPalette p) {
    final logs = controller.paginatedLogs;

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: logs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final log = logs[index];

        return InkWell(
          onTap: () => controller.openLogDetails(log),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.cardBorder),
              boxShadow: p.cardShadows,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: ID, Severity, Category, Time
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: p.cyan.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: p.cyan.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        '#${log.id}',
                        style: TextStyle(
                          color: p.cyanText,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _buildSeverityBadge(p, log.severity),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: p.subtleOverlay,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          log.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textSecondary, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      log.formattedTime,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 10,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Action Title
                Text(
                  log.action,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (log.description.isNotEmpty && log.description != log.action) ...[
                  const SizedBox(height: 4),
                  Text(
                    log.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.textSecondary, fontSize: 11),
                  ),
                ],
                const SizedBox(height: 10),

                // Bottom Footer: Actor & Inspect Link
                Container(
                  padding: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: p.divider)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(Icons.person_outline_rounded, size: 14, color: p.textMuted),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                log.actorRole.isNotEmpty
                                    ? '${log.actorName} (${log.actorRole})'
                                    : log.actorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          Text(
                            'inspect_payload'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.cyanText, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.arrow_forward_rounded, size: 12, color: p.cyanText),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Severity Badge Helper ---
  Widget _buildSeverityBadge(FleetOpPalette p, String severity) {
    Color bg;
    Color border;
    Color text;

    switch (severity.toUpperCase()) {
      case 'CRITICAL':
        bg = p.redPillBg;
        border = p.red.withValues(alpha: 0.4);
        text = p.redText;
        break;
      case 'WARNING':
        bg = p.amberPillBg;
        border = p.amber.withValues(alpha: 0.4);
        text = p.amberText;
        break;
      default:
        bg = p.cyan.withValues(alpha: 0.15);
        border = p.cyan.withValues(alpha: 0.4);
        text = p.cyanText;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border),
      ),
      child: Text(
        FleetL10n.severityLabel(severity).toUpperCase(),
        style: TextStyle(color: text, fontSize: 9.5, fontWeight: FontWeight.w900),
      ),
    );
  }

  // --- 5. Global Pagination Strip ("next page ke count show ho rhe hai") ---
  Widget _buildPaginationStrip(FleetOpPalette p) {
    return Obx(() {
      final curPage = controller.currentPage.value;
      final tPages = controller.totalPages;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          children: [
            // Top Row: Showing count & Rows per page
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // "Showing 1 - 10 of 48 entries"
                Expanded(
                  child: Text(
                    controller.paginationRangeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Rows per page selector
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'per_page_label'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    DropdownButton<int>(
                      value: controller.pageSize.value,
                      underline: const SizedBox.shrink(),
                      isDense: true,
                      dropdownColor: p.cardBg,
                      style: TextStyle(color: p.cyanText, fontSize: 11, fontWeight: FontWeight.bold),
                      icon: Icon(Icons.arrow_drop_down, color: p.cyanText, size: 16),
                      items: controller.pageSizeOptions.map((sz) {
                        return DropdownMenuItem<int>(
                          value: sz,
                          child: Text('$sz'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) controller.changePageSize(val);
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Bottom Row: Navigation Buttons + Page Number Pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Previous Button
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded, size: 20),
                    color: controller.canPrev ? p.cyanText : p.textSubtle,
                    onPressed: controller.canPrev ? controller.prevPage : null,
                    tooltip: 'previous_page'.tr,
                  ),

                  const SizedBox(width: 4),

                  // Page Pills: Up to 5 visible page numbers
                  ...List.generate(tPages, (index) {
                    final pageNum = index + 1;
                    // Only show reasonable window around currentPage
                    if (tPages > 5 && (pageNum < curPage - 2 || pageNum > curPage + 2)) {
                      if (pageNum == 1 || pageNum == tPages) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Text('.', style: TextStyle(color: p.textMuted)),
                        );
                      }
                      return const SizedBox.shrink();
                    }

                    final isSelected = pageNum == curPage;
                    return GestureDetector(
                      onTap: () => controller.goToPage(pageNum),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? p.cyan : p.subtleOverlay,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? p.cyan : p.border,
                          ),
                        ),
                        child: Text(
                          '$pageNum',
                          style: TextStyle(
                            color: isSelected ? Colors.white : p.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(width: 4),

                  // Next Button
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, size: 20),
                    color: controller.canNext ? p.cyanText : p.textSubtle,
                    onPressed: controller.canNext ? controller.nextPage : null,
                    tooltip: 'next_page'.tr,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // --- Inspect Log Details BottomSheet / Modal ---
  Widget _buildLogDetailsBottomSheet(FleetOpPalette p, ActivityLogModel log) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(Get.context!).size.height * 0.82,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: p.cyan, width: 1.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with #ID and Close
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.cyan.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: p.cyan.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        '#${log.id}',
                        style: TextStyle(
                          color: p.cyanText,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'log_details_payload'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.close_rounded, color: p.textMuted, size: 20),
                onPressed: () => controller.selectedLog.value = null,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Action & Event Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.subtleOverlay,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'action_and_event'.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildSeverityBadge(p, log.severity),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          log.action,
                          style: TextStyle(color: p.textPrimary, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        if (log.description.isNotEmpty && log.description != log.action) ...[
                          const SizedBox(height: 4),
                          Text(
                            log.description,
                            style: TextStyle(color: p.textSecondary, fontSize: 11),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          'recorded_at_time'.trParams({'time': log.formattedTime}),
                          style: TextStyle(color: p.cyanText, fontSize: 10.5, fontFamily: 'monospace'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // User Actor & Category Cards Grid
                  Row(
                    children: [
                      // Actor Card
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: p.subtleOverlay,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'user_actor_caps'.tr,
                                style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                log.actorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                              if (log.actorEmail.isNotEmpty)
                                Text(
                                  log.actorEmail,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: p.textMuted, fontSize: 10),
                                ),
                              if (log.actorRole.isNotEmpty)
                                Text(
                                  'role_prefix_val'.trParams({'role': log.actorRole}),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: p.cyanText, fontSize: 10, fontWeight: FontWeight.w600),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Category & IP Card
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: p.subtleOverlay,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'category_and_ip'.tr,
                                style: TextStyle(color: p.textMuted, fontSize: 9.5, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                log.category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'ip_prefix_val'.trParams({'ip': log.ipAddress}),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.textSecondary, fontSize: 10, fontFamily: 'monospace'),
                              ),
                              Text(
                                'event_prefix_val'.trParams({'event': log.event}),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: p.cyanText, fontSize: 10, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Raw Payload Header & Copy Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'raw_payload_data'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.textMuted, fontSize: 10, fontWeight: FontWeight.w900),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: Icon(Icons.copy_rounded, size: 12, color: p.cyanText),
                        label: Text(
                          'copy_data_btn'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.cyanText, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () => controller.copyLogPayload(log),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Formatted Code Block
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.inputBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.inputBorder),
                    ),
                    child: SelectableText(
                      log.rawJsonString,
                      style: TextStyle(
                        color: p.cyanText,
                        fontSize: 10.5,
                        fontFamily: 'monospace',
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // Bottom Close Action
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: p.btnMutedBg,
                foregroundColor: p.textPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () => controller.selectedLog.value = null,
              child: Text('close_modal'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  // --- Empty & Loading States ---
  Widget _buildEmptyState(FleetOpPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
      ),
      child: Column(
        children: [
          Icon(Icons.list_alt_rounded, size: 48, color: p.textSubtle),
          const SizedBox(height: 12),
          Text(
            'no_activity_logs_title'.tr,
            style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'no_activity_logs_sub'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: p.cyan,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: controller.resetFilters,
            child: Text('reset_filters_btn'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState(FleetOpPalette p) {
    return Container(
      height: 200,
      alignment: Alignment.center,
      child: CircularProgressIndicator(color: p.cyan),
    );
  }
}
