import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vmovexa/app/theme/app_theme.dart';
import '../../utils/finance_l10n.dart';
import '../../utils/finance_palette.dart';
import '../controller/financial_reconciliation_controller.dart';
import '../model/financial_reconciliation_model.dart';
import 'start_reconciliation_view.dart';
import 'reconciliation_complete_view.dart';

class FinancialReconciliationView extends GetView<FinancialReconciliationController> {
  const FinancialReconciliationView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.fin;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Obx(() {
          switch (controller.currentScreenIndex.value) {
            case 2:
              return const ReconciliationCompleteView();
            case 1:
              return const StartReconciliationView();
            case 0:
            default:
              return _buildDashboard(context, p);
          }
        }),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, FinPalette p) {
    return Column(
      children: [
        _buildAppBar(p),
        Expanded(
          child: Obx(() {
            if (controller.isLoadingSummary.value && controller.summary.value == null) {
              return Center(child: CircularProgressIndicator(color: p.blue));
            }

            final summary = controller.summary.value ?? ReconciliationSummaryModel.empty();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 4 Summary KPI Cards matching Admin Panel 1:1
                  _buildKpiGrid(p, summary),
                  const SizedBox(height: 18),

                  // Ledger Accounts Roster Section
                  _buildAccountsSection(context, p),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }

  // ==========================================
  // TOP APP BAR
  // ==========================================
  Widget _buildAppBar(FinPalette p) {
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
            icon: Icon(Icons.arrow_back_rounded, color: p.iconPrimary, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: p.elevatedBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                  'reconciliation'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'reconcile_corporate_sub'.tr,
                  style: TextStyle(color: p.textMuted, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: controller.loadReconciliationSummary,
            icon: Icon(Icons.refresh_rounded, color: p.iconSecondary, size: 18),
            style: IconButton.styleFrom(
              backgroundColor: p.elevatedBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              minimumSize: const Size(36, 36),
            ),
            tooltip: 'refresh'.tr,
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => controller.startWizardForAccount(null),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 12),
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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 15),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'start_recon_wizard'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 4 SUMMARY KPI CARDS MATCHING ADMIN PANEL 1:1
  // ==========================================
  Widget _buildKpiGrid(FinPalette p, ReconciliationSummaryModel summary) {
    return LayoutBuilder(builder: (context, constraints) {
      final cardWidth = (constraints.maxWidth - 10) / 2;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          // 1. Total Transactions
          _buildKpiCard(
            p: p,
            width: cardWidth,
            label: 'total_transactions'.tr.toUpperCase(),
            value: '${summary.totalTransactions}',
            sub: 'recorded_across_accounts'.tr,
            valColor: p.indigoSoftText,
            icon: Icons.receipt_long_outlined,
            iconBg: p.indigoPillBg,
            iconColor: p.indigoText,
          ),
          // 2. Matched Feeds
          _buildKpiCard(
            p: p,
            width: cardWidth,
            label: 'matched_feeds'.tr.toUpperCase(),
            value: '${summary.matched}',
            sub: 'auto_matched_bank'.tr,
            valColor: p.greenText,
            icon: Icons.check_circle_outline_rounded,
            iconBg: p.greenPillBg,
            iconColor: p.greenText,
          ),
          // 3. Requires Review
          _buildKpiCard(
            p: p,
            width: cardWidth,
            label: 'requires_review'.tr.toUpperCase(),
            value: '${summary.unmatched}',
            sub: 'requires_audit'.tr,
            valColor: p.redText,
            icon: Icons.warning_amber_rounded,
            iconBg: p.redPillBg,
            iconColor: p.redText,
          ),
          // 4. In Progress
          _buildKpiCard(
            p: p,
            width: cardWidth,
            label: 'in_progress'.tr.toUpperCase(),
            value: '${summary.inProgress}',
            sub: 'pending_bank_clearance'.tr,
            valColor: p.amberText,
            icon: Icons.sync_rounded,
            iconBg: p.amberPillBg,
            iconColor: p.amberText,
          ),
        ],
      );
    });
  }

  Widget _buildKpiCard({
    required FinPalette p,
    required double width,
    required String label,
    required String value,
    required String sub,
    required Color valColor,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(16),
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
                  label,
                  style: TextStyle(
                    color: p.textFaint,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: valColor,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: TextStyle(color: p.textMuted, fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // LEDGER ACCOUNTS ROSTER SECTION
  // ==========================================
  Widget _buildAccountsSection(BuildContext context, FinPalette p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.cardAltBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.cardBorder),
        boxShadow: p.cardShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Text(
            'ledger_accounts_roster'.tr.toUpperCase(),
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'ledger_accounts_sub'.tr,
            style: TextStyle(color: p.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 14),

          // Search Box with clear button
          Obx(() {
            final searchVal = controller.accountSearch.value;
            return TextField(
              onChanged: (val) {
                controller.accountSearch.value = val;
                controller.currentPage.value = 1;
              },
              style: TextStyle(color: p.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'search_accounts_ph'.tr,
                hintStyle: TextStyle(color: p.textFaint, fontSize: 12),
                prefixIcon: Icon(Icons.search_rounded, color: p.textFaint, size: 18),
                suffixIcon: searchVal.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear_rounded, color: p.textFaint, size: 16),
                        onPressed: () {
                          controller.accountSearch.value = '';
                          controller.currentPage.value = 1;
                        },
                      )
                    : null,
                filled: true,
                fillColor: p.cardInnerBg,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.inputBorder)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: p.blueSoftText)),
              ),
            );
          }),
          const SizedBox(height: 14),

          // Accounts List
          Obx(() {
            final accounts = controller.paginatedAccounts;
            if (accounts.isEmpty) {
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 36),
                alignment: Alignment.center,
                child: Text(
                  controller.accountSearch.value.isNotEmpty
                      ? 'no_matching_accounts'.tr
                      : 'no_accounts_configured'.tr,
                  style: TextStyle(color: p.textFaint, fontSize: 12),
                ),
              );
            }

            return Column(
              children: accounts.map((acc) => _buildAccountCard(p, acc)).toList(),
            );
          }),

          const SizedBox(height: 12),

          // Pagination
          Obx(() => _buildPagination(p)),
        ],
      ),
    );
  }

  // Account Card matching Admin Panel 1:1 with primaryGradient action
  Widget _buildAccountCard(FinPalette p, ReconciliationAccountModel acc) {
    final isReconciled = acc.status.toLowerCase() == 'reconciled';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardInnerBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: p.bluePillBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  acc.category.toUpperCase(),
                  style: TextStyle(color: p.blueText, fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isReconciled ? p.greenPillBg : p.amberPillBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isReconciled
                        ? p.green.withValues(alpha: 0.4)
                        : p.amber.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  '● ${FinanceL10n.displayReconStatus(acc.status)}',
                  style: TextStyle(
                    color: isReconciled ? p.greenText : p.amberText,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            acc.name,
            style: TextStyle(color: p.textPrimary, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            acc.accountNumber,
            style: TextStyle(color: p.textMuted, fontSize: 11, fontFamily: 'monospace'),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: p.borderSubtle),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn(p, 'txns'.tr.toUpperCase(), '${acc.totalTxns}', p.textPrimary),
                _buildStatColumn(p, 'matched'.tr.toUpperCase(), '${acc.matched}', p.greenText),
                _buildStatColumn(p, 'unmatched'.tr.toUpperCase(), '${acc.unmatched}', p.redText),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ledger_balance'.tr.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.textFaint, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        acc.ledgerBalance,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => controller.startWizardForAccount(acc),
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: p.indigo.withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          'reconcile'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(FinPalette p, String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: p.textFaint, fontSize: 9, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
        ),
      ],
    );
  }

  // Pagination controls
  Widget _buildPagination(FinPalette p) {
    final total = controller.totalPages;
    final current = controller.currentPage.value;
    final count = controller.filteredAccounts.length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'fin_page_x_of_y_accounts'.trParams({
            'cur': '$current',
            'tot': '$total',
            'cnt': '$count',
          }),
          style: TextStyle(color: p.textMuted, fontSize: 11),
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.chevron_left_rounded, color: p.iconPrimary),
              onPressed: current > 1 ? () => controller.currentPage.value-- : null,
              disabledColor: p.textFaint,
            ),
            IconButton(
              icon: Icon(Icons.chevron_right_rounded, color: p.iconPrimary),
              onPressed: current < total ? () => controller.currentPage.value++ : null,
              disabledColor: p.textFaint,
            ),
          ],
        ),
      ],
    );
  }
}
