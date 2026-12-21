import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/government_models.dart';
import 'package:vmovexa/app/theme/app_colors.dart';
import 'package:vmovexa/app/widgets/custom_back_button.dart';
import '../controllers/gov_leads_controller.dart';

class GovLeadsView extends GetView<GovLeadsController> {
  const GovLeadsView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (controller.isDetailLevel) {
          controller.backToSummary();
        } else {
          Get.back();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    CustomBackButton(
                      onTap: () {
                        if (controller.isDetailLevel) {
                          controller.backToSummary();
                        } else {
                          Get.back();
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'leads.title'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Obx(() => IconButton(
                          icon: controller.isRefreshing.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF3B82F6),
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
                          onPressed: controller.isRefreshing.value
                              ? null
                              : () => controller.handleRefresh(),
                        )),
                  ],
                ),
              ),

              // Body
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => controller.handleRefresh(),
                  color: const Color(0xFF3B82F6),
                  backgroundColor: const Color(0xFF1E293B),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeaderBanner(),
                        const SizedBox(height: 12),
                        _buildTopContextOrSummaryKpis(),
                        const SizedBox(height: 12),
                        _buildControlsSection(),
                        const SizedBox(height: 14),
                        _buildMainListSection(),
                        const SizedBox(height: 14),
                        _buildPaginationSection(),
                        const SizedBox(height: 28),
                      ],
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

  Widget _buildHeaderBanner() {
    return Obx(() {
      final sel = controller.selectedSummary.value;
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
            Text(
              '${'nav_government'.tr} / ${'leads.title'.tr}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'leads.title'.tr,
              style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              sel != null ? 'leads.list_description'.tr : 'leads.summary_subtitle'.tr,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.35),
            ),
            if (sel != null) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: controller.backToSummary,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 15),
                      const SizedBox(width: 6),
                      Text(
                        'leads.back_to_campaigns'.tr,
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _buildTopContextOrSummaryKpis() {
    return Obx(() {
      final sel = controller.selectedSummary.value;
      if (sel == null) {
        return Row(
          children: [
            Expanded(
              child: _buildKpiChip(
                icon: Icons.qr_code_scanner_rounded,
                label: 'leads.campaign_scans'.tr,
                value: '${controller.summaryScanCount.value}',
                color: const Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildKpiChip(
                icon: Icons.people_alt_rounded,
                label: 'leads.enquiries'.tr,
                value: '${controller.summaryLeadCount.value}',
                color: const Color(0xFF10B981),
              ),
            ),
          ],
        );
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    sel.campaignTitle,
                    style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.bold),
                  ),
                ),
                if (sel.campaignCode != null && sel.campaignCode!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      sel.campaignCode!,
                      style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10.5, fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${'leads.advertisement'.tr}: ${sel.advertisementName}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                _buildSmallStat('${'leads.scans'.tr}: ${sel.scanCount}', const Color(0xFF60A5FA)),
                _buildSmallStat('${'leads.enquiries'.tr}: ${sel.leadCount}', const Color(0xFF34D399)),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildSmallStat(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildKpiChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 10.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsSection() {
    return Obx(() {
      final isDetail = controller.isDetailLevel;
      final hasQuery = controller.searchText.value.isNotEmpty;
      final selectedView = controller.viewMode.value;
      final activeContact = controller.contactFilter.value;
      final activeCampaign = controller.campaignFilter.value;
      final activeSort = controller.sortOrder.value;
      final campaignOpts = controller.campaignOptions;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar + Card/Table Toggle
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder, width: 1.2),
                  ),
                  child: TextField(
                    controller: controller.searchController,
                    style: const TextStyle(color: Colors.white, fontSize: 12.5),
                    decoration: InputDecoration(
                      hintText: isDetail ? 'leads.search_contacts'.tr : 'leads.search_campaigns'.tr,
                      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 19),
                      suffixIcon: hasQuery
                          ? IconButton(
                              onPressed: controller.clearSearch,
                              icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 17),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 42,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    _buildViewModeButton(
                      icon: Icons.view_agenda_rounded,
                      active: selectedView == 'card',
                      onTap: () => controller.viewMode.value = 'card',
                    ),
                    _buildViewModeButton(
                      icon: Icons.table_rows_rounded,
                      active: selectedView == 'table',
                      onTap: () => controller.viewMode.value = 'table',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Filter Dropdown + Sort Dropdown
          Row(
            children: [
              if (!isDetail)
                Expanded(
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: (activeCampaign == 'all' || campaignOpts.any((c) => c.id == activeCampaign))
                            ? activeCampaign
                            : 'all',
                        isExpanded: true,
                        dropdownColor: AppColors.cardBg,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted, size: 18),
                        style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                        items: [
                          DropdownMenuItem<String>(
                            value: 'all',
                            child: Text('leads.all_campaigns'.tr, overflow: TextOverflow.ellipsis),
                          ),
                          ...campaignOpts.map(
                            (c) => DropdownMenuItem<String>(
                              value: c.id,
                              child: Text(c.title, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.setCampaignFilter(val);
                        },
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(
                          label: 'leads.all'.tr,
                          active: activeContact == 'all',
                          onTap: () => controller.setContactFilter('all'),
                        ),
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          label: 'leads.with_email'.tr,
                          active: activeContact == 'email',
                          onTap: () => controller.setContactFilter('email'),
                        ),
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          label: 'leads.with_message'.tr,
                          active: activeContact == 'message',
                          onTap: () => controller.setContactFilter('message'),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              Container(
                height: 38,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: activeSort,
                    dropdownColor: AppColors.cardBg,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted, size: 17),
                    style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                    items: [
                      DropdownMenuItem(value: 'newest', child: Text('leads.newest'.tr)),
                      DropdownMenuItem(value: 'oldest', child: Text('leads.oldest'.tr)),
                    ],
                    onChanged: (val) {
                      if (val != null) controller.setSortOrder(val);
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildViewModeButton({
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF2563EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 17, color: active ? Colors.white : AppColors.textMuted),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF3B82F6).withValues(alpha: 0.2) : AppColors.cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? const Color(0xFF3B82F6) : AppColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? const Color(0xFF93C5FD) : AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: active ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildMainListSection() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
            ),
          ),
        );
      }

      if (controller.hasError.value) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.4)),
          ),
          child: Column(
            children: [
              const Icon(Icons.error_outline_rounded, color: Color(0xFFF87171), size: 32),
              const SizedBox(height: 10),
              Text(
                'leads.error'.tr,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              if (controller.errorMessage.value.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  controller.errorMessage.value,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () => controller.fetchCurrentView(),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text('retry_btn'.tr),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        );
      }

      if (!controller.isDetailLevel) {
        final rows = controller.summaryRows;
        if (rows.isEmpty) {
          final isFiltered =
              controller.activeSearchQuery.value.isNotEmpty || controller.campaignFilter.value != 'all';
          return _buildEmptyCard(
            icon: Icons.qr_code_2_rounded,
            title: isFiltered ? 'leads.no_matches'.tr : 'leads.no_scans'.tr,
            subtitle: isFiltered ? 'leads.search_hint'.tr : 'leads.empty_hint'.tr,
          );
        }
        return controller.viewMode.value == 'table'
            ? _buildSummaryTable(rows)
            : Column(children: rows.map(_buildSummaryCard).toList());
      }

      final items = controller.leads;
      if (items.isEmpty) {
        final isFiltered =
            controller.activeSearchQuery.value.isNotEmpty || controller.contactFilter.value != 'all';
        return _buildEmptyCard(
          icon: Icons.contact_mail_outlined,
          title: isFiltered ? 'leads.no_matches'.tr : 'leads.no_contacts'.tr,
          subtitle: isFiltered ? 'leads.search_hint'.tr : 'leads.empty_hint'.tr,
        );
      }
      return controller.viewMode.value == 'table'
          ? _buildLeadsTable(items)
          : Column(children: items.map(_buildLeadCard).toList());
    });
  }

  Widget _buildEmptyCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textMuted, size: 38),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(GovLeadSummaryRow row) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: row.campaignId.isNotEmpty
                      ? () => controller.openCampaignDetails(row.campaignId)
                      : null,
                  child: Text(
                    row.campaignTitle,
                    style: TextStyle(
                      color: row.campaignId.isNotEmpty ? const Color(0xFF60A5FA) : Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (row.campaignCode != null && row.campaignCode!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    row.campaignCode!,
                    style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 10.5, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${'leads.advertisement'.tr}: ${row.advertisementName}',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildSmallStat('${'leads.scans'.tr}: ${row.scanCount}', const Color(0xFF60A5FA)),
              const SizedBox(width: 8),
              _buildSmallStat('${'leads.enquiries'.tr}: ${row.leadCount}', const Color(0xFF34D399)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${'leads.last_scan'.tr}: ${controller.formatDate(row.lastScanAt, row.lastScanAtRaw)}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => controller.openSummary(row),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                ),
                child: Text(
                  'leads.view_details'.tr,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTable(List<GovLeadSummaryRow> rows) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.black26),
          dataRowMinHeight: 52,
          dataRowMaxHeight: 68,
          columnSpacing: 18,
          columns: [
            DataColumn(label: Text('leads.campaign'.tr, style: _thStyle)),
            DataColumn(label: Text('leads.advertisement'.tr, style: _thStyle)),
            DataColumn(label: Text('leads.scans'.tr, style: _thStyle), numeric: true),
            DataColumn(label: Text('leads.enquiries'.tr, style: _thStyle), numeric: true),
            DataColumn(label: Text('leads.last_scan'.tr, style: _thStyle)),
            DataColumn(label: Text('leads.actions'.tr, style: _thStyle)),
          ],
          rows: rows
              .map(
                (r) => DataRow(cells: [
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: InkWell(
                        onTap: r.campaignId.isNotEmpty
                            ? () => controller.openCampaignDetails(r.campaignId)
                            : null,
                        child: Text(
                          r.campaignTitle,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 150),
                      child: Text(r.advertisementName, overflow: TextOverflow.ellipsis, style: _tdStyle),
                    ),
                  ),
                  DataCell(Text('${r.scanCount}', style: _tdStyle)),
                  DataCell(Text('${r.leadCount}', style: _tdStyle)),
                  DataCell(Text(controller.formatDate(r.lastScanAt, r.lastScanAtRaw), style: _tdMutedStyle)),
                  DataCell(
                    TextButton(
                      onPressed: () => controller.openSummary(r),
                      child: Text('leads.view_details'.tr, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ]),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _buildLeadCard(GovLeadModel lead) {
    final statusColor = lead.contacted ? const Color(0xFF34D399) : const Color(0xFFFBBF24);
    final campaignText = lead.campaignTitle ?? controller.selectedSummary.value?.campaignTitle ?? '—';
    final adText = lead.advertisementName ?? controller.selectedSummary.value?.advertisementName ?? '—';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  lead.name.isNotEmpty ? lead.name : '—',
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                ),
                child: Text(
                  lead.contacted ? 'leads.contacted'.tr : 'leads.not_contacted'.tr,
                  style: TextStyle(color: statusColor, fontSize: 10.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (lead.phone.isNotEmpty)
            InkWell(
              onTap: () => controller.copyText(lead.phone, 'phone_number_label'.tr),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    const Icon(Icons.phone_outlined, color: Color(0xFF34D399), size: 15),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(lead.phone, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
                    ),
                    const Icon(Icons.copy_rounded, color: AppColors.textMuted, size: 14),
                  ],
                ),
              ),
            ),
          if (lead.email != null && lead.email!.isNotEmpty)
            InkWell(
              onTap: () => controller.copyText(lead.email!, 'email_address_label'.tr),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    const Icon(Icons.email_outlined, color: Color(0xFF60A5FA), size: 15),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(lead.email!, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ),
                    const Icon(Icons.copy_rounded, color: AppColors.textMuted, size: 14),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            '${'leads.campaign'.tr}: $campaignText',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
          ),
          const SizedBox(height: 2),
          Text(
            '${'leads.advertisement'.tr}: $adText',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
          ),
          if (lead.message != null && lead.message!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Text(
                lead.message!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.35),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  controller.formatDate(lead.createdAt, lead.createdAtRaw),
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => controller.openLeadDetails(lead),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                ),
                child: Text(
                  'leads.view_details'.tr,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeadsTable(List<GovLeadModel> items) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(Colors.black26),
          dataRowMinHeight: 54,
          dataRowMaxHeight: 72,
          columnSpacing: 18,
          columns: [
            DataColumn(label: Text('leads.contact_name'.tr, style: _thStyle)),
            DataColumn(label: Text('leads.contact_details'.tr, style: _thStyle)),
            DataColumn(label: Text('leads.status'.tr, style: _thStyle)),
            DataColumn(label: Text('leads.advertisement'.tr, style: _thStyle)),
            DataColumn(label: Text('leads.received'.tr, style: _thStyle)),
            DataColumn(label: Text('leads.actions'.tr, style: _thStyle)),
          ],
          rows: items.map((l) {
            final statusColor = l.contacted ? const Color(0xFF34D399) : const Color(0xFFFBBF24);
            return DataRow(cells: [
              DataCell(Text(l.name.isNotEmpty ? l.name : '—', style: _tdStyle)),
              DataCell(
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.phone.isNotEmpty ? l.phone : '—', style: _tdStyle),
                    if (l.email != null && l.email!.isNotEmpty)
                      Text(l.email!, style: _tdMutedStyle),
                  ],
                ),
              ),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l.contacted ? 'leads.contacted'.tr : 'leads.not_contacted'.tr,
                    style: TextStyle(color: statusColor, fontSize: 10.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              DataCell(
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    l.advertisementName ?? controller.selectedSummary.value?.advertisementName ?? '—',
                    overflow: TextOverflow.ellipsis,
                    style: _tdStyle,
                  ),
                ),
              ),
              DataCell(Text(controller.formatDate(l.createdAt, l.createdAtRaw), style: _tdMutedStyle)),
              DataCell(
                TextButton(
                  onPressed: () => controller.openLeadDetails(l),
                  child: Text('leads.view_details'.tr, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                ),
              ),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPaginationSection() {
    return Obx(() {
      final total = controller.totalItems.value;
      final page = controller.currentPage.value;
      final totalP = controller.totalPages.value;
      final size = controller.pageSize.value;

      if (total == 0) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '${'gov_reports.page'.tr} $page ${'gov_reports.of'.tr} $totalP ($total ${'items_suffix'.tr})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: size,
                      dropdownColor: AppColors.cardBg,
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                      items: GovLeadsController.pageSizeOptions
                          .map((s) => DropdownMenuItem<int>(value: s, child: Text('$s')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) controller.setPageSize(v);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 22),
                  onPressed: page > 1 ? () => controller.goToPage(page - 1) : null,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 22),
                  onPressed: page < totalP ? () => controller.goToPage(page + 1) : null,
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

  static const TextStyle _thStyle = TextStyle(
    color: AppColors.textMuted,
    fontSize: 11,
    fontWeight: FontWeight.bold,
  );
  static const TextStyle _tdStyle = TextStyle(
    color: Colors.white,
    fontSize: 12,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle _tdMutedStyle = TextStyle(
    color: AppColors.textMuted,
    fontSize: 11,
  );
}
