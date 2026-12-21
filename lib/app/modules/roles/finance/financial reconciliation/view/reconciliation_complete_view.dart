import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/financial_reconciliation_controller.dart';

class ReconciliationCompleteView extends GetView<FinancialReconciliationController> {
  const ReconciliationCompleteView({super.key});

  static const Color kCardBg = Color(0xFF13131F);
  static const Color kInputBg = Color(0xFF1B1B2A);
  static const Color kBorderColor = Color(0xFF232336);

  @override
  Widget build(BuildContext context) {
    final todayFormatted = DateFormat('dd MMM yyyy').format(DateTime.now());

    return Column(
      children: [
        _buildTopBar(),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            child: Obx(() {
              final accountName = controller.completedAccountName.value.isNotEmpty
                  ? controller.completedAccountName.value
                  : 'consolidated_corporate_accounts'.tr;
              final period = controller.completedPeriod.value.isNotEmpty
                  ? controller.completedPeriod.value
                  : DateFormat('MMMM yyyy').format(DateTime.now());
              final balance = controller.completedBalance.value.isNotEmpty
                  ? controller.completedBalance.value
                  : '₹0.00';
              final matchedRate = controller.completedMatchedRate.value.isNotEmpty
                  ? controller.completedMatchedRate.value
                  : '100%';
              final discrepancy = controller.completedDiscrepancy.value.isNotEmpty
                  ? controller.completedDiscrepancy.value
                  : 'recon_zero_variance_balanced'.tr;
              final statementRef = controller.completedStatementRef.value.isNotEmpty
                  ? controller.completedStatementRef.value
                  : 'BRS-${DateTime.now().year}${DateTime.now().month.toString().padLeft(2, '0')}-0001';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderBanner(),
                  const SizedBox(height: 16),
                  _build4KpiGrid(
                    accountName: accountName,
                    period: period,
                    balance: balance,
                    matchedRate: matchedRate,
                    discrepancy: discrepancy,
                  ),
                  const SizedBox(height: 18),
                  _buildBrsCertificateCard(
                    period: period,
                    balance: balance,
                    statementRef: statementRef,
                    dateStr: todayFormatted,
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: kCardBg,
        border: Border(bottom: BorderSide(color: kBorderColor, width: 1)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: controller.backToRoster,
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF1C1C2D),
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
                  'recon_complete_title'.tr,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'recon_complete_brs_label'.tr,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: controller.backToRoster,
            icon: const Icon(Icons.list_alt_rounded, size: 15, color: Color(0xFF60A5FA)),
            label: Text(
              'back'.tr,
              style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 11.5, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF334155)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B).withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5)),
            ),
            child: const Icon(Icons.check_rounded, color: Color(0xFF34D399), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'recon_complete_title'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w900),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF065F46),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF34D399).withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(color: Color(0xFF34D399), shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'recon_100_balanced'.tr,
                            style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 10, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'recon_complete_subtitle'.tr,
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _build4KpiGrid({
    required String accountName,
    required String period,
    required String balance,
    required String matchedRate,
    required String discrepancy,
  }) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.35,
      children: [
        _kpiTile(
          label: 'recon_account_audited'.tr,
          value: accountName,
          sub: 'recon_active_operating_acc'.tr,
          icon: Icons.description_outlined,
          accent: const Color(0xFF60A5FA),
        ),
        _kpiTile(
          label: 'recon_reconciled_period'.tr,
          value: period,
          sub: 'recon_monthly_audit_cycle'.tr,
          icon: Icons.access_time_rounded,
          accent: const Color(0xFFA78BFA),
        ),
        _kpiTile(
          label: 'recon_audited_balance'.tr,
          value: balance,
          sub: 'recon_matched_with_bank_feed'.tr,
          icon: Icons.account_balance_wallet_outlined,
          accent: const Color(0xFF34D399),
          isMono: true,
        ),
        _kpiTile(
          label: 'recon_net_variance'.tr,
          value: discrepancy,
          sub: '$matchedRate ${'recon_records_matched'.tr}',
          icon: Icons.verified_user_outlined,
          accent: const Color(0xFF34D399),
        ),
      ],
    );
  }

  Widget _kpiTile({
    required String label,
    required String value,
    required String sub,
    required IconData icon,
    required Color accent,
    bool isMono = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: accent, size: 15),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: isMono ? 15 : 13,
              fontWeight: FontWeight.w900,
              fontFamily: isMono ? 'monospace' : null,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            sub,
            style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBrsCertificateCard({
    required String period,
    required String balance,
    required String statementRef,
    required String dateStr,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user_rounded, color: Color(0xFF34D399), size: 15),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'recon_official_brs'.tr.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF34D399),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'recon_certificate_title'.tr,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 3),
          Text(
            'recon_verified_telemetry_sub'.tr,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: kInputBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kBorderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'recon_statement_ref'.tr.toUpperCase(),
                      style: const TextStyle(color: Colors.white38, fontSize: 9.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statementRef,
                      style: const TextStyle(
                        color: Color(0xFF93C5FD),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
                Text(dateStr, style: const TextStyle(color: Colors.white60, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _auditLineRow(
            title: '${'recon_opening_balance_for'.tr} $period',
            ledger: balance,
            bankFeed: balance,
            variance: '₹0.00',
            badge: 'recon_matched_badge'.tr,
          ),
          const SizedBox(height: 10),
          _auditLineRow(
            title: 'recon_gateway_inflow_row'.tr,
            ledger: 'recon_reconciled_badge'.tr,
            bankFeed: 'recon_reconciled_badge'.tr,
            variance: '₹0.00',
            badge: 'recon_matched_badge'.tr,
          ),
          const SizedBox(height: 10),
          _auditLineRow(
            title: 'recon_operator_payouts_row'.tr,
            ledger: 'recon_cleared_badge'.tr,
            bankFeed: 'recon_cleared_badge'.tr,
            variance: '₹0.00',
            badge: 'recon_cleared_badge'.tr,
          ),
          const SizedBox(height: 10),
          _auditLineRow(
            title: 'recon_closing_ledger_pos'.tr,
            ledger: balance,
            bankFeed: balance,
            variance: 'recon_zero_variance_amt'.tr,
            badge: 'recon_100_balanced'.tr,
            highlight: true,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF064E3B).withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 17),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'recon_audit_status_sealed'.tr,
                        style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'recon_audit_sealed_desc'.tr,
                  style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.35),
                ),
                const SizedBox(height: 8),
                Text(
                  '${'recon_seal_prefix'.tr} $statementRef-OK',
                  style: const TextStyle(
                    color: Color(0xFF34D399),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _auditLineRow({
    required String title,
    required String ledger,
    required String bankFeed,
    required String variance,
    required String badge,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFF064E3B).withValues(alpha: 0.2) : kInputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? const Color(0xFF10B981).withValues(alpha: 0.4) : kBorderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF065F46).withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(color: Color(0xFF34D399), fontSize: 9.5, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${'recon_ledger_record'.tr}: $ledger', style: const TextStyle(color: Colors.white60, fontSize: 10.5)),
              Text('${'recon_bank_feed'.tr}: $bankFeed', style: const TextStyle(color: Colors.white60, fontSize: 10.5)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${'recon_variance_label'.tr}: $variance',
            style: TextStyle(
              color: highlight ? const Color(0xFF34D399) : Colors.white54,
              fontSize: 10.5,
              fontWeight: highlight ? FontWeight.bold : FontWeight.w500,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
