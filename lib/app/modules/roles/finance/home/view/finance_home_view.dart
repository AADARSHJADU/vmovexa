import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../routes/app_routes.dart';
import '../../../../../theme/app_theme.dart';
import '../../../../../widgets/theme_toggle_button.dart';
import '../../utils/finance_l10n.dart';
import '../../utils/finance_palette.dart';
import '../controller/finance_home_controller.dart';

class FinanceHomeView extends GetView<FinanceHomeController> {
  const FinanceHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: _buildTopGreetingHeader(context, p),
            ),
            Expanded(
              child: Obx(
                () => controller.isLoading.value && controller.recentInvoices.isEmpty && controller.kpis.value.totalRevenue == 0
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.gradientBlue,
                        ),
                      )
                    : RefreshIndicator(
                        color: AppTheme.gradientBlue,
                        backgroundColor: p.cardSlateBg,
                        onRefresh: controller.onRefresh,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            _buildPeriodFilterRow(p),
                            const SizedBox(height: 18),
                            _build4PrimaryKpiCards(p),
                            const SizedBox(height: 18),
                            _buildRevenueBySourceCard(p),
                            const SizedBox(height: 18),
                            _buildSavedTaxBreakdownCard(p),
                            const SizedBox(height: 18),
                            _buildRecentInvoicesCard(p),
                            const SizedBox(height: 18),
                            _buildActiveSubscriptionsCard(p),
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

  // ==========================================================
  // 1. Top Greeting Header (Welcome, User + Actions)
  // ==========================================================
  Widget _buildTopGreetingHeader(BuildContext context, FinPalette p) {
    return Row(
      children: [
        // Hamburger Menu Icon with subtle gradient glow
        InkWell(
          onTap: controller.onMenuTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: p.cardSlateBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.slateBorder),
              boxShadow: p.cardShadows,
            ),
            child: Icon(Icons.menu, color: p.iconPrimary, size: 22),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(
                () => Text(
                  '${'welcome_comma'.tr}${controller.userName.value}',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'overview_revenue_sub'.tr,
                style: TextStyle(
                  color: p.textMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const ThemeToggleButton(compact: true),
        const SizedBox(width: 8),
        // Refresh Action Button with AppTheme.primaryGradient glow
        Obx(
          () => InkWell(
            onTap: controller.isRefreshing.value ? null : controller.onRefresh,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: p.cardSlateBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.slateBorder),
                boxShadow: p.cardShadows,
              ),
              child: controller.isRefreshing.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.gradientPink,
                      ),
                    )
                  : Icon(Icons.refresh, color: p.iconPrimary, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // 2. Period Filter Pills (All time, This month, This quarter, This year)
  // ==========================================================
  Widget _buildPeriodFilterRow(FinPalette p) {
    final periods = [
      {'key': 'all', 'label': 'all_time'.tr},
      {'key': 'month', 'label': 'this_month'.tr},
      {'key': 'quarter', 'label': 'this_quarter'.tr},
      {'key': 'year', 'label': 'this_year'.tr},
    ];

    return Obx(() {
      final current = controller.selectedPeriod.value;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: periods.map((item) {
            final isSelected = current == item['key'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => controller.onPeriodChanged(item['key']!),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : p.cardSlateBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : p.slateBorder,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppTheme.gradientBlue.withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : p.cardShadows,
                  ),
                  child: Text(
                    item['label']!,
                    style: TextStyle(
                      color: isSelected ? Colors.white : p.textSecondary,
                      fontSize: 11.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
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

  // ==========================================================
  // 3. 4 Primary KPI Cards (Exact Mirror of FinanceDashboardPage.jsx)
  // ==========================================================
  Widget _build4PrimaryKpiCards(FinPalette p) {
    return Obx(() {
      final k = controller.kpis.value;
      return Column(
        children: [
          Row(
            children: [
              // Card 1: Collected Revenue
              Expanded(
                child: _buildKpiCard(
                  p,
                  title: 'collected_revenue'.tr,
                  value: controller.formatCurrency(k.totalRevenue),
                  subtitle: '${'base'.tr} ${controller.formatCurrency(k.baseRevenue)} + ${'tax_plus'.tr} ${controller.formatCurrency(k.taxCollected)}',
                  icon: Icons.check_circle_outline,
                  accentColor: p.green,
                  onTap: () => controller.navigateToTab(2), // Payments tab
                ),
              ),
              const SizedBox(width: 12),
              // Card 2: Total Invoices
              Expanded(
                child: _buildKpiCard(
                  p,
                  title: 'total_invoices_label'.tr,
                  value: controller.formatNumber(k.totalInvoices),
                  subtitle: '${controller.formatNumber(k.paidInvoices)} ${'paid_invoices_count'.tr}',
                  icon: Icons.receipt_long_outlined,
                  accentColor: p.blue,
                  onTap: () => controller.navigateToTab(1), // Invoices tab
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Card 3: Successful Payments
              Expanded(
                child: _buildKpiCard(
                  p,
                  title: 'successful_payments'.tr,
                  value: controller.formatCurrency(k.totalPayments),
                  subtitle: '${controller.formatNumber(k.successfulPayments)} ${'ledger_entries_count'.tr}',
                  icon: Icons.bar_chart_outlined,
                  accentColor: p.indigoText,
                  onTap: () => controller.navigateToTab(2), // Payments tab
                ),
              ),
              const SizedBox(width: 12),
              // Card 4: Outstanding Receivables
              Expanded(
                child: _buildKpiCard(
                  p,
                  title: 'outstanding_receivables'.tr,
                  value: controller.formatCurrency(k.pendingAmount),
                  subtitle: '${controller.formatNumber(k.pendingInvoices)} ${'pending_dot'.tr} ${controller.formatNumber(k.overdueInvoices)} ${'overdue_suffix'.tr}',
                  icon: Icons.warning_amber_rounded,
                  accentColor: p.amber,
                  onTap: () => controller.navigateToTab(1), // Invoices tab
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildKpiCard(
    FinPalette p, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.cardSlateBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: p.slateBorder),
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
                    title,
                    style: TextStyle(
                      color: accentColor.withValues(alpha: 0.95),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(icon, color: accentColor, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  color: accentColor,
                  size: 14,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // 4. Revenue by Source Card (Exact Mirror of FinanceDashboardPage.jsx)
  // ==========================================================
  Widget _buildRevenueBySourceCard(FinPalette p) {
    return Obx(() {
      final k = controller.kpis.value;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardSlateBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.slateBorder),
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
                        'revenue_by_source'.tr,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'revenue_by_source_sub'.tr,
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                ShaderMask(
                  shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                  child: const Icon(
                    Icons.pie_chart_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _buildBreakdownTile(
                    p,
                    label: 'advertising_campaigns'.tr,
                    amount: controller.formatCurrency(k.advertisingRevenue),
                    accentColor: p.blue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildBreakdownTile(
                    p,
                    label: 'government_psa'.tr,
                    amount: controller.formatCurrency(k.governmentRevenue),
                    accentColor: p.violet,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildBreakdownTile(
                    p,
                    label: 'subscriptions_revenue'.tr,
                    amount: controller.formatCurrency(k.subscriptionRevenue),
                    accentColor: p.green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildBreakdownTile(
                    p,
                    label: 'other_revenue'.tr,
                    amount: controller.formatCurrency(k.otherRevenue),
                    accentColor: p.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildBreakdownTile(
    FinPalette p, {
    required String label,
    required String amount,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: accentColor.withValues(alpha: 0.9),
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            amount,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w900,
              fontFamily: 'monospace',
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // 5. Saved Tax Breakdown Card (Exact Mirror of FinanceDashboardPage.jsx)
  // ==========================================================
  Widget _buildSavedTaxBreakdownCard(FinPalette p) {
    return Obx(() {
      final k = controller.kpis.value;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: p.cardSlateBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.slateBorder),
          boxShadow: p.cardShadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Left Side Title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'saved_tax_breakdown'.tr,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'saved_tax_breakdown_sub'.tr,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Right Side Action
                Flexible(
                  child: InkWell(
                    onTap: () => Get.toNamed(Routes.GST_MANAGEMENT),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: ShaderMask(
                        shaderCallback: (bounds) =>
                            AppTheme.primaryGradient.createShader(bounds),
                        child: Text(
                          'gst_ledger_arrow'.tr,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildTaxRow(p, 'base_revenue_label'.tr, controller.formatCurrency(k.baseRevenue)),
            const SizedBox(height: 8),
            _buildTaxRow(p, 'fin_cgst_short'.tr, controller.formatCurrency(k.cgst)),
            const SizedBox(height: 8),
            _buildTaxRow(p, 'fin_sgst_short'.tr, controller.formatCurrency(k.sgst)),
            const SizedBox(height: 8),
            _buildTaxRow(p, 'fin_igst_short'.tr, controller.formatCurrency(k.igst)),
            const SizedBox(height: 8),
            _buildTaxRow(p, 'gst_compensation_cess'.tr, controller.formatCurrency(k.cess)),
            const SizedBox(height: 8),
            _buildTaxRow(p, 'other_statutory_tax'.tr, controller.formatCurrency(k.otherStatutoryTax)),
            Divider(color: p.slateBorder, height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'total_tax_collected'.tr,
                    style: TextStyle(
                      color: p.amberText,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  controller.formatCurrency(k.taxCollected),
                  style: TextStyle(
                    color: p.amberText,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
            Divider(color: p.slateBorder, height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'total_collected'.tr,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  controller.formatCurrency(k.totalRevenue),
                  style: TextStyle(
                    color: p.greenText,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTaxRow(FinPalette p, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: p.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // 6. Recent Invoices Card (Top 5 Real Invoices from Backend)
  // ==========================================================
  Widget _buildRecentInvoicesCard(FinPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardSlateBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.slateBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'recent_invoices'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'latest_bills_sub'.tr,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => controller.navigateToTab(1),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: ShaderMask(
                    shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                    child: Text(
                      'view_all_arrow'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Divider(color: p.slateBorder, height: 20),
          Obx(() {
            if (controller.recentInvoices.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'no_invoices_generated'.tr,
                    style: TextStyle(color: p.textMuted, fontSize: 12),
                  ),
                ),
              );
            }
            return Column(
              children: controller.recentInvoices.map((inv) {
                final isCancelled = inv.status == 'cancelled' || inv.status == 'canceled';
                final isPaid = inv.status == 'paid';
                final isOverdue = inv.status == 'overdue';
                final statusBg = isPaid
                    ? p.greenPillBg
                    : isOverdue
                        ? p.redPillBg
                        : isCancelled
                            ? p.textSecondary.withValues(alpha: 0.15)
                            : p.amberPillBg;
                final statusColor = isPaid
                    ? p.greenText
                    : isOverdue
                        ? p.redText
                        : isCancelled
                            ? p.textSecondary
                            : p.amberText;
                final statusLabel = _translateBillingStatus(inv.status);

                final dateStr = inv.issuedAt != null
                    ? FinanceL10n.formatDate(inv.issuedAt!)
                    : '—';

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    inv.code,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      fontFamily: 'monospace',
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    inv.customerName,
                                    style: TextStyle(
                                      color: p.textLight70,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${'issued_colon'.tr}$dateStr',
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            controller.formatCurrency(inv.total),
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: statusColor.withValues(alpha: 0.35)),
                            ),
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 10),
          // View All Button with primaryGradient accent
          InkWell(
            onTap: () => controller.navigateToTab(1),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: p.cardSlateBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.gradientBlue.withValues(alpha: 0.4)),
              ),
              child: Center(
                child: ShaderMask(
                  shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                  child: Text(
                    'view_all_invoices_arrow'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // 7. Active Subscriptions Card (Top 5 Active Client Subscriptions)
  // ==========================================================
  String _translateBillingStatus(String rawStatus) {
    final key = rawStatus.trim().toLowerCase();
    if (key.isEmpty) return '—';
    if (key == 'issued') return 'unpaid'.tr;
    if (key == 'paid') return 'paid'.tr;
    if (key == 'overdue') return 'overdue'.tr;
    if (key == 'pending') return 'pending'.tr;
    if (key == 'active') return 'active'.tr;
    if (key == 'cancelled' || key == 'canceled') return 'cancelled'.tr;
    return rawStatus.capitalizeFirst ?? rawStatus;
  }

  Widget _buildActiveSubscriptionsCard(FinPalette p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardSlateBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.slateBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'active_subscriptions'.tr,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'active_client_plans_sub'.tr,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => controller.navigateToTab(3),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: ShaderMask(
                    shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                    child: Text(
                      'view_all_arrow'.tr,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Divider(color: p.slateBorder, height: 20),
          Obx(() {
            if (controller.activeSubscriptions.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'no_active_subscriptions'.tr,
                    style: TextStyle(color: p.textMuted, fontSize: 12),
                  ),
                ),
              );
            }
            return Column(
              children: controller.activeSubscriptions.map((sub) {
                final cycleDisplay = FinanceL10n.displayBillingCycle(sub.billingCycle);

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    sub.organizationName,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: p.indigoPillBg,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: p.indigo.withValues(alpha: 0.35)),
                                    ),
                                    child: Text(
                                      sub.planName,
                                      style: TextStyle(
                                        color: p.indigoSoftText,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${'cycle_colon'.tr}$cycleDisplay',
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            controller.formatCurrency(sub.amount),
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: p.greenPillBg,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: p.green.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              _translateBillingStatus(sub.status.isEmpty ? 'active' : sub.status),
                              style: TextStyle(
                                color: p.greenText,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 10),
          // View All Button with primaryGradient accent
          InkWell(
            onTap: () => controller.navigateToTab(3),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: p.cardSlateBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.gradientPink.withValues(alpha: 0.4)),
              ),
              child: Center(
                child: ShaderMask(
                  shaderCallback: (bounds) => AppTheme.primaryGradient.createShader(bounds),
                  child: Text(
                    'view_all_subscriptions_arrow'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
