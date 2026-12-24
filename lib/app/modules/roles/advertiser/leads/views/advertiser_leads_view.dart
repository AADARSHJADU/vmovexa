import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/data/models/campaign_model.dart';
import 'package:vmovexa/app/widgets/custom_back_button.dart';
import '../../utils/advertiser_palette.dart';
import '../controllers/advertiser_leads_controller.dart';

class AdvertiserLeadsView extends GetView<AdvertiserLeadsController> {
  const AdvertiserLeadsView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.adv;
    return Scaffold(
      backgroundColor: p.bg,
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
                      'leads.title'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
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
                                  color: Color(0xFF8B5CF6),
                                ),
                              )
                            : Icon(Icons.refresh_rounded, color: p.iconPrimary, size: 22),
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
                color: const Color(0xFF8B5CF6),
                backgroundColor: p.cardBg,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderBanner(),
                      const SizedBox(height: 12),
                      _buildDemoNoticeBanner(),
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
    );
  }

  Widget _buildHeaderBanner() {
    final p = Get.context!.adv;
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
            '${'advertiser'.tr} / ${'leads.title'.tr}',
            style: TextStyle(
              color: p.textMuted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'leads.title'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'leads.summary_subtitle'.tr,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 12),
          Obx(() {
            final demo = controller.isDemoMode.value;
            return Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton.icon(
                onPressed: controller.toggleDemoMode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: demo ? p.btnMutedBg : const Color(0xFF2563EB),
                  foregroundColor: demo ? p.textPrimary : Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: Icon(
                  demo ? Icons.verified_outlined : Icons.preview_rounded,
                  size: 16,
                ),
                label: Text(
                  demo ? 'leads.show_actual'.tr : 'leads.show_sample'.tr,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDemoNoticeBanner() {
    return Obx(() {
      if (!controller.isDemoMode.value) return const SizedBox.shrink();
      final p = Get.context!.adv;
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: p.amberPillBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, color: p.amberText, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'leads.sample_notice'.tr,
                  style: TextStyle(
                    color: p.amberText,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildTopContextOrSummaryKpis() {
    return Obx(() {
      final p = Get.context!.adv;
      final selected = controller.selectedSummary.value;
      if (selected != null) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.35)),
            boxShadow: p.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: controller.backToSummary,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: p.fieldBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.cardBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back_rounded, color: p.iconPrimary, size: 15),
                      const SizedBox(width: 6),
                      Text(
                        'leads.back_to_campaigns'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${selected.campaignTitle} · ${selected.advertisementName}',
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${'leads.campaign_scans'.tr}: ${selected.scanCount} · ${'leads.enquiries'.tr}: ${selected.leadCount}',
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        );
      }

      // Level 1: Campaign QR scans & Enquiries KPI cards
      return Row(
        children: [
          Expanded(
            child: _buildSummaryMetricCard(
              label: 'leads.campaign_scans'.tr,
              value: '${controller.summaryScanCount.value}',
              icon: Icons.qr_code_scanner_rounded,
              accent: p.blueText,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildSummaryMetricCard(
              label: 'leads.enquiries'.tr,
              value: '${controller.summaryLeadCount.value}',
              icon: Icons.contact_mail_outlined,
              accent: p.violetText,
            ),
          ),
        ],
      );
    });
  }

  Widget _buildSummaryMetricCard({
    required String label,
    required String value,
    required IconData icon,
    required Color accent,
  }) {
    final p = Get.context!.adv;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1.1),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(icon, color: accent, size: 17),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsSection() {
    final p = Get.context!.adv;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder, width: 1),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        children: [
          Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: p.fieldBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.cardBorder),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: p.textMuted, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Obx(() {
                    final hint = controller.isDetailLevel
                        ? 'leads.search_contacts'.tr
                        : 'leads.search_campaigns'.tr;
                    return TextField(
                      controller: controller.searchController,
                      style: TextStyle(color: p.textPrimary, fontSize: 12),
                      decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: TextStyle(color: p.textMuted, fontSize: 11),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    );
                  }),
                ),
                Obx(() {
                  if (controller.searchText.value.isNotEmpty) {
                    return GestureDetector(
                      onTap: controller.clearSearch,
                      child: Icon(Icons.close_rounded, color: p.textMuted, size: 16),
                    );
                  }
                  return const SizedBox.shrink();
                }),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Level 1: Campaign filter; Level 2: Contact filter
              Expanded(
                child: Obx(() {
                  if (!controller.isDetailLevel) {
                    final opts = controller.campaignOptions;
                    final currentVal = opts.any((c) => c.id == controller.campaignFilter.value)
                        ? controller.campaignFilter.value
                        : 'all';
                    return _buildDropdownBox(
                      value: currentVal,
                      onChanged: (v) {
                        if (v != null) controller.setCampaignFilter(v);
                      },
                      items: [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text('leads.all_campaigns'.tr, overflow: TextOverflow.ellipsis),
                        ),
                        ...opts.map((c) {
                          final label = c.code != null ? '${c.title} (${c.code})' : c.title;
                          return DropdownMenuItem(
                            value: c.id,
                            child: Text(label, overflow: TextOverflow.ellipsis),
                          );
                        }),
                      ],
                    );
                  }

                  return _buildDropdownBox(
                    value: controller.contactFilter.value,
                    onChanged: (v) {
                      if (v != null) controller.setContactFilter(v);
                    },
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text('leads.all'.tr, overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'email',
                        child: Text('leads.with_email'.tr, overflow: TextOverflow.ellipsis),
                      ),
                      DropdownMenuItem(
                        value: 'message',
                        child: Text('leads.with_message'.tr, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  );
                }),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Obx(() => _buildDropdownBox(
                      value: controller.sortOrder.value,
                      onChanged: (v) {
                        if (v != null) controller.setSortOrder(v);
                      },
                      items: [
                        DropdownMenuItem(
                          value: 'newest',
                          child: Text('leads.newest'.tr, overflow: TextOverflow.ellipsis),
                        ),
                        DropdownMenuItem(
                          value: 'oldest',
                          child: Text('leads.oldest'.tr, overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    )),
              ),
              const SizedBox(width: 8),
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
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: vm == 'card' ? const Color(0xFF8B5CF6) : Colors.transparent,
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
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: vm == 'table' ? const Color(0xFF8B5CF6) : Colors.transparent,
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
        ],
      ),
    );
  }

  Widget _buildDropdownBox({
    required String value,
    required ValueChanged<String?> onChanged,
    required List<DropdownMenuItem<String>> items,
  }) {
    final p = Get.context!.adv;
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: p.dialogBg,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.textMuted, size: 18),
          style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildMainListSection() {
    final p = Get.context!.adv;
    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 1.2),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Obx(() {
              final detail = controller.isDetailLevel;
              return Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          detail ? 'leads.submitted_contacts'.tr : 'leads.campaign_list'.tr,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          detail ? 'leads.list_description'.tr : 'leads.scans_by_ad'.tr,
                          style: TextStyle(
                            color: p.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: p.violetPillBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      '${controller.totalItems.value}',
                      style: TextStyle(
                        color: p.violetText,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          Container(height: 1, color: p.cardBorder),
          Obx(() {
            if (controller.isLoading.value) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 42),
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B5CF6)),
                  ),
                ),
              );
            }

            if (controller.hasError.value) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.error_outline_rounded, color: p.redText, size: 32),
                      const SizedBox(height: 10),
                      Text(
                        'leads.error'.tr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: p.redText,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (controller.errorMessage.value.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: p.textMuted, fontSize: 11),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () => controller.fetchCurrentView(),
                        icon: const Icon(Icons.refresh_rounded, color: Color(0xFF8B5CF6), size: 16),
                        label: Text(
                          'retry_btn'.tr,
                          style: TextStyle(
                            color: p.violetText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (!controller.isDetailLevel) {
              final rows = controller.summaryRows;
              if (rows.isEmpty) {
                return _buildEmptyState(
                  title: 'leads.no_scans'.tr,
                  subtitle: 'leads.empty_hint'.tr,
                );
              }
              if (controller.viewMode.value == 'table') {
                return _buildSummaryTable(rows);
              }
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: rows.map((row) => _buildSummaryCard(row)).toList(),
                ),
              );
            }

            final items = controller.leads;
            if (items.isEmpty) {
              final hasQuery = controller.activeSearchQuery.value.isNotEmpty ||
                  controller.contactFilter.value != 'all';
              return _buildEmptyState(
                title: hasQuery ? 'leads.no_matches'.tr : 'leads.no_contacts'.tr,
                subtitle: hasQuery ? 'leads.search_hint'.tr : 'leads.empty_hint'.tr,
              );
            }

            if (controller.viewMode.value == 'table') {
              return _buildLeadsTable(items);
            }
            return Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: items.map((lead) => _buildLeadCard(lead)).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyState({required String title, required String subtitle}) {
    final p = Get.context!.adv;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: p.cardBorder),
              ),
              child: Icon(Icons.contact_mail_outlined, color: p.textMuted, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textSecondary, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // LEVEL 1: Campaign & Advertisement Scan Summary
  // ==========================================================

  Widget _buildSummaryCard(CampaignLeadSummaryRow row) {
    final p = Get.context!.adv;
    return InkWell(
      onTap: () => controller.openSummary(row),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.fieldBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.campaignTitle,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (row.campaignCode != null && row.campaignCode!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          row.campaignCode!,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 10.5,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'leads.actions'.tr,
                  color: p.dialogBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: p.cardBorder),
                  ),
                  icon: Icon(Icons.more_vert_rounded, color: p.iconSecondary, size: 20),
                  onSelected: (value) {
                    if (value == 'details') controller.openSummary(row);
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem<String>(
                      value: 'details',
                      child: Row(
                        children: [
                          Icon(Icons.visibility_outlined, color: p.blueText, size: 17),
                          const SizedBox(width: 8),
                          Text(
                            'leads.view_details'.tr,
                            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${'leads.advertisement'.tr}: ${row.advertisementName}',
              style: TextStyle(color: p.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _buildStatPill('${'leads.campaign_scans'.tr}: ${row.campaignScanCount}', p.blueText),
                _buildStatPill('${'leads.scans'.tr}: ${row.scanCount}', p.blueText),
                _buildStatPill('${'leads.enquiries'.tr}: ${row.leadCount}', p.violetText),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${'leads.last_scan'.tr}: ${controller.formatDate(row.lastScanAt, row.lastScanAtRaw)}',
                  style: TextStyle(color: p.textMuted, fontSize: 10.5),
                ),
                Text(
                  'leads.view_details'.tr,
                  style: TextStyle(
                    color: p.violetText,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSummaryTable(List<CampaignLeadSummaryRow> rows) {
    final p = Get.context!.adv;
    final thStyle = _thStyle(p);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(p.fieldBg),
        dataRowMinHeight: 56,
        dataRowMaxHeight: 80,
        columnSpacing: 18,
        columns: [
          DataColumn(label: Text('leads.campaign'.tr, style: thStyle)),
          DataColumn(label: Text('leads.advertisement'.tr, style: thStyle)),
          DataColumn(label: Text('leads.scans'.tr, style: thStyle)),
          DataColumn(label: Text('leads.enquiries'.tr, style: thStyle)),
          DataColumn(label: Text('leads.last_scan'.tr, style: thStyle)),
          DataColumn(label: Text('leads.actions'.tr, style: thStyle)),
        ],
        rows: rows.map((row) {
          return DataRow(
            cells: [
              DataCell(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    row.campaignTitle,
                    style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  if (row.campaignCode != null && row.campaignCode!.isNotEmpty)
                    Text(
                      row.campaignCode!,
                      style: TextStyle(color: p.textMuted, fontSize: 10, fontFamily: 'monospace'),
                    ),
                ],
              )),
              DataCell(Text(
                row.advertisementName,
                style: TextStyle(color: p.textSecondary, fontSize: 11.5),
              )),
              DataCell(Text(
                '${row.scanCount}',
                style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
              )),
              DataCell(Text(
                '${row.leadCount}',
                style: TextStyle(color: p.violetText, fontSize: 12, fontWeight: FontWeight.bold),
              )),
              DataCell(Text(
                controller.formatDate(row.lastScanAt, row.lastScanAtRaw),
                style: TextStyle(color: p.textSecondary, fontSize: 11),
              )),
              DataCell(
                TextButton(
                  onPressed: () => controller.openSummary(row),
                  child: Text(
                    'leads.view_details'.tr,
                    style: TextStyle(color: p.blueText, fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ==========================================================
  // LEVEL 2: Submitted Enquiries for selected Campaign/Ad
  // ==========================================================

  Widget _buildLeadCard(CampaignLeadModel lead) {
    final p = Get.context!.adv;
    return InkWell(
      onTap: () => controller.openLeadDetails(lead),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.fieldBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lead.name.isNotEmpty ? lead.name : '—',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '#${lead.id} · ${controller.formatDate(lead.createdAt, lead.createdAtRaw)}',
                        style: TextStyle(color: p.textMuted, fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildContactedBadge(lead.contacted),
                PopupMenuButton<String>(
                  tooltip: 'leads.actions'.tr,
                  color: p.dialogBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: p.cardBorder),
                  ),
                  icon: Icon(Icons.more_vert_rounded, color: p.iconSecondary, size: 20),
                  onSelected: (value) {
                    if (value == 'view_contact') controller.openLeadDetails(lead);
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem<String>(
                      value: 'view_contact',
                      child: Row(
                        children: [
                          Icon(Icons.person_search_rounded, color: p.blueText, size: 17),
                          const SizedBox(width: 8),
                          Text(
                            'leads.view_contact'.tr,
                            style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'leads.contact_details'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 10),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                InkWell(
                  onTap: lead.phone.isNotEmpty
                      ? () => controller.copyText(lead.phone, 'phone_number_label'.tr)
                      : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: p.cardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: p.cardBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone_outlined, color: p.greenText, size: 13),
                        const SizedBox(width: 5),
                        Text(
                          lead.phone.isNotEmpty ? lead.phone : '—',
                          style: TextStyle(color: p.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                if (lead.email != null && lead.email!.isNotEmpty)
                  InkWell(
                    onTap: () => controller.copyText(lead.email!, 'email_address_label'.tr),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: p.cardBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: p.cardBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.email_outlined, color: p.blueText, size: 13),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              lead.email!,
                              style: TextStyle(color: p.textSecondary, fontSize: 11.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'leads.message'.tr,
              style: TextStyle(color: p.textMuted, fontSize: 10),
            ),
            const SizedBox(height: 3),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: p.cardBorder),
              ),
              child: Text(
                lead.message ?? '—',
                style: TextStyle(color: p.textSecondary, fontSize: 11.5, height: 1.35),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${'leads.view_contact'.tr} →',
                style: TextStyle(
                  color: p.violetText,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactedBadge(bool contacted) {
    final p = Get.context!.adv;
    final color = contacted ? p.greenText : p.amberText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: contacted ? p.greenPillBg : p.amberPillBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        contacted ? 'leads.contacted'.tr : 'leads.not_contacted'.tr,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildLeadsTable(List<CampaignLeadModel> items) {
    final p = Get.context!.adv;
    final thStyle = _thStyle(p);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(p.fieldBg),
        dataRowMinHeight: 56,
        dataRowMaxHeight: 84,
        columnSpacing: 18,
        columns: [
          DataColumn(label: Text('leads.contact_name'.tr, style: thStyle)),
          DataColumn(label: Text('leads.contact_details'.tr, style: thStyle)),
          DataColumn(label: Text('leads.message'.tr, style: thStyle)),
          DataColumn(label: Text('leads.received'.tr, style: thStyle)),
          DataColumn(label: Text('leads.status'.tr, style: thStyle)),
          DataColumn(label: Text('leads.actions'.tr, style: thStyle)),
        ],
        rows: items.map((lead) {
          return DataRow(
            cells: [
              DataCell(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    lead.name.isNotEmpty ? lead.name : '—',
                    style: TextStyle(color: p.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '#${lead.id}',
                    style: TextStyle(color: p.textMuted, fontSize: 10, fontFamily: 'monospace'),
                  ),
                ],
              )),
              DataCell(Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    lead.phone.isNotEmpty ? lead.phone : '—',
                    style: TextStyle(color: p.textPrimary, fontSize: 11.5),
                  ),
                  if (lead.email != null && lead.email!.isNotEmpty)
                    Text(
                      lead.email!,
                      style: TextStyle(color: p.textMuted, fontSize: 10.5),
                    ),
                ],
              )),
              DataCell(ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: Text(
                  lead.message ?? '—',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textSecondary, fontSize: 11),
                ),
              )),
              DataCell(Text(
                controller.formatDate(lead.createdAt, lead.createdAtRaw),
                style: TextStyle(color: p.textSecondary, fontSize: 11),
              )),
              DataCell(_buildContactedBadge(lead.contacted)),
              DataCell(
                TextButton(
                  onPressed: () => controller.openLeadDetails(lead),
                  child: Text(
                    'leads.view_contact'.tr,
                    style: TextStyle(color: p.blueText, fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  TextStyle _thStyle(AdvertiserPalette p) => TextStyle(
        color: p.textMuted,
        fontSize: 10.5,
        fontWeight: FontWeight.w800,
      );

  Widget _buildPaginationSection() {
    return Obx(() {
      if (controller.isLoading.value || controller.hasError.value) {
        return const SizedBox.shrink();
      }
      final p = Get.context!.adv;
      final total = controller.totalItems.value;
      final totalP = controller.totalPages.value;
      final currentP = controller.currentPage.value;
      final size = controller.pageSize.value;

      if (total == 0) return const SizedBox.shrink();

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: p.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.cardBorder, width: 1),
          boxShadow: p.cardShadows,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${'gov_reports.page'.tr} $currentP ${'gov_reports.of'.tr} $totalP ($total ${'items_suffix'.tr})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: p.fieldBg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: p.cardBorder),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: size,
                  dropdownColor: p.dialogBg,
                  icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.textMuted, size: 16),
                  style: TextStyle(color: p.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                  items: AdvertiserLeadsController.pageSizeOptions
                      .map((s) => DropdownMenuItem(value: s, child: Text('$s')))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) controller.setPageSize(v);
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.chevron_left_rounded, color: p.iconPrimary, size: 22),
              onPressed: currentP > 1 ? () => controller.goToPage(currentP - 1) : null,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 12),
            IconButton(
              icon: Icon(Icons.chevron_right_rounded, color: p.iconPrimary, size: 22),
              onPressed: currentP < totalP ? () => controller.goToPage(currentP + 1) : null,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      );
    });
  }
}
