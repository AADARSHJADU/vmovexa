import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/finance_palette.dart';
import '../controller/report_details_controller.dart';
import '../model/report_models.dart';

class ReportDetailsView extends GetView<ReportDetailsController> {
  const ReportDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ReportDetailsController>()) {
      Get.put(ReportDetailsController());
    }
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
          if (controller.isLoading.value) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(p.indigo),
              ),
            );
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: _buildHeaderBar(context, p),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Executive Financial KPI Cards (Top 4 Boxes matching Admin Panel 1:1)
                      _buildExecutiveKpis(p, currencyFormatter),
                      const SizedBox(height: 16),

                      // Metadata Strip (Period, Generated On, Invoice Count, CGST Ledger Note)
                      _buildMetadataStrip(p),
                      const SizedBox(height: 16),

                      // Itemized Transaction Ledger & Invoices Section
                      _buildItemizedLedgerSection(p, currencyFormatter),
                      const SizedBox(height: 24),
                    ],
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
  // TOP HEADER BAR & CTAS
  // ==========================================
  Widget _buildHeaderBar(BuildContext context, FinPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back to Reports Button
            InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: p.elevatedBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.arrow_back_rounded,
                      color: p.iconSecondary,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'back_to_reports'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Refresh & Export Excel/CSV Action CTAs
            Column(
              children: [
                IconButton(
                  onPressed: () => controller.fetchDetails(),
                  icon: Icon(
                    Icons.refresh_rounded,
                    color: p.iconSecondary,
                    size: 18,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: p.elevatedBg,
                    padding: const EdgeInsets.all(7),
                    minimumSize: const Size(34, 34),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: p.cardBorder),
                    ),
                  ),
                  tooltip: 'refresh'.tr,
                ),

              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: MediaQuery.of(context).size.width,
          height: 45,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: p.indigo.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ElevatedButton.icon(
            onPressed: controller.isDownloading.value
                ? null
                : () => controller.exportCsv(),
            icon: controller.isDownloading.value
                ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : const Icon(
              Icons.download_rounded,
              size: 15,
              color: Colors.white,
            ),
            label: Text(
              controller.isDownloading.value
                  ? 'downloading'.tr
                  : 'export_excel_csv'.tr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Report Title, REP ID Badge & Status Badge
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              controller.reportTitle.value.isNotEmpty
                  ? controller.reportTitle.value
                  : 'financial_reports'.tr,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.3,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: p.bluePillBg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: p.blue.withValues(alpha: 0.45)),
              ),
              child: Text(
                'REP-${controller.reportId.value}',
                style: TextStyle(
                  color: p.blueText,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
              ),
            ),
            _buildStatusBadge(p, controller.status.value),
          ],
        ),
        const SizedBox(height: 4),

        // Subtitle / Legal period description
        Text(
          '${'itemized_transaction_ledger_desc'.tr} ${controller.periodStr.value}',
          style: TextStyle(
            color: p.textMuted,
            fontSize: 11.5,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(FinPalette p, String status) {
    Color bg = p.greenPillBg;
    Color border = p.green.withValues(alpha: 0.45);
    Color text = p.greenText;
    String label = 'ready'.tr;

    final lower = status.toLowerCase();
    if (lower == 'generating') {
      bg = p.amberPillBg;
      border = p.amber.withValues(alpha: 0.45);
      text = p.amberText;
      label = 'generating'.tr;
    } else if (lower == 'failed') {
      bg = p.redPillBg;
      border = p.red.withValues(alpha: 0.45);
      text = p.redText;
      label = 'failed'.tr;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Text(
        '● $label',
        style: TextStyle(
          color: text,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ==========================================
  // TOP 4 EXECUTIVE FINANCIAL KPI CARDS
  // ==========================================
  Widget _buildExecutiveKpis(FinPalette p, NumberFormat currencyFormatter) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            // 1. Gross Invoiced / Billed
            _buildKpiCard(
              p: p,
              width: cardWidth,
              title: 'gross_billed'.tr,
              value: currencyFormatter.format(controller.totalBilled.value),
              subtitle: 'billed_across_ledger'.tr,
              valueColor: p.textPrimary,
              borderColor: p.cardBorder,
              bgHighlight: Colors.transparent,
            ),

            // 2. Realized Collections
            _buildKpiCard(
              p: p,
              width: cardWidth,
              title: 'realized_collections'.tr,
              value: currencyFormatter.format(controller.totalRevenue.value),
              subtitle: 'settled_realized'.tr,
              valueColor: p.greenText,
              borderColor: p.green.withValues(alpha: 0.4),
              bgHighlight: p.greenPillBg,
            ),

            // 3. Total GST Accrued
            _buildKpiCard(
              p: p,
              width: cardWidth,
              title: 'total_gst_accrued'.tr,
              value: currencyFormatter.format(controller.totalTax.value),
              subtitle:
                  '${'fin_cgst_short'.tr} ₹${currencyFormatter.format(controller.cgstTotal.value).replaceAll('₹', '')} · ${'fin_sgst_short'.tr} ₹${currencyFormatter.format(controller.sgstTotal.value).replaceAll('₹', '')} · ${'fin_igst_short'.tr} ₹${currencyFormatter.format(controller.igstTotal.value).replaceAll('₹', '')} | ${'cess_short'.tr} ₹${currencyFormatter.format(controller.cessTotal.value).replaceAll('₹', '')} · ${'other_short'.tr} ₹${currencyFormatter.format(controller.otherStatutoryTaxTotal.value).replaceAll('₹', '')}',
              valueColor: p.amberText,
              borderColor: p.amber.withValues(alpha: 0.4),
              bgHighlight: p.amberPillBg,
            ),

            // 4. Outstanding Receivables
            _buildKpiCard(
              p: p,
              width: cardWidth,
              title: 'outstanding_receivables'.tr,
              value: currencyFormatter.format(controller.pendingDues.value),
              subtitle: 'unpaid_balance'.tr,
              valueColor: p.redText,
              borderColor: p.red.withValues(alpha: 0.4),
              bgHighlight: p.redPillBg,
            ),
          ],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required FinPalette p,
    required double width,
    required String title,
    required String value,
    required String subtitle,
    required Color valueColor,
    required Color borderColor,
    required Color bgHighlight,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgHighlight != Colors.transparent ? bgHighlight : p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: bgHighlight == Colors.transparent ? p.cardShadows : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textFaint,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 10,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // METADATA STRIP
  // ==========================================
  Widget _buildMetadataStrip(FinPalette p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 20,
            runSpacing: 10,
            children: [
              _buildMetaItem(
                p: p,
                label: 'period_label'.tr,
                value: controller.periodStr.value.isNotEmpty
                    ? controller.periodStr.value
                    : '—',
                valueColor: p.textPrimary,
              ),
              _buildMetaItem(
                p: p,
                label: 'generated_on'.tr,
                value: controller.generatedDate.value.isNotEmpty
                    ? controller.generatedDate.value
                    : '—',
                valueColor: p.textSecondary,
              ),
              _buildMetaItem(
                p: p,
                label: 'invoice_count'.tr,
                value:
                    '${controller.allInvoices.length} ${'transactions'.tr}',
                valueColor: p.blueSoftText,
                isBold: true,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: p.divider, height: 1),
          const SizedBox(height: 8),
          Text(
            'rule_46_cgst_statutory'.tr,
            style: TextStyle(
              color: p.textFaint,
              fontSize: 10,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaItem({
    required FinPalette p,
    required String label,
    required String value,
    required Color valueColor,
    bool isBold = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: p.textFaint,
            fontSize: 9,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 11.5,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // ITEMIZED LEDGER & INVOICES SECTION
  // ==========================================
  Widget _buildItemizedLedgerSection(FinPalette p, NumberFormat currencyFormatter) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title & Subtitle
          Text(
            'itemized_ledger_and_invoices'.tr,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'line_items_breakdown'.tr,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),

          // Filters: Status Dropdown (Exact 4 options) & Search Bar
          Row(
            children: [
              // Status Filter Dropdown
              Expanded(
                flex: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                  decoration: BoxDecoration(
                    color: p.elevatedBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.inputBorder),
                  ),
                  child: Obx(
                    () => DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.statusFilter.value,
                        dropdownColor: p.cardBg,
                        isExpanded: true,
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
                              style: TextStyle(color: p.textPrimary, fontSize: 11),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'paid',
                            child: Text(
                              'paid'.tr,
                              style: TextStyle(color: p.greenText, fontSize: 11),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'issued',
                            child: Text(
                              'issued_unpaid'.tr,
                              style: TextStyle(color: p.amberText, fontSize: 11),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'overdue',
                            child: Text(
                              'overdue'.tr,
                              style: TextStyle(color: p.redText, fontSize: 11),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            controller.onStatusFilterChanged(val);
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Search Bar
              Expanded(
                flex: 5,
                child: TextField(
                  controller: controller.searchController,
                  onChanged: controller.onSearchChanged,
                  style: TextStyle(color: p.textPrimary, fontSize: 11.5),
                  decoration: InputDecoration(
                    hintText: 'search_invoice_ph'.tr,
                    hintStyle: TextStyle(color: p.textFaint, fontSize: 11),
                    prefixIcon: Icon(Icons.search_rounded, color: p.textFaint, size: 16),
                    filled: true,
                    fillColor: p.elevatedBg,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: p.inputBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: p.inputBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: p.indigo),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Invoices Items List
          Obx(() {
            final pagedList = controller.pagedInvoices;
            if (pagedList.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                decoration: BoxDecoration(
                  color: p.cardInnerBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.borderSubtle),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      color: p.textFaint,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'no_matching_transactions'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: pagedList.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final inv = pagedList[index];
                    return _buildInvoiceCard(p, inv, currencyFormatter);
                  },
                ),
                const SizedBox(height: 14),

                // Pagination Controls
                _buildPaginationControls(p),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInvoiceCard(FinPalette p, LiveInvoiceItem inv, NumberFormat currencyFormatter) {
    Color statusBg = p.greenPillBg;
    Color statusBorder = p.green.withValues(alpha: 0.45);
    Color statusColor = p.greenText;

    if (inv.status == 'issued') {
      statusBg = p.amberPillBg;
      statusBorder = p.amber.withValues(alpha: 0.45);
      statusColor = p.amberText;
    } else if (inv.status == 'overdue') {
      statusBg = p.redPillBg;
      statusBorder = p.red.withValues(alpha: 0.45);
      statusColor = p.redText;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardInnerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Code Badge, Client Name, Payer Type, Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: p.blue.withValues(alpha: 0.45)),
                ),
                child: Text(
                  inv.code,
                  style: TextStyle(
                    color: p.blueText,
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inv.customerName,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      inv.formattedPayerType,
                      style: TextStyle(
                        color: p.textFaint,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: statusBorder),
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

          // Details Grid (Category, Dates, Taxable, Tax, Gross Total)
          Container(
            padding: const EdgeInsets.all(10),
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
                      '${'category'.tr}:',
                      style: TextStyle(color: p.textFaint, fontSize: 10.5),
                    ),
                    Text(
                      inv.formattedBillingStream,
                      style: TextStyle(
                        color: p.indigoText,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${'issue_date'.tr} / ${'due_date'.tr}:',
                      style: TextStyle(color: p.textFaint, fontSize: 10.5),
                    ),
                    Text(
                      '${inv.issuedAt.split('T').first} → ${inv.dueAt.isNotEmpty ? inv.dueAt.split('T').first : '—'}',
                      style: TextStyle(color: p.textSecondary, fontSize: 10.5),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Divider(color: p.divider, height: 1),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'taxable_subtotal'.tr,
                      style: TextStyle(color: p.textMuted, fontSize: 10.5),
                    ),
                    Text(
                      currencyFormatter.format(inv.subtotal),
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'total_tax'.tr,
                      style: TextStyle(color: p.amberText, fontSize: 10.5),
                    ),
                    Text(
                      currencyFormatter.format(inv.taxAmount),
                      style: TextStyle(
                        color: p.amberText,
                        fontSize: 11,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'gross_total'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 11.5,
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
  // PAGINATION CONTROLS
  // ==========================================
  Widget _buildPaginationControls(FinPalette p) {
    return Obx(() {
      final current = controller.currentPage.value;
      final total = controller.totalPages;

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Page Button
          OutlinedButton.icon(
            onPressed: current > 1
                ? () => controller.onPageChanged(current - 1)
                : null,
            icon: const Icon(Icons.chevron_left_rounded, size: 14),
            label: Text('previous'.tr, style: const TextStyle(fontSize: 11)),
            style: OutlinedButton.styleFrom(
              foregroundColor: p.textPrimary,
              disabledForegroundColor: p.textFaint,
              side: BorderSide(color: p.border),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),

          // Page Indicator
          Text(
            '${'page'.tr} $current ${'of'.tr} $total',
            style: TextStyle(
              color: p.textMuted,
              fontSize: 11,
              fontFamily: 'monospace',
            ),
          ),

          // Next Page Button
          OutlinedButton.icon(
            onPressed: current < total
                ? () => controller.onPageChanged(current + 1)
                : null,
            label: Text('next'.tr, style: const TextStyle(fontSize: 11)),
            icon: const Icon(Icons.chevron_right_rounded, size: 14),
            style: OutlinedButton.styleFrom(
              foregroundColor: p.textPrimary,
              disabledForegroundColor: p.textFaint,
              side: BorderSide(color: p.border),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      );
    });
  }
}
