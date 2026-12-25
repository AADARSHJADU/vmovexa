import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/routes/app_routes.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/finance_palette.dart';
import '../controller/revenue_reporting_controller.dart';
import '../model/report_models.dart';

class RevenueReportingView extends GetView<RevenueReportingController> {
  const RevenueReportingView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    final currencyFormatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value &&
              controller.archiveReports.isEmpty &&
              controller.liveInvoices.isEmpty) {
            return Center(
              child: CircularProgressIndicator(color: p.blue),
            );
          }

          return Column(
            children: [
              _buildTopHeader(p),
              Expanded(
                child: RefreshIndicator(
                  color: p.blue,
                  backgroundColor: p.cardBg,
                  onRefresh: controller.onRefresh,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. LIVE PERIOD FINANCIAL KPI STRIP (4 BOXES)
                        _build4LiveKpiCards(p, currencyFormatter),
                        const SizedBox(height: 16),

                        // 2. SIMPLE GENERATION & FILTER STUDIO (Filter By Period + Category + Compile CSV)
                        _buildFilterStudioCard(context, p),
                        const SizedBox(height: 20),

                        // 3. WORKSPACE TABS & REGISTRY (Live Revenue Ledger | Compiled Reports)
                        _buildWorkspaceTabsAndRegistry(p, currencyFormatter),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // ==========================================
  // TOP APP BAR
  // ==========================================
  Widget _buildTopHeader(FinPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        border: Border(bottom: BorderSide(color: p.borderSubtle, width: 1)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: p.iconPrimary,
              size: 20,
            ),
            style: IconButton.styleFrom(
              backgroundColor: p.elevatedBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(8),
              minimumSize: const Size(36, 36),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'financial_reports_and_ledgers'.tr,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'financial_reports_sub'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 10.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: controller.onRefresh,
            icon: Icon(
              Icons.refresh_rounded,
              color: p.iconSecondary,
              size: 18,
            ),
            style: IconButton.styleFrom(
              backgroundColor: p.elevatedBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              minimumSize: const Size(36, 36),
            ),
            tooltip: 'refresh'.tr,
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: () => Get.toNamed(Routes.GST_MANAGEMENT),
            style: TextButton.styleFrom(
              backgroundColor: p.elevatedBg,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              minimumSize: Size.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              '${'gst'.tr} →',
              style: TextStyle(
                color: p.blueSoftText,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION 1: 4 LIVE KPI CARDS (Matching Admin Panel)
  // ==========================================
  Widget _build4LiveKpiCards(FinPalette p, NumberFormat currencyFormatter) {
    return Obx(() {
      final isLoading = controller.summaryLoading.value;

      String realizedSub = 'settled_and_realized'.tr;
      if (controller.selectedReportType.value == 'subscription_revenue') {
        realizedSub =
            '${controller.activeSubs.value} ${'active_subscriptions'.tr}';
      } else if (controller.selectedReportType.value == 'revenue_summary') {
        realizedSub =
            '${'fin_subs_short'.tr} ${currencyFormatter.format(controller.subRevenue.value)} · ${'fin_ads_short'.tr} ${currencyFormatter.format(controller.campaignRevenue.value)} · ${'fin_gov_short'.tr} ${currencyFormatter.format(controller.governmentRevenue.value)}';
      }

      final gstBreakdownSub =
          'CGST ${currencyFormatter.format(controller.cgstTotal.value)} · SGST ${currencyFormatter.format(controller.sgstTotal.value)} · IGST ${currencyFormatter.format(controller.igstTotal.value)} | ${'cess_short'.tr} ${currencyFormatter.format(controller.cessTotal.value)} · ${'other_short'.tr} ${currencyFormatter.format(controller.otherStatutoryTaxTotal.value)}';

      return GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.35,
        children: [
          // 1. GROSS INVOICED
          _buildKpiCard(
            p: p,
            icon: Icons.receipt_long_rounded,
            iconColor: p.indigoSoftText,
            borderColor: p.indigo.withValues(alpha: 0.35),
            label: 'gross_invoiced'.tr.toUpperCase(),
            value: isLoading
                ? '...'
                : currencyFormatter.format(controller.totalBilled.value),
            sub: '${controller.invoiceCount.value} ${'invoices_in_period'.tr}',
          ),
          // 2. REALIZED COLLECTIONS
          _buildKpiCard(
            p: p,
            icon: Icons.payments_rounded,
            iconColor: p.greenText,
            borderColor: p.green.withValues(alpha: 0.35),
            label: 'realized_collections'.tr.toUpperCase(),
            value: isLoading
                ? '...'
                : currencyFormatter.format(controller.totalRevenue.value),
            sub: realizedSub,
          ),
          // 3. TOTAL GST ACCRUED
          _buildKpiCard(
            p: p,
            icon: Icons.account_balance_rounded,
            iconColor: p.amberText,
            borderColor: p.amber.withValues(alpha: 0.35),
            label: 'total_gst_accrued'.tr.toUpperCase(),
            value: isLoading
                ? '...'
                : currencyFormatter.format(controller.taxTotal.value),
            sub: gstBreakdownSub,
          ),
          // 4. OUTSTANDING RECEIVABLES
          _buildKpiCard(
            p: p,
            icon: Icons.warning_amber_rounded,
            iconColor: p.redText,
            borderColor: p.red.withValues(alpha: 0.35),
            label: 'outstanding_receivables'.tr.toUpperCase(),
            value: isLoading
                ? '...'
                : currencyFormatter.format(controller.pendingDues.value),
            sub: 'unpaid_balance'.tr,
          ),
        ],
      );
    });
  }

  Widget _buildKpiCard({
    required FinPalette p,
    required IconData icon,
    required Color iconColor,
    required Color borderColor,
    required String label,
    required String value,
    required String sub,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 14),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                fontFamily: 'monospace',
              ),
              maxLines: 1,
            ),
          ),
          Text(
            sub,
            style: TextStyle(color: p.textFaint, fontSize: 9.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION 2: FILTER BY PERIOD & COMPILE STUDIO
  // ==========================================
  Widget _buildFilterStudioCard(BuildContext context, FinPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter By Period Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: p.blueSoftText,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'filter_by_period'.tr.toUpperCase(),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      'select_reporting_period_desc'.tr,
                      style: TextStyle(
                        color: p.textFaint,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 5 Period Presets (Matching Admin Panel)
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildPresetChip(p, 'preset_this_month'.tr, 'this_month'),
              _buildPresetChip(p, 'preset_last_30'.tr, 'last_30'),
              _buildPresetChip(p, 'preset_this_quarter'.tr, 'this_quarter'),
              _buildPresetChip(p, 'preset_this_year'.tr, 'this_year'),
              _buildPresetChip(p, 'preset_all_time'.tr, 'all'),
            ],
          ),
          const SizedBox(height: 14),

          // From & To Date selectors
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => controller.pickCustomDateRange(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.cardInnerBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.inputBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'from_date'.tr.toUpperCase(),
                          style: TextStyle(
                            color: p.textFaint,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Obx(
                          () => Text(
                            controller.startDate.value,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () => controller.pickCustomDateRange(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: p.cardInnerBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.inputBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'to_date'.tr.toUpperCase(),
                          style: TextStyle(
                            color: p.textFaint,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Obx(
                          () => Text(
                            controller.endDate.value,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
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
          const SizedBox(height: 12),

          // Report Category Dropdown
          Text(
            'report_category'.tr,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            decoration: BoxDecoration(
              color: p.cardInnerBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.inputBorder),
            ),
            child: Obx(
              () => DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: controller.selectedReportType.value,
                  dropdownColor: p.cardBg,
                  isExpanded: true,
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: p.iconSecondary,
                  ),
                  items: controller.reportTypes.map((rt) {
                    return DropdownMenuItem<String>(
                      value: rt.id,
                      child: Row(
                        children: [
                          Icon(rt.icon, size: 16, color: rt.color),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              rt.labelKey.tr,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      controller.selectedReportType.value = val;
                      controller.loadReportSummary();
                    }
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Compile & Export CSV Button (Gradient)
          Obx(
            () => Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.gradientPink.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: controller.isGenerating.value
                    ? null
                    : () => controller.onGenerateReport(),
                icon: controller.isGenerating.value
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.download_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                label: Text(
                  controller.isGenerating.value
                      ? 'compiling_report'.tr
                      : 'compile_export_csv'.tr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetChip(FinPalette p, String label, String id) {
    return Obx(() {
      final isSelected = controller.activePreset.value == id;
      return InkWell(
        onTap: () => controller.applyPreset(id),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            gradient: isSelected ? AppTheme.primaryGradient : null,
            color: isSelected ? null : p.elevatedBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? Colors.transparent : p.borderSubtle,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppTheme.gradientPink.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : p.textSecondary,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      );
    });
  }

  // ==========================================
  // SECTION 3: WORKSPACE TABS & REGISTRY
  // ==========================================
  Widget _buildWorkspaceTabsAndRegistry(FinPalette p, NumberFormat currencyFormatter) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 2 Switcher Tabs (Live Revenue Ledger | Compiled Reports)
          Obx(() {
            final isLedger = controller.activeTab.value == 'ledger';
            final liveCount = controller.liveInvoices.length;
            final archiveCount = controller.archiveTotalItems.value > 0
                ? controller.archiveTotalItems.value
                : controller.archiveReports.length;

            return Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: p.cardInnerBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.borderSubtle),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => controller.activeTab.value = 'ledger',
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          gradient: isLedger ? AppTheme.primaryGradient : null,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'live_revenue_ledger_tab'.tr,
                              style: TextStyle(
                                color: isLedger ? Colors.white : p.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: isLedger
                                    ? Colors.white.withValues(alpha: 0.25)
                                    : p.badgeNeutralBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$liveCount',
                                style: TextStyle(
                                  color: isLedger ? Colors.white : p.textBody,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: InkWell(
                      onTap: () => controller.activeTab.value = 'archive',
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          gradient: !isLedger ? AppTheme.primaryGradient : null,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'compiled_reports_tab'.tr,
                              style: TextStyle(
                                color: !isLedger
                                    ? Colors.white
                                    : p.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: !isLedger
                                    ? Colors.white.withValues(alpha: 0.25)
                                    : p.badgeNeutralBg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$archiveCount',
                                style: TextStyle(
                                  color: !isLedger ? Colors.white : p.textBody,
                                  fontSize: 10,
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
          const SizedBox(height: 8),

          // Workspace Tab Description
          Obx(
            () => Text(
              controller.activeTab.value == 'ledger'
                  ? 'live_ledger_desc'.tr
                  : 'compiled_archive_desc'.tr,
              style: TextStyle(color: p.textFaint, fontSize: 10.5),
            ),
          ),
          const SizedBox(height: 14),

          // TAB CONTENT
          Obx(() {
            if (controller.activeTab.value == 'ledger') {
              return _buildTab1LiveLedgerView(p, currencyFormatter);
            } else {
              return _buildTab2CompiledArchiveView(p, currencyFormatter);
            }
          }),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 1: LIVE REVENUE LEDGER
  // ==========================================
  Widget _buildTab1LiveLedgerView(FinPalette p, NumberFormat currencyFormatter) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Controls Row: Status Filter & Search
        Row(
          children: [
            // Status Dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              decoration: BoxDecoration(
                color: p.cardInnerBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.inputBorder),
              ),
              child: Obx(
                () => DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.ledgerStatusFilter.value,
                    dropdownColor: p.cardBg,
                    icon: Icon(
                      Icons.filter_list_rounded,
                      color: p.textMuted,
                      size: 16,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(
                          'all_statuses'.tr,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'paid',
                        child: Text(
                          'paid'.tr,
                          style: TextStyle(
                            color: p.greenText,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'issued',
                        child: Text(
                          'unpaid'.tr,
                          style: TextStyle(
                            color: p.amberText,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'overdue',
                        child: Text(
                          'overdue'.tr,
                          style: TextStyle(
                            color: p.redText,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'draft',
                        child: Text(
                          'draft'.tr,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        controller.ledgerStatusFilter.value = val;
                        controller.ledgerPage.value = 1;
                      }
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Search Input
            Expanded(
              child: TextField(
                controller: controller.ledgerSearchController,
                onChanged: (val) {
                  controller.ledgerSearch.value = val;
                  controller.ledgerPage.value = 1;
                },
                style: TextStyle(color: p.textPrimary, fontSize: 11.5),
                decoration: InputDecoration(
                  hintText: 'search_invoice_or_client'.tr,
                  hintStyle: TextStyle(
                    color: p.textFaint,
                    fontSize: 11,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: p.textFaint,
                    size: 16,
                  ),
                  filled: true,
                  fillColor: p.cardInnerBg,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: p.inputBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: p.inputBorder),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Live Invoices List
        Obx(() {
          if (controller.summaryLoading.value) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: CircularProgressIndicator(color: p.blue),
              ),
            );
          }

          final list = controller.pagedLiveInvoices;
          if (list.isEmpty) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 36),
              alignment: Alignment.center,
              child: Text(
                'no_live_records_found'.tr,
                style: TextStyle(color: p.textFaint, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            );
          }

          return Column(
            children: [
              ...list.map(
                (inv) => _buildLiveInvoiceCard(p, inv, currencyFormatter),
              ),
              const SizedBox(height: 10),
              _buildPaginationControls(
                p: p,
                currentPage: controller.ledgerPage.value,
                totalPages: controller.ledgerTotalPages,
                totalItems: controller.filteredLiveInvoices.length,
                onPrev: () {
                  if (controller.ledgerPage.value > 1) {
                    controller.ledgerPage.value--;
                  }
                },
                onNext: () {
                  if (controller.ledgerPage.value < controller.ledgerTotalPages) {
                    controller.ledgerPage.value++;
                  }
                },
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildLiveInvoiceCard(
    FinPalette p,
    LiveInvoiceItem inv,
    NumberFormat currencyFormatter,
  ) {
    Color statusColor = p.amberText;
    if (inv.status == 'paid') statusColor = p.greenText;
    if (inv.status == 'overdue') statusColor = p.redText;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardInnerBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: p.blueSoftText,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.customerName,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          inv.code,
                          style: TextStyle(
                            color: p.blueText,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        )
                      ],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      inv.formattedPayerType,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  inv.formattedStatusLabel.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: p.borderSubtle),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'category'.tr,
                      style: TextStyle(
                        color: p.textFaint,
                        fontSize: 10.5,
                      ),
                    ),
                    Text(
                      inv.formattedBillingStream,
                      style: TextStyle(
                        color: p.indigoText,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'issue_date'.tr,
                      style: TextStyle(
                        color: p.textFaint,
                        fontSize: 10.5,
                      ),
                    ),
                    Text(
                      inv.issuedAt.isEmpty ? '—' : inv.issuedAt,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'taxable_subtotal'.tr,
                      style: TextStyle(
                        color: p.textFaint,
                        fontSize: 10.5,
                      ),
                    ),
                    Text(
                      '${currencyFormatter.format(inv.subtotal)} + ${'gst'.tr} ${currencyFormatter.format(inv.taxAmount)}',
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 10,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                Divider(color: p.divider, height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'gross_total'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      currencyFormatter.format(inv.total),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 2: COMPILED REPORTS ARCHIVE
  // ==========================================
  Widget _buildTab2CompiledArchiveView(FinPalette p, NumberFormat currencyFormatter) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Controls Row: Category Filter & Newest/Oldest Sort
        Row(
          children: [
            // Category Filter Dropdown
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                decoration: BoxDecoration(
                  color: p.cardInnerBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.inputBorder),
                ),
                child: Obx(
                  () => DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: controller.selectedCategoryFilter.value,
                      dropdownColor: p.cardBg,
                      isExpanded: true,
                      icon: Icon(
                        Icons.category_outlined,
                        color: p.textMuted,
                        size: 16,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text(
                            'all_categories'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        ...controller.archiveTypeOptions.map(
                          (type) => DropdownMenuItem(
                            value: type,
                            child: Text(
                              controller.reportTypeLabel(type),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          controller.onArchiveCategoryChanged(val);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Newest / Oldest Sort Dropdown
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                decoration: BoxDecoration(
                  color: p.cardInnerBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.inputBorder),
                ),
                child: Obx(
                  () => DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: controller.archiveSort.value,
                      dropdownColor: p.cardBg,
                      isExpanded: true,
                      icon: Icon(
                        Icons.sort_rounded,
                        color: p.textMuted,
                        size: 16,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'newest',
                          child: Text(
                            'newest_first'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'oldest',
                          child: Text(
                            'oldest_first'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'name',
                          child: Text(
                            'name_az'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'category',
                          child: Text(
                            'category_az'.tr,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          controller.onArchiveSortChanged(val);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Search Archive input
        TextField(
          controller: controller.archiveSearchController,
          onChanged: (val) {
            controller.archiveSearch.value = val;
            controller.archivePage.value = 1;
          },
          style: TextStyle(color: p.textPrimary, fontSize: 11.5),
          decoration: InputDecoration(
            hintText: 'search_archive_reports'.tr,
            hintStyle: TextStyle(color: p.textFaint, fontSize: 11),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: p.textFaint,
              size: 16,
            ),
            filled: true,
            fillColor: p.cardInnerBg,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 9,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.inputBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: p.inputBorder),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Archive Reports List
        Obx(() {
          final list = controller.pagedArchiveReports;
          if (list.isEmpty) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 36),
              alignment: Alignment.center,
              child: Text(
                'no_compiled_reports_found'.tr,
                style: TextStyle(color: p.textFaint, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            );
          }

          return Column(
            children: [
              ...list.map(
                (rep) => _buildArchiveReportTile(p, rep, currencyFormatter),
              ),
              const SizedBox(height: 10),
              _buildPaginationControls(
                p: p,
                currentPage: controller.archivePage.value,
                totalPages: controller.archiveTotalPages,
                totalItems: controller.archiveTotalItems.value > 0
                    ? controller.archiveTotalItems.value
                    : controller.filteredArchiveReports.length,
                onPrev: () {
                  if (controller.archivePage.value > 1) {
                    controller.goToArchivePage(controller.archivePage.value - 1);
                  }
                },
                onNext: () {
                  if (controller.archivePage.value < controller.archiveTotalPages) {
                    controller.goToArchivePage(controller.archivePage.value + 1);
                  }
                },
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildArchiveReportTile(
    FinPalette p,
    RecentReport rep,
    NumberFormat currencyFormatter,
  ) {
    return InkWell(
      onTap: () => controller.openReportDetails(rep),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.cardInnerBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: p.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: p.bluePillBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.table_view_rounded,
                    color: p.blueSoftText,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rep.title,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: p.bluePillBg,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              rep.id.startsWith('REP') ? rep.id : 'REP-${rep.id}',
                              style: TextStyle(
                                color: p.blueText,
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          if (rep.badge.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: p.badgeNeutralBg,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: p.borderSubtle,
                                ),
                              ),
                              child: Text(
                                _getBadgeTranslated(rep.badge),
                                style: TextStyle(
                                  color: p.indigoText,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 6),
                          Text(
                            rep.dateText,
                            style: TextStyle(
                              color: p.textFaint,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: p.textFaint,
                  size: 13,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: p.cardBg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: p.borderSubtle),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        '${'period'.tr}: ',
                        style: TextStyle(
                          color: p.textFaint,
                          fontSize: 10.5,
                        ),
                      ),
                      Text(
                        rep.period,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (rep.totalBilled > 0)
                    Text(
                      currencyFormatter.format(rep.totalBilled),
                      style: TextStyle(
                        color: p.greenText,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Action Buttons: Excel / CSV Download & Delete
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Excel / CSV Download CTA
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => controller.downloadCompiledReport(rep),
                    icon: const Icon(
                      Icons.download_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    label: Text(
                      'export_excel_csv'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                // const SizedBox(width: 8),
                // IconButton(
                //   onPressed: () => controller.confirmDeleteReport(rep),
                //   icon: const Icon(
                //     Icons.delete_outline_rounded,
                //     color: Color(0xFFEF4444),
                //     size: 16,
                //   ),
                //   style: IconButton.styleFrom(
                //     backgroundColor: const Color(
                //       0xFF7F1D1D,
                //     ).withValues(alpha: 0.2),
                //     padding: const EdgeInsets.all(6),
                //     minimumSize: const Size(28, 28),
                //     tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                //     shape: RoundedRectangleBorder(
                //       borderRadius: BorderRadius.circular(8),
                //     ),
                //   ),
                //   tooltip: 'delete_report'.tr,
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SHARED PAGINATION CONTROLS
  // ==========================================
  Widget _buildPaginationControls({
    required FinPalette p,
    required int currentPage,
    required int totalPages,
    required int totalItems,
    required VoidCallback onPrev,
    required VoidCallback onNext,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            '${'total'.tr}: $totalItems',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: p.textFaint, fontSize: 11),
          ),
        ),
        const SizedBox(width: 8),
        Row(
          children: [
            IconButton(
              onPressed: currentPage > 1 ? onPrev : null,
              icon: const Icon(Icons.chevron_left_rounded, size: 18),
              style: IconButton.styleFrom(
                backgroundColor: p.elevatedBg,
                disabledBackgroundColor: p.cardInnerBg,
                foregroundColor: p.iconPrimary,
                disabledForegroundColor: p.textFaint,
                padding: const EdgeInsets.all(4),
                minimumSize: const Size(28, 28),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$currentPage / $totalPages',
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: currentPage < totalPages ? onNext : null,
              icon: const Icon(Icons.chevron_right_rounded, size: 18),
              style: IconButton.styleFrom(
                backgroundColor: p.elevatedBg,
                disabledBackgroundColor: p.cardInnerBg,
                foregroundColor: p.iconPrimary,
                disabledForegroundColor: p.textFaint,
                padding: const EdgeInsets.all(4),
                minimumSize: const Size(28, 28),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getBadgeTranslated(String badge) {
    switch (badge) {
      case 'All Revenue':
        return 'badge_all_revenue'.tr;
      case 'Subscription':
        return 'badge_subscription'.tr;
      case 'Ad Spend':
        return 'badge_ad_spend'.tr;
      case 'Government':
        return 'badge_government'.tr;
      default:
        return badge;
    }
  }
}
